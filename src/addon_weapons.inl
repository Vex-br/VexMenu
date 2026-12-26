// VexMenu - addon API 1.4: weapons, their ammo, how they shoot, and the player's weapon wheel. A part of addons.cpp, inside its
// unnamed namespace. Changes that go back are made in undo_weapons.inl.
constexpr uint32_t kBareHands = 0x5595784F;  // the game's Unarmed: no weapon for an addon
constexpr int kMostAmmo = 100000;            // ViceHook's

// VEXMENU_OK, or why not. NULL is the player.
int32_t whoOf(const uint64_t ped[2], Entity* out) {
    *out = given(ped) ? entityOf(ped) : Entity(game::me());
    if (!game::exists(*out)) return given(ped) ? VEXMENU_BAD_HANDLE : VEXMENU_ERROR;  // no player: a loading screen
    return game::isPed(*out) ? VEXMENU_OK : VEXMENU_BAD_HANDLE;
}
uint32_t VEXMENU_CALL api_weapon_find(void* ctx, const char* name) {
    std::string n;
    return byContext(ctx) && name && gameText(name, 96, false, &n) ? weapons::byName(util::trim(n)) : 0;
}
int32_t VEXMENU_CALL api_weapon_give(void* ctx, const uint64_t ped[2], uint32_t weapon, uint32_t flags) {
    Addon* a = byContext(ctx);
    if (!a) return VEXMENU_NOT_ACTIVE;
    if (!inOwnJob(a)) return VEXMENU_NOT_IN_JOB;
    if (!weapon || weapon == kBareHands || flags > (VEXMENU_WEAPON_IN_HAND | VEXMENU_WEAPON_REPLACE)) return VEXMENU_BAD_ARG;
    Entity who;
    if (const int32_t bad = whoOf(ped, &who)) return bad;
    if (!vhx::ready(VF::GiveWeapons)) return VEXMENU_ERROR;
    if (!weapons::valid(weapon)) return VEXMENU_NOT_FOUND;
    const weapons::Given r = weapons::giveFor(who, weapon, (flags & VEXMENU_WEAPON_REPLACE) != 0, (flags & VEXMENU_WEAPON_IN_HAND) != 0);
    if (a->state != State::Active) return VEXMENU_NOT_ACTIVE;  // it waited
    switch (r) {
        case weapons::Given::Yes: return VEXMENU_OK;
        case weapons::Given::NoRoom: return VEXMENU_LIMIT;
        case weapons::Given::Away: return VEXMENU_BUSY;
        case weapons::Given::Gone: return VEXMENU_BAD_HANDLE;
        default: return VEXMENU_ERROR;
    }
}

// The weapons on a ped's body, without its bare hands. False: they can't be read.
bool ammoOf(const Entity& who, std::vector<VhAmmo>* out) {
    out->assign(16, VhAmmo{});
    int n = vhx::calls().pedAmmo(who, out->data(), int(out->size()));
    if (n > int(out->size())) out->assign(size_t(n), VhAmmo{}), n = std::min(n, vhx::calls().pedAmmo(who, out->data(), n));
    if (n < 0) return false;
    out->resize(size_t(n));
    for (const ammo::Held& h : ammo::held(who))  // those it doesn't see (ammo.cpp)
        if (std::none_of(out->begin(), out->end(), [&h](const VhAmmo& w) { return w.weapon == h.weapon; })) out->push_back({h.weapon, h.magazine, h.rounds, h.total});
    out->erase(std::remove_if(out->begin(), out->end(), [](const VhAmmo& w) { return !w.weapon || w.weapon == kBareHands; }), out->end());
    return true;
}
KeroWeaponV1 weaponRow(const VhAmmo& w, uint32_t hand) {
    KeroWeaponV1 r{};
    r.weapon = w.weapon, r.in_hand = w.weapon == hand, r.magazine = w.magazineSize, r.rounds = w.rounds, r.total = w.total;
    copyText(r.name, sizeof r.name, weapons::label(w.weapon));
    return r;
}
int32_t VEXMENU_CALL api_weapon_list(void* ctx, const uint64_t ped[2], KeroWeaponV1* out, uint32_t capacity, uint32_t* count) {
    if (count) *count = 0;
    if (!byContext(ctx)) return VEXMENU_NOT_ACTIVE;
    if (!out && (capacity || !count)) return VEXMENU_BAD_ARG;
    Entity who;
    if (const int32_t bad = whoOf(ped, &who)) return bad;
    std::vector<VhAmmo> has;
    if (!vhx::ready(VF::Ammo) || !ammoOf(who, &has)) return VEXMENU_ERROR;
    const uint32_t hand = weapons::inHand(who);
    for (size_t i = 0; i < has.size() && i < capacity; ++i) out[i] = weaponRow(has[i], hand);
    if (count) *count = uint32_t(has.size());
    return VEXMENU_OK;
}
// The one weapon a call is about: 0 is what the ped holds.
int32_t oneWeapon(const uint64_t ped[2], uint32_t weapon, Entity* who, uint32_t* hand, VhAmmo* out) {
    if (const int32_t bad = whoOf(ped, who)) return bad;
    std::vector<VhAmmo> has;
    if (!vhx::ready(VF::Ammo) || !ammoOf(*who, &has)) return VEXMENU_ERROR;
    *hand = weapons::inHand(*who);
    for (const VhAmmo& w : has)
        if (w.weapon == (weapon ? weapon : *hand)) return *out = w, VEXMENU_OK;
    return VEXMENU_NOT_FOUND;
}
int32_t VEXMENU_CALL api_weapon_ammo_get(void* ctx, const uint64_t ped[2], uint32_t weapon, KeroWeaponV1* out) {
    if (out) *out = KeroWeaponV1{};
    if (!byContext(ctx)) return VEXMENU_NOT_ACTIVE;
    if (!out) return VEXMENU_BAD_ARG;
    Entity who;
    uint32_t hand = 0;
    VhAmmo w{};
    if (const int32_t bad = oneWeapon(ped, weapon, &who, &hand, &w)) return bad;
    *out = weaponRow(w, hand);
    return VEXMENU_OK;
}
int32_t VEXMENU_CALL api_weapon_ammo_set(void* ctx, const uint64_t ped[2], uint32_t weapon, int32_t rounds, int32_t total) {
    if (!byContext(ctx)) return VEXMENU_NOT_ACTIVE;
    if (rounds < VEXMENU_AMMO_KEEP || rounds > kMostAmmo || total < VEXMENU_AMMO_KEEP || total > kMostAmmo) return VEXMENU_BAD_ARG;
    Entity who;
    uint32_t hand = 0;
    VhAmmo w{};
    if (const int32_t bad = oneWeapon(ped, weapon, &who, &hand, &w)) return bad;
    // In the magazine never more than it holds (or has now: one more can be in the barrel), and never more than there are in all.
    int in = rounds == VEXMENU_AMMO_KEEP ? w.rounds : std::min(rounds, std::max(w.magazineSize, w.rounds));
    int all = total == VEXMENU_AMMO_KEEP ? std::max(w.total, in) : total;
    if (const int most = weapons::mostAmmo(who, w.weapon); most && total != VEXMENU_AMMO_KEEP) all = std::min(all, most);  // the game doesn't keep more
    in = std::min(in, all);
    if (in == w.rounds && all == w.total) return VEXMENU_OK;
    if (all > w.total) weapons::keepAmmo(who, w.weapon, all);
    VhAmmo sees[64];
    const int n = std::min(vhx::calls().pedAmmo(who, sees, int(std::size(sees))), int(std::size(sees)));
    const bool its = std::any_of(sees, sees + std::max(n, 0), [&w](const VhAmmo& x) { return x.weapon == w.weapon; });
    return (its ? vhx::calls().pedAmmoSet(who, w.weapon, in, all) != FALSE : ammo::setHeld(who, w.weapon, in, all)) ? VEXMENU_OK : VEXMENU_ERROR;
}

bool isStat(int32_t stat) { return stat >= VEXMENU_WEAPON_SPREAD && stat <= VEXMENU_WEAPON_RECOVERY; }
int32_t VEXMENU_CALL api_weapon_stat_get(void* ctx, uint32_t weapon, int32_t stat, float* now, float* own) {
    if (now) *now = 0;
    if (own) *own = 0;
    if (!byContext(ctx)) return VEXMENU_NOT_ACTIVE;
    if (!weapon || weapon == kBareHands || !isStat(stat) || (!now && !own)) return VEXMENU_BAD_ARG;
    if (!vhx::ready(VF::WeaponStats)) return VEXMENU_ERROR;
    const undo::Key key = undo::weaponStat(weapon, uint32_t(stat));
    float is = 0, was = 0;
    if (!weapons::valid(weapon) || !undo::statNow(key, &is)) return VEXMENU_NOT_FOUND;
    if (!undo::own(key, &was) && !wmods::own(weapon, stat, &was)) was = is;
    if (now) *now = is;
    if (own) *own = was;
    return VEXMENU_OK;
}
int32_t VEXMENU_CALL api_weapon_stat_set(void* ctx, uint32_t weapon, int32_t stat, float value) {
    Addon* a = byContext(ctx);
    if (!a) return VEXMENU_NOT_ACTIVE;
    if (!weapon || weapon == kBareHands || !isStat(stat) || !(value >= 0 && value <= 100)) return VEXMENU_BAD_ARG;  // NaN too
    if (!vhx::ready(VF::WeaponStats)) return VEXMENU_ERROR;
    const undo::Key key = undo::weaponStat(weapon, uint32_t(stat));
    undo::Value v;
    v.f[0] = value;
    if (undo::playersOwn(key)) return VEXMENU_BUSY;
    if (undo::same(a, key, v)) return VEXMENU_OK;
    float is = 0;
    if (!weapons::valid(weapon) || !undo::statNow(key, &is)) return VEXMENU_NOT_FOUND;
    return change(*a, key, v);
}
int32_t VEXMENU_CALL api_weapon_stat_clear(void* ctx, uint32_t weapon, int32_t stat) {
    Addon* a = byContext(ctx);
    if (!a) return VEXMENU_NOT_ACTIVE;
    if (stat && !isStat(stat)) return VEXMENU_BAD_ARG;
    const undo::Key key = undo::weaponStat(weapon, uint32_t(stat));
    if (weapon && stat) undo::unset(a, key);
    else if (weapon) undo::unsetAll(a, key);
    else if (stat) undo::unsetEverywhere(a, key);
    else undo::unsetAll(a, undo::Kind::WeaponStat);
    return VEXMENU_OK;
}

int32_t VEXMENU_CALL api_wheel_item_add(void* ctx, uint32_t weapon) {
    Addon* a = byContext(ctx);
    if (!a) return VEXMENU_NOT_ACTIVE;
    if (!inOwnJob(a)) return VEXMENU_NOT_IN_JOB;
    if (!weapon || weapon == kBareHands) return VEXMENU_BAD_ARG;
    const Ped me = game::me();
    if (!vhx::ready(VF::WheelItems) || !game::exists(me)) return VEXMENU_ERROR;
    const undo::Key key = undo::wheelItem(weapon);
    if (undo::same(a, key, {})) return VEXMENU_OK;
    // One the player owns but hasn't on them: giving it and taking it out again could take theirs.
    const bool had = weapons::owned(me, weapon), lent = had && undo::wheelLent(weapon);
    // The game's own weapons VexMenu gives itself, as Give Weapon does: ViceHook gives one as stored, not equipped, and the gun in the hand couldn't
    // be seen (24 Dec 2026). It also looks at one wheel only, which isn't always this player's. Only another mod's sort of item is left to it.
    const bool games = weapons::valid(weapon), seen = !games && (!had || vhx::calls().wheelItemHas(weapon));
    if (had && !lent && !seen && !weapons::onPed(me, weapon)) return VEXMENU_BUSY;
    if (const int32_t bad = change(*a, key, {})) return bad;  // its place first: if this addon stops while it waits, the weapon goes again
    undo::wheelStart(weapon);
    const bool listed = seen && vhx::calls().wheelItemAdd(weapon) != FALSE;
    bool ok = lent || weapons::onPed(me, weapon) || (listed && weapons::owned(me, weapon));
    if (!ok && (games || listed)) ok = weapons::giveFor(me, weapon, false, true) == weapons::Given::Yes;
    ok = ok && game::me() == me;  // it waited
    if (!ok && !had) weapons::takeAway(me, weapon);  // no free place: then a give can leave it in their locker
    undo::wheelEnd(weapon, had, ok, listed);
    if (!ok) undo::unset(a, key);
    if (a->state != State::Active) return VEXMENU_NOT_ACTIVE;
    return ok ? VEXMENU_OK : weapons::valid(weapon) ? VEXMENU_ERROR : VEXMENU_NOT_FOUND;  // valid can't know another mod's own weapon
}
int32_t VEXMENU_CALL api_wheel_item_remove(void* ctx, uint32_t weapon) {
    Addon* a = byContext(ctx);
    if (!a) return VEXMENU_NOT_ACTIVE;
    if (!weapon) return undo::unsetAll(a, undo::Kind::WheelItem), VEXMENU_OK;
    return undo::unset(a, undo::wheelItem(weapon)) ? VEXMENU_OK : VEXMENU_BAD_HANDLE;
}

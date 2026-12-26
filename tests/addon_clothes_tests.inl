// undo_addons_test.cpp: the tests of Clothes. What the pieces do on the way is tests/undo_clothes_tests.inl's.
Ref somebody() { return refOf(spawnPed(M::A)); }
Entity pedOfRef(const Ref& r) { Entity e; e.a = r[0], e.b = r[1]; return e; }
int32_t equip(const Api* a, const Ref& p, uint32_t item) { return a->ped_worn_equip(a->context, p.data(), item); }
int32_t takeOff(const Api* a, const Ref& p, uint32_t item, const char* slot = nullptr) { return a->ped_worn_remove(a->context, p.data(), item, slot); }
bool wearsNow(const Ref& p, const char* items, const char* what) { return check(closet::wears(pedOfRef(p)) == items, what, closet::wears(pedOfRef(p))); }
bool clothesBack(const Ref& p, const char* what) {
    frames(150);
    return wearsNow(p, closet::kOwnClothes, what) && check(undo::g_worn.empty() && !closet::w.bad && !g.waits, std::string(what) + ": nothing left, and nothing waited");
}
void testClothesCalls() {
    using namespace closet;
    both("clothes");
    const Api* a = M::A;
    void* c = M::C;
    const Ref p = somebody(), me = refOf(game::me());
    KeroWornV1 list[16];
    uint32_t n = 0;
    check(a->ped_worn_list(c, p.data(), list, 16, &n) == VEXMENU_OK && n == 7 && list[0].item == kHat && list[0].category == util::joaat("hats") && std::string(list[0].slot) == "hats", "what somebody wears, each piece once");
    check(a->ped_worn_list(c, p.data(), nullptr, 0, &n) == VEXMENU_OK && n == 7 && a->ped_worn_list(c, p.data(), list, 2, &n) == VEXMENU_OK && n == 7 && a->ped_worn_list(c, me.data(), list, 16, nullptr) == VEXMENU_OK, "only counted, too little room, the player");
    on(pedOfRef(p)).push_back({kStrange, in(kStrange)}), a->ped_worn_list(c, p.data(), list, 16, &n);
    check(n == 8 && !list[7].slot[0] && list[7].category == in(kStrange), "a slot without a name");
    check(takeOff(a, p, kStrange) == VEXMENU_ERROR, "which stays as it is");
    off(pedOfRef(p), kStrange);

    check(equip(a, p, kCap) == VEXMENU_OK && takeOff(a, p, 0, "Jackets") == VEXMENU_OK, "a cap on, the jacket off, in any case");
    wearsNow(p, kOwnClothes, "not at once");
    frames(100);
    wearsNow(p, "102 301 401 501 601 602", "a moment later");
    const int touched = w.reads + w.puts + w.takes;
    for (int i = 0; i < 100; ++i) check(equip(a, p, kCap) == VEXMENU_OK && takeOff(a, p, 0, "jackets") == VEXMENU_OK && takeOff(a, p, kJacket) == VEXMENU_OK, "in every frame");
    check(touched == w.reads + w.puts + w.takes, "that's cheap");
    check(a->ped_worn_clear(c, p.data()) == VEXMENU_OK && a->ped_worn_clear(c, p.data()) == VEXMENU_OK, "cleared, twice");
    clothesBack(p, "cleared");
    inJobOf(a, 0, [&] { equip(M::A, p, kCap); });
    frames(100);
    wearsNow(p, "102 201 301 401 501 601 602", "from a job too");

    // What's refused
    check(equip(a, p, kNoBody) == VEXMENU_NOT_FOUND && takeOff(a, p, kHat) == VEXMENU_NOT_FOUND, "not for this body; not worn");
    g_bodyGame.child = true;
    check(equip(a, p, kCap) == VEXMENU_NOT_FOUND && takeOff(a, p, kJacket) == VEXMENU_NOT_FOUND && takeOff(a, p, 0, "jackets") == VEXMENU_NOT_FOUND, "never a child's");
    g_bodyGame.child = false;
    check(equip(a, p, 0x999) == VEXMENU_BAD_ARG && takeOff(a, p, 0, "heads") == VEXMENU_BAD_ARG && takeOff(a, p, kHead) == VEXMENU_BAD_ARG && takeOff(a, p, 0, "basetops") == VEXMENU_BAD_ARG, "the body stays");
    check(takeOff(a, p, 0, nullptr) == VEXMENU_BAD_ARG && takeOff(a, p, kCap, "hats") == VEXMENU_BAD_ARG && takeOff(a, p, 0, "a very long name that is none") == VEXMENU_BAD_ARG && takeOff(a, p, 0, "socks") == VEXMENU_BAD_ARG, "one of the two, and a real slot");
    check(equip(a, refOf(car(0)), kCap) == VEXMENU_BAD_HANDLE && equip(a, Ref{0, 0}, kCap) == VEXMENU_BAD_ARG, "a car wears nothing");
    a->ped_worn_clear(c, nullptr);
    clothesBack(p, "NULL: everyone's");

    // The player's own comes first
    check(equip(a, me, kCap) == VEXMENU_OK, "the player");
    frames(100);
    for (bool* sets : {&w.look, &w.transformed, &w.bare}) {
        *sets = true;
        check(equip(a, me, kCoat) == VEXMENU_BUSY && takeOff(a, me, 0, "pants") == VEXMENU_BUSY && equip(a, p, kCap) == VEXMENU_OK && a->ped_worn_clear(c, p.data()) == VEXMENU_OK, "VEXMENU_BUSY, but only for the player");
        frames(100), wearsNow(me, kOwnClothes, "and what was on steps aside");
        *sets = false, frames(100), wearsNow(me, "102 201 301 401 501 601 602", "then it's back");
    }
    a->ped_worn_clear(c, nullptr);
    clothesBack(me, "the player's own");

    // has_feature
    char why[128] = "";
    check(a->has_feature(c, "ped_worn_equip", why, sizeof why) == VEXMENU_FEATURE_YES && !*why, "it works here");
    w.can = false;
    check(a->has_feature(c, "ped_worn_equip", why, sizeof why) == VEXMENU_FEATURE_NO && std::string(why) == "VexMenu can't do this on this version of the game." && a->has_feature(c, "ped_worn", why, sizeof why) == VEXMENU_FEATURE_YES, "on another version of the game only the list works", why);
    check(equip(a, p, kCap) == VEXMENU_ERROR && takeOff(a, p, kHat) == VEXMENU_ERROR && a->ped_worn_list(c, p.data(), list, 16, &n) == VEXMENU_OK && n == 7, "and so it is");
    w.can = true, g_say[vhx::Feature::WornEquip] = vhx::State::OldViceHook;
    check(equip(a, p, kCap) == VEXMENU_ERROR && a->ped_worn_list(c, p.data(), list, 16, &n) == VEXMENU_OK, "a ViceHook that can only list them");
    g_say.clear(), g_oldViceHook = true;
    check(a->ped_worn_list(c, p.data(), list, 16, &n) == VEXMENU_ERROR && !n && equip(a, p, kCap) == VEXMENU_ERROR && takeOff(a, p, kHat) == VEXMENU_ERROR && a->ped_worn_clear(c, nullptr) == VEXMENU_OK, "an old one");
    g_oldViceHook = false;
    check(!g.bad, "no call that never may be");
}
void testClothesLimits() {
    using namespace closet;
    both("clothes, the limits");
    const Api* a = M::A;
    std::vector<Ref> all;
    for (int i = 0; i < 12; ++i) all.push_back(somebody());
    int taken = 0;
    uint32_t seen = 0;
    for (const Ref& p : all) for (const uint32_t item : {kCap, kCoat, kWig}) taken += (item == kWig ? takeOff(a, p, 0, "pants") : equip(a, p, item)) == VEXMENU_OK;
    check(taken == 32 && M::U->count(M::C, UNDOTEST_WORN) == 32, "32 at once", num(taken));
    frames(800);
    check(equip(a, all[11], kCap) == VEXMENU_LIMIT, "and 32 in all");
    check(logged("VEXMENU_LIMIT") >= 1, "with a line in the log");
    a->ped_worn_clear(a->context, nullptr);
    frames(300);
    int refused = 0;
    on(pedOfRef(all[1])).push_back({kBeret, in(kBeret)});
    a->ped_worn_list(a->context, all[1].data(), nullptr, 0, &seen), off(pedOfRef(all[1]), kBeret);
    for (int i = 0; i < 200; ++i) refused += equip(a, all[0], i & 1 ? kCap : kBeret) == VEXMENU_LIMIT;
    check(refused == 84, "changing one hat back and forth has an end too: 32 times", num(refused));
    a->ped_worn_clear(a->context, nullptr);
    for (const Ref& p : all) if (!clothesBack(p, "all back")) break;
}
void testClothesStops() {
    using namespace closet;
    const struct { const char* name; void (*stop)(); } kStops[] = {
        {"switched off", [] { press(kSettings, "API Test"); }},
        {"all addons off", [] { press(kSettings, "Addons Enabled"); }},
        {"unregistered", [] { M::A->unregister_addon(M::C); }},
        {"a crash", [] { addons::g_cfg.faultLimit = 1, press(kUndoPage, "Crash Me"); }},
    };
    for (const auto& s : kStops) for (const int after : {0, 1, 20, 33, 36, 120}) {  // before it loaded, while it shows, and long after
        both(("clothes, " + std::string(s.name) + " after " + num(after) + " frames").c_str());
        const Ref p = somebody(), me = refOf(game::me());
        equip(M::A, p, kCap), takeOff(M::A, p, 0, "jackets"), equip(M::A, me, kCoat);
        frames(after), s.stop();
        if (!clothesBack(p, "their own clothes") || !clothesBack(me, "the player's")) break;
    }
    both("clothes, two addons");
    const Ref p = somebody();
    uint32_t seen = 0;
    equip(M::A, p, kCap), frames(80), equip(P::A, p, kBeret), M::A->ped_worn_list(M::C, p.data(), nullptr, 0, &seen), frames(80);
    wearsNow(p, "103 201 301 401 501 601 602", "the last one wins");
    press(kSettings, "API Test Partner"), frames(80);
    wearsNow(p, "102 201 301 401 501 601 602", "it stops: the first one's is back");
    press(kSettings, "API Test");
    clothesBack(p, "both stopped");

    both("clothes, somebody who goes");
    const Ref q = somebody();
    equip(M::A, q, kCap), frames(80), g.made.erase(q[0]), frames(150);
    check(undo::g_worn.empty() && !w.bad && M::U->count(M::C, UNDOTEST_WORN) == 0, "forgotten");

    both("clothes, faults");
    addons::g_cfg.faultLimit = 1 << 30;
    for (int n = 1; n < 12; ++n) {
        const Ref r = somebody();
        w.faultIn = n, inJobOf(M::A, 0, [&] { equip(M::A, r, kCap); }), frames(60);
        w.faultIn = 0, M::A->ped_worn_clear(M::C, nullptr);
        if (!clothesBack(r, ("a fault in call " + num(n)).c_str())) break;
    }
}
void testClothes() { testClothesCalls(), testClothesLimits(), testClothesStops(); }

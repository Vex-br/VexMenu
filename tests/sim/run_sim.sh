#!/bin/sh
# Runs VexMenu against a simulated game (Linux, g++). Needs: a ViceHook checkout (VICEHOOK=path),
# /tmp/veh_names.txt and /tmp/kits.txt (the vehicle / ped-kit name lists; see tools/_gen_default_lists.py).
set -e
cd "$(dirname "$0")"
VICEHOOK=${VICEHOOK:-../../../vicehook}
python3 gen_native_db.py "$VICEHOOK/data/natives-1794606036.json"
g++ -std=c++17 -O1 -w -Ishim -I"$VICEHOOK/sdk/inc" -I../../src -I../../include sim.cpp training_test.cpp hashspawn_test.cpp addons_test.cpp bodyshape_test.cpp dump_test.cpp workshop_test.cpp hud_test.cpp input_test.cpp noclip_test.cpp events_test.cpp apitest_test.cpp services_test.cpp theme_test.cpp ../../src/*.cpp -o sim -ldl
# Super Punch's hit rules (0.14.0, codeApe-7's #227): 1,440 approach angles on four vehicle lengths, damage sources,
# stale flags, body contact, grapples, slaps and riding.
g++ -std=c++17 -O1 -I"$VICEHOOK/sdk/inc" -I../../src punch_rules_test.cpp -o punch_rules_test && ./punch_rules_test
(
toast_test=$(mktemp)
trap 'rm -f -- "$toast_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../toast_layout_test.cpp -o "$toast_test"
"$toast_test"
)
# Vehicle Pictures: the game's own store, not a pack's patch layer (#308).
(
store_test=$(mktemp)
trap 'rm -f -- "$store_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../vpreview_store_test.cpp -o "$store_test"
"$store_test"
)
# ScooterBros (0.14.2, #257): the app's focus (10,000 selection changes).
(
scooter_test=$(mktemp)
trap 'rm -f -- "$scooter_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../scooter_focus_test.cpp -o "$scooter_test" && "$scooter_test"
)
# Mod Shop (0.14.2, #363, #146): Back to Stock's plan and part names without the game's text markup.
(
shop_test=$(mktemp)
trap 'rm -f -- "$shop_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../vehshop_stock_test.cpp -o "$shop_test" && "$shop_test"
)
# Menu input (0.14.2, #335): taps between two of ViceHook's key reads reach the menu, once.
(
tap_test=$(mktemp)
trap 'rm -f -- "$tap_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../tap_rescue_test.cpp -o "$tap_test" && "$tap_test"
)
# A number row's Left, Right and Enter with any range an addon gives it (0.15.0).
(
step_test=$(mktemp)
trap 'rm -f -- "$step_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../row_step_test.cpp -o "$step_test" && "$step_test"
)
# The d-pad keeps to the direction pressed first (0.14.5, #386): a roll onto Right while Down is held doesn't page.
(
axis_test=$(mktemp)
trap 'rm -f -- "$axis_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../dpad_axis_test.cpp -o "$axis_test" && "$axis_test"
)
# Auto Repair's hit watch (0.14.5, #384): a crash on an indestructible car is repaired once, nothing else is.
(
hit_test=$(mktemp)
trap 'rm -f -- "$hit_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../hit_watch_test.cpp -o "$hit_test" && "$hit_test"
)
# Body Armor by part of the body (0.14.5): torso, arm and leg pieces are worn together.
(
parts_test=$(mktemp)
trap 'rm -f -- "$parts_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../wear_parts_test.cpp -o "$parts_test" && "$parts_test"
)
# Delete This Theme on real folders (0.15.0, #315), and what it finishes at the next start.
(
theme_test=$(mktemp)
trap 'rm -f -- "$theme_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../theme_delete_test.cpp -o "$theme_test" && "$theme_test"
)
# Saved loadouts of any length, and the ones 0.14.5 cut read back (0.15.0, #413).
(
loadouts_test=$(mktemp)
trap 'rm -f -- "$loadouts_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../saved_loadouts_test.cpp -o "$loadouts_test" && "$loadouts_test"
)
# Which base part a gun wears, a unique variant hiding its parts (0.15.0, #413).
(
base_test=$(mktemp)
trap 'rm -f -- "$base_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../gun_base_test.cpp -o "$base_test" && "$base_test"
)
# The Main Menu under every page, so Back always leads out (0.15.0, #411).
(
stack_test=$(mktemp)
trap 'rm -f -- "$stack_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../menu_stack_test.cpp -o "$stack_test" && "$stack_test"
)
# A plane's boosts: off with the brake, back with the throttle (0.15.0, #404, #353).
(
plane_test=$(mktemp)
trap 'rm -f -- "$plane_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../plane_boost_test.cpp -o "$plane_test" && "$plane_test"
)
# Everyone Ignores You: whose reactions are blocked, who is calmed (0.15.0, #409).
(
ignore_test=$(mktemp)
trap 'rm -f -- "$ignore_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../ignore_you_test.cpp -o "$ignore_test" && "$ignore_test"
)
# Which pieces the game's purchase is tried for, and what a whole build dropped (0.15.0, #406, #407).
(
rules_test=$(mktemp)
trap 'rm -f -- "$rules_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../wardrobe_rules_test.cpp -o "$rules_test" && "$rules_test"
)
# A window message going round between VexMenu's procedure and an overlay's (0.15.0, #385).
(
chain_test=$(mktemp)
trap 'rm -f -- "$chain_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../window_chain_test.cpp -o "$chain_test" && "$chain_test"
)
# Whose a left click in Spooner Mode is (0.15.0).
(
claim_test=$(mktemp)
trap 'rm -f -- "$claim_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../click_claim_test.cpp -o "$claim_test" && "$claim_test"
)
# Turning a camera with the mouse where the layer doesn't (0.15.0).
(
turn_test=$(mktemp)
trap 'rm -f -- "$turn_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../mouse_turn_test.cpp -o "$turn_test" && "$turn_test"
)
# How VexMenu's cameras move, the same at every frame rate (0.15.0).
(
motion_test=$(mktemp)
trap 'rm -f -- "$motion_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../camera_motion_test.cpp -o "$motion_test" && "$motion_test"
)
# Picture cards for animals, weapons, items and props (0.14.2, #151): the tables, and with VEXMENU_SIM_TTPF every picture.
(
pic_test=$(mktemp)
trap 'rm -f -- "$pic_test"' 0
g++ -std=c++17 -O2 -Wall -Wextra -Werror ../picture_keys_test.cpp ../../src/ttpf.cpp -o "$pic_test" && "$pic_test"
)
rm -rf run && mkdir -p run/mods/VexMenu && cp -r ../../data/* run/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run/" ./sim
# Always Shoeless (#194), with a clean wardrobe and menu settings.
(
shoeless_run=$(mktemp -d)
trap 'rm -rf -- "$shoeless_run"' 0
mkdir -p "$shoeless_run/mods/VexMenu"
cp -r ../../data/. "$shoeless_run/mods/VexMenu/"
VEXMENU_SIM_ROOT="$shoeless_run/" VEXMENU_SIM_SHOELESS=1 ./sim
)
# Two sessions in a fresh trainer folder, including saved per-character lock targets.
(
training_run=$(mktemp -d)
trap 'rm -rf -- "$training_run"' 0
mkdir -p "$training_run/mods/VexMenu"
cp -r ../../data/. "$training_run/mods/VexMenu/"
VEXMENU_SIM_ROOT="$training_run/" VEXMENU_SIM_TRAINING=1 ./sim
VEXMENU_SIM_ROOT="$training_run/" VEXMENU_SIM_LAYER=minixs VEXMENU_SIM_TRAINING=2 ./sim
)
# Spawn by Hash (0.12.0): every kind, the page's actions, and Recent across two sessions.
(
hash_run=$(mktemp -d)
trap 'rm -rf -- "$hash_run"' 0
mkdir -p "$hash_run/mods/VexMenu"
cp -r ../../data/. "$hash_run/mods/VexMenu/"
VEXMENU_SIM_ROOT="$hash_run/" VEXMENU_SIM_HASH=1 ./sim
VEXMENU_SIM_ROOT="$hash_run/" VEXMENU_SIM_LAYER=minixs VEXMENU_SIM_HASH=2 ./sim
)
# Weapons > Aim Assist (0.12.1, selebate's #29): the run, then a second start on the same folder (Remember Options).
rm -rf run_aim && mkdir -p run_aim/mods/VexMenu && cp -r ../../data/* run_aim/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_aim/" VEXMENU_SIM_AIM=1 ./sim
VEXMENU_SIM_ROOT="$PWD/run_aim/" VEXMENU_SIM_AIM=2 ./sim
rm -rf run_aim
# Linux (0.12.1, wine.cpp): Windows, Gamescope (UseTakeFocus unset and set), Wayland (two starts) and Proton's Wayland driver.
for mode in windows gamescope gamescope-set wayland driver; do
  rm -rf run_wine && mkdir -p run_wine/mods/VexMenu && cp -r ../../data/* run_wine/mods/VexMenu/
  VEXMENU_SIM_ROOT="$PWD/run_wine/" VEXMENU_SIM_WINE_RUN=$mode ./sim
  [ "$mode" = wayland ] && VEXMENU_SIM_ROOT="$PWD/run_wine/" VEXMENU_SIM_WINE_RUN=$mode VEXMENU_SIM_WINE_SECOND=1 ./sim
done
rm -rf run_wine
# Remember Options (0.10.3): three sessions on one VexMenu folder.
rm -rf run_remember && mkdir -p run_remember/mods/VexMenu && cp -r ../../data/* run_remember/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_remember/" VEXMENU_SIM_REMEMBER=1 ./sim
VEXMENU_SIM_ROOT="$PWD/run_remember/" VEXMENU_SIM_REMEMBER=2 ./sim
VEXMENU_SIM_ROOT="$PWD/run_remember/" VEXMENU_SIM_REMEMBER=3 ./sim
# No Vehicle Ejection (0.12.1, #161): switched on on a bike, a restart, then off while mounted.
rm -rf run_ejection && mkdir -p run_ejection/mods/VexMenu && cp -r ../../data/* run_ejection/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_ejection/" VEXMENU_SIM_EJECTION=1 ./sim
VEXMENU_SIM_ROOT="$PWD/run_ejection/" VEXMENU_SIM_EJECTION=2 ./sim
# Sprint Indoors (0.14.0, Daniel210191's #296) and No Restricted Areas' page (artinMirzay's #290).
rm -rf run_indoor && mkdir -p run_indoor/mods/VexMenu && cp -r ../../data/* run_indoor/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_indoor/" VEXMENU_SIM_INDOOR=1 ./sim
rm -rf run_indoor
# Heat (0.10.3): fake police records in memory.
rm -rf run_heat && mkdir -p run_heat/mods/VexMenu && cp -r ../../data/* run_heat/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_heat/" VEXMENU_SIM_HEAT=1 ./sim
# Fast Health Regeneration and Armour Vest (0.10.3).
rm -rf run_health && mkdir -p run_health/mods/VexMenu && cp -r ../../data/* run_health/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_health/" VEXMENU_SIM_HEALTH=1 ./sim
# Super Jump (0.10.3).
rm -rf run_jump && mkdir -p run_jump/mods/VexMenu && cp -r ../../data/* run_jump/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_jump/" VEXMENU_SIM_JUMP=1 ./sim
# Remove All Ammo through the ammo records (0.12.1, #120): a fake weapon pool in memory.
rm -rf run_ammo && mkdir -p run_ammo/mods/VexMenu && cp -r ../../data/* run_ammo/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_ammo/" VEXMENU_SIM_AMMO=1 ./sim
# Teleports land on the ground (0.9.2), and Locations on the street beside a building, hotels at their door (0.14.0, #84).
rm -rf run_tp && mkdir -p run_tp/mods/VexMenu && cp -r ../../data/* run_tp/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_tp/" VEXMENU_SIM_TP=1 ./sim
command -v python3 >/dev/null 2>&1 && (cd ../.. && python3 -m unittest tests/tools/test_gen_surveyed.py)
# Auto Drive and the 0.10.3 hotkeys.
rm -rf run_drive && mkdir -p run_drive/mods/VexMenu && cp -r ../../data/* run_drive/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_drive/" VEXMENU_SIM_DRIVE=1 ./sim
# Delete Current Vehicle keeps trying (0.11.1, #112).
rm -rf run_delete && mkdir -p run_delete/mods/VexMenu && cp -r ../../data/* run_delete/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_delete/" VEXMENU_SIM_DELETE=1 ./sim
# Text boxes, Search All and Favorites (0.13.0): two sessions on one folder.
rm -rf run_quick && mkdir -p run_quick/mods/VexMenu && cp -r ../../data/* run_quick/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_quick/" VEXMENU_SIM_QUICK=1 ./sim
VEXMENU_SIM_ROOT="$PWD/run_quick/" VEXMENU_SIM_QUICK=2 ./sim
# Fix Game Weather (0.13.0): a stand-in game image (season, locks, holds, the patch); a release build has no Snow on the
# Ground. Then the same with Snow on the Ground built in, as a lab build has it (-DVEXMENU_SNOW_GROUND: the snow cover settings).
rm -rf run_wfix && mkdir -p run_wfix/mods/VexMenu && cp -r ../../data/* run_wfix/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_wfix/" VEXMENU_SIM_WFIX=1 ./sim
g++ -std=c++17 -O1 -w -DVEXMENU_SNOW_GROUND -Ishim -I"$VICEHOOK/sdk/inc" -I../../src -I../../include sim.cpp training_test.cpp hashspawn_test.cpp addons_test.cpp bodyshape_test.cpp dump_test.cpp workshop_test.cpp hud_test.cpp input_test.cpp noclip_test.cpp events_test.cpp apitest_test.cpp services_test.cpp theme_test.cpp ../../src/*.cpp -o sim_ground
rm -rf run_wfix && mkdir -p run_wfix/mods/VexMenu && cp -r ../../data/* run_wfix/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_wfix/" VEXMENU_SIM_WFIX=1 ./sim_ground
rm -rf run_wfix sim_ground
rm -rf run_quick
# The weapon catalog (0.13.0, #17): every weapon of the game's item catalog, categories, makers, unique variants, search.
rm -rf run_weapons && mkdir -p run_weapons/mods/VexMenu && cp -r ../../data/* run_weapons/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_weapons/" VEXMENU_SIM_WEAPONS=1 ./sim
rm -rf run_weapons
# Spawner > Item Spawner (0.13.0, #17): the item catalog, what you have, giving, Missing Only, the collection, search.
rm -rf run_items && mkdir -p run_items/mods/VexMenu && cp -r ../../data/* run_items/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_items/" VEXMENU_SIM_ITEMS=1 ./sim
rm -rf run_items
# Weapons > Customize Weapons (0.13.0, #195): parts fitted under the base part, needs, finishes, setups saved and put back.
rm -rf run_wmods && mkdir -p run_wmods/mods/VexMenu && cp -r ../../data/* run_wmods/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_wmods/" VEXMENU_SIM_WMODS=1 ./sim
rm -rf run_wmods
# NEW tags (0.10.3): two sessions.
rm -rf run_new && mkdir -p run_new/mods/VexMenu && cp -r ../../data/* run_new/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_new/" VEXMENU_SIM_NEW=1 ./sim
VEXMENU_SIM_ROOT="$PWD/run_new/" VEXMENU_SIM_NEW=2 ./sim
# Drivetrain menu, persistence and a restart after restoring defaults.
(
drive_run=$(mktemp -d)
trap 'rm -rf -- "$drive_run"' 0
mkdir -p "$drive_run/mods/VexMenu"
cp -r ../../data/. "$drive_run/mods/VexMenu/"
VEXMENU_SIM_ROOT="$drive_run/" VEXMENU_SIM_DRIVETRAIN=1 ./sim
VEXMENU_SIM_ROOT="$drive_run/" VEXMENU_SIM_DRIVETRAIN=2 ./sim
VEXMENU_SIM_ROOT="$drive_run/" VEXMENU_SIM_DRIVETRAIN=3 ./sim
for test in drivetrain_stability_test drivetrain_wheelbrake_test drivetrain_esc_throttle_test \
    drivetrain_native_lift_test drivetrain_lift_lifetime_test drivetrain_lift_preview_test drivetrain_lift_flames_test \
    drivetrain_manual_compare_test drivetrain_asr_test drivetrain_transitions_test drivetrain_rpm_test drivetrain_instruments_test drivetrain_boost_test drivetrain_fuel_test drivetrain_tuning_test drivetrain_stop_test drivetrain_power_test drivetrain_test launch_release_test drivetrain_hud_test drivetrain_routes_test; do
    g++ -std=c++17 -O2 -Wall -Wextra -Werror "../$test.cpp" -o "$drive_run/$test"
    "$drive_run/$test"
done
g++ -std=c++17 -O2 -Wall -Wextra -Werror -pthread ../wheel_probe_test.cpp -o "$drive_run/wheel_probe_test"
"$drive_run/wheel_probe_test"
)
# Grip (0.10.3).
rm -rf run_grip && mkdir -p run_grip/mods/VexMenu && cp -r ../../data/* run_grip/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_grip/" VEXMENU_SIM_GRIP=1 ./sim
# Vehicle Jump (0.10.3).
rm -rf run_vjump && mkdir -p run_vjump/mods/VexMenu && cp -r ../../data/* run_vjump/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_vjump/" VEXMENU_SIM_VJUMP=1 ./sim
# Pad combos for every hotkey (0.11.0): two sessions.
rm -rf run_padkeys && mkdir -p run_padkeys/mods/VexMenu && cp -r ../../data/* run_padkeys/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_padkeys/" VEXMENU_SIM_PADKEYS=1 ./sim
VEXMENU_SIM_ROOT="$PWD/run_padkeys/" VEXMENU_SIM_PADKEYS=2 ./sim
# The pad works the menu (0.10.2), and Spooner Mode on a pad: flying, looking, the object browser, rotating (0.12.0).
rm -rf run_pad && mkdir -p run_pad/mods/VexMenu && cp -r ../../data/* run_pad/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_pad/" VEXMENU_SIM_PAD=1 ./sim
# Key Bindings and Reload Plugins (0.11.0, Gamen0ut's #109): two sessions.
rm -rf run_keybinds && mkdir -p run_keybinds/mods/VexMenu && cp -r ../../data/* run_keybinds/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_keybinds/" VEXMENU_SIM_KEYBINDS=1 ./sim
VEXMENU_SIM_ROOT="$PWD/run_keybinds/" VEXMENU_SIM_KEYBINDS=2 ./sim
# Num + / Num - in Noclip (#171).
rm -rf run_noclip && mkdir -p run_noclip/mods/VexMenu && cp -r ../../data/* run_noclip/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_noclip/" VEXMENU_SIM_NOCLIP=1 ./sim
rm -rf run_noclip
# The update check (0.11.0): what the servers answer, and what the menu does with it.
for m in newer:v99.0.0-alpha same:v0.11.0-alpha older:v0.10.2-alpha none: junk:latest off:v99.0.0-alpha; do
  rm -rf run_update && mkdir -p run_update/mods/VexMenu && cp -r ../../data/* run_update/mods/VexMenu/
  VEXMENU_SIM_ROOT="$PWD/run_update/" VEXMENU_SIM_UPDATE="${m%%:*}" VEXMENU_SIM_LATEST="${m#*:}" ./sim
done
# Mod Shop, Saved Vehicles, Brake Power, versions (0.11.1).
rm -rf run_shop && mkdir -p run_shop/mods/VexMenu && cp -r ../../data/* run_shop/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_shop/" VEXMENU_SIM_SHOP=1 ./sim
# Saved outfit names (#319). Keep all writes in a fresh profile.
(
outfit_run=$(mktemp -d)
trap 'rm -rf -- "$outfit_run"' 0
mkdir -p "$outfit_run/mods/VexMenu"
cp -r ../../data/. "$outfit_run/mods/VexMenu/"
VEXMENU_SIM_ROOT="$outfit_run/" VEXMENU_SIM_OUTFITS=1 ./sim
)
# Vehicle Pictures (0.13.0): the game's own pictures, when its store is there (VEXMENU_SIM_TTPF, else skipped).
rm -rf run_vpic && mkdir -p run_vpic/mods/VexMenu && cp -r ../../data/* run_vpic/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_vpic/" VEXMENU_SIM_VPIC=1 ./sim
# ScooterBros (0.14.2, Daniel210191's #257): the phone card and its settings, on a fresh folder (the same store).
rm -rf run_vpic && mkdir -p run_vpic/mods/VexMenu && cp -r ../../data/* run_vpic/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_vpic/" VEXMENU_SIM_VPIC=1 VEXMENU_SIM_SCOOTER=1 ./sim
rm -rf run_vpic
# HUD widgets, addon hotkeys and input, events, services and dependencies (0.13.5, addon API 1.3): fake addons that draw,
# read and keep input, hear the game (through a stand-in for ViceHook's event bus) and each other, need each other and
# call each other's services; and examples\api-test-addon, run as it is.
# examples\library-addon (Wallet and Bounties), built as they are, for the services run to load.
for x in wallet bounties; do g++ -std=c++17 -O1 -shared -fPIC -I../../include ../../examples/library-addon/${x}_addon.cpp -o lib$x.so; done
export VEXMENU_SIM_EXAMPLES="$PWD"
for m in HUD=1 HUD=2 INPUT=1 EVENTS=1 SERVICES=1 APITEST=1; do
  rm -rf run_api13 && mkdir -p run_api13/mods/VexMenu && cp -r ../../data/* run_api13/mods/VexMenu/
  env VEXMENU_SIM_ROOT="$PWD/run_api13/" VEXMENU_SIM_$m ./sim
done
rm -rf run_api13
# Themes (0.13.5): every built-in theme, the example themes and the style engine's test themes on six pages each
# (theme_*.txt; tools/theme_render.py draws them, tools/theme_compare.py compares two builds); the theme key list
# matches src/ui.cpp.
rm -rf run_theme && mkdir -p run_theme/mods/VexMenu && cp -r ../../data/* run_theme/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_theme/" VEXMENU_SIM_THEME=1 ./sim
rm -rf run_theme
command -v python3 >/dev/null 2>&1 && python3 ../../tools/theme_keys.py --check
# The Workshop (0.13.5): a kerosene.gg made by the real publish tool (Node 18+), two sessions on one folder.
if command -v node >/dev/null 2>&1; then
  ws_fixture=$(mktemp -d)
  node workshop_fixture.mjs "$ws_fixture"
  rm -rf run_ws && mkdir -p run_ws/mods/VexMenu && cp -r ../../data/* run_ws/mods/VexMenu/
  VEXMENU_SIM_ROOT="$PWD/run_ws/" VEXMENU_SIM_WORKSHOP_FIXTURE="$ws_fixture" VEXMENU_SIM_WORKSHOP=1 ./sim
  VEXMENU_SIM_ROOT="$PWD/run_ws/" VEXMENU_SIM_WORKSHOP_FIXTURE="$ws_fixture" VEXMENU_SIM_WORKSHOP=2 ./sim
  rm -rf run_ws "$ws_fixture"
  node ../../tools/workshop/test.mjs
  # The list the website makes from its own listings (VEXMENU_WEBSITE=path to the website repo, with npm ci done).
  if [ -n "$VEXMENU_WEBSITE" ]; then
    site_fixture=$(mktemp -d)
    (cd "$VEXMENU_WEBSITE" && GAME_EXPORT="$site_fixture" npm run -s test:game)
    rm -rf run_site && mkdir -p run_site/mods/VexMenu && cp -r ../../data/* run_site/mods/VexMenu/
    VEXMENU_SIM_ROOT="$PWD/run_site/" VEXMENU_SIM_WORKSHOP_FIXTURE="$site_fixture" VEXMENU_SIM_WORKSHOP=3 ./sim
    rm -rf run_site "$site_fixture"
  fi
else
  echo "the Workshop run needs Node 18+: skipped"
fi

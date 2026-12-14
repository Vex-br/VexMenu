#!/bin/sh
# Runs VexMenu against a simulated game (Linux, g++). Needs: a ViceHook checkout (VICEHOOK=path),
# /tmp/veh_names.txt and /tmp/kits.txt (the vehicle / ped-kit name lists; see tools/_gen_default_lists.py).
set -e
cd "$(dirname "$0")"
VICEHOOK=${VICEHOOK:-../../../vicehook}
python3 gen_native_db.py "$VICEHOOK/data/natives-1794606036.json"
g++ -std=c++17 -O1 -w -Ishim -I"$VICEHOOK/sdk/inc" -I../../src sim.cpp addons_test.cpp bodyshape_test.cpp dump_test.cpp ../../src/*.cpp -o sim
rm -rf run && mkdir -p run/mods/VexMenu && cp -r ../../data/* run/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run/" ./sim
# Remember Options (0.10.3): three sessions on one VexMenu folder.
rm -rf run_remember && mkdir -p run_remember/mods/VexMenu && cp -r ../../data/* run_remember/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_remember/" VEXMENU_SIM_REMEMBER=1 ./sim
VEXMENU_SIM_ROOT="$PWD/run_remember/" VEXMENU_SIM_REMEMBER=2 ./sim
VEXMENU_SIM_ROOT="$PWD/run_remember/" VEXMENU_SIM_REMEMBER=3 ./sim
# Heat (0.10.3): fake police records in memory.
rm -rf run_heat && mkdir -p run_heat/mods/VexMenu && cp -r ../../data/* run_heat/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_heat/" VEXMENU_SIM_HEAT=1 ./sim
# Fast Health Regeneration and Armour Vest (0.10.3).
rm -rf run_health && mkdir -p run_health/mods/VexMenu && cp -r ../../data/* run_health/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_health/" VEXMENU_SIM_HEALTH=1 ./sim
# Super Jump (0.10.3).
rm -rf run_jump && mkdir -p run_jump/mods/VexMenu && cp -r ../../data/* run_jump/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_jump/" VEXMENU_SIM_JUMP=1 ./sim
# Auto Drive and the 0.10.3 hotkeys.
rm -rf run_drive && mkdir -p run_drive/mods/VexMenu && cp -r ../../data/* run_drive/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_drive/" VEXMENU_SIM_DRIVE=1 ./sim
# Delete Current Vehicle keeps trying (0.11.1, #112).
rm -rf run_delete && mkdir -p run_delete/mods/VexMenu && cp -r ../../data/* run_delete/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_delete/" VEXMENU_SIM_DELETE=1 ./sim
# NEW tags (0.10.3): two sessions.
rm -rf run_new && mkdir -p run_new/mods/VexMenu && cp -r ../../data/* run_new/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_new/" VEXMENU_SIM_NEW=1 ./sim
VEXMENU_SIM_ROOT="$PWD/run_new/" VEXMENU_SIM_NEW=2 ./sim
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
# Key Bindings and Reload Plugins (0.11.0, Gamen0ut's #109): two sessions.
rm -rf run_keybinds && mkdir -p run_keybinds/mods/VexMenu && cp -r ../../data/* run_keybinds/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_keybinds/" VEXMENU_SIM_KEYBINDS=1 ./sim
VEXMENU_SIM_ROOT="$PWD/run_keybinds/" VEXMENU_SIM_KEYBINDS=2 ./sim
# Mod Shop, Saved Vehicles, Brake Power, versions (0.11.1).
rm -rf run_shop && mkdir -p run_shop/mods/VexMenu && cp -r ../../data/* run_shop/mods/VexMenu/
VEXMENU_SIM_ROOT="$PWD/run_shop/" VEXMENU_SIM_SHOP=1 ./sim

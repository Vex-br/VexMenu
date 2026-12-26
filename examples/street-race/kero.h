// VexMenu, for the whole addon: the table of calls, and which parts of it work on this player's PC.
// Every other file that talks to VexMenu includes this one.
#pragma once
#include "vexmenu_addon.h"

#include <string>

namespace kero {
extern const VexMenuApiV1* api;  // every call is in here: kero::api->notify(kero::ctx, "Hello")
extern void* ctx;                 // the first argument of every call

// The parts of addon API 1.4 this addon uses. Each one can be missing: an older VexMenu, an older ViceHook, another build of
// the game. So nothing calls one before asking can() (hud_draw.cpp, which doesn't know this file, asks VEXMENU_API_HAS), and the race works without all of them.
enum Part {
    Marker, MarkerLook, Objective, Subtitle, Notice, Hint, Prompt, Sound, Radio, Handling, Plate, SirenTraffic, GameValue,
    WorldList, Owner, SpawnBudget, BoneTurn, Body, GiveWeapon, Ammo, PictureValue, Screenshot, Gradient, ImagePart, Phone, kParts
};
void start(const VexMenuApiV1* table);  // first thing in vexmenu_addon_init: asks once for every part
bool can(Part part);
const char* title(Part part);  // "Sounds in the world"
const char* why(Part part);    // why not, in the player's language. "" when it works

void log(const char* format, ...);     // a line in ViceHook.log, with the addon's name in front
std::string folder();                  // our own folder, UTF-8, with a \ at the end
extern double (*clock)();              // seconds, for the race's own clock. The test puts one here that runs faster
}  // namespace kero

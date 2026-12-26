// VexMenu - version information. Bump these for every build you hand out, and add a CHANGELOG.md entry.
// src/VexMenu.rc includes this file too (0.12.0): the version info Windows shows for VexMenu.asi comes from here.
#ifndef RC_INVOKED  // the resource compiler reads only the #defines
#pragma once
#endif

#define VEXMENU_NAME           "VexMenu"
#define VEXMENU_VERSION_MAJOR  0
#define VEXMENU_VERSION_MINOR  15
#define VEXMENU_VERSION_PATCH  0
#define VEXMENU_VERSION_TAG    "alpha"          // "alpha", "beta", "rc1", "" for a release
#define VEXMENU_VERSION_STRING "0.15.0-alpha"

// The one game build every address-free native id in this plugin was checked against.
#define VEXMENU_GAME_BUILD     1794606036u      // Xbox Series 1.0.2.1 (game_scarlett_master.exe PE timestamp)
#define VEXMENU_GAME_BUILD_STR "Xbox Series 1.0.2.1"

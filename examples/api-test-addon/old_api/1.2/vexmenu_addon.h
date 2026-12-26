/* VexMenu addon API, version 1.2 (VexMenu 0.12.1 and later; 1.0 and 1.1: VexMenu 0.10.0 and later). See docs/ADDONS.md.
 * By NaVAWU (github.com/NaVAWU), pull request #30. 1.2, spawning through VexMenu: Kyuhl (github.com/Kyuhl), pull request #102.
 * An addon exports vexmenu_addon_info and vexmenu_addon_init (required) and vexmenu_addon_shutdown (optional).
 * Everything runs on VexMenu's UI fiber: return quickly and never wait. Use post_job for work that must wait. */
#ifndef VEXMENU_ADDON_H
#define VEXMENU_ADDON_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* The API table only grows within a major version; check api->size before using newer fields. */
#define VEXMENU_ADDON_ABI_MAJOR 1u
#define VEXMENU_ADDON_ABI_MINOR 2u

#if defined(_WIN32)
#define VEXMENU_CALL __cdecl
#define VEXMENU_EXPORT __declspec(dllexport)
#else
#define VEXMENU_CALL
#define VEXMENU_EXPORT
#endif

/* Return codes. Zero is success. */
enum {
    VEXMENU_OK = 0,
    VEXMENU_ERROR = 1,  /* something failed; see ViceHook.log */
    VEXMENU_BAD_ARG = 2,  /* null or out-of-range argument */
    VEXMENU_BAD_HANDLE = 3,  /* the handle isn't yours or is gone */
    VEXMENU_QUEUE_FULL = 4,  /* too many pending jobs; try later */
    VEXMENU_UNSUPPORTED_ABI = 5,  /* built for an ABI VexMenu doesn't support */
    VEXMENU_DUPLICATE_ID = 6,  /* another addon already uses this id */
    VEXMENU_LIMIT = 7,  /* a size or count limit was reached */
    VEXMENU_NOT_ACTIVE = 8,  /* the addon is off, faulted or going away */
    VEXMENU_NOT_IN_JOB = 9   /* (ABI 1.2) the call must be made from inside one of your own post_job jobs */
};

/* Why vexmenu_addon_init is being called (api->init_reason). */
enum {
    VEXMENU_INIT_FIRST_START = 0,
    VEXMENU_INIT_VEXMENU_RELOAD = 1,   /* reserved: not sent yet */
    VEXMENU_INIT_OWNERSHIP_CHANGE = 2,  /* reserved: not sent yet */
    VEXMENU_INIT_REENABLED = 3          /* the user switched the addon (or all addons) back on */
};

/* Item badges for item_set_badge. */
enum { VEXMENU_BADGE_NONE = 0, VEXMENU_BADGE_EXP = 1, VEXMENU_BADGE_NA = 2 };

/* Levels for log. */
enum { VEXMENU_LOG_INFO = 0, VEXMENU_LOG_WARNING = 1, VEXMENU_LOG_ERROR = 2 };

/* Text limits (fixed): longer text is cut. The MAX_MENUS, MAX_ITEMS_PER_MENU and MAX_SUBSCRIPTIONS values are the defaults of
 * limits the user can change in Addon Settings > Limits; a call over a limit returns 0 and a line is logged once. */
enum {
    VEXMENU_MAX_ID = 64,
    VEXMENU_MAX_LABEL = 96,
    VEXMENU_MAX_DESCRIPTION = 512,
    VEXMENU_MAX_OPTION = 96,
    VEXMENU_MAX_OPTIONS = 128,
    VEXMENU_MAX_MENUS = 32,
    VEXMENU_MAX_ITEMS_PER_MENU = 128,
    VEXMENU_MAX_TEXT = 128
};

/* Events (ABI 1.1). Advisory: an addon is told, and cannot cancel or change anything. Delivered on the UI fiber. */
enum {
    VEXMENU_EVENT_MENU_OPENED = 1,
    VEXMENU_EVENT_MENU_CLOSED = 2,
    VEXMENU_EVENT_ENTITY_SPAWNED = 3,        /* data: KeroEntitySpawnedV1, for a ped or vehicle VexMenu created */
    VEXMENU_EVENT_PLAYER_MODEL_CHANGED = 4,  /* data: KeroModelChangedV1 */
    VEXMENU_EVENT_EFFECTS_OFF = 5,           /* "Turn Everything Off" was pressed: switch off what your addon applies */
    VEXMENU_EVENT_DATA_RELOADED = 6,         /* "Reload Data Files" finished (vehicle, ped, bookmark and location lists) */
    VEXMENU_EVENT_TELEPORTED = 7,            /* data: KeroTeleportedV1, after VexMenu moved the player to a place and landed */
    VEXMENU_EVENT_CLEAN_MODE_CHANGED = 8     /* data: KeroCleanModeV1 */
};
/* VEXMENU_ENTITY_OBJECT (ABI 1.2) is for model_kind and spawn_object only: VEXMENU_EVENT_ENTITY_SPAWNED is never sent for an object. */
enum { VEXMENU_ENTITY_PED = 0, VEXMENU_ENTITY_VEHICLE = 1, VEXMENU_ENTITY_OBJECT = 2 };
enum { VEXMENU_MAX_SUBSCRIPTIONS = 32 };

typedef struct KeroEventV1 {
    uint32_t size;       /* sizeof(KeroEventV1) */
    uint32_t type;       /* VEXMENU_EVENT_* */
    double time;         /* seconds, the clock VexMenu uses */
    const void* data;    /* the event's struct, or null; valid only during the callback */
    uint32_t data_size;
} KeroEventV1;

typedef struct KeroEntitySpawnedV1 {
    uint32_t kind;       /* VEXMENU_ENTITY_* */
    uint64_t model;      /* the 64-bit model key */
    uint64_t entity[2];  /* the game's 16-byte entity reference; check it still exists before using it later */
} KeroEntitySpawnedV1;

typedef struct KeroModelChangedV1 {
    uint64_t old_model, new_model;
} KeroModelChangedV1;

typedef struct KeroTeleportedV1 {
    float x, y, z;       /* where the player was put */
    uint32_t water;      /* 1: on a water surface */
} KeroTeleportedV1;

typedef struct KeroCleanModeV1 {
    uint32_t on;         /* 1: clean recording mode is on: VexMenu draws nothing */
} KeroCleanModeV1;

enum { VEXMENU_DATA_VEHICLE = 0, VEXMENU_DATA_PED = 1, VEXMENU_DATA_SCENARIO = 2 };

enum { VEXMENU_STATE_MENU_OPEN = 1, VEXMENU_STATE_CLEAN_MODE = 2, VEXMENU_STATE_HIDDEN_FROM_CAPTURE = 4 };

typedef void(VEXMENU_CALL* KeroEventFn)(void* user, const KeroEventV1* event);

/* Handles. 0 is invalid. They stop being valid when VexMenu reloads. */
typedef uint32_t KeroMenu;
typedef uint32_t KeroItem;

typedef void(VEXMENU_CALL* KeroTickFn)(void* user, double dt_seconds);
typedef void(VEXMENU_CALL* KeroActionFn)(void* user);
typedef void(VEXMENU_CALL* KeroToggleFn)(void* user, int32_t value);
typedef void(VEXMENU_CALL* KeroIntFn)(void* user, int32_t value);
typedef void(VEXMENU_CALL* KeroFloatFn)(void* user, float value);

typedef void(VEXMENU_CALL* KeroStringFn)(void* user, const char* value); /* the text the user typed */
/* Writes UTF-8, NUL-terminated, at most capacity bytes. */
typedef void(VEXMENU_CALL* KeroTextFn)(void* user, char* out, uint32_t capacity);
typedef void(VEXMENU_CALL* KeroJobFn)(void* user);

/* Filled in by the addon in vexmenu_addon_info. id must be unique: [A-Za-z0-9._-], e.g. "io.github.you.chaos". */
typedef struct VexMenuAddonInfoV1 {
    uint32_t size;
    uint32_t abi_major;
    uint32_t abi_minor;
    uint32_t flags;
    char id[VEXMENU_MAX_ID + 1];
    char name[VEXMENU_MAX_LABEL + 1];
    char version[32 + 1];
} VexMenuAddonInfoV1;

/* True when this VexMenu's table has the field (newer fields are missing on an older VexMenu). */
#define VEXMENU_API_HAS(api, field) ((api)->size >= offsetof(VexMenuApiV1, field) + sizeof((api)->field))

/* Pass api->context as the first argument of every call. Callbacks run on the UI fiber and must not wait. */
typedef struct VexMenuApiV1 {
    uint32_t size;
    uint32_t abi_major;
    uint32_t abi_minor;
    uint32_t init_reason;
    uint32_t vexmenu_major, vexmenu_minor, vexmenu_patch;
    uint32_t game_build;
    const char* vexmenu_version;
    void* context;

    /* Runs fn every frame (one tick per addon; null removes it). */
    int32_t(VEXMENU_CALL* register_tick)(void* ctx, KeroTickFn fn, void* user);

    /* Stop being called now. Don't call this from DllMain: VexMenu may already be unloaded (Insert reloads every plugin). */
    int32_t(VEXMENU_CALL* unregister_addon)(void* ctx);

    /* Runs fn on the worker fiber, where it may wait. VEXMENU_QUEUE_FULL when too many are pending. */
    int32_t(VEXMENU_CALL* post_job)(void* ctx, const char* label, KeroJobFn fn, void* user);

    /* Your first page is your entry on the Addons page. */
    KeroMenu(VEXMENU_CALL* menu_create)(void* ctx, const char* title);
    int32_t(VEXMENU_CALL* menu_set_visible)(void* ctx, KeroMenu menu, int32_t visible);

    /* Items. VexMenu keeps each value and calls fn on every change. Each returns 0 on failure. */
    KeroItem(VEXMENU_CALL* add_action)(void* ctx, KeroMenu menu, const char* label, const char* description,
                                        KeroActionFn fn, void* user);
    KeroItem(VEXMENU_CALL* add_toggle)(void* ctx, KeroMenu menu, const char* label, const char* description,
                                        int32_t initial, KeroToggleFn fn, void* user);

    /* fmt: one printf conversion for the number (%d / %i; for add_float %f %g %e), flags, a width and a precision of
     * up to two digits, any text and %% around it ("%d s", "%d%%", "x%.1f"). Anything else shows as %d / %.2f. */
    KeroItem(VEXMENU_CALL* add_int)(void* ctx, KeroMenu menu, const char* label, const char* description,
                                     int32_t initial, int32_t min, int32_t max, int32_t step, const char* fmt,
                                     KeroIntFn fn, void* user);

    KeroItem(VEXMENU_CALL* add_float)(void* ctx, KeroMenu menu, const char* label, const char* description,
                                       float initial, float min, float max, float step, const char* fmt,
                                       KeroFloatFn fn, void* user);
    KeroItem(VEXMENU_CALL* add_list)(void* ctx, KeroMenu menu, const char* label, const char* description,
                                      const char* const* options, uint32_t option_count, int32_t initial,
                                      KeroIntFn fn, void* user);

    KeroItem(VEXMENU_CALL* add_link)(void* ctx, KeroMenu menu, const char* label, const char* description,
                                      KeroMenu target);

    /* Read-only row; fn supplies the right-hand text each time it is drawn, so keep it fast. */
    KeroItem(VEXMENU_CALL* add_info)(void* ctx, KeroMenu menu, const char* label, const char* description,
                                      KeroTextFn fn, void* user);

    /* Change an item after creation. item_remove hides it; handles are never reused. */
    int32_t(VEXMENU_CALL* item_set_label)(void* ctx, KeroItem item, const char* label);
    int32_t(VEXMENU_CALL* item_set_badge)(void* ctx, KeroItem item, int32_t badge);
    int32_t(VEXMENU_CALL* item_set_toggle)(void* ctx, KeroItem item, int32_t value);
    int32_t(VEXMENU_CALL* item_set_int)(void* ctx, KeroItem item, int32_t value);
    int32_t(VEXMENU_CALL* item_set_float)(void* ctx, KeroItem item, float value);
    int32_t(VEXMENU_CALL* item_set_list)(void* ctx, KeroItem item, int32_t index);

    int32_t(VEXMENU_CALL* item_remove)(void* ctx, KeroItem item);

    /* A corner message. log writes to ViceHook.log tagged with your id. */
    void(VEXMENU_CALL* notify)(void* ctx, const char* utf8);
    void(VEXMENU_CALL* log)(void* ctx, int32_t level, const char* utf8);

    /* Events (ABI 1.1): check VEXMENU_API_HAS(api, subscribe) first. Returns a handle (above 0), or 0 on failure. */
    int32_t(VEXMENU_CALL* subscribe)(void* ctx, uint32_t event_type, KeroEventFn fn, void* user);
    int32_t(VEXMENU_CALL* unsubscribe)(void* ctx, int32_t handle);

    /* Dynamic pages (ABI 1.1). menu_clear removes every item of a page at once; their handles stop working. */
    int32_t(VEXMENU_CALL* menu_clear)(void* ctx, KeroMenu menu);
    int32_t(VEXMENU_CALL* item_set_visible)(void* ctx, KeroItem item, int32_t visible);
    int32_t(VEXMENU_CALL* item_set_description)(void* ctx, KeroItem item, const char* description);

    /* Your own folder, mods\VexMenu\addons\<id>\ (made if missing): UTF-8 with a closing backslash. VEXMENU_LIMIT if too small. */
    int32_t(VEXMENU_CALL* get_data_dir)(void* ctx, char* out, uint32_t capacity);

    /* VEXMENU_STATE_* flags now. An addon that draws its own overlay should draw nothing while CLEAN_MODE is set. */
    uint32_t(VEXMENU_CALL* get_state)(void* ctx);

    /* Data for VexMenu's lists. kind: VEXMENU_DATA_*. Shown under the category "<your name>: <category>" (category may be
     * NULL: "Other"). For vehicles and peds `name` is the model name and `key` its 64-bit key (0: VexMenu hashes the name);
     * for scenarios `name` is the label and `key` the hash (0: VexMenu hashes the label). The same entries can be put in
     * vehicles.txt, peds.txt and scenarios.txt in your data folder. They are removed when your addon stops. */
    int32_t(VEXMENU_CALL* add_data)(void* ctx, int32_t kind, const char* category, const char* name, uint64_t key);

    /* A place for Teleport > Locations. x, y, z are game coordinates (z 0: find the ground). region and district may be NULL;
     * category is shown as "<your name>: <category>". The same can be a locations.txt in your data folder (VexMenu's
     * format: id|x|y|z|region|district|category|flags|name|area). A themes folder in your data folder adds themes to
     * Settings > Appearance > Accent Color, named "<your name>: <theme name>". */
    int32_t(VEXMENU_CALL* add_location)(void* ctx, const char* name, float x, float y, float z, const char* region, const char* district, const char* category);

    /* A heading on a page: shown as "---- label ----". An empty label gives a plain separator line. */
    KeroItem(VEXMENU_CALL* add_header)(void* ctx, KeroMenu menu, const char* label);

    /* A row that shows `initial` on the right; selecting it opens a text prompt (`prompt`, or the label when NULL) and, once
     * the user confirms, fn(user, text) is called with up to VEXMENU_MAX_TEXT characters. Cancelling does nothing.
     * item_set_text changes the shown text (fn is not called). */
    KeroItem(VEXMENU_CALL* add_text_input)(void* ctx, KeroMenu menu, const char* label, const char* description, const char* prompt,
                                            const char* initial, KeroStringFn fn, void* user);
    int32_t(VEXMENU_CALL* item_set_text)(void* ctx, KeroItem item, const char* text);

    /* Keep the value of a toggle, number, list or text item between sessions (call it right after creating the item).
     * VexMenu stores it in values.ini in your data folder under "<page title>/<label>", so give saved items a label that is
     * unique on their page and don't rename them. If a value was saved, it replaces the one you created the item with,
     * and your callback is called with it on the next tick (not inside init). The user can turn this off in Addon Settings. */
    int32_t(VEXMENU_CALL* item_set_saved)(void* ctx, KeroItem item, int32_t saved);

    /* Spawning (ABI 1.2, Kyuhl's pull request #102): check VEXMENU_API_HAS(api, spawn_vehicle) first.
     * Creates a vehicle or ped the way VexMenu's own Vehicle and Ped Spawners do (the model is loaded, made, retried once,
     * released): model_key is the 64-bit model key (model_key() gives it for a name), x, y, z game coordinates, heading in
     * radians (GTA VI's unit; facing heading h, ahead is (-sin h, cos h)). The entity is a mission entity (it doesn't
     * despawn), counts as VexMenu's (World > Clear Area removes it) and is yours: delete it with delete_spawned.
     * On VEXMENU_OK out_handle gets the game's 16-byte entity reference {a, b}, as in KeroEntitySpawnedV1; on any other
     * result it is zeroed.
     * Only from inside a job you posted with post_job: creating waits frames on the worker fiber, and the call returns
     * once the entity exists (or with VEXMENU_ERROR when the game won't make it). Anywhere else: VEXMENU_NOT_IN_JOB,
     * nothing done. VEXMENU_BAD_ARG: no out_handle, a coordinate that isn't a number, or a key that isn't a model of that
     * kind in this game build. VEXMENU_LIMIT: you already have Max Spawned Entities alive (Addon Settings > Limits).
     * Other addons get VEXMENU_EVENT_ENTITY_SPAWNED for a vehicle or ped; the addon that called is not told (it has the handle). */
    int32_t(VEXMENU_CALL* spawn_vehicle)(void* ctx, uint64_t model_key, float x, float y, float z, float heading, uint64_t out_handle[2]);
    int32_t(VEXMENU_CALL* spawn_ped)(void* ctx, uint64_t model_key, float x, float y, float z, float heading, uint64_t out_handle[2]);
    /* The same for an object (a prop, the create behind Spawn by Hash and the Spooner), placed exactly at x, y, z. */
    int32_t(VEXMENU_CALL* spawn_object)(void* ctx, uint64_t model_key, float x, float y, float z, float heading, uint64_t out_handle[2]);

    /* Deletes an entity your spawn calls made (from anywhere: no job needed). VEXMENU_OK when it is gone (or already was),
     * VEXMENU_BAD_HANDLE when it isn't one of yours, VEXMENU_ERROR when the game kept it. */
    int32_t(VEXMENU_CALL* delete_spawned)(void* ctx, const uint64_t handle[2]);

    /* The 64-bit model key of a model name, as VexMenu's lists have it ("buffalo", "player_story000_00"); a name its lists
     * don't have is hashed the way the game hashes model names. 0 for an empty or over-long name. From anywhere. */
    uint64_t(VEXMENU_CALL* model_key)(void* ctx, const char* name);

    /* What a model key is: VEXMENU_ENTITY_VEHICLE, _PED or _OBJECT (VexMenu's lists, else the game), or -1 when this game
     * build has no such model. From anywhere (nothing is loaded). A few ped models are only known to the game once they've
     * been requested: they answer -1 here, and spawn_ped still loads and makes them. */
    int32_t(VEXMENU_CALL* model_kind)(void* ctx, uint64_t model_key);

    /* Where the ped you control stands: out[0..2] x, y, z and out[3] its heading in radians. VEXMENU_ERROR when there is no
     * player ped yet (a loading screen). From anywhere. */
    int32_t(VEXMENU_CALL* get_player_position)(void* ctx, float out[4]);
} VexMenuApiV1;

typedef int32_t(VEXMENU_CALL* VexMenuAddonInfoFn)(VexMenuAddonInfoV1* out);
typedef int32_t(VEXMENU_CALL* VexMenuAddonInitFn)(const VexMenuApiV1* api);
typedef void(VEXMENU_CALL* VexMenuAddonShutdownFn)(void);

#ifdef __cplusplus
}
#endif
#endif

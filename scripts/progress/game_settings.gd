class_name GameSettings
extends RefCounted
## B7 · H22 · Player options (D-055 pause menu): mouse sensitivity, volume, FOV, window mode and size,
## PSX effect, gloves, on-screen help, sound captions and keyboard remapping. Stored in a ConfigFile next to the
## save (`<save dir>/settings.cfg`), separate from the progress: options never change the game state,
## and tests that use an isolated save never touch the player's real options.
##
## Every value is validated on load (out of range / wrong type → default) and on change. A missing or
## unreadable file gives the defaults. Only `save()` writes; nothing is written just by opening.

const FILE_NAME := "settings.cfg"
const SECTION := "options"
const BINDINGS_SECTION := "bindings"
const CROSSHAIR_SECTION := "crosshair"

const SENSITIVITY_RANGE := Vector2(0.25, 3.0)
const SENSITIVITY_STEP := 0.25
const VOLUME_STEP := 0.1
const FOV_RANGE := Vector2(60.0, 100.0)
const FOV_STEP := 5.0
const WINDOW_MODES: Array[String] = ["windowed", "fullscreen"]
const RESOLUTIONS: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080)]

## Keyboard actions that can be remapped (mouse buttons stay on the mouse, D-033).
const REMAPPABLE: Array[StringName] = [
    InputActions.MOVE_FORWARD, InputActions.MOVE_BACK, InputActions.MOVE_LEFT, InputActions.MOVE_RIGHT,
    InputActions.SPRINT, InputActions.JUMP, InputActions.INTERACT, InputActions.HEAL, InputActions.RELOAD,
    InputActions.ULTIMATE, InputActions.SLOT_1, InputActions.SLOT_2, InputActions.SLOT_3,
]
## Keys owned by the game shell: pause, help and PSX toggle. They can never be assigned to an action.
const RESERVED_KEYS: Array[Key] = [KEY_ESCAPE, KEY_F1, KEY_F10, KEY_ENTER, KEY_TAB]

const ACTION_NAMES := {
    &"move_forward": "MOVE FORWARD", &"move_back": "MOVE BACK", &"move_left": "STRAFE LEFT", &"move_right": "STRAFE RIGHT",
    &"sprint": "SPRINT", &"jump": "JUMP", &"interact": "INTERACT", &"heal": "HEAL (hold)",
    &"reload": "RELOAD", &"ultimate": "ULTIMATE", &"slot_1": "SLOT 1", &"slot_2": "SLOT 2", &"slot_3": "SLOT 3",
}

static var current: GameSettings

var path := ""
var mouse_sensitivity := 1.0  # multiplier of PlayerMovementConfig.mouse_sensitivity
var master_volume := 0.8
var fov := 75.0
var window_mode := "windowed"
var resolution := Vector2i(1280, 720)
var psx_enabled := true
var gloves_enabled := false
## D-079 · Full-screen glitch at low health (can be turned off: photosensitivity / taste).
var glitch_enabled := true
var crosshair := {}
var help_visible := true
var captions := true
## action → keycode; only actions that differ from InputActions.KEY_BINDINGS are needed, but all are kept.
var bindings := {}
## True when the file did not exist (first launch): the game shows a short onboarding hint.
var first_launch := false


static func path_for_save(save_file: String) -> String:
    return save_file.get_base_dir().path_join(FILE_NAME)


static func defaults() -> GameSettings:
    var settings := GameSettings.new()
    settings.bindings = default_bindings()
    return settings


static func default_bindings() -> Dictionary:
    var result := {}
    for action in REMAPPABLE:
        result[action] = int(InputActions.KEY_BINDINGS[action])
    return result


## Loads `file_path`; any invalid entry falls back to its default.
static func load_from(file_path: String) -> GameSettings:
    var settings := defaults()
    settings.path = file_path
    var config := ConfigFile.new()
    if not FileAccess.file_exists(file_path):
        settings.first_launch = true
        return settings
    if config.load(file_path) != OK:
        push_warning("GameSettings: unreadable %s, using defaults" % file_path)
        return settings
    settings.set_sensitivity(config.get_value(SECTION, "mouse_sensitivity", settings.mouse_sensitivity))
    settings.set_volume(config.get_value(SECTION, "master_volume", settings.master_volume))
    settings.set_fov(config.get_value(SECTION, "fov", settings.fov))
    settings.set_window_mode(config.get_value(SECTION, "window_mode", settings.window_mode))
    settings.set_resolution(config.get_value(SECTION, "resolution", settings.resolution))
    for key in ["psx_enabled", "help_visible", "captions", "gloves_enabled", "glitch_enabled"]:
        var value: Variant = config.get_value(SECTION, key, settings.get(key))
        if value is bool:
            settings.set(key, value)
    if config.has_section(CROSSHAIR_SECTION):
        for key in config.get_section_keys(CROSSHAIR_SECTION):
            var value: Variant = config.get_value(CROSSHAIR_SECTION, key)
            if GameCrosshair.accepts(key, value):
                settings.crosshair[key] = value
    var loaded := {}
    for action in REMAPPABLE:
        var code: Variant = config.get_value(BINDINGS_SECTION, String(action), settings.bindings[action])
        loaded[action] = int(code) if (code is int and code > 0) else settings.bindings[action]
    if _bindings_are_valid(loaded):
        settings.bindings = loaded
    else:
        push_warning("GameSettings: invalid key bindings in %s, using defaults" % file_path)
    return settings


static func _bindings_are_valid(candidate: Dictionary) -> bool:
    var seen := {}
    for action in REMAPPABLE:
        var code := int(candidate.get(action, 0))
        if code <= 0 or seen.has(code) or RESERVED_KEYS.has(code):
            return false
        seen[code] = true
    return true


func save() -> bool:
    if path == "":
        return false
    var config := ConfigFile.new()
    config.set_value(SECTION, "mouse_sensitivity", mouse_sensitivity)
    config.set_value(SECTION, "master_volume", master_volume)
    config.set_value(SECTION, "fov", fov)
    config.set_value(SECTION, "window_mode", window_mode)
    config.set_value(SECTION, "resolution", resolution)
    config.set_value(SECTION, "psx_enabled", psx_enabled)
    config.set_value(SECTION, "gloves_enabled", gloves_enabled)
    config.set_value(SECTION, "glitch_enabled", glitch_enabled)
    config.set_value(SECTION, "help_visible", help_visible)
    config.set_value(SECTION, "captions", captions)
    for key in crosshair:
        config.set_value(CROSSHAIR_SECTION, key, crosshair[key])
    for action in REMAPPABLE:
        config.set_value(BINDINGS_SECTION, String(action), int(bindings[action]))
    DirAccess.make_dir_recursive_absolute(path.get_base_dir())
    return config.save(path) == OK


# --- validated setters (each returns the stored value) ---------------------------------------------

func set_sensitivity(value: Variant) -> float:
    if (value is float or value is int) and is_finite(float(value)):
        mouse_sensitivity = snappedf(clampf(float(value), SENSITIVITY_RANGE.x, SENSITIVITY_RANGE.y), 0.01)
    return mouse_sensitivity


func set_volume(value: Variant) -> float:
    if (value is float or value is int) and is_finite(float(value)):
        master_volume = snappedf(clampf(float(value), 0.0, 1.0), 0.01)
    return master_volume


func set_fov(value: Variant) -> float:
    if (value is float or value is int) and is_finite(float(value)):
        fov = clampf(float(value), FOV_RANGE.x, FOV_RANGE.y)
    return fov


func set_window_mode(value: Variant) -> String:
    if value is String and WINDOW_MODES.has(value):
        window_mode = value
    return window_mode


func set_resolution(value: Variant) -> Vector2i:
    if value is Vector2i and RESOLUTIONS.has(value):
        resolution = value
    return resolution


## Steps a numeric/choice option by `direction` (±1). Returns false for an unknown option.
func step(option: String, direction: int) -> bool:
    match option:
        "mouse_sensitivity":
            set_sensitivity(mouse_sensitivity + SENSITIVITY_STEP * direction)
        "master_volume":
            set_volume(master_volume + VOLUME_STEP * direction)
        "fov":
            set_fov(fov + FOV_STEP * direction)
        "window_mode":
            window_mode = WINDOW_MODES[posmod(WINDOW_MODES.find(window_mode) + direction, WINDOW_MODES.size())]
        "resolution":
            resolution = RESOLUTIONS[posmod(RESOLUTIONS.find(resolution) + direction, RESOLUTIONS.size())]
        "psx_enabled", "help_visible", "captions", "gloves_enabled", "glitch_enabled":
            set(option, not get(option))
        _:
            return false
    return true


## Remaps a keyboard action. Codes: "OK", "NOT_REMAPPABLE", "RESERVED", "IN_USE:<action>".
func remap(action: StringName, keycode: int) -> String:
    if not REMAPPABLE.has(action):
        return "NOT_REMAPPABLE"
    if keycode <= 0 or RESERVED_KEYS.has(keycode):
        return "RESERVED"
    for other in REMAPPABLE:
        if other != action and int(bindings[other]) == keycode:
            return "IN_USE:%s" % other
    bindings[action] = keycode
    return "OK"


func reset_options() -> void:
    var fresh := GameSettings.defaults()
    for key in ["mouse_sensitivity", "master_volume", "fov", "window_mode", "resolution", "psx_enabled",
            "help_visible", "captions", "gloves_enabled", "glitch_enabled"]:
        set(key, fresh.get(key))


func reset_bindings() -> void:
    bindings = default_bindings()


func key_name(action: StringName) -> String:
    return OS.get_keycode_string(int(bindings.get(action, 0)))


# --- applying to the engine ------------------------------------------------------------------------

## Rebinds the keyboard actions in the InputMap (mouse events of an action are kept).
func apply_bindings() -> void:
    InputActions.ensure_registered()
    for action in REMAPPABLE:
        for event in InputMap.action_get_events(action):
            if event is InputEventKey:
                InputMap.action_erase_event(action, event)
        var key := InputEventKey.new()
        key.keycode = int(bindings[action]) as Key
        InputMap.action_add_event(action, key)


func apply_audio() -> void:
    AudioServer.set_bus_mute(0, master_volume <= 0.0)
    AudioServer.set_bus_volume_db(0, linear_to_db(maxf(master_volume, 0.0001)))


## Window mode/size: skipped without a real display (headless tests, servers).
func apply_window() -> bool:
    if DisplayServer.get_name() == "headless":
        return false
    if window_mode == "fullscreen":
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
    else:
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
        DisplayServer.window_set_size(resolution)
    return true


static func captions_enabled() -> bool:
    return current == null or current.captions

class_name InputActions
extends RefCounted
## Shared player input map, registered at runtime. The historical H1 test fixture
## keeps raw keys and Q dash. Current bindings follow docs/CONTROLS.md:
## WASD move, double tap dash (D-025), Shift sprint, Space jump, F interact (D-027),
## E hold to heal (H08), left click fire, right click weapon secondary (D-033),
## R reload, Q ultimate, 1/2/3 weapon slots (D-033). Esc = pause menu, F1 = help, F10 = PSX look (D-055,
## owned by the game shell, never remappable). Keyboard actions can be remapped in the pause menu (GameSettings).

const MOVE_FORWARD := &"move_forward"
const MOVE_BACK := &"move_back"
const MOVE_LEFT := &"move_left"
const MOVE_RIGHT := &"move_right"
const SPRINT := &"sprint"
const JUMP := &"jump"
const INTERACT := &"interact"
const HEAL := &"heal"
const FIRE := &"fire"
const SECONDARY := &"secondary"
const RELOAD := &"reload"
const ULTIMATE := &"ultimate"
const SLOT_1 := &"slot_1"
const SLOT_2 := &"slot_2"
const SLOT_3 := &"slot_3"

const MOVE_ACTIONS: Array[StringName] = [MOVE_FORWARD, MOVE_BACK, MOVE_LEFT, MOVE_RIGHT]
const SLOT_ACTIONS: Array[StringName] = [SLOT_1, SLOT_2, SLOT_3]

const KEY_BINDINGS := {
    MOVE_FORWARD: KEY_W,
    MOVE_BACK: KEY_S,
    MOVE_LEFT: KEY_A,
    MOVE_RIGHT: KEY_D,
    SPRINT: KEY_SHIFT,
    JUMP: KEY_SPACE,
    INTERACT: KEY_F,
    HEAL: KEY_E,
    RELOAD: KEY_R,
    ULTIMATE: KEY_Q,
    SLOT_1: KEY_1,
    SLOT_2: KEY_2,
    SLOT_3: KEY_3,
}

const MOUSE_BINDINGS := {
    FIRE: MOUSE_BUTTON_LEFT,
    SECONDARY: MOUSE_BUTTON_RIGHT,
}


## Idempotent: creates missing actions only, never overrides a binding the user remapped.
static func ensure_registered() -> void:
    for action in KEY_BINDINGS:
        if InputMap.has_action(action):
            continue
        InputMap.add_action(action)
        var key_event := InputEventKey.new()
        key_event.keycode = KEY_BINDINGS[action]
        InputMap.action_add_event(action, key_event)
    for action in MOUSE_BINDINGS:
        if InputMap.has_action(action):
            continue
        InputMap.add_action(action)
        var mouse_event := InputEventMouseButton.new()
        mouse_event.button_index = MOUSE_BINDINGS[action]
        InputMap.action_add_event(action, mouse_event)


## Local planar direction for a movement action: x = right, y = back (Godot -Z is forward).
static func local_direction(action: StringName) -> Vector2:
    match action:
        MOVE_FORWARD:
            return Vector2(0, -1)
        MOVE_BACK:
            return Vector2(0, 1)
        MOVE_LEFT:
            return Vector2(-1, 0)
        MOVE_RIGHT:
            return Vector2(1, 0)
    return Vector2.ZERO


## Returns which movement action this event presses (fresh or echo), or &"".
static func movement_action_of(event: InputEvent) -> StringName:
    for action in MOVE_ACTIONS:
        if event.is_action(action, true):
            return action
    return &""


## Returns the slot index (0..2) pressed by this event, or -1.
static func slot_of(event: InputEvent) -> int:
    for index in range(SLOT_ACTIONS.size()):
        if event.is_action_pressed(SLOT_ACTIONS[index], false, true):
            return index
    return -1

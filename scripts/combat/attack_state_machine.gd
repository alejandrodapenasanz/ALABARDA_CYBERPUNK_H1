class_name AttackStateMachine
extends Node
## H06/H07 · READY → ATTACK → RECOVERY → READY, READY → RELOAD → READY, and the weapon switch
## states DRAW → READY and HOLSTER → READY (+ holstered). Driven ONLY by the AnimationPlayer: the hit
## frame is a method-track key calling anim_hit_event(), and state changes on animation_finished.
## There is no independent cadence timer (D-005). `attack_speed` scales attack/recovery playback
## (Overdrive, H09), so cadence still follows the animations.

signal state_changed(state: int)
signal hit_frame
signal reloaded
signal drawn
signal holstered

enum State { READY, ATTACK, RECOVERY, RELOAD, DRAW, HOLSTER }

const ANIM_ATTACK := &"attack"
const ANIM_RECOVERY := &"recovery"
const ANIM_RELOAD := &"reload"
const ANIM_DRAW := &"draw"
const ANIM_HOLSTER := &"holster"

@export var animation_player_path: NodePath
@export var magazine_size := 12
## Melee weapons do not use ammo: attacks are never blocked by the magazine and never reload.
@export var uses_ammo := true

var animation_player: AnimationPlayer
var state: int = State.READY
var ammo := 0
var attack_speed := 1.0
var _hit_emitted := false


func _ready() -> void:
    if animation_player == null and not animation_player_path.is_empty():
        animation_player = get_node_or_null(animation_player_path) as AnimationPlayer
    if animation_player != null:
        animation_player.animation_finished.connect(_on_animation_finished)
    ammo = magazine_size if uses_ammo else 0


## Starts an attack spending `cost` rounds (shotgun double barrel = 2). Melee ignores cost.
func request_attack(cost: int = 1) -> bool:
    if state != State.READY or animation_player == null:
        return false
    if uses_ammo:
        if cost < 1 or ammo < cost:
            return false
        ammo -= cost
    _hit_emitted = false
    _enter(State.ATTACK, ANIM_ATTACK, attack_speed)
    return true


## Partial or empty reload; the reserve is infinite (D-005). Ammo is refilled only when the
## reload animation finishes, so an interrupted reload adds nothing.
func request_reload() -> bool:
    if not uses_ammo or state != State.READY or ammo >= magazine_size or animation_player == null:
        return false
    _enter(State.RELOAD, ANIM_RELOAD)
    return true


## Draw animation after equipping. Cancels whatever was playing (switch is direct, D-026).
func request_draw() -> bool:
    if animation_player == null or not animation_player.has_animation(ANIM_DRAW):
        return false
    _enter(State.DRAW, ANIM_DRAW)
    return true


## Holster animation when the equipped slot is pressed again. Not allowed mid-attack.
func request_holster() -> bool:
    if animation_player == null or not animation_player.has_animation(ANIM_HOLSTER):
        return false
    if state == State.ATTACK or state == State.DRAW or state == State.HOLSTER:
        return false
    _enter(State.HOLSTER, ANIM_HOLSTER)
    return true


func is_busy() -> bool:
    return state == State.ATTACK or state == State.DRAW or state == State.HOLSTER


## Called by the attack animation's method track at the hit frame. Emits once per attack.
func anim_hit_event() -> void:
    if state == State.ATTACK and not _hit_emitted:
        _hit_emitted = true
        hit_frame.emit()


## Stops everything (death, weapon switch). Returns to READY without firing or refilling.
func interrupt() -> void:
    if animation_player != null:
        animation_player.stop()
    _set_state(State.READY)


func _on_animation_finished(anim_name: StringName) -> void:
    match state:
        State.ATTACK:
            if anim_name == ANIM_ATTACK:
                _enter(State.RECOVERY, ANIM_RECOVERY, attack_speed)
        State.RECOVERY:
            if anim_name == ANIM_RECOVERY:
                _set_state(State.READY)
        State.RELOAD:
            if anim_name == ANIM_RELOAD:
                ammo = magazine_size
                _set_state(State.READY)
                reloaded.emit()
        State.DRAW:
            if anim_name == ANIM_DRAW:
                _set_state(State.READY)
                drawn.emit()
        State.HOLSTER:
            if anim_name == ANIM_HOLSTER:
                _set_state(State.READY)
                holstered.emit()


func _enter(new_state: int, anim_name: StringName, speed: float = 1.0) -> void:
    _set_state(new_state)
    # Recovery continues the same motion. Rewinding attack here shows its rest pose
    # for one rendered frame before AnimationPlayer samples the next clip.
    animation_player.stop(new_state == State.RECOVERY)
    animation_player.play(anim_name, -1, speed)


func _set_state(new_state: int) -> void:
    if new_state == state:
        return
    state = new_state
    state_changed.emit(new_state)

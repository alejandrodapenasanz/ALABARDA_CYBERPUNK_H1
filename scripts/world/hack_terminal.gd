class_name HackTerminal
extends HideoutStation
## D-107 · Hold-the-position hack (CONTRACT_YAKUZA_DESIGN §4, CONTRACT_LEVEL_DESIGN): F starts a download
## of `seconds`; it only advances while the player stays within `radius_m` of the terminal (leaving pauses
## it, nothing is lost) and it makes a noise every `noise_every_s` that draws the guards around. When it
## completes, `completed` fires once and the terminal stays done. Values are PROVISIONAL_VALUE.

signal started
signal completed

const NOISE_KIND := &"hack"

@export var label := "TERMINAL"
@export var seconds := 12.0
@export var radius_m := 2.5
@export var noise_every_s := 2.5
@export var noise_radius_m := 9.0

var progress := 0.0
var running := false
var done := false
var _actor: Node3D
var _noise_left := 0.0


func _ready() -> void:
    super._ready()
    prompt_provider = _prompt
    action = _start


func _start(actor: Node) -> bool:
    if done:
        return false
    _actor = actor as Node3D
    if not running:
        running = true
        _noise_left = 0.0
        started.emit()
    return true


func _prompt() -> String:
    if done:
        return "%s  ·  HACKED" % label
    if running:
        return "%s  ·  HACKING %d%%%s" % [label, int(progress * 100.0), "" if in_range() else "  ·  PAUSED, GET CLOSER"]
    return "F  ·  HACK %s  (%d s, stay close, it makes noise)" % [label, int(seconds)]


func in_range() -> bool:
    return _actor != null and is_instance_valid(_actor) and _actor.global_position.distance_to(global_position) <= radius_m + 0.6


func _physics_process(delta: float) -> void:
    step(delta)


## Public for deterministic tests.
func step(delta: float) -> void:
    if not running or done or not is_finite(delta) or delta <= 0.0:
        return
    if not in_range():
        return
    progress = minf(1.0, progress + delta / maxf(0.1, seconds))
    _noise_left -= delta
    if _noise_left <= 0.0:
        _noise_left = noise_every_s
        NoiseEvents.broadcast(get_tree(), global_position, noise_radius_m, NOISE_KIND, self)
    if progress >= 1.0:
        running = false
        done = true
        completed.emit()

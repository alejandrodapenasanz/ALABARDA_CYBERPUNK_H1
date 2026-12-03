class_name AlarmPanel
extends InteractableSwitch
## H12 · Physical alarm panel on a wall. A linked camera or a guard reaching it ARMS it; after
## `alarm_arm_s` it TRIGGERS once (the SecurityNetwork raises the general alarm). The player can
## neutralize it with F (interaction contract of InteractableSwitch) while IDLE or ARMING: it becomes
## DISABLED for the attempt and its linked cameras switch off. Once triggered it cannot be undone.
## States reset only with a new attempt (new scene instance), never persisted.

signal armed(panel: AlarmPanel, source: Node)
signal triggered(panel: AlarmPanel)
signal neutralized(panel: AlarmPanel)

enum State { IDLE, ARMING, TRIGGERED, DISABLED }

const DEFAULT_CONFIG := preload("res://resources/ai/security_default.tres")
const NAMES := ["EN ESPERA", "ARMÁNDOSE", "DISPARADA", "NEUTRALIZADA"]
const REACH_M := 1.0

@export var config: SecurityConfig
## Horizontal direction the panel faces (into the room). Guards stand REACH_M in front of it.
@export var facing := Vector3.BACK
@export var auto_process := true

var state: int = State.IDLE
var arm_left := 0.0
var trigger_count := 0
var armed_by: Node = null
var _label: Label3D


func _ready() -> void:
    if config == null:
        config = DEFAULT_CONFIG
    facing = Vector3(facing.x, 0.0, facing.z).normalized() if Vector3(facing.x, 0.0, facing.z).length() > 0.01 \
            else Vector3.BACK
    size = Vector3(0.25, 1.0, 0.9) if absf(facing.x) > absf(facing.z) else Vector3(0.9, 1.0, 0.25)
    super._ready()
    add_to_group(&"alarm_panels")
    _label = Label3D.new()
    _label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    _label.font_size = 40
    _label.outline_size = 8
    _label.position = Vector3(0, 0.85, 0) + facing * 0.2
    add_child(_label)
    _refresh_look()


func _physics_process(delta: float) -> void:
    if auto_process:
        step(delta)


func state_name(value: int = state) -> String:
    return NAMES[value] if value >= 0 and value < NAMES.size() else "?"


## Floor point in front of the panel where a guard pulls it.
func approach_point() -> Vector3:
    var point := global_position + facing * REACH_M
    return Vector3(point.x, 0.0, point.z)


## Starts the countdown. Only from IDLE: a neutralized or already triggered panel ignores it.
func arm(source: Node = null) -> bool:
    if state != State.IDLE:
        return false
    state = State.ARMING
    arm_left = config.alarm_arm_s
    armed_by = source
    _refresh_look()
    armed.emit(self, source)
    return true


func step(delta: float) -> void:
    if state != State.ARMING or not is_finite(delta) or delta <= 0.0:
        return
    arm_left -= WorldClock.world_delta(delta)
    if arm_left <= 0.0:
        arm_left = 0.0
        state = State.TRIGGERED
        trigger_count += 1
        _refresh_look()
        triggered.emit(self)
    elif _label != null:
        _label.text = "ALARMA %.1f s\nF · NEUTRALIZAR" % arm_left


## B4 · Firmware S4 "Fantasma de red": the network cancels a panel that has just triggered. It ends
## DISABLED (as if neutralized) and emits `neutralized` so its linked cameras switch off.
func ghost_cancel() -> void:
    if state != State.TRIGGERED:
        return
    state = State.DISABLED
    arm_left = 0.0
    _refresh_look()
    neutralized.emit(self)


## F: neutralize before it triggers. A triggered panel cannot be undone.
func interact(_actor: Node) -> void:
    interaction_count += 1
    if state == State.IDLE or state == State.ARMING:
        state = State.DISABLED
        arm_left = 0.0
        _refresh_look()
        neutralized.emit(self)
        toggled.emit(false)


func _refresh_look() -> void:
    if _mesh == null:
        return
    var color: Color = [Color("c98a2b"), Color("ff3b3b"), Color("ff1a1a"), Color("4a5a52")][state]
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.emission_enabled = state == State.ARMING or state == State.TRIGGERED
    mat.emission = color
    _mesh.material_override = mat
    match state:
        State.IDLE:
            prompt = "F  ·  neutralizar panel de alarma"
        State.ARMING:
            prompt = "F  ·  NEUTRALIZAR ALARMA (%.1f s)" % arm_left
        State.TRIGGERED:
            prompt = "ALARMA DISPARADA"
        _:
            prompt = "PANEL NEUTRALIZADO"
    if _label != null:
        _label.modulate = color
        _label.text = {State.IDLE: "ALARMA", State.ARMING: "ALARMA %.1f s\nF · NEUTRALIZAR" % arm_left,
                State.TRIGGERED: "ALARMA GENERAL", State.DISABLED: "NEUTRALIZADA"}[state]

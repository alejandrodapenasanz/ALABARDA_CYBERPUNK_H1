class_name SecurityNetwork
extends Node
## H12 · Security coordinator of one level instance: enemies, cameras and alarm panels. A plain scene
## node (no autoload, no static state), so a retry (scene reload / new instance) always starts clean
## and an alarm never persists between attempts.
##
## Alert scope (SecurityConfig):
## - Camera full detection → LOCAL alert to enemies within `local_alert_radius_m` of the camera
##   (Clue.CAMERA at the player's position) and the camera's linked panel starts ARMING.
## - An enemy entering COMBAT → its allies within its `comm_radius_m` investigate (Clue.ALLY).
## - An enemy finding a corpse → allies within `comm_radius_m` investigate the corpse (Clue.CORPSE).
## - On combat or corpse, one guard at a time that `can_raise_alarm` (never tanks) runs to the nearest
##   IDLE panel and arms it; killing or delaying it prevents the alarm.
## - A panel that TRIGGERS → GENERAL alarm: every enemy gets set_general_alarm(); stealth cannot be
##   recovered for the rest of the attempt (D-003). Local alerts stay reversible.

signal general_alarm_raised(origin: Vector3)
signal local_alert_sent(origin: Vector3, notified: int)
signal runner_assigned(enemy: Enemy, panel: AlarmPanel)
## B4 · A triggered panel was cancelled by firmware S4 instead of raising the general alarm.
signal alarm_ghosted(panel: AlarmPanel)

const DEFAULT_CONFIG := preload("res://resources/ai/security_default.tres")

@export var config: SecurityConfig

var enemies: Array[Enemy] = []
var cameras: Array[SecurityCamera] = []
var panels: Array[AlarmPanel] = []
## camera -> AlarmPanel
var camera_links: Dictionary = {}
var general_alarm := false
var general_alarm_count := 0
var alarm_origin := Vector3.ZERO
var runner: Enemy = null
var corpses_found := 0
## B4 · Firmware S4: general alarms this attempt can still cancel (set before entering the tree).
## A scene node value, so a retry restores it (one cancellation per attempt).
var ghost_charges := 0
var ghosted_count := 0


func _ready() -> void:
    if config == null:
        config = DEFAULT_CONFIG


func register_enemy(enemy: Enemy) -> void:
    if enemy == null or enemies.has(enemy):
        return
    enemies.append(enemy)
    enemy.state_changed.connect(_on_enemy_state_changed.bind(enemy))
    enemy.corpse_found.connect(_on_corpse_found)
    enemy.defeated.connect(_on_enemy_defeated)
    enemy.alarm_run_ended.connect(_on_alarm_run_ended)
    if general_alarm:
        enemy.brain.set_general_alarm(alarm_origin)


func register_camera(camera: SecurityCamera, panel: AlarmPanel = null) -> void:
    if camera == null or cameras.has(camera):
        return
    cameras.append(camera)
    if panel != null:
        camera_links[camera] = panel
    camera.spotted.connect(_on_camera_spotted)


func register_panel(panel: AlarmPanel) -> void:
    if panel == null or panels.has(panel):
        return
    panels.append(panel)
    panel.triggered.connect(_on_panel_triggered)
    panel.neutralized.connect(_on_panel_neutralized)


func linked_cameras(panel: AlarmPanel) -> Array[SecurityCamera]:
    var result: Array[SecurityCamera] = []
    for camera in camera_links:
        if camera_links[camera] == panel:
            result.append(camera)
    return result


## Notifies living enemies within `radius` of `center` (except `skip`) with a clue at `origin`.
func local_alert(center: Vector3, radius: float, origin: Vector3, clue: int, skip: Enemy = null) -> int:
    var count := 0
    for enemy in enemies:
        if enemy == skip or not is_instance_valid(enemy) or enemy.is_dead():
            continue
        if enemy.global_position.distance_to(center) <= radius:
            enemy.brain.notify(origin, clue)
            count += 1
    local_alert_sent.emit(origin, count)
    return count


func arming_panel() -> AlarmPanel:
    for panel in panels:
        if is_instance_valid(panel) and panel.state == AlarmPanel.State.ARMING:
            return panel
    return null


func has_runner() -> bool:
    return runner != null and is_instance_valid(runner) and not runner.is_dead() and runner.alarm_target != null


## Sends `enemy` to the nearest IDLE panel if nobody else is running, no panel is arming and the
## general alarm is not up yet. Returns the panel or null.
func request_runner(enemy: Enemy) -> AlarmPanel:
    if general_alarm or has_runner() or arming_panel() != null or enemy == null or enemy.is_dead() \
            or not enemy.archetype.can_raise_alarm:
        return null
    var best: AlarmPanel = null
    for panel in panels:
        if not is_instance_valid(panel) or panel.state != AlarmPanel.State.IDLE:
            continue
        var distance := enemy.global_position.distance_to(panel.approach_point())
        if distance <= config.runner_max_distance_m and (best == null
                or distance < enemy.global_position.distance_to(best.approach_point())):
            best = panel
    if best == null:
        return null
    runner = enemy
    enemy.start_alarm_run(best)
    runner_assigned.emit(enemy, best)
    return best


func raise_general_alarm(origin: Vector3) -> void:
    if general_alarm:
        return
    general_alarm = true
    general_alarm_count += 1
    alarm_origin = origin
    for enemy in enemies:
        if is_instance_valid(enemy) and not enemy.is_dead():
            enemy.cancel_alarm_run()
            enemy.brain.set_general_alarm(origin)
    runner = null
    general_alarm_raised.emit(origin)


## HUD: GENERAL alarm overrides everything (stealth lost for the attempt); otherwise the worst state.
func stealth_text() -> String:
    if general_alarm:
        return "SIGILO · PERDIDO (ALARMA GENERAL)"
    var worst := -1
    for state_value in [EnemyBrain.State.COMBAT, EnemyBrain.State.SEARCH, EnemyBrain.State.INVESTIGATE,
            EnemyBrain.State.SUSPICIOUS]:
        for enemy in enemies:
            if is_instance_valid(enemy) and enemy.state() == state_value:
                worst = state_value
                break
        if worst >= 0:
            break
    var names := {EnemyBrain.State.COMBAT: "COMBATE", EnemyBrain.State.SEARCH: "BÚSQUEDA",
            EnemyBrain.State.INVESTIGATE: "INVESTIGAN", EnemyBrain.State.SUSPICIOUS: "SOSPECHA"}
    return "SIGILO · %s" % names.get(worst, "OCULTO")


func alarm_text() -> String:
    if general_alarm:
        return "ALARMA GENERAL · sigilo perdido en este intento"
    var arming := arming_panel()
    if arming != null:
        return "ALARMA ARMÁNDOSE  %.1f s  ·  F en el panel para neutralizar" % arming.arm_left
    if has_runner():
        return "UN GUARDIA CORRE AL PANEL DE ALARMA"
    return ""


func _player_position(fallback: Vector3) -> Vector3:
    var player := get_tree().get_first_node_in_group(&"player") as Node3D if is_inside_tree() else null
    return player.global_position if player != null else fallback


func _on_camera_spotted(camera: SecurityCamera, at: Vector3) -> void:
    if general_alarm:
        local_alert(camera.global_position, config.local_alert_radius_m, at, EnemyBrain.Clue.ALARM)
        return
    local_alert(camera.global_position, config.local_alert_radius_m, at, EnemyBrain.Clue.CAMERA)
    var panel: AlarmPanel = camera_links.get(camera)
    if panel != null and is_instance_valid(panel):
        panel.arm(camera)


func _on_enemy_state_changed(_from: int, to: int, enemy: Enemy) -> void:
    if to != EnemyBrain.State.COMBAT or general_alarm:
        return
    local_alert(enemy.global_position, enemy.archetype.comm_radius_m, enemy.brain.last_known_position,
            EnemyBrain.Clue.ALLY, enemy)
    request_runner(enemy)


func _on_corpse_found(enemy: Enemy, _corpse: Enemy, at: Vector3) -> void:
    corpses_found += 1
    if general_alarm:
        return
    local_alert(enemy.global_position, enemy.archetype.comm_radius_m, at, EnemyBrain.Clue.CORPSE, enemy)
    request_runner(enemy)


func _on_enemy_defeated(enemy: Enemy) -> void:
    if enemy == runner:
        runner = null


func _on_alarm_run_ended(enemy: Enemy, _armed: bool) -> void:
    if enemy == runner:
        runner = null


func _on_panel_triggered(panel: AlarmPanel) -> void:
    if ghost_charges > 0 and not general_alarm:
        ghost_charges -= 1
        ghosted_count += 1
        panel.ghost_cancel()
        runner = null
        alarm_ghosted.emit(panel)
        return
    raise_general_alarm(_player_position(panel.global_position))


func _on_panel_neutralized(panel: AlarmPanel) -> void:
    for camera in linked_cameras(panel):
        camera.disable()

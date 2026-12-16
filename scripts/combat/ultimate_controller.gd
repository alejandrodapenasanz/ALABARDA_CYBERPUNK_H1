class_name UltimateController
extends Node
## H09 · One equipped ultimate (D-009), activated with Q (D-033) at >= 100 energy, independent of HP.
## Activation consumes ALL energy (100..150) and only the DURATION scales with the energy captured
## before consuming it (6 s at 100 → 10 s at 150, linear, provisional). Power never scales.
## - Dead Eye: world clock at 50% (projectiles, hazards, future AI); player/camera/weapons normal;
##   works with any weapon.
## - Aimbot: highlights visible heads and strongly turns the camera toward the closest one inside a
##   cone, respecting occlusion and the D-030 wall guard; it NEVER fires.
## - Overdrive: firearms only get faster attack/recovery playback (cadence still by animation) and
##   more damage; melee gets nothing.
## The timer is real (player) time. Everything is restored on end, on death and on leaving the tree.

signal activated(id: StringName, duration: float, energy_before: float)
signal ended(id: StringName)
signal equipped_changed(id: StringName)
signal aimbot_targets_changed(heads: Array)

const DEAD_EYE := &"dead_eye"
const AIMBOT := &"aimbot"
const OVERDRIVE := &"overdrive"
const ORDER: Array[StringName] = [DEAD_EYE, AIMBOT, OVERDRIVE]
const NAMES := {DEAD_EYE: "DEAD EYE", AIMBOT: "AIMBOT", OVERDRIVE: "OVERDRIVE"}

## APPROVED_RULE initial value (D-009).
@export var dead_eye_world_scale := 0.5
## PROVISIONAL_VALUE / PENDING_PLAYTEST (P-006 parameters).
@export var aimbot_cone_deg := 30.0
@export var aimbot_range_m := 60.0
@export var aimbot_turn_rad_per_s := 10.0
## Provisional: deliberate mouse travel releases the lock; a new head needs closer aim.
@export var aimbot_release_angle_deg := 12.0
@export var aimbot_reacquire_cone_deg := 10.0
@export var overdrive_rate_scale := 1.5
@export var overdrive_damage_scale := 1.5

var equipped: StringName = DEAD_EYE
var active_id: StringName = &""
var time_left := 0.0
var duration := 0.0
var player: PlayerController
var config: EnergyConfig
var visible_heads: Array = []
var locked_head: Hitbox
var _released_head: Hitbox
var _manual_travel := Vector2.ZERO
var _reacquiring := false


## Only actual mouse input counts: automatic tracking never consumes this release threshold.
func manual_look(angular_delta: Vector2) -> void:
    if active_id != AIMBOT or not is_instance_valid(locked_head):
        return
    _manual_travel += angular_delta
    if _manual_travel.length() >= deg_to_rad(aimbot_release_angle_deg):
        _released_head = locked_head
        locked_head = null
        _manual_travel = Vector2.ZERO
        _reacquiring = true


func setup(owner_player: PlayerController, energy_config: EnergyConfig) -> void:
    player = owner_player
    config = energy_config if energy_config != null else EnergyConfig.new()


func is_active() -> bool:
    return active_id != &""


## D-083 · Cone the assist uses right now: narrower after a manual release (reacquisition).
func assist_cone_deg() -> float:
    return aimbot_reacquire_cone_deg if _reacquiring else aimbot_cone_deg


func display_name(id: StringName = equipped) -> String:
    return NAMES.get(id, String(id).to_upper())


func can_activate() -> bool:
    return player != null and not is_active() and not player.is_dead() \
            and player.energy.has_at_least(config.ultimate_activation_min)


func activate() -> bool:
    if not can_activate():
        return false
    var before := player.energy.consume_all()
    duration = config.ultimate_duration(before)
    time_left = duration
    active_id = equipped
    _apply(active_id, true)
    activated.emit(active_id, duration, before)
    return true


## Ends the active ultimate and restores every state it changed. Safe to call when inactive.
func end() -> void:
    if not is_active():
        return
    var finished := active_id
    _apply(finished, false)
    active_id = &""
    time_left = 0.0
    ended.emit(finished)


func set_equipped(id: StringName) -> bool:
    if is_active() or not ORDER.has(id):
        return false
    equipped = id
    equipped_changed.emit(id)
    return true


## Training-arena selector (until H18).
func cycle_equipped() -> bool:
    return set_equipped(ORDER[(ORDER.find(equipped) + 1) % ORDER.size()])


func _physics_process(delta: float) -> void:
    tick(delta)


## Real-time step (not world-scaled). Public so tests can drive it.
func tick(delta: float) -> void:
    if not is_active() or not is_finite(delta) or delta <= 0.0:
        return
    if active_id == AIMBOT:
        _aimbot_step(delta)
    time_left -= delta
    if time_left <= 0.0:
        end()


func _exit_tree() -> void:
    end()


func _apply(id: StringName, enable: bool) -> void:
    match id:
        DEAD_EYE:
            if enable:
                WorldClock.set_scale(dead_eye_world_scale)
            else:
                WorldClock.reset()
        OVERDRIVE:
            player.weapon_slots.set_overdrive(enable, overdrive_rate_scale, overdrive_damage_scale)
        AIMBOT:
            locked_head = null
            _released_head = null
            _manual_travel = Vector2.ZERO
            _reacquiring = false
            if not enable:
                visible_heads = []
                aimbot_targets_changed.emit(visible_heads)


## Visible heads: within range and the camera's view, with a clear line of sight (walls occlude).
func find_visible_heads() -> Array:
    var heads: Array = []
    if player == null:
        return heads
    var camera := player.camera
    var origin := camera.global_position
    var forward := -camera.global_transform.basis.z
    var space := player.get_world_3d().direct_space_state
    for node in player.get_tree().get_nodes_in_group(Hitbox.HEAD_GROUP):
        var head := node as Hitbox
        if head == null or head.collision_layer == 0 or head.health == null or head.health.is_dead():
            continue
        var point := head.aim_point()
        if point.distance_to(origin) > aimbot_range_m or forward.angle_to(point - origin) > deg_to_rad(camera.fov):
            continue
        var excluded: Array[RID] = [player.get_rid()]
        var query := PhysicsRayQueryParameters3D.create(origin, point, PhysicsLayers.WORLD, excluded)
        if space.intersect_ray(query).is_empty():
            heads.append(head)
    return heads


## The visible head closest to the crosshair inside the assist cone, or null.
func pick_target(heads: Array, cone_deg: float = aimbot_cone_deg) -> Hitbox:
    var camera := player.camera
    var forward := -camera.global_transform.basis.z
    var best: Hitbox = null
    var best_angle := deg_to_rad(cone_deg) * 0.5
    for head in heads:
        if head == _released_head:
            continue
        var angle := forward.angle_to(head.aim_point() - camera.global_position)
        if angle <= best_angle:
            best_angle = angle
            best = head
    return best


func _aimbot_step(delta: float) -> void:
    visible_heads = find_visible_heads()
    aimbot_targets_changed.emit(visible_heads)
    if is_instance_valid(_released_head):
        var away := (-player.camera.global_transform.basis.z).angle_to(
                _released_head.aim_point() - player.camera.global_position)
        if away > deg_to_rad(aimbot_cone_deg) * 0.5 or not visible_heads.has(_released_head):
            _released_head = null
    if not is_instance_valid(locked_head) or not visible_heads.has(locked_head):
        locked_head = pick_target(visible_heads, aimbot_reacquire_cone_deg if _reacquiring else aimbot_cone_deg)
        _manual_travel = Vector2.ZERO
    if locked_head == null:
        return
    var camera := player.camera
    var to_target := (locked_head.aim_point() - camera.global_position).normalized()
    var local := camera.global_transform.basis.inverse() * to_target
    var yaw_error := atan2(-local.x, -local.z)
    var pitch_error := atan2(local.y, Vector2(local.x, local.z).length())
    var max_step := aimbot_turn_rad_per_s * delta
    player.assist_turn(clampf(yaw_error, -max_step, max_step), clampf(pitch_error, -max_step, max_step))

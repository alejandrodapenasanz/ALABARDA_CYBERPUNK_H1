class_name UltimateController
extends Node
## H09 · One equipped ultimate (D-009), activated with Q (D-033) at >= 100 energy, independent of HP.
## Activation consumes ALL energy (100..150) and only the DURATION scales with the energy captured
## before consuming it (6 s at 100 → 10 s at 150, linear, provisional). Power never scales.
## - Dead Eye (D-091, supersedes the firearm part of D-009): every living target gets a white outline.
##   With a FIREARM equipped it is mark-and-execute: the world runs at 10 %, the player stands still and
##   only looks; each left click drops a mark (unlimited) where the crosshair is, stuck to what it hit.
##   When the time runs out or Q is pressed again the camera snaps to each mark in order and the weapon
##   fires once per mark in a fast burst (no magazine round spent). Marks on targets that died before
##   their turn are skipped. With melee or unarmed it keeps the classic slowdown: world 50 %, player
##   free (D-009).
## - Aimbot: highlights visible heads and strongly turns the camera toward the closest one inside a
##   cone, respecting occlusion and the D-030 wall guard; it NEVER fires.
## - Overdrive: firearms only get faster attack/recovery playback (cadence still by animation) and
##   more damage; melee gets nothing.
## The timer is real (player) time. Everything is restored on end, on death and on leaving the tree.

signal activated(id: StringName, duration: float, energy_before: float)
signal ended(id: StringName)
signal equipped_changed(id: StringName)
signal aimbot_targets_changed(heads: Array)
## D-091 · Dead Eye mark-and-execute.
signal dead_eye_phase_changed(phase: int)
signal mark_added(mark: Dictionary)
signal mark_fired(mark: Dictionary, result: Dictionary)

enum DeadEyePhase { NONE, SLOW, MARKING, EXECUTING }

const DEAD_EYE := &"dead_eye"
const AIMBOT := &"aimbot"
const OVERDRIVE := &"overdrive"
const ORDER: Array[StringName] = [DEAD_EYE, AIMBOT, OVERDRIVE]
const NAMES := {DEAD_EYE: "DEAD EYE", AIMBOT: "AIMBOT", OVERDRIVE: "OVERDRIVE"}
const OUTLINE_SHADER := preload("res://resources/shaders/dead_eye_outline.gdshader")
const OUTLINE_REFRESH_S := 0.25

## APPROVED_RULE initial value (D-009).
@export var dead_eye_world_scale := 0.5
## D-091 · Creator choice: world at 10 % while marking (and during the burst).
@export var dead_eye_mark_world_scale := 0.1
## PROVISIONAL_VALUE / PENDING_PLAYTEST (D-091 burst feel).
@export var dead_eye_shot_interval_s := 0.12
@export var dead_eye_turn_rad_per_s := 30.0
@export var dead_eye_aim_tolerance_deg := 2.0
@export var dead_eye_max_aim_s := 0.35
@export var dead_eye_mark_range_m := 150.0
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
var dead_eye_phase: int = DeadEyePhase.NONE
## [{point: Vector3, anchor: Node3D, local: Vector3, target: Hitbox, fired: bool, skipped: bool}]
var marks: Array[Dictionary] = []
var shot_index := 0
var _execution_weapon: Weapon
var _since_shot := 0.0
var _aim_time := 0.0
## [{entity: Node, health: HealthComponent, meshes: [[MeshInstance3D, Material previous_overlay]]}]
var _outlined: Array[Dictionary] = []
var _outline_left := 0.0
var _outline_material: ShaderMaterial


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


## D-107 · Set every frame by the contract while a jammer (counter-hacker) is near: no ultimate can start.
var jammed := false


func can_activate() -> bool:
    return player != null and not is_active() and not player.is_dead() and not jammed \
            and player.energy.has_at_least(config.ultimate_activation_min)


## D-091 · True while Dead Eye holds the player still (marking or firing the burst).
func locks_player() -> bool:
    return active_id == DEAD_EYE and (dead_eye_phase == DeadEyePhase.MARKING or dead_eye_phase == DeadEyePhase.EXECUTING)


func is_marking() -> bool:
    return active_id == DEAD_EYE and dead_eye_phase == DeadEyePhase.MARKING


func is_executing() -> bool:
    return active_id == DEAD_EYE and dead_eye_phase == DeadEyePhase.EXECUTING


## D-091 · Left click while marking: a mark where the crosshair points, stuck to whatever it hit so it
## follows a (slowly) moving enemy. Unlimited. Returns false outside the marking phase.
func add_mark() -> bool:
    if not is_marking():
        return false
    var camera := player.camera
    var from := camera.global_position
    var to := from - camera.global_transform.basis.z * dead_eye_mark_range_m
    var excluded: Array[RID] = [player.get_rid(), player.hitbox.get_rid()]
    var query := PhysicsRayQueryParameters3D.create(from, to, Hitscan.MASK, excluded)
    query.collide_with_areas = true
    var hit := player.get_world_3d().direct_space_state.intersect_ray(query)
    var mark := {"point": to, "anchor": null, "local": Vector3.ZERO, "target": null, "fired": false, "skipped": false}
    if not hit.is_empty():
        mark.point = hit.position
        var anchor := hit.collider as Node3D
        if anchor != null:
            mark.anchor = anchor
            mark.local = anchor.global_transform.affine_inverse() * hit.position
        mark.target = hit.collider as Hitbox
    marks.append(mark)
    mark_added.emit(mark)
    return true


## Current world position of a mark: it rides on the node it was placed on while that node exists.
func mark_point(mark: Dictionary) -> Vector3:
    var anchor = mark.get("anchor")
    if anchor != null and is_instance_valid(anchor) and anchor.is_inside_tree():
        return anchor.global_transform * mark.local
    return mark.point


## A mark on a target that died (or vanished) before its turn is skipped; marks on walls always fire.
func mark_is_live(mark: Dictionary) -> bool:
    var target = mark.get("target")
    if target == null:
        return true
    if not is_instance_valid(target) or not target.is_inside_tree():
        return false
    return target.health != null and not target.health.is_dead()


## D-091 · Ends the marking phase (Q again or time out) and starts the burst. No marks = ultimate ends.
func finish_marking() -> bool:
    if not is_marking():
        return false
    time_left = 0.0
    if marks.is_empty():
        end()
        return true
    shot_index = 0
    _aim_time = 0.0
    _since_shot = dead_eye_shot_interval_s
    _set_phase(DeadEyePhase.EXECUTING)
    return true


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
    if active_id == DEAD_EYE:
        _outline_step(delta)
        if dead_eye_phase == DeadEyePhase.EXECUTING:
            _execute_step(delta)
            return  # the burst has no timer: it lasts as long as its marks
    time_left -= delta
    if time_left <= 0.0:
        if is_marking():
            finish_marking()
        else:
            end()


func _exit_tree() -> void:
    end()


func _apply(id: StringName, enable: bool) -> void:
    match id:
        DEAD_EYE:
            if enable:
                marks.clear()
                shot_index = 0
                var weapon := player.weapon
                if weapon != null and weapon.is_firearm():
                    _execution_weapon = weapon
                    weapon.interrupt()  # an interrupted reload adds nothing (D-005); the burst spends no rounds
                    WorldClock.set_scale(dead_eye_mark_world_scale)
                    _set_phase(DeadEyePhase.MARKING)
                else:
                    WorldClock.set_scale(dead_eye_world_scale)
                    _set_phase(DeadEyePhase.SLOW)
                _outline_left = 0.0
                _outline_step(0.0)
            else:
                WorldClock.reset()
                _clear_outlines()
                if is_instance_valid(_execution_weapon) and dead_eye_phase == DeadEyePhase.EXECUTING:
                    _execution_weapon.interrupt()  # back to idle from the last shot pose
                _execution_weapon = null
                marks.clear()
                shot_index = 0
                _set_phase(DeadEyePhase.NONE)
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
    _turn_toward(locked_head.aim_point(), aimbot_turn_rad_per_s * delta)


## Turns the camera toward `point` by at most `max_step` rad per axis (through the player's wall guard).
## Returns the angle left between the view axis and the point afterwards.
func _turn_toward(point: Vector3, max_step: float) -> float:
    var camera := player.camera
    var to_target := (point - camera.global_position).normalized()
    var local := camera.global_transform.basis.inverse() * to_target
    var yaw_error := atan2(-local.x, -local.z)
    var pitch_error := atan2(local.y, Vector2(local.x, local.z).length())
    player.assist_turn(clampf(yaw_error, -max_step, max_step), clampf(pitch_error, -max_step, max_step))
    return (-camera.global_transform.basis.z).angle_to(point - camera.global_position)


func _set_phase(phase: int) -> void:
    if phase == dead_eye_phase:
        return
    dead_eye_phase = phase
    dead_eye_phase_changed.emit(phase)


## D-091 · Burst: aim at the next live mark, fire once per mark at the shot interval, end after the last.
## The shot itself goes straight at the mark (Weapon.ultimate_shot); the camera turn is presentation.
func _execute_step(delta: float) -> void:
    _since_shot += delta
    while shot_index < marks.size() and not mark_is_live(marks[shot_index]):
        marks[shot_index].skipped = true
        shot_index += 1
    if shot_index >= marks.size():
        if _since_shot >= dead_eye_shot_interval_s:
            end()
        return
    if not is_instance_valid(_execution_weapon) or _execution_weapon != player.weapon:
        end()
        return
    var mark := marks[shot_index]
    var point := mark_point(mark)
    var error := _turn_toward(point, dead_eye_turn_rad_per_s * delta)
    _aim_time += delta
    if _since_shot < dead_eye_shot_interval_s:
        return
    if error > deg_to_rad(dead_eye_aim_tolerance_deg) and _aim_time < dead_eye_max_aim_s:
        return
    var result := _execution_weapon.ultimate_shot(point, dead_eye_shot_interval_s)
    mark.fired = true
    mark_fired.emit(mark, result)
    shot_index += 1
    _since_shot = 0.0
    _aim_time = 0.0


## D-091 · White outline on every living target (entity owning a head hitbox), refreshed a few times a
## second: targets that die lose it, new ones get it. Uses material_overlay, so materials stay untouched.
func _outline_step(delta: float) -> void:
    _outline_left -= delta
    if _outline_left > 0.0:
        return
    _outline_left = OUTLINE_REFRESH_S
    for index in range(_outlined.size() - 1, -1, -1):
        var entry := _outlined[index]
        var health = entry.health
        if not is_instance_valid(entry.entity) or not is_instance_valid(health) or health.is_dead():
            _restore_outline(entry)
            _outlined.remove_at(index)
    for target in outline_targets():
        var known := false
        for entry in _outlined:
            if entry.entity == target.entity:
                known = true
                break
        if not known:
            _outlined.append(_apply_outline(target.entity, target.health))


## Living targets: [{entity: Node3D, health: HealthComponent}], one per head hitbox owner, never the player.
func outline_targets() -> Array[Dictionary]:
    var targets: Array[Dictionary] = []
    if player == null or not player.is_inside_tree():
        return targets
    for node in player.get_tree().get_nodes_in_group(Hitbox.HEAD_GROUP):
        var head := node as Hitbox
        if head == null or head.health == null or head.health.is_dead():
            continue
        var entity := head.get_parent() as Node3D
        if entity == null or entity == player:
            continue
        var seen := false
        for target in targets:
            if target.entity == entity:
                seen = true
                break
        if not seen:
            targets.append({"entity": entity, "health": head.health})
    return targets


func is_outlined(entity: Node) -> bool:
    for entry in _outlined:
        if entry.entity == entity:
            return true
    return false


func _apply_outline(entity: Node, health: HealthComponent) -> Dictionary:
    if _outline_material == null:
        _outline_material = ShaderMaterial.new()
        _outline_material.shader = OUTLINE_SHADER
    var entry := {"entity": entity, "health": health, "meshes": []}
    for mesh in _outline_meshes(entity):
        entry.meshes.append([mesh, mesh.material_overlay])
        mesh.material_overlay = _outline_material
    return entry


## Solid visible meshes of the entity; transparent ones (attack telegraphs) are left alone.
func _outline_meshes(node: Node) -> Array[MeshInstance3D]:
    var found: Array[MeshInstance3D] = []
    for child in node.get_children():
        var mesh := child as MeshInstance3D
        if mesh != null and mesh.mesh != null:
            var base := mesh.material_override as BaseMaterial3D
            if base == null or base.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
                found.append(mesh)
        found.append_array(_outline_meshes(child))
    return found


func _restore_outline(entry: Dictionary) -> void:
    for pair in entry.meshes:
        if is_instance_valid(pair[0]) and pair[0].material_overlay == _outline_material:
            pair[0].material_overlay = pair[1]


func _clear_outlines() -> void:
    for entry in _outlined:
        _restore_outline(entry)
    _outlined.clear()

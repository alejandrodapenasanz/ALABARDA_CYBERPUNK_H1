class_name YakuzaBoss
extends CharacterBody3D
## B6 · H20 · Boss of the Yakuza contract (floor 3 arena). Two phases with deterministic pattern cycles
## (BossConfig): phase 1 alternates a shuriken fan and an aimed burst; at `phase_2_threshold` of its health it
## changes ONCE to phase 2 (invulnerable transition, faster/wider patterns and telegraphed dashes).
## Every attack is telegraphed: red lines show each shuriken direction (aim freezes before release, so it can
## be dodged), a red ground disc marks a dash destination, the visor glows before a close slash.
## Shurikens are DamageProjectiles (no tunnelling through pillars/walls, Dead Eye via WorldClock).
## Death is single: `defeated` once, all its shurikens removed, no more attacks. The kill is credited like any
## enemy kill (+15 energy once per life, H08); rewards are paid by the contract, never here.
## No state is saved: a retry reloads the scene and builds a fresh boss.

signal activated
signal phase_changed(phase: int)
signal attack_telegraphed(pattern: String)
signal shuriken_thrown(shuriken: Shuriken)
signal defeated(boss: YakuzaBoss)

enum State { INACTIVE, INTRO, RECOVER, WINDUP, THROWING, DASH, SLASH, TRANSITION, DEAD }

const DEFAULT_CONFIG := preload("res://resources/enemies/yakuza_boss.tres")
const GRAVITY := 22.0
const HEIGHT := 2.1
const RADIUS := 0.45
const TELEGRAPH_LENGTH := 12.0
const DASH_MAX_S := 1.5
const NAMES := ["INACTIVE", "INTRO", "RECOVERY", "WINDUP", "THROW", "LEAP", "SLASH", "PHASE CHANGE", "DOWN"]

@export var config: BossConfig
@export var auto_process := true
## Arena points (world) the boss moves between; set by the contract.
var anchors: Array[Vector3] = []
var target: Node3D
var state: int = State.INACTIVE
var phase := 1
var state_left := 0.0
var pattern := ""
var pattern_index := 0
var thrown_in_pattern := 0
var aim_point := Vector3.ZERO
var dash_target := Vector3.ZERO
var anchor_index := 0
var health: HealthComponent
var body_hitbox: Hitbox
var head_hitbox: Hitbox
var phase_change_count := 0
var history: Array[String] = []
var ragdoll: EnemyRagdoll
var _telegraph_root: Node3D
var _lines: Array[MeshInstance3D] = []
var _disc: MeshInstance3D
var _visor_mat: StandardMaterial3D
var _body_mat: StandardMaterial3D
var _label: Label3D
var _defeated_emitted := false


func _ready() -> void:
    if config == null:
        config = DEFAULT_CONFIG
    collision_layer = PhysicsLayers.ENEMY
    collision_mask = PhysicsLayers.WORLD | PhysicsLayers.PLAYER
    var capsule := CapsuleShape3D.new()
    capsule.radius = RADIUS
    capsule.height = HEIGHT
    var collider := CollisionShape3D.new()
    collider.shape = capsule
    collider.position = Vector3(0, HEIGHT * 0.5, 0)
    add_child(collider)
    health = HealthComponent.new()
    health.name = "HealthComponent"
    health.max_health = config.max_health
    health.auto_regen_enabled = false
    health.auto_process = false
    # Not invulnerable while waiting: a hit (e.g. from the antechamber) counts and starts the fight.
    add_child(health)
    var body_shape := BoxShape3D.new()
    body_shape.size = Vector3(RADIUS * 2.0 + 0.15, HEIGHT * 0.72, RADIUS * 2.0)
    body_hitbox = _hitbox("BodyHitbox", DamageInfo.ZONE_BODY, 1.0, body_shape, Vector3(0, HEIGHT * 0.42, 0))
    var head_shape := BoxShape3D.new()
    head_shape.size = Vector3(0.38, 0.38, 0.38)
    head_hitbox = _hitbox("HeadHitbox", DamageInfo.ZONE_HEAD, Hitbox.HEAD_MULTIPLIER_PROVISIONAL, head_shape,
            Vector3(0, HEIGHT - 0.2, 0))
    health.damaged.connect(_on_damaged)
    health.died.connect(_on_died)
    _build_visual()


func _physics_process(delta: float) -> void:
    if auto_process:
        step(delta)


func state_name() -> String:
    return NAMES[state]


func is_dead() -> bool:
    return state == State.DEAD


func is_active() -> bool:
    return state != State.INACTIVE and state != State.DEAD


## Starts the fight (player entered the arena or hit the boss). Only once.
func activate(new_target: Node3D = null) -> bool:
    if state != State.INACTIVE:
        return false
    if new_target != null:
        target = new_target
    _enter(State.INTRO, config.intro_s)
    activated.emit()
    return true


## One AI step of real time (scaled by the world clock: Dead Eye slows the boss). Public for tests.
func step(delta: float) -> void:
    if state == State.INACTIVE or state == State.DEAD or not is_finite(delta) or delta <= 0.0:
        return
    var dt := WorldClock.world_delta(delta)
    state_left -= dt
    match state:
        State.INTRO, State.TRANSITION:
            _face(dt)
            if state_left <= 0.0:
                if state == State.TRANSITION:
                    health.invulnerable = false
                _enter(State.RECOVER, _recovery_s())
        State.RECOVER:
            _move_to(anchors[anchor_index] if not anchors.is_empty() else global_position, _move_speed(), dt)
            _face(dt)
            if state_left <= 0.0:
                _choose_next()
        State.WINDUP:
            if state_left > config.aim_freeze_s:
                aim_point = _target_chest()
            _face(dt)
            _update_telegraph()
            if state_left <= 0.0:
                _set_telegraph(false)
                thrown_in_pattern = 0
                _enter(State.THROWING, 0.0)
        State.THROWING:
            if state_left <= 0.0:
                _throw_next()
        State.DASH:
            if state_left > 0.0 and pattern == "dash_windup":
                _face(dt)
            else:
                pattern = "dash"
                _set_telegraph(false)
                var arrived := _move_to(dash_target, config.dash_speed_mps, dt)
                if arrived or state_left < -DASH_MAX_S:
                    _enter(State.RECOVER, _recovery_s() * 0.5)
        State.SLASH:
            _face(dt)
            if state_left <= 0.0:
                _slash()
                _visor(false)
                _enter(State.RECOVER, _recovery_s())
    _apply_gravity(dt)


func current_patterns() -> Array[String]:
    return config.phase_1_patterns if phase == 1 else config.phase_2_patterns


func _choose_next() -> void:
    if _target_alive() and _flat(target.global_position - global_position).length() <= config.slash_range_m:
        pattern = "slash"
        history.append("slash")
        _visor(true)
        attack_telegraphed.emit("slash")
        _enter(State.SLASH, config.slash_windup_s)
        return
    var cycle := current_patterns()
    pattern = cycle[pattern_index % cycle.size()]
    pattern_index += 1
    history.append(pattern)
    attack_telegraphed.emit(pattern)
    if pattern == "dash":
        dash_target = _farthest_anchor()
        pattern = "dash_windup"
        _show_disc(dash_target)
        _enter(State.DASH, config.dash_windup_s)
        return
    aim_point = _target_chest()
    _set_telegraph(true)
    _enter(State.WINDUP, config.windup_s if phase == 1 else config.phase_2_windup_s)


func _throw_next() -> void:
    if pattern == "fan":
        for direction in fan_directions():
            _launch(direction)
        _enter(State.RECOVER, _recovery_s())
        _next_anchor()
        return
    # burst: one shuriken per interval, each re-aimed at the player
    _launch((_target_chest() - _muzzle()).normalized())
    thrown_in_pattern += 1
    var count := config.burst_count if phase == 1 else config.phase_2_burst_count
    if thrown_in_pattern >= count:
        _enter(State.RECOVER, _recovery_s())
        _next_anchor()
    else:
        state_left = config.burst_interval_s if phase == 1 else config.phase_2_burst_interval_s


## Directions of the current fan, centred on the frozen aim point (also the telegraph lines).
func fan_directions() -> Array[Vector3]:
    var count := config.fan_count if phase == 1 else config.phase_2_fan_count
    var spread := deg_to_rad(config.fan_spread_deg if phase == 1 else config.phase_2_fan_spread_deg)
    var center := aim_point - _muzzle()
    if center.length_squared() < 0.0001:
        center = -global_transform.basis.z
    center = center.normalized()
    var result: Array[Vector3] = []
    for i in range(count):
        var t := 0.0 if count == 1 else (float(i) / float(count - 1)) - 0.5
        result.append(center.rotated(Vector3.UP, t * spread).normalized())
    return result


func _launch(direction: Vector3) -> void:
    var shot := Shuriken.new()
    shot.speed_mps = config.shuriken_speed_mps if phase == 1 else config.phase_2_shuriken_speed_mps
    shot.lifetime_s = 2.5
    get_parent().add_child(shot)
    var own: Array[RID] = [get_rid(), body_hitbox.get_rid(), head_hitbox.get_rid()]
    shot.launch(_muzzle(), direction, DamageInfo.create(config.shuriken_damage, DamageInfo.PROJECTILE, self), own)
    shuriken_thrown.emit(shot)


func _slash() -> void:
    if not _target_alive():
        return
    var offset := _flat(target.global_position - global_position)
    var facing := _flat(-global_transform.basis.z)
    if offset.length() > config.slash_range_m + 0.35 or rad_to_deg(facing.angle_to(offset)) > config.slash_cone_deg * 0.5:
        return
    var hitbox: Hitbox = target.get(&"hitbox") as Hitbox
    if hitbox != null:
        hitbox.receive_hit(DamageInfo.create(config.slash_damage, DamageInfo.MELEE, self), target.global_position)


func _on_damaged(info: DamageInfo, applied: float) -> void:
    EnemyBlood.hit(self, info, applied)
    if state == State.INACTIVE:
        activate(target)
    if phase == 1 and not health.is_dead() and health.health <= health.max_health * config.phase_2_threshold:
        _start_phase_2()


func _start_phase_2() -> void:
    phase = 2
    phase_change_count += 1
    pattern_index = 0
    _set_telegraph(false)
    _show_disc_off()
    _visor(true)
    health.invulnerable = true
    _body_mat.albedo_color = Color("5a1418")
    _label.text = "%s · PHASE 2" % config.display_name
    _enter(State.TRANSITION, config.phase_transition_s)
    phase_changed.emit(2)


func _on_died() -> void:
    EnemyBlood.died(self)
    var momentum := velocity * WorldClock.scale
    _enter(State.DEAD, 0.0)
    _set_telegraph(false)
    _show_disc_off()
    collision_layer = 0
    collision_mask = 0
    body_hitbox.collision_layer = 0
    head_hitbox.collision_layer = 0
    velocity = Vector3.ZERO
    clear_shurikens()
    _start_ragdoll.call_deferred(momentum)
    _label.text = "%s · DEFEATED" % config.display_name
    if not _defeated_emitted:
        _defeated_emitted = true
        defeated.emit(self)


func _start_ragdoll(momentum: Vector3) -> void:
    if not is_inside_tree() or ragdoll != null:
        return
    ragdoll = EnemyRagdoll.new()
    add_child(ragdoll)
    ragdoll.from_greybox(_visual_root(), HEIGHT, RADIUS)
    ragdoll.start(health.last_damage, momentum, -global_basis.z)


## Removes every shuriken still flying in this scene (victory, death of the boss).
func clear_shurikens() -> void:
    if not is_inside_tree():
        return
    for shot in get_tree().get_nodes_in_group(Shuriken.GROUP):
        if is_instance_valid(shot) and not shot.finished:
            shot.finished = true
            shot.queue_free()


# --- Movement and helpers -----------------------------------------------------------------------

func _enter(next: int, seconds: float) -> void:
    state = next
    state_left = seconds


func _recovery_s() -> float:
    return config.recovery_s if phase == 1 else config.phase_2_recovery_s


func _move_speed() -> float:
    return config.move_speed_mps if phase == 1 else config.phase_2_move_speed_mps


## Moves on the floor toward `point`. Returns true when there.
func _move_to(point: Vector3, speed: float, dt: float) -> bool:
    var offset := _flat(point - global_position)
    if offset.length() < 0.4:
        velocity.x = 0.0
        velocity.z = 0.0
        return true
    var step_velocity := offset.normalized() * minf(speed, offset.length() / maxf(dt, 0.0001))
    velocity.x = step_velocity.x
    velocity.z = step_velocity.z
    return false


func _apply_gravity(dt: float) -> void:
    if not is_on_floor():
        velocity.y -= GRAVITY * dt
    else:
        velocity.y = 0.0
    # move_and_slide integrates with the physics delta; scale velocity so Dead Eye slows the movement too
    var scale := WorldClock.world_delta(1.0)
    var saved := velocity
    velocity = Vector3(velocity.x * scale, velocity.y, velocity.z * scale)
    move_and_slide()
    velocity = Vector3(saved.x, velocity.y, saved.z)


func _face(dt: float) -> void:
    var look := aim_point if state == State.WINDUP else (target.global_position if _target_alive() else global_position)
    var flat := _flat(look - global_position)
    if flat.length_squared() < 0.0001:
        return
    var wanted := atan2(-flat.x, -flat.z)
    rotation.y = lerp_angle(rotation.y, wanted, clampf(dt * 10.0, 0.0, 1.0))


func _next_anchor() -> void:
    if anchors.size() > 1:
        anchor_index = (anchor_index + 1) % anchors.size()


func _farthest_anchor() -> Vector3:
    if anchors.is_empty() or not _target_alive():
        return global_position
    var best := anchors[0]
    for point in anchors:
        if point.distance_to(target.global_position) > best.distance_to(target.global_position):
            best = point
    return best


func _target_alive() -> bool:
    return target != null and is_instance_valid(target) and not (target.has_method(&"is_dead") and target.is_dead())


func _target_chest() -> Vector3:
    return target.global_position + Vector3(0, 0.3, 0) if _target_alive() else global_position - global_transform.basis.z


func _muzzle() -> Vector3:
    return global_position + Vector3(0, HEIGHT * 0.7, 0) + _flat(-global_transform.basis.z).normalized() * 0.7


func _flat(v: Vector3) -> Vector3:
    return Vector3(v.x, 0.0, v.z)


func _hitbox(node_name: String, zone: StringName, mult: float, shape: Shape3D, offset: Vector3) -> Hitbox:
    var box := Hitbox.new()
    box.name = node_name
    box.zone = zone
    box.multiplier = mult
    box.health = health
    var collider := CollisionShape3D.new()
    collider.shape = shape
    collider.position = offset
    box.add_child(collider)
    add_child(box)
    return box


# --- Greybox visuals and telegraphs ---------------------------------------------------------------

func _visual_root() -> Node3D:
    return get_node_or_null("Visual") as Node3D


func _build_visual() -> void:
    var root := Node3D.new()
    root.name = "Visual"
    add_child(root)
    _body_mat = _material(Color("1c1c22"))
    var trim := _material(Color("6a1f22"))
    _visor_mat = _material(Color("ff5a4a"), true)
    _box(root, Vector3(0.9, 1.1, 0.5), Vector3(0, 1.25, 0), _body_mat)  # long coat
    _box(root, Vector3(0.75, 0.8, 0.45), Vector3(0, 0.4, 0), _body_mat)
    _box(root, Vector3(1.2, 0.18, 0.55), Vector3(0, 1.78, 0), trim)  # shoulders
    _box(root, Vector3(0.36, 0.36, 0.36), Vector3(0, HEIGHT - 0.2, 0), _material(Color("b89a80")))
    _box(root, Vector3(0.34, 0.07, 0.05), Vector3(0, HEIGHT - 0.17, -0.19), _visor_mat)
    _box(root, Vector3(0.08, 0.08, 1.2), Vector3(0.5, 0.9, 0.0), trim).rotation.x = 0.4  # sheathed blade
    _label = Label3D.new()
    _label.text = config.display_name
    _label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    _label.position = Vector3(0, HEIGHT + 0.45, 0)
    _label.font_size = 40
    _label.outline_size = 8
    _label.modulate = Color("ff8a6a")
    add_child(_label)
    _telegraph_root = Node3D.new()
    _telegraph_root.name = "Telegraph"
    _telegraph_root.top_level = true
    add_child(_telegraph_root)
    var line_mat := _material(Color("ff3030"), true)
    line_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    line_mat.albedo_color.a = 0.55
    for i in range(maxi(config.fan_count, config.phase_2_fan_count)):
        var line := MeshInstance3D.new()
        var mesh := BoxMesh.new()
        mesh.size = Vector3(0.04, 0.04, TELEGRAPH_LENGTH)
        line.mesh = mesh
        line.material_override = line_mat
        line.visible = false
        _telegraph_root.add_child(line)
        _lines.append(line)
    _disc = MeshInstance3D.new()
    var disc := CylinderMesh.new()
    disc.top_radius = 1.2
    disc.bottom_radius = 1.2
    disc.height = 0.04
    _disc.mesh = disc
    _disc.material_override = line_mat
    _disc.visible = false
    _telegraph_root.add_child(_disc)


func telegraph_visible() -> bool:
    for line in _lines:
        if line.visible:
            return true
    return _disc.visible or _visor_mat.emission_energy_multiplier > 2.0


func _set_telegraph(on: bool) -> void:
    for line in _lines:
        line.visible = false
    if on:
        _update_telegraph()


func _update_telegraph() -> void:
    var directions: Array[Vector3] = []
    if pattern == "fan":
        directions = fan_directions()
    else:
        directions.append((aim_point - _muzzle()).normalized())
    var origin := _muzzle()
    for i in range(_lines.size()):
        var line := _lines[i]
        line.visible = i < directions.size()
        if line.visible and directions[i].length_squared() > 0.0001:
            var center := origin + directions[i] * TELEGRAPH_LENGTH * 0.5
            line.global_transform = Transform3D(Basis.looking_at(directions[i], Vector3.UP), center)


func _show_disc(point: Vector3) -> void:
    _disc.visible = true
    _disc.global_position = Vector3(point.x, point.y + 0.03, point.z)


func _show_disc_off() -> void:
    if _disc != null:
        _disc.visible = false


func _visor(on: bool) -> void:
    _visor_mat.emission_energy_multiplier = 4.0 if on else 1.4


func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
    var mesh_instance := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh_instance.mesh = box
    mesh_instance.material_override = mat
    mesh_instance.position = pos
    parent.add_child(mesh_instance)
    return mesh_instance


func _material(color: Color, glow: bool = false) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.8
    if glow:
        mat.emission_enabled = true
        mat.emission = color
        mat.emission_energy_multiplier = 1.4
    return mat

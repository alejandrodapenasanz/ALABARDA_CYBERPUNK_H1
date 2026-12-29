class_name Enemy
extends CharacterBody3D
## H10 · Shared enemy: one script for the three archetypes (squishy, tirador, tanque), configured by
## an EnemyArchetype Resource. Everyone patrols (D-002). The deterministic EnemyBrain decides the state;
## this node perceives (vision with occlusion), moves on the Godot navigation map
## (NavigationServer3D path queries, no route → reported, never walks through walls) and attacks with
## a visible telegraph (wind-up) so dodging/dashing is rewarded.
##
## Combat contract (B1/B2): body + head Hitboxes on layer 4 forward to one HealthComponent; heads join
## the Aimbot group; the tank's armor pool absorbs damage and its plates disappear when it breaks.
## A death credited to the player goes through HealthComponent.killed → PlayerController.register_kill
## (+15 once per life, no archetype bonus, no HP). Every timer and speed uses WorldClock (Dead Eye).
## Greybox primitives only: no external asset. Values are PROVISIONAL (EnemyArchetype).

signal state_changed(from: int, to: int)
signal attack_telegraphed(enemy: Enemy)
signal attacked(enemy: Enemy, hit: bool)
signal route_failed(enemy: Enemy)
signal defeated(enemy: Enemy)
## H11 · A noise passed the hearing check (radius × hearing × wall attenuation).
signal heard(enemy: Enemy, origin: Vector3, kind: StringName)
## H12 · This enemy saw an undiscovered corpse (each corpse is discovered once).
signal corpse_found(enemy: Enemy, corpse: Enemy, at: Vector3)
## H12 · A run to an alarm panel ended: `armed` true when it reached and armed the panel.
signal alarm_run_ended(enemy: Enemy, armed: bool)

enum AttackPhase { IDLE, WINDUP, COOLDOWN }
enum Route { OK, PENDING, FAILED }

const GROUP := &"enemies"
const CORPSE_GROUP := &"corpses"
const STEALTH_DEFAULT := preload("res://resources/ai/stealth_default.tres")
const SECURITY_DEFAULT := preload("res://resources/ai/security_default.tres")
const GRAVITY := 22.0
const ARRIVE_DISTANCE := 0.6
const PATH_POINT_DISTANCE := 0.35
const ROUTE_TOLERANCE := 0.8
const REPATH_S := 0.5
const STUCK_S := 1.5
const NAV_PENDING_S := 2.0
const ATTACK_FACING_DEG := 30.0
const VISOR_COLORS := {
    EnemyBrain.State.PATROL: Color("39d6e8"), EnemyBrain.State.RETURN: Color("39d6e8"),
    EnemyBrain.State.SUSPICIOUS: Color("ffc23d"), EnemyBrain.State.INVESTIGATE: Color("ffc23d"),
    EnemyBrain.State.SEARCH: Color("ffc23d"), EnemyBrain.State.COMBAT: Color("ff3b3b"),
    EnemyBrain.State.DEAD: Color("2a2f36"),
}

@export var archetype: EnemyArchetype
## World positions visited in a loop. Empty = guard its spawn point.
@export var patrol_points: Array[Vector3] = []
## When false the owner/test drives the AI with step(delta) (deterministic integration tests).
@export var auto_process := true
## H11 · Noise rules shared with the player (wall attenuation).
@export var stealth: StealthConfig
## H12 · Corpse detection range/interval (shared security tunables).
@export var security_config: SecurityConfig

var brain: EnemyBrain
var health: HealthComponent
var body_hitbox: Hitbox
var head_hitbox: Hitbox
var attack_phase: int = AttackPhase.IDLE
var attack_left := 0.0
var aim_point := Vector3.ZERO
var home_position := Vector3.ZERO
var route_failed_flag := false
var current_goal := Vector3.ZERO
var has_goal := false
var visual: Node3D
var armor_parts: Array[MeshInstance3D] = []
var telegraph: MeshInstance3D
var indicator: Label3D
## Last projectile fired by a tirador (tests/inspection).
var last_projectile: DamageProjectile
## H12 · Panel this enemy is running to (raise the alarm), or null.
var alarm_target: AlarmPanel = null
## H12 · As a corpse: already found by some enemy (found once).
var discovered := false
## D-105: created on death; owns physical bodies through the enemy's visual skeleton.
var ragdoll: EnemyRagdoll

var _player: PlayerController
var _path := PackedVector3Array()
var _path_index := 0
var _path_goal := Vector3.INF
var _repath_left := 0.0
var _patrol_index := 0
var _wait_left := 0.0
var _stuck_left := STUCK_S
var _nav_pending_left := NAV_PENDING_S
var _home_set := false
var _visor_material: StandardMaterial3D
var _body_material: StandardMaterial3D
var _telegraph_material: StandardMaterial3D
var _corpse_check_left := 0.0
## D-090 · Vision range used on the last perception tick (base range × steam factor).
var sight_range := 0.0


func _ready() -> void:
    if archetype == null:
        archetype = EnemyArchetype.new()
    elif not archetype.validation_errors().is_empty():
        push_warning("Enemy: invalid archetype %s: %s" % [archetype.id, ", ".join(archetype.validation_errors())])
    add_to_group(GROUP)
    add_to_group(NoiseEvents.LISTENER_GROUP)
    if stealth == null:
        stealth = STEALTH_DEFAULT
    if security_config == null:
        security_config = SECURITY_DEFAULT
    collision_layer = PhysicsLayers.ENEMY
    collision_mask = PhysicsLayers.WORLD | PhysicsLayers.PLAYER | PhysicsLayers.ENEMY
    floor_snap_length = 0.3
    var capsule := CapsuleShape3D.new()
    capsule.radius = archetype.body_radius_m
    capsule.height = archetype.body_height_m
    _add_collider(self, capsule, Vector3(0, archetype.body_height_m * 0.5, 0))
    health = HealthComponent.new()
    health.name = "HealthComponent"
    health.max_health = archetype.max_health
    health.armor = archetype.armor
    health.auto_regen_enabled = false
    health.auto_process = false
    add_child(health)
    var h := archetype.body_height_m
    var body_shape := BoxShape3D.new()
    body_shape.size = Vector3(archetype.body_radius_m * 2.0 + 0.1, h * 0.75, archetype.body_radius_m * 2.0)
    body_hitbox = _add_hitbox("BodyHitbox", DamageInfo.ZONE_BODY, 1.0, body_shape, Vector3(0, h * 0.42, 0))
    var head_shape := BoxShape3D.new()
    head_shape.size = Vector3(0.36, 0.36, 0.36)
    head_hitbox = _add_hitbox("HeadHitbox", DamageInfo.ZONE_HEAD, Hitbox.HEAD_MULTIPLIER_PROVISIONAL,
            head_shape, Vector3(0, h - 0.18, 0))
    brain = EnemyBrain.new(archetype)
    brain.state_changed.connect(_on_brain_state_changed)
    health.damaged.connect(_on_damaged)
    health.died.connect(_on_died)
    health.armor_broken.connect(_on_armor_broken)
    _build_visual()
    _refresh_look()


func _physics_process(delta: float) -> void:
    if auto_process:
        step(delta)


## One AI step of real time (the world clock scales it). Public for deterministic tests.
func step(delta: float) -> void:
    if health == null or health.is_dead() or not is_finite(delta) or delta <= 0.0:
        return
    if not _home_set:
        _home_set = true
        home_position = global_position
    var dt := WorldClock.world_delta(delta)
    _perceive(dt)
    _look_for_corpses(dt)
    _update_attack(dt)
    _update_movement(dt)
    _refresh_look()


func state() -> int:
    return brain.state


func is_dead() -> bool:
    return health.is_dead()


func eye_position() -> Vector3:
    return global_position + Vector3(0, archetype.body_height_m * 0.9, 0)


func forward() -> Vector3:
    var f := -global_transform.basis.z
    f.y = 0.0
    return f.normalized() if f.length_squared() > 0.0001 else Vector3.FORWARD


func target_player() -> PlayerController:
    if _player == null or not is_instance_valid(_player):
        _player = get_tree().get_first_node_in_group(&"player") as PlayerController if is_inside_tree() else null
    return _player


## Excluded from our own rays/projectiles: body and both hitboxes.
func own_rids() -> Array[RID]:
    var rids: Array[RID] = [get_rid(), body_hitbox.get_rid(), head_hitbox.get_rid()]
    return rids


func _perceive(dt: float) -> void:
    var player := target_player()
    sight_range = archetype.vision_range_m
    if player != null:
        # D-090 · bath steam shortens the sight of a guard standing in it or looking into it
        sight_range *= SteamZone.vision_factor_between(get_tree(), eye_position(), player.global_position)
    var point: Variant = EnemyPerception.visible_player_point(get_world_3d().direct_space_state, eye_position(),
            forward(), player, archetype.vision_fov_deg, sight_range)
    # D-107 · a holstered player in a public area (casino, club) passes for a customer until a fight starts
    if point != null and brain.state != EnemyBrain.State.COMBAT and PublicZone.blends_in(get_tree(), player):
        point = null
    if point == null:
        brain.tick(dt, false)
        return
    brain.tick(dt, true, player.global_position, eye_position().distance_to(point))


# --- Movement -------------------------------------------------------------------------------------

func _update_movement(dt: float) -> void:
    var face: Variant = null
    var speed := _alarm_run_speed()
    if speed < 0.0:
        speed = 0.0
        match brain.state:
            EnemyBrain.State.PATROL:
                speed = _patrol_goal(dt)
            EnemyBrain.State.SUSPICIOUS:
                _set_goal(global_position, false)
                face = brain.last_known_position
            EnemyBrain.State.COMBAT:
                speed = _combat_goal()
                face = _player.global_position if brain.sees_player and _player != null else null
            EnemyBrain.State.RETURN:
                _set_goal(_nearest_patrol_point(), true)
                speed = archetype.walk_speed_mps
            _:
                speed = _extra_state_goal()
                if brain.sees_player and _player != null:
                    face = _player.global_position
                elif brain.state == EnemyBrain.State.INVESTIGATE and brain.looking:
                    rotation.y += archetype.turn_rad_per_s * 0.35 * dt  # slow scan around the clue
    var moving := has_goal and speed > 0.0 and _follow_path(dt)
    var planar := Vector3.ZERO
    if moving:
        var next := _path[_path_index]
        planar = Vector3(next.x - global_position.x, 0.0, next.z - global_position.z).normalized() * speed
        if face == null:
            face = global_position + planar
    if face != null:
        _turn_toward(face, dt)
    velocity.x = planar.x * WorldClock.scale
    velocity.z = planar.z * WorldClock.scale
    if not is_on_floor():
        velocity.y -= GRAVITY * dt
    else:
        velocity.y = minf(velocity.y, 0.0)
    var before := global_position
    move_and_slide()
    _check_stuck(moving, before, dt)


## H11 · INVESTIGATE walks to the clue and then looks around; SEARCH walks the search pattern.
func _extra_state_goal() -> float:
    match brain.state:
        EnemyBrain.State.INVESTIGATE:
            if brain.looking:
                _set_goal(global_position, false)
                return 0.0
            _set_goal(brain.investigate_target, true)
            return minf(archetype.walk_speed_mps * 1.4, archetype.run_speed_mps)
        EnemyBrain.State.SEARCH:
            _set_goal(brain.search_point(), true)
            return minf(archetype.walk_speed_mps * 1.6, archetype.run_speed_mps)
    _set_goal(global_position, false)
    return 0.0


## H11 · Listener contract (NoiseEvents): radius scaled by hearing, attenuated by walls in between.
func hear_noise(origin: Vector3, radius_m: float, kind: StringName, source: Node = null) -> bool:
    if health == null or health.is_dead() or source == self or not origin.is_finite():
        return false
    var ears := eye_position()
    var distance := ears.distance_to(origin)
    if distance > NoiseEvents.effective_radius(radius_m, archetype.hearing_multiplier, false, 1.0):
        return false
    var occluded := not EnemyPerception.has_line_of_sight(get_world_3d().direct_space_state, ears, origin)
    if not NoiseEvents.can_hear(distance, radius_m, archetype.hearing_multiplier, occluded, stealth.wall_attenuation):
        return false
    brain.hear(origin)
    heard.emit(self, origin, kind)
    return true


# --- H12 · Corpses and alarm runs -------------------------------------------------------------------

## Every `corpse_check_interval_s` a non-fighting enemy looks for undiscovered corpses in its view
## cone (range capped by `corpse_detect_range_m`, WORLD occlusion). Found once: CORPSE clue.
func _look_for_corpses(dt: float) -> void:
    if brain.state == EnemyBrain.State.COMBAT or brain.is_dead():
        return
    _corpse_check_left -= dt
    if _corpse_check_left > 0.0:
        return
    _corpse_check_left = security_config.corpse_check_interval_s
    var space := get_world_3d().direct_space_state
    var range_m := minf(archetype.vision_range_m, security_config.corpse_detect_range_m)
    for node in get_tree().get_nodes_in_group(CORPSE_GROUP):
        var corpse := node as Enemy
        if corpse == null or corpse == self or corpse.discovered:
            continue
        var point := corpse.corpse_position()
        if EnemyPerception.can_see(space, eye_position(), forward(), point, archetype.vision_fov_deg, range_m):
            corpse.discovered = true
            brain.notify(point, EnemyBrain.Clue.CORPSE)
            corpse_found.emit(self, corpse, point)
            return


## Sent by the SecurityNetwork: run to `panel` and arm it (no attacks while running).
func start_alarm_run(panel: AlarmPanel) -> void:
    if panel == null or health.is_dead():
        return
    alarm_target = panel
    _cancel_attack()
    _path_goal = Vector3.INF


func cancel_alarm_run() -> void:
    if alarm_target != null:
        _end_alarm_run(false)


func is_running_to_alarm() -> bool:
    return alarm_target != null


## Movement while running to a panel; -1 when not running (normal state movement).
func _alarm_run_speed() -> float:
    if alarm_target == null:
        return -1.0
    if not is_instance_valid(alarm_target) or alarm_target.state != AlarmPanel.State.IDLE:
        _end_alarm_run(false)
        return -1.0
    var goal := alarm_target.approach_point()
    if _flat_distance(goal) <= AlarmPanel.REACH_M:
        _set_goal(global_position, false)
        _end_alarm_run(alarm_target.arm(self))
        return 0.0
    _set_goal(goal, true)
    return archetype.run_speed_mps


func _end_alarm_run(armed: bool) -> void:
    alarm_target = null
    _path_goal = Vector3.INF
    alarm_run_ended.emit(self, armed)


func _patrol_goal(dt: float) -> float:
    if patrol_points.is_empty():
        _set_goal(home_position, true)
        return archetype.walk_speed_mps if _flat_distance(home_position) > ARRIVE_DISTANCE else 0.0
    if _wait_left > 0.0:
        _wait_left -= dt
        return 0.0
    _set_goal(patrol_points[_patrol_index % patrol_points.size()], true)
    return archetype.walk_speed_mps


func _combat_goal() -> float:
    if attack_phase == AttackPhase.WINDUP:
        _set_goal(global_position, false)
        return 0.0
    var player := _player
    if brain.sees_player and player != null:
        var distance := _flat_distance(player.global_position)
        var stop := archetype.attack_range_m * 0.75
        if archetype.attack == EnemyArchetype.Attack.PROJECTILE:
            stop = maxf(archetype.preferred_distance_m, 1.5)
        if distance <= stop:
            _set_goal(global_position, false)
            return 0.0
        _set_goal(player.global_position, true)
        return archetype.run_speed_mps
    _set_goal(brain.last_known_position, true)
    return archetype.run_speed_mps


func _nearest_patrol_point() -> Vector3:
    if patrol_points.is_empty():
        return home_position
    var best := 0
    for i in range(patrol_points.size()):
        if _flat_distance(patrol_points[i]) < _flat_distance(patrol_points[best]):
            best = i
    _patrol_index = best
    return patrol_points[best]


func _set_goal(goal: Vector3, active: bool) -> void:
    if not active:
        has_goal = false
        return
    if not has_goal or goal.distance_to(current_goal) > 0.01:
        current_goal = goal
        has_goal = true
        route_failed_flag = false


## Advances along the navigation path. Returns true while there is a next point to walk to.
func _follow_path(dt: float) -> bool:
    _repath_left -= dt
    if _path_goal == Vector3.INF or current_goal.distance_to(_path_goal) > 0.5 or _repath_left <= 0.0:
        var result := _repath()
        if result == Route.PENDING:
            _nav_pending_left -= dt
            if _nav_pending_left <= 0.0:
                _nav_pending_left = NAV_PENDING_S
                _route_failed()
            return false
        _nav_pending_left = NAV_PENDING_S
        if result == Route.FAILED:
            _route_failed()
            return false
    if _path.is_empty():
        return false
    while _path_index < _path.size() - 1 and _flat_distance(_path[_path_index]) < PATH_POINT_DISTANCE:
        _path_index += 1
    if _flat_distance(_path[_path.size() - 1]) <= ARRIVE_DISTANCE:
        _arrived()
        return false
    return true


## Queries a route. Without any navigation region on the map (bare test worlds) it walks straight,
## which move_and_slide still stops at walls. While the asynchronous map has not loaded polygons under
## the enemy yet it reports PENDING (the owner gives up after NAV_PENDING_S), never a false failure.
func _repath() -> int:
    _repath_left = REPATH_S
    _path_goal = current_goal
    _path_index = 0
    _path = PackedVector3Array()
    var map := get_world_3d().navigation_map
    if NavigationServer3D.map_get_regions(map).is_empty():
        _path = PackedVector3Array([global_position, current_goal])
        return Route.OK
    if NavigationServer3D.map_get_iteration_id(map) == 0 \
            or not NavigationServer3D.map_get_closest_point_owner(map, global_position).is_valid() \
            or NavigationServer3D.map_get_closest_point(map, global_position).distance_to(global_position) > 1.5:
        _path_goal = Vector3.INF
        return Route.PENDING
    var path := NavigationServer3D.map_get_path(map, global_position, current_goal, true)
    if path.is_empty() or Vector2(path[path.size() - 1].x - current_goal.x,
            path[path.size() - 1].z - current_goal.z).length() > ROUTE_TOLERANCE:
        return Route.FAILED
    _path = path
    return Route.OK


func _arrived() -> void:
    has_goal = false
    _path_goal = Vector3.INF
    if alarm_target != null:
        return  # the run checks the panel reach itself
    if brain.state == EnemyBrain.State.PATROL and not patrol_points.is_empty():
        _patrol_index = (_patrol_index + 1) % patrol_points.size()
        _wait_left = archetype.patrol_wait_s
    brain.on_arrived()


func _route_failed() -> void:
    route_failed_flag = true
    has_goal = false
    route_failed.emit(self)
    if alarm_target != null:
        _end_alarm_run(false)  # no route to the panel: give up the run, normal behaviour resumes
        return
    if brain.state == EnemyBrain.State.PATROL and not patrol_points.is_empty():
        _patrol_index = (_patrol_index + 1) % patrol_points.size()
        _wait_left = archetype.patrol_wait_s
    brain.on_route_failed()


## A body pushed against a corner without progress gives up the goal instead of grinding forever.
func _check_stuck(moving: bool, before: Vector3, dt: float) -> void:
    if not moving or WorldClock.scale <= 0.0:
        _stuck_left = STUCK_S
        return
    if _flat_distance(before) > 0.02 * WorldClock.scale:
        _stuck_left = STUCK_S
        return
    _stuck_left -= dt
    if _stuck_left <= 0.0:
        _stuck_left = STUCK_S
        _path_goal = Vector3.INF
        _route_failed()


func _turn_toward(point: Vector3, dt: float) -> void:
    var to := Vector3(point.x - global_position.x, 0.0, point.z - global_position.z)
    if to.length_squared() < 0.0004:
        return
    var target_yaw := atan2(-to.x, -to.z)
    var diff := wrapf(target_yaw - rotation.y, -PI, PI)
    var max_step := archetype.turn_rad_per_s * dt
    rotation.y += clampf(diff, -max_step, max_step)


func _flat_distance(point: Vector3) -> float:
    return Vector2(point.x - global_position.x, point.z - global_position.z).length()


# --- Attack ---------------------------------------------------------------------------------------

func _update_attack(dt: float) -> void:
    match attack_phase:
        AttackPhase.IDLE:
            if _can_start_attack():
                _start_windup()
        AttackPhase.WINDUP:
            if brain.state != EnemyBrain.State.COMBAT:
                _cancel_attack()
                return
            attack_left -= dt
            if archetype.attack == EnemyArchetype.Attack.PROJECTILE and attack_left > archetype.aim_freeze_s \
                    and brain.sees_player and _player != null:
                aim_point = _player_chest()
            _turn_toward(aim_point, dt)
            _update_telegraph()
            if attack_left <= 0.0:
                _strike()
                attack_phase = AttackPhase.COOLDOWN
                attack_left = archetype.cooldown_s
                telegraph.visible = false
        AttackPhase.COOLDOWN:
            attack_left -= dt
            if attack_left <= 0.0:
                attack_phase = AttackPhase.IDLE


func _can_start_attack() -> bool:
    var player := _player
    if brain.state != EnemyBrain.State.COMBAT or not brain.sees_player or player == null or player.is_dead() \
            or alarm_target != null:
        return false
    if eye_position().distance_to(_player_chest()) > archetype.attack_range_m + 0.35:
        return false
    return rad_to_deg(forward().angle_to(_flat(player.global_position - global_position))) <= ATTACK_FACING_DEG


func _start_windup() -> void:
    attack_phase = AttackPhase.WINDUP
    attack_left = archetype.windup_s
    aim_point = _player_chest()
    telegraph.visible = true
    _update_telegraph()
    attack_telegraphed.emit(self)


func _cancel_attack() -> void:
    attack_phase = AttackPhase.IDLE
    attack_left = 0.0
    if telegraph != null:
        telegraph.visible = false


func _strike() -> void:
    var player := target_player()
    if archetype.attack == EnemyArchetype.Attack.PROJECTILE:
        var shot := DamageProjectile.new()
        shot.speed_mps = archetype.projectile_speed_mps
        get_parent().add_child(shot)
        last_projectile = shot
        var muzzle := _muzzle()
        shot.launch(muzzle, aim_point - muzzle, DamageInfo.create(archetype.attack_damage, DamageInfo.PROJECTILE, self),
                own_rids())
        attacked.emit(self, true)
        return
    var hit := false
    if player != null and not player.is_dead():
        var offset := player.global_position - global_position
        var in_reach := _flat(offset).length() <= archetype.attack_range_m + 0.35
        var in_cone := rad_to_deg(forward().angle_to(_flat(offset))) <= archetype.strike_cone_deg * 0.5
        if in_reach and in_cone and EnemyPerception.has_line_of_sight(get_world_3d().direct_space_state,
                eye_position(), _player_chest()):
            hit = player.hitbox.receive_hit(DamageInfo.create(archetype.attack_damage, DamageInfo.MELEE, self),
                    player.global_position) > 0.0 or player.is_dead()
    attacked.emit(self, hit)


func _player_chest() -> Vector3:
    return _player.global_position + Vector3(0, 0.3, 0) if _player != null else global_position


func _muzzle() -> Vector3:
    return global_transform * Vector3(0.18, archetype.body_height_m * 0.68, -0.75)


func _flat(v: Vector3) -> Vector3:
    return Vector3(v.x, 0.0, v.z)


# --- Health ---------------------------------------------------------------------------------------

func _on_damaged(info: DamageInfo, applied: float) -> void:
    EnemyBlood.hit(self, info, applied)
    if health.is_dead() or info == null:
        return
    var source := info.source as Node3D
    if source != null and is_instance_valid(source) and source != self and not (source is Enemy):
        brain.on_damaged(source.global_position)


func _on_died() -> void:
    EnemyBlood.died(self)
    var momentum := velocity
    remove_from_group(NoiseEvents.LISTENER_GROUP)
    add_to_group(CORPSE_GROUP)
    cancel_alarm_run()
    brain.kill()
    _cancel_attack()
    has_goal = false
    velocity = Vector3.ZERO
    body_hitbox.collision_layer = 0
    head_hitbox.collision_layer = 0
    collision_layer = 0
    collision_mask = 0
    _start_ragdoll.call_deferred(momentum)
    _refresh_look()
    defeated.emit(self)


func _start_ragdoll(momentum: Vector3) -> void:
    if not is_inside_tree() or ragdoll != null:
        return
    ragdoll = EnemyRagdoll.new()
    add_child(ragdoll)
    ragdoll.from_greybox(visual, archetype.body_height_m, archetype.body_radius_m)
    ragdoll.start(health.last_damage, momentum, forward())


func corpse_position() -> Vector3:
    return ragdoll.corpse_position() if ragdoll != null else global_position + Vector3(0, 0.4, 0)


func _on_armor_broken() -> void:
    for part in armor_parts:
        part.visible = false
    _body_material.albedo_color = Color("7a2f2f")


func _on_brain_state_changed(from: int, to: int) -> void:
    if to != EnemyBrain.State.COMBAT:
        _cancel_attack()
    _path_goal = Vector3.INF
    state_changed.emit(from, to)


# --- Greybox visuals ------------------------------------------------------------------------------

func _build_visual() -> void:
    visual = Node3D.new()
    visual.name = "Visual"
    add_child(visual)
    _body_material = _material(archetype.body_color)
    var accent := _material(archetype.accent_color)
    _visor_material = _material(Color("39d6e8"), true)
    var h := archetype.body_height_m
    var r := archetype.body_radius_m
    var torso_w := r * 2.0
    match archetype.attack:
        EnemyArchetype.Attack.MELEE:
            _box(Vector3(torso_w * 0.75, h * 0.38, r * 0.7), Vector3(0, h * 0.62, 0), _body_material)
            _box(Vector3(0.13, h * 0.42, 0.14), Vector3(-r * 0.35, h * 0.21, 0), accent)
            _box(Vector3(0.13, h * 0.42, 0.14), Vector3(r * 0.35, h * 0.21, 0), accent)
            _box(Vector3(0.05, 0.05, 0.45), Vector3(r * 0.7, h * 0.5, -0.3), accent)  # short blade
        EnemyArchetype.Attack.PROJECTILE:
            _box(Vector3(torso_w * 0.85, h * 0.4, r * 0.85), Vector3(0, h * 0.6, 0), _body_material)
            _box(Vector3(0.16, h * 0.42, 0.16), Vector3(-r * 0.4, h * 0.21, 0), _body_material)
            _box(Vector3(0.16, h * 0.42, 0.16), Vector3(r * 0.4, h * 0.21, 0), _body_material)
            _box(Vector3(0.09, 0.12, 0.85), Vector3(0.18, h * 0.68, -0.38), accent)  # long rifle
            _box(Vector3(torso_w * 0.6, h * 0.22, 0.18), Vector3(0, h * 0.64, r * 0.55), accent)  # pack
        _:
            _box(Vector3(torso_w * 1.1, h * 0.45, r * 1.3), Vector3(0, h * 0.58, 0), _body_material)
            _box(Vector3(0.26, h * 0.4, 0.26), Vector3(-r * 0.45, h * 0.2, 0), _body_material)
            _box(Vector3(0.26, h * 0.4, 0.26), Vector3(r * 0.45, h * 0.2, 0), _body_material)
            _box(Vector3(0.28, 0.28, 0.6), Vector3(r * 0.95, h * 0.5, -0.25), accent)  # heavy fist
            armor_parts.append(_box(Vector3(torso_w * 1.15, h * 0.32, 0.12), Vector3(0, h * 0.62, -r * 0.7), accent))
            armor_parts.append(_box(Vector3(0.36, 0.2, r * 1.3), Vector3(-r * 1.05, h * 0.8, 0), accent))
            armor_parts.append(_box(Vector3(0.36, 0.2, r * 1.3), Vector3(r * 1.05, h * 0.8, 0), accent))
            armor_parts.append(_box(Vector3(0.44, 0.14, 0.44), Vector3(0, h - 0.02, 0), accent))  # helmet
    _box(Vector3(0.34, 0.34, 0.34), Vector3(0, h - 0.18, 0), _body_material)
    _box(Vector3(0.3, 0.07, 0.04), Vector3(0, h - 0.15, -0.18), _visor_material)
    telegraph = MeshInstance3D.new()
    telegraph.name = "Telegraph"
    _telegraph_material = _material(Color(1.0, 0.15, 0.1, 0.55), true)
    _telegraph_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    telegraph.material_override = _telegraph_material
    telegraph.visible = false
    if archetype.attack == EnemyArchetype.Attack.PROJECTILE:
        var beam := BoxMesh.new()
        beam.size = Vector3(0.025, 0.025, 1.0)
        telegraph.mesh = beam
        add_child(telegraph)  # world-space laser, placed in _update_telegraph
    else:
        var disc := CylinderMesh.new()
        disc.top_radius = archetype.attack_range_m
        disc.bottom_radius = archetype.attack_range_m
        disc.height = 0.03
        telegraph.mesh = disc
        telegraph.position = Vector3(0, 0.03, -archetype.attack_range_m * 0.35)
        visual.add_child(telegraph)
    indicator = Label3D.new()
    indicator.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    indicator.font_size = 96
    indicator.outline_size = 18
    indicator.position = Vector3(0, h + 0.45, 0)
    add_child(indicator)


func _update_telegraph() -> void:
    if archetype.attack != EnemyArchetype.Attack.PROJECTILE or telegraph == null:
        return
    var from := _muzzle()
    var length := maxf(0.05, from.distance_to(aim_point))
    telegraph.global_transform = Transform3D(Basis.looking_at(aim_point - from if length > 0.05 else forward()),
            from.lerp(aim_point, 0.5))
    telegraph.scale = Vector3(1, 1, length)


func _refresh_look() -> void:
    if indicator == null:
        return
    var state_now := brain.state
    _visor_material.albedo_color = VISOR_COLORS.get(state_now, Color.WHITE)
    _visor_material.emission = _visor_material.albedo_color
    if state_now == EnemyBrain.State.DEAD:
        _body_material.albedo_color = Color("3a3f46")
        indicator.text = ""
        return
    if state_now == EnemyBrain.State.COMBAT:
        indicator.text = "!"
        indicator.modulate = Color("ff3b3b")
    elif brain.is_alerted():
        indicator.text = "?"
        indicator.modulate = Color("ffc23d")
    else:
        indicator.text = ""


func _box(size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
    var mesh_instance := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh_instance.mesh = box
    mesh_instance.position = pos
    mesh_instance.material_override = mat
    visual.add_child(mesh_instance)
    return mesh_instance


func _material(color: Color, glow: bool = false) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    if glow:
        mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        mat.emission_enabled = true
        mat.emission = color
    return mat


func _add_collider(parent: Node, shape: Shape3D, offset: Vector3) -> void:
    var collider := CollisionShape3D.new()
    collider.shape = shape
    collider.position = offset
    parent.add_child(collider)


func _add_hitbox(node_name: String, zone: StringName, mult: float, shape: Shape3D, offset: Vector3) -> Hitbox:
    var box := Hitbox.new()
    box.name = node_name
    box.zone = zone
    box.multiplier = mult
    box.health = health
    _add_collider(box, shape, offset)
    add_child(box)
    return box

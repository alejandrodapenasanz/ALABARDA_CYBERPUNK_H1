class_name NinjaEnemy
extends Enemy
## D-086 · Arena test enemy. Shared Enemy AI/damage/navigation with a Blender-skinned visual.
## Guard -> visible defensive window -> exposed recovery; three alternating katana attacks.
## All timing follows WorldClock, including physical death and deflection sparks.

signal bullet_deflected(at: Vector3)

const MODEL := preload("res://resources/characters/ninja/ninja.glb")
const ATTACK_CLIPS := [&"attack_slash", &"attack_sweep", &"attack_thrust"]
const GUARD_RAISE_S := 0.16
const GUARD_HOLD_S := 0.85
const GUARD_REST_S := 1.45
const GUARD_HALF_CONE := 60.0

var animator: AnimationPlayer
var skeleton: Skeleton3D
var model: Node3D
var guard_age := -1.0
var guard_cooldown := 0.35
var attack_index := -1
var last_reflected: DamageProjectile
var _one_shot_left := 0.0
var _clip: StringName = &""
var _spark: Node3D
var _spark_left := 0.0
var _head_bone := -1


func _ready() -> void:
    super._ready()
    body_hitbox.deflector = self
    head_hitbox.deflector = self


func _build_visual() -> void:
    super._build_visual()
    for child in visual.get_children():
        if child is MeshInstance3D and child != telegraph:
            child.hide()
    model = MODEL.instantiate()
    visual.add_child(model)
    animator = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
    skeleton = model.find_child("Skeleton3D", true, false) as Skeleton3D
    _head_bone = skeleton.find_bone("Head_05")
    animator.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
    for clip in [&"guard", &"walk", &"run", &"defense"]:
        animator.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
    for mesh in model.find_children("*", "MeshInstance3D", true, false):
        mesh.extra_cull_margin = 2.0
    _play(&"guard", 0.0)


func step(delta: float) -> void:
    if health == null or not is_finite(delta) or delta <= 0.0:
        return
    var dt := WorldClock.world_delta(delta)
    if health.is_dead():
        _update_spark(dt)
        return
    if not health.is_dead():
        _update_guard(dt)
        super.step(delta)
        _one_shot_left = maxf(0.0, _one_shot_left - dt)
        if _one_shot_left <= 0.0:
            if guard_age >= 0.0:
                _play(&"defense")
            elif velocity.length_squared() > 0.2:
                _play(&"run" if state() == EnemyBrain.State.COMBAT else &"walk")
            else:
                _play(&"guard")
    animator.speed_scale = 1.0
    if _clip == &"walk" or _clip == &"run":
        var speed := Vector2(velocity.x, velocity.z).length() / maxf(WorldClock.scale, 0.01)
        animator.speed_scale = clampf(speed / (3.1 if _clip == &"run" else 1.1), 0.2, 2.5)
    animator.advance(dt)
    skeleton.force_update_all_bone_transforms()
    if not health.is_dead() and _head_bone >= 0:
        # The head zone follows the actual animated head; Aimbot uses the same aim_point.
        var head := skeleton.global_transform * skeleton.get_bone_global_pose(_head_bone).origin
        (head_hitbox.get_child(0) as CollisionShape3D).global_position = head + Vector3.UP * 0.08
    _update_spark(dt)


func _update_guard(dt: float) -> void:
    if state() != EnemyBrain.State.COMBAT:
        guard_age = -1.0
        return
    if guard_age >= 0.0:
        guard_age += dt
        if guard_age >= GUARD_RAISE_S + GUARD_HOLD_S:
            guard_age = -1.0
            guard_cooldown = GUARD_REST_S
        return
    guard_cooldown = maxf(0.0, guard_cooldown - dt)
    if guard_cooldown <= 0.0 and attack_phase == AttackPhase.IDLE and _one_shot_left <= 0.0:
        guard_age = 0.0
        _play(&"defense")


func is_defending() -> bool:
    return not health.is_dead() and state() == EnemyBrain.State.COMBAT \
        and guard_age >= GUARD_RAISE_S and guard_age < GUARD_RAISE_S + GUARD_HOLD_S \
        and attack_phase == AttackPhase.IDLE


func _can_start_attack() -> bool:
    return guard_age < 0.0 and super._can_start_attack()


func _combat_goal() -> float:
    if guard_age >= 0.0:
        _set_goal(global_position, false)
        return 0.0
    return super._combat_goal()


func _start_windup() -> void:
    guard_age = -1.0
    attack_index = (attack_index + 1) % ATTACK_CLIPS.size()
    super._start_windup()
    _play(ATTACK_CLIPS[attack_index], 0.06, true)
    _one_shot_left = animator.get_animation(ATTACK_CLIPS[attack_index]).length


func _on_damaged(info: DamageInfo, applied: float) -> void:
    super._on_damaged(info, applied)
    if health.health > 0.0 and attack_phase == AttackPhase.IDLE and guard_age < 0.0:
        _play(&"hit", 0.04, true)
        _one_shot_left = 0.3


func _on_died() -> void:
    animator.pause()
    animator.active = false
    super._on_died()
    guard_age = -1.0


func _start_ragdoll(momentum: Vector3) -> void:
    if not is_inside_tree() or ragdoll != null:
        return
    ragdoll = EnemyRagdoll.new()
    add_child(ragdoll)
    ragdoll.from_ninja(skeleton)
    ragdoll.start(health.last_damage, momentum, forward())


func _play(clip: StringName, blend: float = 0.1, restart := false) -> void:
    if _clip == clip and not restart:
        return
    _clip = clip
    animator.play(clip, blend)
    animator.advance(0.0)


func _can_deflect(incoming: Vector3) -> bool:
    return is_defending() and incoming.is_finite() and incoming.length_squared() > 0.0001 \
        and forward().angle_to(-incoming.normalized()) <= deg_to_rad(GUARD_HALF_CONE)


## Existing travelling-projectile contract used by the player's katana as well.
func try_deflect(projectile: DamageProjectile, at: Vector3) -> bool:
    if projectile == null or projectile.deflected or not projectile.deflectable \
            or not _can_deflect(projectile.direction):
        return false
    projectile.redirect(-projectile.direction, self, own_rids())
    projectile.global_position = at + projectile.direction * 0.08
    last_reflected = projectile
    _parry(at)
    return true


## Bullets from player guns are hitscan. Convert a blocked hit into one visible return projectile.
## It retraces the incoming direction, so moving sideways can dodge it; it never homes on a target.
func try_deflect_hitscan(info: DamageInfo, incoming: Vector3, at: Vector3) -> bool:
    if info == null or info.damage_type != DamageInfo.HITSCAN or not info.is_valid() \
            or not _can_deflect(incoming):
        return false
    var shot := DamageProjectile.new()
    var reflected := DamageInfo.create(info.amount, DamageInfo.PROJECTILE, self)
    reflected.multiplier = info.multiplier
    reflected.armor_multiplier = info.armor_multiplier
    get_parent().add_child(shot)
    shot.launch(at - incoming.normalized() * 0.08, -incoming, reflected, own_rids())
    shot.deflected = true  # One reflection per bullet, consistent with the player contract.
    last_reflected = shot
    _parry(at)
    return true


func _parry(at: Vector3) -> void:
    _play(&"parry", 0.025, true)
    _one_shot_left = minf(0.23, GUARD_RAISE_S + GUARD_HOLD_S - guard_age)
    if is_instance_valid(_spark):
        _spark.queue_free()
    _spark = Node3D.new()
    add_child(_spark)
    _spark.global_position = at
    var mat := StandardMaterial3D.new()
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.albedo_color = Color("fff0a8")
    for i in range(5):
        var ray := MeshInstance3D.new()
        var shape := BoxMesh.new()
        shape.size = Vector3(0.012, 0.23, 0.012)
        ray.mesh = shape
        ray.material_override = mat
        ray.rotation = Vector3(i * 0.7, i * 0.9, i * 1.2)
        _spark.add_child(ray)
    _spark_left = 0.12
    bullet_deflected.emit(at)


func _update_spark(dt: float) -> void:
    if not is_instance_valid(_spark):
        return
    _spark_left -= dt
    if _spark_left <= 0.0:
        _spark.queue_free()
        _spark = null
    else:
        _spark.scale = Vector3.ONE * (0.6 + _spark_left * 7.0)

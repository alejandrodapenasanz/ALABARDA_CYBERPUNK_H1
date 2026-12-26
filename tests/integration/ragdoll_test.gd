extends GdUnitTestSuite
## D-105: real physics frames, floor/obstacle contacts, pose handoff and existing death contracts.

const World = preload("res://tests/support/test_world.gd")
const BASE := preload("res://resources/enemies/squishy.tres")
var world: World


func before_test() -> void:
    WorldClock.reset()
    world = auto_free(World.new())
    add_child(world)
    world.add_floor()


func after_test() -> void:
    WorldClock.reset()
    get_tree().paused = false


func _frames(count: int) -> void:
    for i in range(count):
        await get_tree().physics_frame


func _ninja(at := Vector3.ZERO) -> NinjaEnemy:
    var enemy := NinjaEnemy.new()
    enemy.auto_process = false
    enemy.position = at
    world.add_child(enemy)
    return enemy


func _kill(enemy: Node, direction := Vector3.BACK, zone := DamageInfo.ZONE_BODY) -> void:
    var info := DamageInfo.create(1000)
    info.direction = direction
    info.hit_zone = zone
    enemy.health.apply_damage(info)


func test_ninja_starts_from_attack_pose_releases_sword_and_stops_combat() -> void:
    var enemy := _ninja()
    enemy.animator.play("attack_sweep", 0.0)
    enemy.animator.seek(0.55, true)
    enemy.skeleton.force_update_all_bone_transforms()
    var wrist := enemy.skeleton.find_bone("Right hand_029")
    var prop := enemy.skeleton.find_bone("prop_katana_025")
    var wrist_before := enemy.skeleton.get_bone_global_pose(wrist)
    var prop_before := enemy.skeleton.get_bone_global_pose(prop)
    _kill(enemy)
    assert_bool(enemy.animator.active).is_false()
    assert_int(enemy.head_hitbox.collision_layer).is_equal(0)
    assert_bool(enemy.is_defending()).is_false()
    # Build explicitly before the first physics tick to measure continuity at the handoff.
    enemy._start_ragdoll(Vector3.ZERO)
    var rig := enemy.skeleton
    assert_float(wrist_before.origin.distance_to(rig.get_bone_global_pose(wrist).origin)).is_less(0.001)
    assert_float(prop_before.origin.distance_to(rig.get_bone_global_pose(prop).origin)).is_less(0.001)
    assert_int(rig.get_bone_parent(wrist)).is_equal(rig.find_bone("Right elbow_028"))
    assert_int(rig.get_bone_parent(prop)).is_equal(rig.find_bone("_rootJoint"))
    assert_int(enemy.ragdoll.bodies.size()).is_equal(17)
    await _frames(3)
    for body in enemy.ragdoll.bodies:
        assert_bool(body.is_simulating_physics()).is_true()


func test_ninja_lands_and_remains_stable_above_floor() -> void:
    var enemy := _ninja(Vector3(0, 0.1, 0))
    _kill(enemy)
    await _frames(360)
    var pelvis := enemy.ragdoll.pelvis
    assert_float(pelvis.global_position.y).is_between(0.05, 0.6)
    for body in enemy.ragdoll.bodies:
        assert_bool(body.global_position.is_finite()).is_true()
        assert_float(body.global_position.y).is_greater(-0.02)
        assert_float(body.linear_velocity.length()).is_less(1.0)
        assert_float(body.global_position.distance_to(pelvis.global_position)).is_less(3.0)
    var resting := pelvis.global_position
    await _frames(120)
    assert_float(resting.distance_to(pelvis.global_position)).is_less(0.08)


func test_opposite_hits_produce_opposite_reactions() -> void:
    var front := _ninja(Vector3(-3, 0.1, 0))
    var back := _ninja(Vector3(3, 0.1, 0))
    _kill(front, Vector3.BACK, DamageInfo.ZONE_HEAD)
    _kill(back, Vector3.FORWARD, DamageInfo.ZONE_HEAD)
    await _frames(18)
    assert_float(front.ragdoll.head.global_position.z).is_greater(back.ragdoll.head.global_position.z + 0.05)
    assert_vector(front.ragdoll.impact_direction).is_equal(Vector3.BACK)
    assert_vector(back.ragdoll.impact_direction).is_equal(Vector3.FORWARD)


func test_raised_platform_and_wall_support_the_body() -> void:
    world.add_block(Vector3(0, 0.5, 0), Vector3(6, 1, 6))
    world.add_block(Vector3(0, 2, 0.65), Vector3(6, 2, 0.25))
    var enemy := _ninja(Vector3(0, 1.1, 0))
    _kill(enemy, Vector3.BACK)
    await _frames(300)
    for body in enemy.ragdoll.bodies:
        assert_float(body.global_position.y).is_greater(0.98)
        assert_float(body.global_position.z).is_less(0.65)


func test_dead_eye_slows_free_fall_and_restores_velocity_without_launching() -> void:
    var normal := _ninja(Vector3(0, 10, 0))
    _kill(normal)
    await _frames(3)
    var y := normal.ragdoll.pelvis.global_position.y
    await _frames(24)
    var normal_fall := y - normal.ragdoll.pelvis.global_position.y
    normal.queue_free()
    WorldClock.set_scale(0.5)
    var slow := _ninja(Vector3(0, 10, 0))
    _kill(slow)
    await _frames(3)
    y = slow.ragdoll.pelvis.global_position.y
    await _frames(24)
    var slow_fall := y - slow.ragdoll.pelvis.global_position.y
    assert_float(slow_fall / normal_fall).is_between(0.15, 0.4)
    WorldClock.reset()
    await _frames(4)
    assert_float(slow.ragdoll.pelvis.linear_velocity.y).is_between(-5.0, -0.5)
    assert_float(Engine.time_scale).is_equal(1.0)


func test_greybox_archetypes_and_boss_have_articulated_deaths() -> void:
    var actors: Array = []
    for path in ["squishy", "ranged", "tank"]:
        var enemy := world.spawn_enemy(load("res://resources/enemies/" + path + ".tres"), Vector3(actors.size() * 3, 0.1, 0))
        actors.append(enemy)
    var boss := YakuzaBoss.new()
    boss.auto_process = false
    boss.position = Vector3(-3, 0.1, 0)
    world.add_child(boss)
    actors.append(boss)
    for actor in actors:
        _kill(actor)
    await _frames(300)
    for actor in actors:
        assert_int(actor.ragdoll.bodies.size()).is_equal(7)
        assert_float(actor.ragdoll.pelvis.global_position.y).is_between(0.02, 0.65)
        for body in actor.ragdoll.bodies:
            assert_bool(body.is_simulating_physics()).is_true()
            assert_int(body.collision_layer).is_equal(0)
            assert_int(body.collision_mask).is_equal(PhysicsLayers.WORLD)


func test_reset_frees_every_physical_body_and_corpse_clue_tracks_pelvis() -> void:
    var arena := NinjaTestRange.new()
    world.add_child(arena)
    _kill(arena.enemy)
    await _frames(120)
    var corpse := arena.enemy
    assert_vector(corpse.corpse_position()).is_equal(corpse.ragdoll.pelvis.global_position)
    var bodies := corpse.ragdoll.bodies.duplicate()
    arena.reset_enemy()
    await _frames(3)
    for body in bodies:
        assert_bool(is_instance_valid(body)).is_false()
    assert_bool(arena.enemy.is_dead()).is_false()
    assert_bool(arena.enemy.ragdoll == null).is_true()


func test_every_combat_pose_can_die_at_ground_level_without_exploding() -> void:
    var actors: Array[NinjaEnemy] = []
    for clip in ["guard", "walk", "run", "defense", "parry", "attack_slash", "attack_sweep", "attack_thrust"]:
        var enemy := _ninja(Vector3(actors.size() * 3 - 10, 0, 0))
        enemy.animator.play(clip, 0.0)
        enemy.animator.seek(enemy.animator.get_animation(clip).length * 0.5, true)
        _kill(enemy, Vector3(1, 0, 1).normalized())
        actors.append(enemy)
    await _frames(480)
    for enemy in actors:
        for body in enemy.ragdoll.bodies:
            assert_float(body.global_position.y).is_between(-0.02, 0.8)
            assert_float(body.global_position.distance_to(enemy.global_position)).is_less(4.0)
            assert_float(body.linear_velocity.length()).is_less(1.0)


func test_rendered_skeleton_matches_physics_including_reparented_support_hand() -> void:
    var enemy := _ninja()
    _kill(enemy)
    await _frames(3)
    var maximum: Array[float] = [0.0]
    enemy.ragdoll.simulator.modification_processed.connect(func():
        for body in enemy.ragdoll.bodies:
            var actual := enemy.skeleton.global_transform * enemy.skeleton.get_bone_global_pose(body.get_bone_id())
            var expected := body.global_transform * body.body_offset.affine_inverse()
            maximum[0] = maxf(maximum[0], actual.origin.distance_to(expected.origin))
    )
    await _frames(180)
    assert_float(maximum[0]).is_less(0.005)

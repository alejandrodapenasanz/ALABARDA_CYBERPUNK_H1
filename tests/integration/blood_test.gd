extends GdUnitTestSuite
## D-095: health-driven blood, bounded lifetime and actual collision queries through corpses.

const World = preload("res://tests/support/test_world.gd")
const BASE := preload("res://resources/enemies/squishy.tres")
var world: World


func before_test() -> void:
    WorldClock.reset()
    world = auto_free(World.new())
    add_child(world)
    world.add_floor()
    await _frames(3)


func after_test() -> void:
    WorldClock.reset()


func _frames(count: int) -> void:
    for i in range(count):
        await get_tree().physics_frame


func _hit(enemy: Enemy, amount := 10.0) -> void:
    var info := DamageInfo.create(amount)
    info.position = enemy.global_position + Vector3.UP
    info.direction = Vector3.BACK
    enemy.body_hitbox.receive_hit(info, info.position)


func test_real_hit_sprays_blood_and_marks_only_world_surfaces() -> void:
    world.add_block(Vector3(0, 1, 1), Vector3(3, 2, 0.2))
    var enemy := world.spawn_enemy(BASE, Vector3.ZERO)
    await _frames(2)
    _hit(enemy)
    var blood := world.get_node("EnemyBlood") as EnemyBlood
    assert_int(blood.total_hits).is_equal(1)
    assert_int(blood.bursts.size()).is_equal(1)
    assert_int(blood.marks.size()).is_greater_equal(2)
    var wall := false
    var floor_mark := false
    for mark in blood.marks:
        wall = wall or mark.normal.dot(Vector3.FORWARD) > 0.9
        floor_mark = floor_mark or mark.normal.dot(Vector3.UP) > 0.9
    assert_bool(wall).is_true()
    assert_bool(floor_mark).is_true()
    assert_int(blood.find_children("*", "CollisionObject3D", true, false).size()).is_equal(0)
    assert_int(blood.find_children("*", "CollisionShape3D", true, false).size()).is_equal(0)


func test_absorbed_armor_and_blocked_bullets_do_not_bleed() -> void:
    var tank := world.spawn_enemy(load("res://resources/enemies/tank.tres"), Vector3(4, 0, 0))
    _hit(tank, 1.0)
    assert_bool(world.has_node("EnemyBlood")).is_false()
    var ninja := NinjaEnemy.new()
    ninja.auto_process = false
    world.add_child(ninja)
    ninja.brain.on_damaged(Vector3(0, 0, -5))
    ninja.guard_age = NinjaEnemy.GUARD_RAISE_S + 0.1
    var blocked := ninja.try_deflect_hitscan(DamageInfo.create(10.0), Vector3.BACK, Vector3(0, 1, 0))
    assert_bool(blocked).is_true()
    assert_bool(world.has_node("EnemyBlood")).is_false()


func test_blood_and_ragdoll_do_not_block_player_enemy_or_shots() -> void:
    var corpse := world.spawn_enemy(BASE, Vector3(0, 0.05, 0))
    _hit(corpse, 1000)
    await _frames(180)
    var player := world.spawn_player(Vector3(0, 0.91, -3))
    player.set_physics_process(false)
    var walker := world.spawn_enemy(BASE, Vector3(-3, 0.05, 0))
    var target := world.spawn_enemy(BASE, Vector3(0, 0.05, 3))
    await _frames(3)
    # Cross the corpse's x/z footprint without touching the live target at z=3.
    assert_bool(player.test_move(player.global_transform, Vector3(0, 0, 4.5))).is_false()
    assert_bool(walker.test_move(walker.global_transform, Vector3(6, 0, 0))).is_false()
    assert_bool(player.test_move(player.global_transform, Vector3.DOWN * 2)).is_true()
    var excluded: Array[RID] = [player.hitbox.get_rid()]
    var hit := Hitscan.fire(world.get_world_3d().direct_space_state, Vector3(0, 0.3, -2), Vector3(0, 0.3, 4),
        DamageInfo.create(5), excluded)
    assert_object(hit.collider).is_same(target.body_hitbox)
    assert_float(hit.applied).is_equal(5.0)
    assert_int(corpse.collision_layer).is_equal(0)
    for body in corpse.ragdoll.bodies:
        assert_int(body.collision_layer).is_equal(0)
        assert_int(body.collision_mask).is_equal(PhysicsLayers.WORLD)


func test_world_clock_scales_drops_and_pool_follows_corpse() -> void:
    var enemy := world.spawn_enemy(BASE, Vector3.ZERO)
    _hit(enemy, 1000)
    var blood := world.get_node("EnemyBlood") as EnemyBlood
    blood.set_physics_process(false)
    WorldClock.set_scale(0.5)
    blood.step(0.2)
    assert_float(blood.bursts[0].age).is_equal_approx(0.1, 0.001)
    assert_float(blood.pools[0].left).is_equal_approx(1.9, 0.001)
    WorldClock.reset()
    await _frames(180)
    var count := blood.marks.size()
    blood.step(2.0)
    assert_int(blood.pools.size()).is_equal(0)
    assert_int(blood.marks.size()).is_greater(count)
    var at: Vector3 = blood.marks.back().at
    assert_float(Vector2(at.x, at.z).distance_to(Vector2(enemy.corpse_position().x, enemy.corpse_position().z))).is_less(0.01)


func test_effect_limits_expiry_and_training_reset_clean_up() -> void:
    var arena := NinjaTestRange.new()
    world.add_child(arena)
    var blood := EnemyBlood.for_victim(arena.enemy)
    blood.set_physics_process(false)
    var info := DamageInfo.create(1.0)
    info.position = arena.enemy.global_position + Vector3.UP
    for i in range(120):
        blood.emit_hit(arena.enemy, info, 1.0)
    assert_int(blood.bursts.size()).is_less_equal(EnemyBlood.MAX_BURSTS)
    assert_int(blood.marks.size()).is_less_equal(EnemyBlood.MAX_MARKS)
    blood.step(EnemyBlood.MARK_LIFE_S + 1.0)
    assert_int(blood.marks.size()).is_equal(0)
    assert_int(blood.bursts.size()).is_equal(0)
    _hit(arena.enemy, 1000)
    arena.reset_enemy()
    assert_int(blood.marks.size()).is_equal(0)
    assert_int(blood.bursts.size()).is_equal(0)
    assert_int(blood.pools.size()).is_equal(0)

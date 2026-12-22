extends GdUnitTestSuite
## D-086: actual ray/projectile contacts, exposed windows, animation/AI clocks and reset.

const World = preload("res://tests/support/test_world.gd")
const BASE := preload("res://resources/enemies/squishy.tres")
const DT := 1.0 / 60.0

var world: World
var ninja: NinjaEnemy
var player: PlayerController


func before_test() -> void:
    WorldClock.reset()
    World.release_all()
    world = auto_free(World.new())
    add_child(world)
    world.add_floor()
    player = world.spawn_player(Vector3(0, 0.91, -6))
    player.health.auto_regen_enabled = false
    ninja = NinjaEnemy.new()
    ninja.archetype = BASE
    ninja.auto_process = false
    world.add_child(ninja)
    await _frames(3)


func after_test() -> void:
    WorldClock.reset()
    World.release_all()


func _frames(count: int) -> void:
    for i in range(count):
        await get_tree().physics_frame


func _defense() -> void:
    ninja.brain.on_damaged(player.global_position)
    ninja.guard_cooldown = 0.0
    for i in range(13):
        ninja.step(DT)


func _fire(from: Vector3, to: Vector3, amount := 10.0) -> Dictionary:
    return Hitscan.fire(world.get_world_3d().direct_space_state, from, to,
        DamageInfo.create(amount, DamageInfo.HITSCAN, player), [player.hitbox.get_rid()])


func test_front_hitscan_is_reflected_and_can_hit_the_shooter() -> void:
    _defense()
    await _frames(1)
    assert_bool(ninja.is_defending()).is_true()
    var before := player.health.health
    var hit := _fire(Vector3(0, 1.0, -6), Vector3(0, 1.0, 2))
    assert_bool(hit.get("deflected", false)).is_true()
    assert_float(ninja.health.health).is_equal(BASE.max_health)
    var shot := ninja.last_reflected
    assert_object(shot).is_not_null()
    assert_object(shot.info.source).is_same(ninja)
    assert_float(shot.direction.z).is_less(0.0)
    for i in range(40):
        if not is_instance_valid(shot) or shot.finished:
            break
        shot.step(DT)
    assert_float(player.health.health).is_equal(before - 10.0)


func test_return_bullet_is_dodgeable_and_world_blocks_it() -> void:
    _defense()
    _fire(Vector3(0, 1.0, -6), Vector3(0, 1.0, 2))
    var shot := ninja.last_reflected
    assert_object(shot).is_not_null()
    player.global_position.x = 2.0
    var wall := world.add_block(Vector3(0, 1, -3), Vector3(2, 2, 0.2))
    await _frames(1)
    var impacted: Array = []
    shot.impacted.connect(func(collider: Object, _damage: float): impacted.append(collider))
    for i in range(40):
        if not is_instance_valid(shot) or shot.finished:
            break
        shot.step(DT)
    assert_int(impacted.size()).is_equal(1)
    assert_object(impacted[0]).is_same(wall)
    assert_float(player.health.health).is_equal(100.0)


func test_rear_hits_and_melee_bypass_defense() -> void:
    _defense()
    var hit := _fire(Vector3(0, 1.0, 4), Vector3(0, 1.0, -2))
    assert_bool(hit.get("deflected", false)).is_false()
    assert_float(hit.applied).is_equal(10.0)
    var damage := ninja.body_hitbox.receive_hit(DamageInfo.create(12.0, DamageInfo.MELEE, player))
    assert_float(damage).is_equal(12.0)
    assert_float(ninja.health.health).is_equal(BASE.max_health - 22.0)


func test_raising_guard_and_recovery_are_exposed() -> void:
    ninja.brain.on_damaged(player.global_position)
    ninja.guard_cooldown = 0.0
    ninja.step(DT)
    assert_bool(ninja.is_defending()).is_false()
    assert_float(_fire(Vector3(0, 1, -6), Vector3(0, 1, 2)).applied).is_equal(10.0)
    for i in range(65):
        ninja.step(DT)
    assert_bool(ninja.is_defending()).is_false()
    assert_float(_fire(Vector3(0, 1, -6), Vector3(0, 1, 2)).applied).is_equal(10.0)


func test_projectile_reflects_once_and_nondeflectable_still_damages() -> void:
    _defense()
    var shot := DamageProjectile.new()
    world.add_child(shot)
    shot.set_physics_process(false)
    shot.launch(Vector3(0, 1, -1), Vector3.BACK, DamageInfo.create(7.0, DamageInfo.PROJECTILE, player))
    for i in range(5):
        shot.step(DT)
        if shot.deflected:
            break
    assert_bool(shot.deflected).is_true()
    assert_float(shot.direction.z).is_less(0.0)
    assert_float(ninja.health.health).is_equal(BASE.max_health)
    assert_bool(ninja.try_deflect(shot, ninja.position)).is_false()
    shot.queue_free()
    var heavy := DamageProjectile.new()
    world.add_child(heavy)
    heavy.set_physics_process(false)
    heavy.deflectable = false
    heavy.launch(Vector3(0, 1, -1), Vector3.BACK, DamageInfo.create(7.0, DamageInfo.PROJECTILE, player))
    for i in range(5):
        if heavy.finished:
            break
        heavy.step(DT)
    assert_float(ninja.health.health).is_equal(BASE.max_health - 7.0)


func test_three_attacks_telegraph_then_hit_once_and_leave_a_recovery() -> void:
    player.global_position = Vector3(0, 0.91, -1.5)
    await _frames(2)
    ninja.brain.on_damaged(player.global_position)
    ninja.guard_cooldown = 100.0
    var strikes: Array = []
    ninja.attacked.connect(func(_enemy: Enemy, hit: bool): strikes.append(hit))
    var clips: Array = []
    ninja.attack_telegraphed.connect(func(_enemy: Enemy): clips.append(ninja.attack_index))
    for i in range(300):
        ninja.step(DT)
        if strikes.size() == 3:
            break
    assert_array(clips).contains_exactly([0, 1, 2])
    assert_array(strikes).contains_exactly([true, true, true])
    assert_float(player.health.health).is_equal(100.0 - BASE.attack_damage * 3.0)
    assert_int(ninja.attack_phase).is_equal(Enemy.AttackPhase.COOLDOWN)
    assert_bool(ninja.is_defending()).is_false()


func test_world_clock_scales_guard_and_animation_and_death_rewards_once() -> void:
    _defense()
    var age := ninja.guard_age
    var time := ninja.animator.current_animation_position
    WorldClock.set_scale(0.5)
    ninja.step(0.1)
    assert_float(ninja.guard_age - age).is_equal_approx(0.05, 0.001)
    assert_float(ninja.animator.current_animation_position - time).is_equal_approx(0.05, 0.001)
    WorldClock.reset()
    ninja.health.apply_damage(DamageInfo.create(1000, DamageInfo.MELEE, player))
    assert_bool(ninja.is_defending()).is_false()
    assert_int(ninja.head_hitbox.collision_layer).is_equal(0)
    assert_bool(ninja.animator.active).is_false()
    ninja.health.apply_damage(DamageInfo.create(1000, DamageInfo.MELEE, player))
    assert_float(player.energy.energy).is_equal(15.0)
    await _frames(3)
    assert_bool(ninja.ragdoll.started).is_true()
    assert_bool(ninja.ragdoll.simulator.is_simulating_physics()).is_true()


func test_training_console_replaces_dead_opponent_without_duplicates() -> void:
    var arena: NinjaTestRange = auto_free(NinjaTestRange.new())
    world.add_child(arena)
    var old := arena.enemy
    old.health.apply_damage(DamageInfo.create(1000))
    arena.reset_console.interact(player)
    assert_bool(arena.reset_console.last_success).is_true()
    assert_bool(arena.enemy == old).is_false()
    assert_bool(arena.enemy.is_dead()).is_false()
    assert_bool(old.is_inside_tree()).is_false()
    var count := 0
    for child in arena.get_children():
        if child is NinjaEnemy:
            count += 1
    assert_int(count).is_equal(1)

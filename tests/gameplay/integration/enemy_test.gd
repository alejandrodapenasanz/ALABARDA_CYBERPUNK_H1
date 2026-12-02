extends GdUnitTestSuite
## H10 · Enemies in a physics world: three archetypes, patrol on a baked navigation mesh, vision with
## FOV/range/wall occlusion, unreachable routes, tank armor, telegraphed dodgeable attacks, katana
## deflection of enemy shots, one energy reward per kill, Dead Eye and several enemies at once.
## Enemies are stepped manually (auto_process = false) at 60 Hz for deterministic results.

const World = preload("res://tests/gameplay/support/test_world.gd")
const SQUISHY := preload("res://resources/enemies/squishy.tres")
const RANGED := preload("res://resources/enemies/ranged.tres")
const TANK := preload("res://resources/enemies/tank.tres")
const DT := 1.0 / 60.0
const S := EnemyBrain.State
const NORMAL_WAIT := 1.3

var world: World
var player: PlayerController


func before_test() -> void:
    World.release_all()
    WorldClock.reset()
    world = auto_free(World.new())
    add_child(world)
    world.add_floor()


func after_test() -> void:
    WorldClock.reset()
    World.release_all()


func _frames(count: int) -> void:
    for i in range(count):
        await get_tree().physics_frame


func _steps(enemies: Array, seconds: float) -> void:
    for i in range(int(round(seconds / DT))):
        for enemy in enemies:
            enemy.step(DT)


func _spawn_player(pos: Vector3) -> void:
    player = world.spawn_player(pos)
    await _frames(10)


func _face(enemy: Enemy, point: Vector3) -> void:
    var to := point - enemy.global_position
    enemy.rotation.y = atan2(-to.x, -to.z)


func _space() -> PhysicsDirectSpaceState3D:
    return world.get_world_3d().direct_space_state


func test_three_archetypes_have_readable_bodies_hitboxes_and_aimbot_heads() -> void:
    var squishy := world.spawn_enemy(SQUISHY, Vector3(-4, 0, -6))
    var ranged := world.spawn_enemy(RANGED, Vector3(0, 0, -6))
    var tank := world.spawn_enemy(TANK, Vector3(4, 0, -6))
    await _frames(2)
    var heads := get_tree().get_nodes_in_group(Hitbox.HEAD_GROUP)
    for enemy in [squishy, ranged, tank]:
        assert_bool(heads.has(enemy.head_hitbox)).is_true()
        assert_bool(enemy.is_in_group(Enemy.GROUP)).is_true()
        assert_int(enemy.state()).is_equal(S.PATROL)
        assert_int(enemy.collision_layer).is_equal(PhysicsLayers.ENEMY)
    assert_float(squishy.health.health).is_equal(60.0)
    assert_float(ranged.health.health).is_equal(80.0)
    assert_float(tank.health.health).is_equal(150.0)
    assert_float(tank.health.armor).is_equal(100.0)
    assert_int(tank.armor_parts.size()).is_greater_equal(3)
    assert_int(squishy.armor_parts.size()).is_equal(0)
    # silhouettes differ by volume: tank widest, squishy slimmest
    assert_float(tank.archetype.body_radius_m).is_greater(ranged.archetype.body_radius_m)
    assert_float(ranged.archetype.body_radius_m).is_greater(squishy.archetype.body_radius_m)
    var hit := Hitscan.fire(_space(), Vector3(-4, squishy.head_hitbox.aim_point().y, 0),
            Vector3(-4, squishy.head_hitbox.aim_point().y, -20), DamageInfo.create(10.0))
    assert_str(String(hit.zone)).is_equal("head")


func test_patrol_walks_navmesh_around_wall_between_points() -> void:
    world.add_block(Vector3(0, 1.5, -5), Vector3(8, 3, 0.6))
    world.bake_navigation()
    assert_bool(await world.await_navigation_sync()).is_true()
    var enemy := world.spawn_enemy(SQUISHY, Vector3(0, 0, -1), [Vector3(0, 0, -1), Vector3(0, 0, -9)])
    await _frames(2)
    var crossed_wall := false
    var reached := false
    for i in range(int(25.0 / DT)):
        enemy.step(DT)
        var p := enemy.global_position
        if absf(p.z + 5.0) < 0.3 and absf(p.x) < 4.0:
            crossed_wall = true
        if Vector2(p.x, p.z + 9.0).length() < 1.0:
            reached = true
            break
    assert_bool(crossed_wall).is_false()
    assert_bool(reached).is_true()
    assert_int(enemy.state()).is_equal(S.PATROL)
    assert_bool(enemy.route_failed_flag).is_false()
    var back := false
    for i in range(int(15.0 / DT)):  # waits at the point, then walks around the wall back to the first
        enemy.step(DT)
        if Vector2(enemy.global_position.x, enemy.global_position.z + 1.0).length() < 1.0:
            back = true
            break
    assert_bool(back).is_true()


func test_vision_needs_cone_range_and_clear_line() -> void:
    await _spawn_player(Vector3(0, 1.0, -8))
    var front := world.spawn_enemy(SQUISHY, Vector3(-6, 0, 0))
    var behind_wall := world.spawn_enemy(SQUISHY, Vector3(6, 0, 0))
    var back_turned := world.spawn_enemy(SQUISHY, Vector3(0, 0, 4))
    var too_far := world.spawn_enemy(SQUISHY, Vector3(0, 0, -30))
    world.add_block(Vector3(3, 1.5, -4), Vector3(0.4, 3, 3))  # wall between behind_wall and player
    await _frames(2)
    for enemy in [front, behind_wall, too_far]:
        _face(enemy, player.global_position)
    back_turned.rotation.y = PI  # faces +Z, away from the player
    _steps([front, behind_wall, back_turned, too_far], 2.0)
    assert_int(front.state()).is_equal(S.COMBAT)
    assert_int(behind_wall.state()).is_equal(S.PATROL)
    assert_int(back_turned.state()).is_equal(S.PATROL)
    assert_int(too_far.state()).is_equal(S.PATROL)
    assert_float(behind_wall.brain.awareness).is_equal(0.0)


func test_unreachable_goal_reports_no_route_and_never_crosses_walls() -> void:
    var box_center := Vector3(0, 0, -10)
    for spec in [[Vector3(0, 1.5, -12.3), Vector3(5, 3, 0.4)], [Vector3(0, 1.5, -7.7), Vector3(5, 3, 0.4)],
            [Vector3(-2.3, 1.5, -10), Vector3(0.4, 3, 5)], [Vector3(2.3, 1.5, -10), Vector3(0.4, 3, 5)]]:
        world.add_block(spec[0], spec[1])
    world.bake_navigation()
    assert_bool(await world.await_navigation_sync()).is_true()
    var enemy := world.spawn_enemy(SQUISHY, Vector3(0, 0, 0), [box_center, Vector3(4, 0, 2)])
    await _frames(2)
    var failures := [0]
    enemy.route_failed.connect(func(_e: Enemy): failures[0] += 1)
    var entered := false
    for i in range(int(8.0 / DT)):
        enemy.step(DT)
        var p := enemy.global_position
        entered = entered or (absf(p.x) < 2.1 and p.z < -7.9 and p.z > -12.1)
    assert_bool(entered).is_false()
    assert_int(failures[0]).is_greater_equal(1)
    assert_int(enemy.state()).is_equal(S.PATROL)
    assert_float(Vector2(enemy.global_position.x - 4.0, enemy.global_position.z - 2.0).length()).is_less(1.5)


func test_tank_armor_absorbs_then_breaks_visibly() -> void:
    var tank := world.spawn_enemy(TANK, Vector3(0, 0, -6))
    await _frames(2)
    for part in tank.armor_parts:
        assert_bool(part.visible).is_true()
    var chest := Vector3(0, 1.0, 0)
    for i in range(2):
        Hitscan.fire(_space(), chest, chest + Vector3(0, 0, -20), DamageInfo.create(40.0))
    assert_float(tank.health.health).is_equal(150.0)
    assert_float(tank.health.armor).is_equal(20.0)
    for part in tank.armor_parts:
        assert_bool(part.visible).is_true()
    Hitscan.fire(_space(), chest, chest + Vector3(0, 0, -20), DamageInfo.create(40.0))
    assert_float(tank.health.armor).is_equal(0.0)
    assert_float(tank.health.health).is_equal(130.0)
    for part in tank.armor_parts:
        assert_bool(part.visible).is_false()


func test_ranged_telegraphs_then_fires_projectile_that_hits_a_still_player() -> void:
    await _spawn_player(Vector3(0, 1.0, -10))
    var ranged := world.spawn_enemy(RANGED, Vector3(0, 0, 0))
    await _frames(2)
    _face(ranged, player.global_position)
    var telegraphs := [0]
    ranged.attack_telegraphed.connect(func(_e: Enemy): telegraphs[0] += 1)
    for i in range(int(4.0 / DT)):
        ranged.step(DT)
        if ranged.attack_phase == Enemy.AttackPhase.WINDUP:
            break
    assert_int(ranged.state()).is_equal(S.COMBAT)
    assert_int(telegraphs[0]).is_equal(1)
    assert_bool(ranged.telegraph.visible).is_true()
    assert_object(ranged.last_projectile).is_null()  # no shot during the wind-up
    _steps([ranged], RANGED.windup_s + 0.02)
    assert_object(ranged.last_projectile).is_not_null()
    assert_bool(ranged.telegraph.visible).is_false()
    var shot := ranged.last_projectile
    for i in range(120):
        if not is_instance_valid(shot) or shot.finished:
            break
        shot.step(DT)
    assert_float(player.health.health).is_equal(100.0 - RANGED.attack_damage)


func test_ranged_shot_can_be_dodged_after_aim_freezes() -> void:
    await _spawn_player(Vector3(0, 1.0, -12))
    var ranged := world.spawn_enemy(RANGED, Vector3(0, 0, 0))
    await _frames(2)
    _face(ranged, player.global_position)
    for i in range(int(4.0 / DT)):
        ranged.step(DT)
        if ranged.attack_phase == Enemy.AttackPhase.WINDUP and ranged.attack_left <= RANGED.aim_freeze_s:
            break
    player.global_position += Vector3(2.5, 0, 0)  # sidestep once the aim is frozen
    await get_tree().process_frame  # flush the transform of the player's hitbox to the physics server
    _steps([ranged], RANGED.aim_freeze_s + 0.02)
    var shot := ranged.last_projectile
    assert_object(shot).is_not_null()
    for i in range(120):
        if not is_instance_valid(shot) or shot.finished:
            break
        shot.step(DT)
    assert_float(player.health.health).is_equal(100.0)


func test_melee_windup_is_visible_and_dodgeable() -> void:
    await _spawn_player(Vector3(0, 1.0, -1.6))
    var squishy := world.spawn_enemy(SQUISHY, Vector3(0, 0, 0))
    await _frames(2)
    _face(squishy, player.global_position)
    squishy.brain.on_damaged(player.global_position)
    squishy.step(DT)
    assert_int(squishy.attack_phase).is_equal(Enemy.AttackPhase.WINDUP)
    assert_bool(squishy.telegraph.visible).is_true()
    player.global_position = Vector3(0, 1.0, -5.5)  # dash out of reach during the wind-up
    _steps([squishy], SQUISHY.windup_s + 0.02)
    assert_int(squishy.attack_phase).is_equal(Enemy.AttackPhase.COOLDOWN)
    assert_float(player.health.health).is_equal(100.0)
    player.global_position = Vector3(0, 1.0, -1.6)
    _face(squishy, player.global_position)
    for i in range(int(3.0 / DT)):
        squishy.step(DT)
        if player.health.health < 100.0:
            break
    assert_float(player.health.health).is_equal(100.0 - SQUISHY.attack_damage)


func test_katana_deflects_enemy_shot_and_kill_rewards_energy_once() -> void:
    await _spawn_player(Vector3(0, 1.0, -10))
    player.select_slot(0)
    for frame in range(60):
        if not player.weapon.attack_machine.is_busy():
            break
        await get_tree().process_frame
    var fragile := RANGED.duplicate() as EnemyArchetype
    fragile.max_health = 10.0
    var ranged := world.spawn_enemy(fragile, Vector3(0, 0, 0))
    await _frames(2)
    _face(ranged, player.global_position)
    player.look_at(Vector3(0, player.global_position.y, 0))
    player.camera.look_at(ranged.global_position + Vector3(0, 1.0, 0))
    player.set_secondary_held(true)
    for i in range(int(4.0 / DT)):
        ranged.step(DT)
        if ranged.last_projectile != null:
            break
    var shot := ranged.last_projectile
    assert_object(shot).is_not_null()
    for i in range(240):
        if not is_instance_valid(shot) or shot.finished:
            break
        player.set_secondary_held(true)
        shot.step(DT)
    assert_bool(ranged.is_dead()).is_true()
    assert_float(player.health.health).is_equal(100.0)
    assert_float(player.energy.energy).is_equal(15.0)
    ranged.health.apply_damage(DamageInfo.create(50.0, DamageInfo.HITSCAN, player))
    assert_float(player.energy.energy).is_equal(15.0)


func test_player_kill_rewards_once_and_corpse_stops_acting() -> void:
    await _spawn_player(Vector3(0, 1.0, -4))
    var squishy := world.spawn_enemy(SQUISHY, Vector3(0, 0, 0))
    await _frames(2)
    var defeats := [0]
    squishy.defeated.connect(func(_e: Enemy): defeats[0] += 1)
    for i in range(3):
        squishy.body_hitbox.receive_hit(DamageInfo.create(30.0, DamageInfo.HITSCAN, player))
    assert_bool(squishy.is_dead()).is_true()
    assert_int(squishy.state()).is_equal(S.DEAD)
    assert_int(defeats[0]).is_equal(1)
    assert_float(player.energy.energy).is_equal(15.0)
    assert_int(squishy.body_hitbox.collision_layer).is_equal(0)
    assert_int(squishy.head_hitbox.collision_layer).is_equal(0)
    var before := squishy.global_position
    _face(squishy, player.global_position)
    _steps([squishy], 2.0)
    assert_vector(squishy.global_position).is_equal(before)
    assert_float(player.health.health).is_equal(100.0)
    assert_float(player.energy.energy).is_equal(15.0)


func test_damage_from_behind_reveals_the_player() -> void:
    await _spawn_player(Vector3(0, 1.0, 6))
    var squishy := world.spawn_enemy(SQUISHY, Vector3(0, 0, 0))
    await _frames(2)
    squishy.rotation.y = 0.0  # looks toward -Z, the player is behind it
    _steps([squishy], 0.5)
    assert_int(squishy.state()).is_equal(S.PATROL)
    squishy.body_hitbox.receive_hit(DamageInfo.create(5.0, DamageInfo.HITSCAN, player))
    assert_int(squishy.state()).is_equal(S.COMBAT)
    _steps([squishy], 1.0)
    var to_player := (player.global_position - squishy.global_position)
    to_player.y = 0.0
    assert_float(rad_to_deg(squishy.forward().angle_to(to_player))).is_less(30.0)


func test_dead_eye_world_clock_halves_enemy_movement_and_timers() -> void:
    var normal := world.spawn_enemy(SQUISHY, Vector3(-3, 0, 0), [Vector3(-3, 0, 0), Vector3(-3, 0, -20)])
    var slowed := world.spawn_enemy(SQUISHY, Vector3(3, 0, 0), [Vector3(3, 0, 0), Vector3(3, 0, -20)])
    await _frames(3)
    _steps([normal, slowed], NORMAL_WAIT)  # both leave the first point after the same patrol wait
    var start_n := normal.global_position.z
    var start_s := slowed.global_position.z
    _steps([normal], 2.0)
    WorldClock.set_scale(0.5)
    _steps([slowed], 2.0)
    WorldClock.reset()
    var moved_n := absf(normal.global_position.z - start_n)
    var moved_s := absf(slowed.global_position.z - start_s)
    assert_float(moved_n).is_greater(1.5)
    assert_float(moved_s / moved_n).is_between(0.4, 0.6)


func test_three_archetypes_engage_together_and_each_kill_pays_once() -> void:
    await _spawn_player(Vector3(0, 1.0, -9))
    var enemies := [world.spawn_enemy(SQUISHY, Vector3(-5, 0, 0)), world.spawn_enemy(RANGED, Vector3(0, 0, 0)),
            world.spawn_enemy(TANK, Vector3(5, 0, 0))]
    await _frames(2)
    for enemy in enemies:
        _face(enemy, player.global_position)
    _steps(enemies, 3.0)
    for enemy in enemies:
        assert_int(enemy.state()).is_equal(S.COMBAT)
    var energy_before := player.energy.energy
    for enemy in enemies:
        var guard := 0
        while not enemy.is_dead() and guard < 20:
            enemy.body_hitbox.receive_hit(DamageInfo.create(60.0, DamageInfo.HITSCAN, player))
            guard += 1
    assert_float(player.energy.energy - energy_before).is_equal(45.0)
    for enemy in enemies:
        enemy.health.apply_damage(DamageInfo.create(60.0, DamageInfo.HITSCAN, player))
    assert_float(player.energy.energy - energy_before).is_equal(45.0)

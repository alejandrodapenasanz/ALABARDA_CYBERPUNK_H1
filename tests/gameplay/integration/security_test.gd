extends GdUnitTestSuite
## H12 · Cameras, alarm panels, corpses and alert scope in a physics world. Cameras, panels and enemies
## are stepped at 60 Hz (auto_process off) so every timing is deterministic.

const World = preload("res://tests/gameplay/support/test_world.gd")
const SQUISHY := preload("res://resources/enemies/squishy.tres")
const TANK := preload("res://resources/enemies/tank.tres")
const DT := 1.0 / 60.0
const S := EnemyBrain.State

var world: World
var player: PlayerController
var config: SecurityConfig


func before_test() -> void:
    World.release_all()
    WorldClock.reset()
    world = auto_free(World.new())
    add_child(world)
    world.add_floor()
    config = SecurityConfig.new()
    config.camera_sweep_deg = 0.0  # fixed cameras unless a test sweeps


func after_test() -> void:
    World.release_all()


func _frames(count: int) -> void:
    for i in range(count):
        await get_tree().physics_frame


func _spawn_player(pos: Vector3) -> void:
    player = world.spawn_player(pos)
    await _frames(10)


func _step_all(nodes: Array, seconds: float) -> void:
    for i in range(int(round(seconds / DT))):
        for node in nodes:
            if is_instance_valid(node):
                node.step(DT)


func _face(enemy: Enemy, point: Vector3) -> void:
    var to := point - enemy.global_position
    enemy.rotation.y = atan2(-to.x, -to.z)


func test_camera_sees_inside_cone_only_and_walls_block_it() -> void:
    await _spawn_player(Vector3(0, 1.0, -7))
    var camera := world.spawn_camera(Vector3(0, 3, 0), 0.0, config)
    await _frames(2)
    var detect := config.camera_detect_time_at(camera.lens_position().distance_to(player.camera.global_position))
    _step_all([camera], detect * 0.6)
    assert_bool(camera.sees_player).is_true()
    assert_float(camera.awareness).is_between(0.4, 0.8)  # progressive, not instant
    assert_int(camera.state).is_equal(SecurityCamera.State.ACTIVE)
    _step_all([camera], detect * 0.5)
    assert_int(camera.state).is_equal(SecurityCamera.State.ALERT)
    assert_int(camera.spot_count).is_equal(1)
    # out of the cone: decays back to ACTIVE
    var side := world.spawn_camera(Vector3(20, 3, 0), 0.0, config)
    player.global_position = Vector3(26, 1.0, -2.5)  # 67° off its axis, FOV 60°
    await get_tree().process_frame
    _step_all([side], 2.0)
    assert_bool(side.sees_player).is_false()
    assert_float(side.awareness).is_equal(0.0)
    # wall between camera and player: never seen
    var walled := world.spawn_camera(Vector3(-20, 3, 0), 0.0, config)
    world.add_block(Vector3(-20, 1.5, -4), Vector3(4, 3, 0.4))
    player.global_position = Vector3(-20, 1.0, -7)
    await _frames(2)
    _step_all([walled], 3.0)
    assert_bool(walled.sees_player).is_false()
    assert_int(walled.spot_count).is_equal(0)


func test_camera_sweeps_and_tracks_the_player() -> void:
    await _spawn_player(Vector3(30, 1.0, 30))  # far away, never seen
    var sweeping := SecurityConfig.new()
    var camera := world.spawn_camera(Vector3(0, 3, 0), 0.0, sweeping)
    await _frames(2)
    var seen_min := 0.0
    var seen_max := 0.0
    for i in range(int(12.0 / DT)):
        camera.step(DT)
        seen_min = minf(seen_min, camera.yaw_offset)
        seen_max = maxf(seen_max, camera.yaw_offset)
    var half := deg_to_rad(sweeping.camera_sweep_deg) * 0.5
    assert_float(seen_max).is_equal_approx(half, 0.01)
    assert_float(seen_min).is_equal_approx(-half, 0.01)


func test_alarm_arms_from_camera_and_triggers_exactly_once_globally() -> void:
    await _spawn_player(Vector3(0, 1.0, -7))
    var network := world.spawn_network(config)
    var panel := world.spawn_panel(Vector3(10, 1.2, 10), Vector3.BACK, config)
    var camera := world.spawn_camera(Vector3(0, 3, 0), 0.0, config)
    network.register_panel(panel)
    network.register_camera(camera, panel)
    var near := world.spawn_enemy(SQUISHY, Vector3(5, 0, 5))
    var far := world.spawn_enemy(TANK, Vector3(-25, 0, 25))  # outside the local radius
    for enemy in [near, far]:
        network.register_enemy(enemy)
    await _frames(2)
    for enemy in [near, far]:
        _face(enemy, enemy.global_position + Vector3(0, 0, 5))
    var triggered := []
    panel.triggered.connect(func(p: AlarmPanel): triggered.append(p))
    _step_all([camera], 2.0)
    assert_int(camera.state).is_equal(SecurityCamera.State.ALERT)
    assert_int(panel.state).is_equal(AlarmPanel.State.ARMING)
    assert_int(near.state()).is_equal(S.INVESTIGATE)  # local scope
    assert_int(near.brain.last_clue).is_equal(EnemyBrain.Clue.CAMERA)
    assert_int(far.state()).is_equal(S.PATROL)
    assert_str(network.alarm_text()).contains("ARMÁNDOSE")
    _step_all([panel], config.alarm_arm_s - 0.2)
    assert_bool(network.general_alarm).is_false()
    _step_all([panel], 0.3)
    assert_int(panel.state).is_equal(AlarmPanel.State.TRIGGERED)
    assert_bool(network.general_alarm).is_true()
    assert_int(far.state()).is_equal(S.SEARCH)  # global scope: everyone hunts
    assert_bool(far.brain.general_alarm and near.brain.general_alarm).is_true()
    # it never triggers again: re-arming is refused and more time changes nothing
    assert_bool(panel.arm(camera)).is_false()
    _step_all([panel, camera], 5.0)
    assert_int(triggered.size()).is_equal(1)
    assert_int(panel.trigger_count).is_equal(1)
    assert_int(network.general_alarm_count).is_equal(1)
    panel.interact(player)  # a triggered panel cannot be undone
    assert_int(panel.state).is_equal(AlarmPanel.State.TRIGGERED)


func test_neutralize_with_f_before_trigger_disables_panel_and_linked_cameras() -> void:
    await _spawn_player(Vector3(0, 1.0, 0))
    var network := world.spawn_network(config)
    var panel := world.spawn_panel(Vector3(0, 1.5, -2), Vector3.BACK, config)
    var camera := world.spawn_camera(Vector3(8, 3, 8), atan2(8.0, 8.0), config)
    var other_panel := world.spawn_panel(Vector3(-10, 1.5, 10), Vector3.BACK, config)
    var other_camera := world.spawn_camera(Vector3(-8, 3, 8), atan2(-8.0, 8.0), config)
    network.register_panel(panel)
    network.register_panel(other_panel)
    network.register_camera(camera, panel)
    network.register_camera(other_camera, other_panel)
    await _frames(3)
    assert_bool(panel.arm(camera)).is_true()
    _step_all([panel], 1.5)
    assert_int(panel.state).is_equal(AlarmPanel.State.ARMING)
    player.look(Vector2.ZERO)
    await _frames(2)
    assert_bool(player.try_interact()).is_true()  # real F path: interaction ray on the panel
    assert_int(panel.state).is_equal(AlarmPanel.State.DISABLED)
    assert_int(camera.state).is_equal(SecurityCamera.State.DISABLED)
    assert_int(other_camera.state).is_not_equal(SecurityCamera.State.DISABLED)  # only its linked cameras
    _step_all([panel, camera], config.alarm_arm_s + 2.0)
    assert_bool(network.general_alarm).is_false()
    assert_int(panel.trigger_count).is_equal(0)
    assert_int(camera.spot_count).is_equal(0)  # disabled: never sees the player in front of it
    assert_bool(panel.arm(camera)).is_false()


func test_destroyed_camera_stops_watching_and_grants_no_energy() -> void:
    await _spawn_player(Vector3(0, 1.0, -7))
    var network := world.spawn_network(config)
    var panel := world.spawn_panel(Vector3(10, 1.2, 10), Vector3.BACK, config)
    var camera := world.spawn_camera(Vector3(0, 3, 0), 0.0, config)
    network.register_panel(panel)
    network.register_camera(camera, panel)
    await _frames(3)
    assert_bool(get_tree().get_nodes_in_group(Hitbox.HEAD_GROUP).has(camera.hitbox)).is_false()
    var energy_before := player.energy.energy
    var kills := []
    player.kill_confirmed.connect(func(victim: HealthComponent, _g: float): kills.append(victim))
    var aim := camera.hitbox.aim_point()
    var from := player.camera.global_position
    var shot := Hitscan.fire(player.get_world_3d().direct_space_state, from, from + (aim - from) * 2.0,
            DamageInfo.create(config.camera_health + 10.0, DamageInfo.HITSCAN, player), [player.hitbox.get_rid()])
    assert_bool(shot.collider == camera.hitbox).is_true()  # weapons hit it (not blocked, HITBOX layer)
    assert_int(camera.state).is_equal(SecurityCamera.State.DESTROYED)
    assert_float(player.energy.energy).is_equal(energy_before)
    assert_array(kills).is_empty()
    _step_all([camera, panel], 4.0)
    assert_int(camera.spot_count).is_equal(0)
    assert_int(panel.state).is_equal(AlarmPanel.State.IDLE)


func test_patrol_finds_corpse_once_alerts_and_runs_to_raise_the_alarm() -> void:
    await _spawn_player(Vector3(25, 1.0, 25))  # far, out of sight
    var network := world.spawn_network(config)
    var panel := world.spawn_panel(Vector3(-6, 1.2, -1), Vector3.RIGHT, config)
    network.register_panel(panel)
    var victim := world.spawn_enemy(SQUISHY, Vector3(0, 0, -6))
    var finder := world.spawn_enemy(SQUISHY, Vector3(0, 0, 0))
    var ally := world.spawn_enemy(SQUISHY, Vector3(6, 0, 6))  # within comm radius, looking away
    var hidden := world.spawn_enemy(SQUISHY, Vector3(-14, 0, -14))
    world.add_block(Vector3(-14, 1.5, -11), Vector3(4, 3, 0.4))  # wall between hidden and the corpse
    for enemy in [victim, finder, ally, hidden]:
        network.register_enemy(enemy)
    await _frames(2)
    _face(finder, victim.global_position)
    _face(ally, ally.global_position + Vector3(10, 0, 0))
    _face(hidden, Vector3(0, 0, -6))
    victim.health.apply_damage(DamageInfo.create(500.0, DamageInfo.MELEE, player))
    assert_bool(get_tree().get_nodes_in_group(Enemy.CORPSE_GROUP).has(victim)).is_true()
    var found := []
    for enemy in [finder, ally, hidden]:
        enemy.corpse_found.connect(func(e: Enemy, c: Enemy, _at: Vector3): found.append([e, c]))
    _step_all([finder, ally, hidden], 0.3)
    assert_int(found.size()).is_equal(1)  # discovered once, by the one that sees it
    assert_bool(found[0][0] == finder).is_true()
    assert_bool(victim.discovered).is_true()
    assert_int(finder.brain.last_clue).is_equal(EnemyBrain.Clue.CORPSE)
    assert_int(finder.brain.alert_level).is_equal(1)
    assert_int(ally.state()).is_equal(S.INVESTIGATE)  # told by the finder (comm radius)
    assert_int(hidden.state()).is_equal(S.PATROL)  # too far and the wall hides the corpse
    assert_bool(network.runner == finder).is_true()
    assert_bool(finder.is_running_to_alarm()).is_true()
    var reached := false
    for i in range(int(6.0 / DT)):
        for enemy in [finder, ally, hidden, panel]:
            enemy.step(DT)
        if panel.state == AlarmPanel.State.ARMING:
            reached = true
            break
    assert_bool(reached).is_true()
    assert_bool(panel.armed_by == finder).is_true()
    assert_bool(network.has_runner()).is_false()


func test_ally_communication_and_tanks_never_run_and_killing_the_runner_stops_the_alarm() -> void:
    await _spawn_player(Vector3(0, 1.0, -8))
    var network := world.spawn_network(config)
    var panel := world.spawn_panel(Vector3(0, 1.2, 19.5), Vector3.FORWARD, config)
    network.register_panel(panel)
    var tank := world.spawn_enemy(TANK, Vector3(0, 0, 0))
    var ally := world.spawn_enemy(SQUISHY, Vector3(8, 0, 4))
    var far := world.spawn_enemy(SQUISHY, Vector3(-24, 0, 20))
    for enemy in [tank, ally, far]:
        network.register_enemy(enemy)
    await _frames(2)
    _face(ally, ally.global_position + Vector3(10, 0, 10))
    _face(far, far.global_position + Vector3(-10, 0, 0))
    tank.brain.on_damaged(player.global_position)  # tank enters combat
    assert_int(tank.state()).is_equal(S.COMBAT)
    assert_int(ally.state()).is_equal(S.INVESTIGATE)
    assert_int(ally.brain.last_clue).is_equal(EnemyBrain.Clue.ALLY)
    assert_int(far.state()).is_equal(S.PATROL)
    assert_object(network.runner).is_null()  # tanks never run to alarms
    ally.brain.on_damaged(player.global_position)  # the squishy enters combat: it runs
    assert_bool(network.runner == ally).is_true()
    _step_all([ally, panel], 0.5)
    assert_bool(ally.is_running_to_alarm()).is_true()
    assert_int(ally.attack_phase).is_equal(Enemy.AttackPhase.IDLE)  # no attacks while running
    ally.health.apply_damage(DamageInfo.create(500.0, DamageInfo.MELEE, player))
    assert_bool(network.has_runner()).is_false()
    _step_all([tank, panel], 6.0)
    assert_int(panel.state).is_equal(AlarmPanel.State.IDLE)
    assert_bool(network.general_alarm).is_false()


func test_local_alert_is_reversible_but_general_alarm_blocks_stealth_recovery() -> void:
    await _spawn_player(Vector3(0, 1.0, -30))
    world.add_block(Vector3(0, 1.5, -20), Vector3(20, 3, 0.6))  # the player stays hidden behind it
    var network := world.spawn_network(config)
    var local_enemy := world.spawn_enemy(SQUISHY, Vector3(0, 0, 0), [Vector3(0, 0, 0), Vector3(4, 0, 0)])
    network.register_enemy(local_enemy)
    await _frames(2)
    network.local_alert(Vector3.ZERO, config.local_alert_radius_m, Vector3(3, 0, 3), EnemyBrain.Clue.CAMERA)
    assert_int(local_enemy.state()).is_equal(S.INVESTIGATE)
    var recovered := false
    for i in range(int(30.0 / DT)):
        local_enemy.step(DT)
        if local_enemy.state() == S.PATROL:
            recovered = true
            break
    assert_bool(recovered).is_true()  # local alert: stealth recovered
    assert_str(network.stealth_text()).is_equal("SIGILO · OCULTO")
    network.raise_general_alarm(Vector3(3, 0, 3))
    assert_int(local_enemy.state()).is_equal(S.SEARCH)
    var history_before := local_enemy.brain.history.size()
    _step_all([local_enemy], 60.0)
    var after := local_enemy.brain.history.slice(history_before)
    assert_bool(after.any(func(t: Vector2i): return t.y == S.RETURN or t.y == S.PATROL)).is_false()
    assert_int(local_enemy.state()).is_equal(S.SEARCH)
    assert_str(network.stealth_text()).contains("PERDIDO")
    # immediate detection under general alarm
    player.global_position = local_enemy.global_position + Vector3(0, 1.0, -6)
    await get_tree().process_frame
    _face(local_enemy, player.global_position)
    local_enemy.step(DT)
    assert_int(local_enemy.state()).is_equal(S.COMBAT)
    network.raise_general_alarm(Vector3.ZERO)
    assert_int(network.general_alarm_count).is_equal(1)

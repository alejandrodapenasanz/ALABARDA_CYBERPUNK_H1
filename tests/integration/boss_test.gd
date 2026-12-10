extends GdUnitTestSuite
## B6 · H20 · Yakuza boss on a test world: phase change at the threshold and only once (invulnerable
## transition), deterministic pattern cycles that change in phase 2, every attack telegraphed before it
## lands, shurikens stopped by pillars (no tunnelling), close slash, Dead Eye, single death that clears
## the shurikens and pays the kill energy once.

const World = preload("res://tests/support/test_world.gd")

var world: Node3D
var player: PlayerController


func before_test() -> void:
    World.release_all()
    WorldClock.reset()
    world = World.new()
    add_child(world)
    world.add_floor()
    player = world.spawn_player(Vector3(0, 1.0, 8))
    player.health.auto_process = false
    await get_tree().physics_frame


func after_test() -> void:
    WorldClock.reset()
    if is_instance_valid(world):
        world.free()


func _boss(at: Vector3 = Vector3.ZERO, config: BossConfig = null) -> YakuzaBoss:
    var boss := YakuzaBoss.new()
    boss.auto_process = false
    if config != null:
        boss.config = config
    boss.position = at
    boss.target = player
    world.add_child(boss)
    for point in [at, at + Vector3(-4, 0, 0), at + Vector3(4, 0, 0)]:
        boss.anchors.append(point)
    return boss


## Steps the boss `seconds` at 60 Hz (physics frames keep shurikens and bodies moving).
func _run(boss: YakuzaBoss, seconds: float) -> void:
    for i in range(int(seconds * 60.0)):
        boss.step(1.0 / 60.0)
        await get_tree().physics_frame


func _hit(boss: YakuzaBoss, amount: float) -> float:
    return boss.health.apply_damage(DamageInfo.create(amount, DamageInfo.HITSCAN, player))


func test_default_config_is_valid_and_bad_values_are_rejected() -> void:
    var config: BossConfig = YakuzaBoss.DEFAULT_CONFIG
    assert_array(config.validation_errors()).is_empty()
    var bad: BossConfig = config.duplicate()
    bad.phase_2_threshold = 1.2
    bad.fan_count = 0
    var cycle: Array[String] = ["fan", "teleport"]
    bad.phase_1_patterns = cycle
    assert_int(bad.validation_errors().size()).is_greater_equal(3)
    var same: BossConfig = config.duplicate()
    same.phase_2_patterns = config.phase_1_patterns.duplicate()
    assert_array(same.validation_errors()).contains(["phase 2 must change the pattern cycle"])


func test_inactive_boss_does_nothing_until_activated_or_hit() -> void:
    var boss := _boss()
    await _run(boss, 2.0)
    assert_int(boss.state).is_equal(YakuzaBoss.State.INACTIVE)
    assert_array(get_tree().get_nodes_in_group(Shuriken.GROUP)).is_empty()
    assert_float(_hit(boss, 10)).is_equal(10.0)  # a hit counts and starts the fight
    assert_bool(boss.is_active()).is_true()
    assert_bool(boss.activate()).is_false()  # only once


func test_phase_changes_once_at_the_threshold_with_an_invulnerable_transition() -> void:
    var boss := _boss()
    var phases: Array[int] = []
    boss.phase_changed.connect(func(p: int): phases.append(p))
    boss.activate(player)
    var max_hp := boss.health.max_health
    _hit(boss, max_hp * 0.49)
    assert_int(boss.phase).is_equal(1)
    _hit(boss, max_hp * 0.02)  # crosses 50 %
    assert_int(boss.phase).is_equal(2)
    assert_int(boss.state).is_equal(YakuzaBoss.State.TRANSITION)
    assert_float(_hit(boss, 50)).is_equal(0.0)  # transition is invulnerable
    await _run(boss, boss.config.phase_transition_s + 0.1)
    assert_float(_hit(boss, 50)).is_greater(0.0)
    _hit(boss, 1)
    assert_array(phases).is_equal([2])
    assert_int(boss.phase_change_count).is_equal(1)


func test_patterns_are_deterministic_telegraphed_and_change_in_phase_2() -> void:
    var boss := _boss()
    var events: Array[String] = []
    boss.attack_telegraphed.connect(func(p: String): events.append("T:" + p))
    boss.shuriken_thrown.connect(func(_s: Shuriken): events.append("S"))
    player.health.invulnerable = true
    boss.activate(player)
    var saw_lines := false
    for i in range(int(12.0 * 60)):
        boss.step(1.0 / 60.0)
        if boss.state == YakuzaBoss.State.WINDUP and boss.telegraph_visible():
            saw_lines = true
        await get_tree().physics_frame
    assert_bool(saw_lines).is_true()
    assert_array(boss.history.slice(0, 4)).is_equal(["fan", "burst", "fan", "burst"])
    # every group of shurikens comes after its telegraph
    assert_str(events[0]).is_equal("T:fan")
    for i in range(events.size()):
        if events[i] == "S":
            assert_bool(events.slice(0, i).any(func(e): return e.begins_with("T:"))).is_true()
    boss.history.clear()
    _hit(boss, boss.health.max_health * 0.6)
    await _run(boss, boss.config.phase_transition_s + 11.0)
    assert_array(boss.history.slice(0, 4)).is_equal(["fan", "dash", "burst", "fan"])
    assert_int(boss.config.phase_2_fan_count).is_greater(boss.config.fan_count)


func test_fan_hits_an_exposed_player_with_shurikens() -> void:
    var boss := _boss()
    boss.activate(player)
    await _run(boss, boss.config.intro_s + boss.config.recovery_s + boss.config.windup_s + 1.2)
    assert_float(player.health.health).is_less(100.0)


func test_shurikens_stop_on_a_pillar_and_never_pass_through() -> void:
    world.add_block(Vector3(0, 2, 4), Vector3(3, 4, 1))  # pillar between boss and player
    var boss := _boss()
    var thrown: Array[Shuriken] = []
    boss.shuriken_thrown.connect(func(s: Shuriken): thrown.append(s))
    boss.activate(player)
    await _run(boss, 6.0)
    assert_int(thrown.size()).is_greater(0)
    assert_float(player.health.health).is_equal(100.0)


func test_aim_freezes_before_release_so_a_sidestep_dodges() -> void:
    var config: BossConfig = YakuzaBoss.DEFAULT_CONFIG.duplicate()
    config.fan_count = 1
    config.phase_1_patterns = ["fan"]
    var boss := _boss(Vector3.ZERO, config)
    boss.activate(player)
    while boss.state != YakuzaBoss.State.WINDUP:
        boss.step(1.0 / 60.0)
        await get_tree().physics_frame
    while boss.state_left > config.aim_freeze_s * 0.5:
        boss.step(1.0 / 60.0)
        await get_tree().physics_frame
    player.global_position += Vector3(3.0, 0, 0)  # sidestep after the aim froze
    await _run(boss, 1.0)
    assert_float(player.health.health).is_equal(100.0)


func test_close_player_gets_a_telegraphed_slash() -> void:
    var boss := _boss(Vector3(0, 0, 6.5))
    var events: Array[String] = []
    boss.attack_telegraphed.connect(func(p: String): events.append(p))
    boss.activate(player)
    await _run(boss, boss.config.intro_s + boss.config.recovery_s + 0.05)
    assert_array(events).contains(["slash"])
    assert_float(player.health.health).is_equal(100.0)  # still the windup
    await _run(boss, boss.config.slash_windup_s + 0.1)
    assert_float(player.health.health).is_less_equal(100.0 - boss.config.slash_damage + 0.01)


func test_dead_eye_halves_the_boss_timers() -> void:
    var normal := _boss(Vector3(-6, 0, 0))
    var slowed := _boss(Vector3(6, 0, 0))
    normal.activate(player)
    slowed.activate(player)
    normal.step(0.5)
    WorldClock.set_scale(0.5)
    slowed.step(0.5)
    WorldClock.reset()
    assert_float(normal.state_left).is_equal_approx(normal.config.intro_s - 0.5, 0.001)
    assert_float(slowed.state_left).is_equal_approx(slowed.config.intro_s - 0.25, 0.001)


func test_death_is_single_clears_shurikens_and_pays_the_kill_once() -> void:
    var boss := _boss()
    var deaths := [0]
    boss.defeated.connect(func(_b: YakuzaBoss): deaths[0] += 1)
    player.health.invulnerable = true
    boss.activate(player)
    await _run(boss, boss.config.intro_s + boss.config.recovery_s + boss.config.windup_s + 0.1)
    assert_int(get_tree().get_nodes_in_group(Shuriken.GROUP).size()).is_greater(0)
    player.energy.set_energy(0)
    _hit(boss, boss.health.max_health * 0.6)
    await _run(boss, boss.config.phase_transition_s + 0.1)
    _hit(boss, 99999)
    _hit(boss, 99999)
    await get_tree().physics_frame
    assert_int(deaths[0]).is_equal(1)
    assert_bool(boss.is_dead()).is_true()
    assert_float(player.energy.energy).is_equal(15.0)  # one confirmed kill, H08
    assert_float(player.health.health).is_equal(100.0)  # killing heals nothing
    await get_tree().process_frame
    for shot in get_tree().get_nodes_in_group(Shuriken.GROUP):
        assert_bool(shot.finished).is_true()
    var before := boss.history.size()
    await _run(boss, 3.0)
    assert_int(boss.history.size()).is_equal(before)


func test_difficulty_scales_a_copy_of_the_boss() -> void:
    var base: BossConfig = YakuzaBoss.DEFAULT_CONFIG
    var hard: BossConfig = ProgressEffects.new(DifficultyProfile.load_profile("hard")).boss(base)
    var easy: BossConfig = ProgressEffects.new(DifficultyProfile.load_profile("easy")).boss(base)
    assert_float(hard.max_health).is_greater(base.max_health)
    assert_float(easy.max_health).is_less(base.max_health)
    assert_float(hard.shuriken_damage).is_greater(base.shuriken_damage)
    assert_float(base.max_health).is_equal(900.0)  # base untouched

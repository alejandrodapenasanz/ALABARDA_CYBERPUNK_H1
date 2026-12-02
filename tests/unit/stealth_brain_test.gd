extends GdUnitTestSuite
## H11 · Stealth brain with mocked perception: memory after losing sight, search, conditioned return,
## reacquisition, a new clue cancelling the search, investigation of noises, no instant reset,
## impossible states (seeded fuzz) and noise math/config.

const SQUISHY := preload("res://resources/enemies/squishy.tres")
const STEALTH := preload("res://resources/ai/stealth_default.tres")
const DT := 1.0 / 60.0
const S := EnemyBrain.State


func _run(brain: EnemyBrain, seconds: float, seen: bool = false, pos: Vector3 = Vector3.ZERO, dist: float = 6.0) -> void:
    for i in range(int(round(seconds / DT))):
        brain.tick(DT, seen, pos, dist)


func _combat_brain(at: Vector3 = Vector3(2, 0, -3)) -> EnemyBrain:
    var brain := EnemyBrain.new(SQUISHY)
    _run(brain, 1.0, true, at, 4.0)
    assert_int(brain.state).is_equal(S.COMBAT)
    return brain


func test_full_cycle_combat_memory_search_return_patrol_is_deterministic() -> void:
    var runs: Array = []
    for attempt in range(2):
        var brain := _combat_brain()
        _run(brain, SQUISHY.memory_s - 0.1)
        assert_int(brain.state).is_equal(S.COMBAT)  # memory: still hunting the last known position
        _run(brain, 0.2)
        assert_int(brain.state).is_equal(S.SEARCH)
        assert_vector(brain.search_center).is_equal(Vector3(2, 0, -3))
        assert_float(brain.awareness).is_greater(0.9)  # no instant reset when contact is lost
        _run(brain, SQUISHY.search_s - 0.1)
        assert_int(brain.state).is_equal(S.SEARCH)
        _run(brain, 0.2)
        assert_int(brain.state).is_equal(S.RETURN)
        assert_int(brain.alert_level).is_equal(1)  # conditioned patrol
        brain.on_arrived()
        assert_int(brain.state).is_equal(S.PATROL)
        runs.append(brain.history.duplicate())
    assert_array(runs[0]).is_equal(runs[1])
    assert_array(runs[0]).is_equal([Vector2i(S.PATROL, S.SUSPICIOUS), Vector2i(S.SUSPICIOUS, S.COMBAT),
            Vector2i(S.COMBAT, S.SEARCH), Vector2i(S.SEARCH, S.RETURN), Vector2i(S.RETURN, S.PATROL)])


func test_reaching_last_known_position_without_sight_starts_search_early() -> void:
    var brain := _combat_brain()
    _run(brain, 0.5)
    brain.on_arrived()
    assert_int(brain.state).is_equal(S.SEARCH)
    var first := brain.search_point()
    brain.on_arrived()
    assert_vector(brain.search_point()).is_not_equal(first)  # walks the deterministic pattern
    assert_float(first.distance_to(brain.search_center)).is_equal_approx(SQUISHY.search_radius_m, 0.001)


func test_reacquisition_during_search_is_fast() -> void:
    var brain := _combat_brain()
    _run(brain, SQUISHY.memory_s + 1.0)
    assert_int(brain.state).is_equal(S.SEARCH)
    var fresh := EnemyBrain.new(SQUISHY)
    var reacquire := 0
    while brain.state != S.COMBAT and reacquire < 600:
        brain.tick(DT, true, Vector3(5, 0, 5), 12.0)
        reacquire += 1
    var first_contact := 0
    while fresh.state != S.COMBAT and first_contact < 600:
        fresh.tick(DT, true, Vector3(5, 0, 5), 12.0)
        first_contact += 1
    assert_int(brain.state).is_equal(S.COMBAT)
    assert_int(reacquire).is_less(first_contact / 2)


func test_new_clue_cancels_search_and_investigates_it() -> void:
    var brain := _combat_brain()
    _run(brain, SQUISHY.memory_s + 0.5)
    assert_int(brain.state).is_equal(S.SEARCH)
    brain.hear(Vector3(-8, 0, 4))
    assert_int(brain.state).is_equal(S.INVESTIGATE)
    assert_vector(brain.investigate_target).is_equal(Vector3(-8, 0, 4))
    _run(brain, SQUISHY.search_s + 1.0)  # the old search timer no longer applies
    assert_int(brain.state).is_equal(S.INVESTIGATE)
    brain.on_arrived()
    assert_bool(brain.looking).is_true()
    _run(brain, SQUISHY.investigate_look_s + 0.1)
    assert_int(brain.state).is_equal(S.RETURN)


func test_noise_in_patrol_investigates_and_second_noise_retargets() -> void:
    var brain := EnemyBrain.new(SQUISHY)
    brain.hear(Vector3(3, 0, 0))
    assert_int(brain.state).is_equal(S.INVESTIGATE)
    brain.hear(Vector3(0, 0, 9))
    assert_int(brain.state).is_equal(S.INVESTIGATE)
    assert_vector(brain.investigate_target).is_equal(Vector3(0, 0, 9))
    assert_int(brain.history.size()).is_equal(1)


func test_noise_during_combat_without_sight_refreshes_memory() -> void:
    var brain := _combat_brain()
    _run(brain, SQUISHY.memory_s - 0.5)
    brain.hear(Vector3(9, 0, 9))
    assert_int(brain.state).is_equal(S.COMBAT)
    assert_vector(brain.last_known_position).is_equal(Vector3(9, 0, 9))
    _run(brain, SQUISHY.memory_s - 0.2)
    assert_int(brain.state).is_equal(S.COMBAT)


func test_sustained_partial_sight_investigates_but_short_glimpse_decays_home() -> void:
    var brain := EnemyBrain.new(SQUISHY)
    _run(brain, 1.0, true, Vector3(1, 0, -14), 15.0)
    assert_int(brain.state).is_equal(S.SUSPICIOUS)
    _run(brain, SQUISHY.suspicious_investigate_after_s + 0.05)
    assert_int(brain.state).is_equal(S.INVESTIGATE)
    assert_vector(brain.investigate_target).is_equal(Vector3(1, 0, -14))
    var glimpse := EnemyBrain.new(SQUISHY)
    _run(glimpse, 0.25, true, Vector3(1, 0, -14), 15.0)
    _run(glimpse, 0.1)
    assert_int(glimpse.state).is_equal(S.SUSPICIOUS)  # still suspicious: gradual, not instant
    _run(glimpse, 1.0)
    assert_int(glimpse.state).is_equal(S.RETURN)


func test_alert_level_speeds_detection_and_is_capped() -> void:
    var calm := EnemyBrain.new(SQUISHY)
    var alerted := EnemyBrain.new(SQUISHY)
    alerted.alert_level = 2
    assert_float(alerted.detection_rate(10.0)).is_greater(calm.detection_rate(10.0))
    for i in range(10):
        alerted.notify(Vector3.ZERO, EnemyBrain.Clue.CORPSE)
    assert_int(alerted.alert_level).is_equal(SQUISHY.max_alert_level)


func test_seeded_fuzz_never_reaches_impossible_states() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 20261202
    var violations: Array[String] = []
    for run in range(20):
        var brain := EnemyBrain.new(SQUISHY)
        for i in range(600):
            var roll := rng.randi_range(0, 99)
            var pos := Vector3(rng.randf_range(-20, 20), 0, rng.randf_range(-20, 20))
            if roll < 55:
                brain.tick(DT, rng.randf() < 0.3, pos, rng.randf_range(0.5, 25.0))
            elif roll < 65:
                brain.hear(pos)
            elif roll < 72:
                brain.on_arrived()
            elif roll < 78:
                brain.on_route_failed()
            elif roll < 81:
                brain.on_damaged(pos)
            elif roll < 83:
                brain.notify(pos, rng.randi_range(0, 3))
            elif roll == 99:
                brain.kill()
            else:
                brain.tick(rng.randf_range(0.2, 2.0), false)
            var bad := ""
            if brain.state < S.PATROL or brain.state > S.DEAD:
                bad = "state out of range"
            elif brain.awareness < 0.0 or brain.awareness > 1.0:
                bad = "awareness out of 0..1"
            elif brain.state == S.COMBAT and brain.awareness != 1.0:
                bad = "combat without full awareness"
            elif (brain.state == S.INVESTIGATE or brain.state == S.SEARCH or brain.state == S.COMBAT) \
                    and not brain.has_last_known:
                bad = "hunting without a last known position"
            elif brain.state == S.DEAD and brain.sees_player:
                bad = "dead enemy sees"
            if bad != "":
                violations.append("run %d step %d: %s" % [run, i, bad])
        for transition in brain.history:
            if transition.x == S.DEAD:
                violations.append("run %d left DEAD" % run)
    assert_array(violations).is_empty()


func test_noise_radius_attenuation_and_default_config() -> void:
    assert_array(STEALTH.validation_errors()).is_empty()
    assert_bool(NoiseEvents.can_hear(5.9, 6.0, 1.0, false, 0.5)).is_true()
    assert_bool(NoiseEvents.can_hear(6.1, 6.0, 1.0, false, 0.5)).is_false()
    assert_bool(NoiseEvents.can_hear(3.1, 6.0, 1.0, true, 0.5)).is_false()  # wall halves the radius
    assert_bool(NoiseEvents.can_hear(2.9, 6.0, 1.0, true, 0.5)).is_true()
    assert_bool(NoiseEvents.can_hear(5.0, 6.0, 0.8, false, 0.5)).is_false()  # duller hearing (tank)
    assert_bool(NoiseEvents.can_hear(NAN, 6.0, 1.0, false, 0.5)).is_false()
    assert_float(NoiseEvents.effective_radius(-1.0, 1.0, false, 0.5)).is_equal(0.0)
    # suppressed and melee weapons are quieter than loud firearms; walking quieter than sprinting
    assert_float(STEALTH.weapon_radius(&"pistol_suppressed")).is_less(STEALTH.weapon_radius(&"revolver"))
    assert_float(STEALTH.weapon_radius(&"rifle_suppressed")).is_less(STEALTH.weapon_radius(&"shotgun_double"))
    assert_float(STEALTH.weapon_radius(&"katana")).is_less(STEALTH.weapon_radius(&"pistol_suppressed"))
    assert_float(STEALTH.walk_step_radius_m).is_less(STEALTH.sprint_step_radius_m)
    assert_float(STEALTH.weapon_radius(&"unknown")).is_equal(STEALTH.default_weapon_radius_m)
    var bad := StealthConfig.new()
    bad.wall_attenuation = 2.0
    bad.walk_step_interval_s = 0.0
    assert_int(bad.validation_errors().size()).is_equal(2)

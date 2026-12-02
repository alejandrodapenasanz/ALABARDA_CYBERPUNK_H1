extends GdUnitTestSuite
## H10 · Pure enemy logic: archetype Resources, deterministic EnemyBrain transitions (with mocked
## perception: the test says what is seen) and view-cone math. No physics, no scene.

const SQUISHY := preload("res://resources/enemies/squishy.tres")
const RANGED := preload("res://resources/enemies/ranged.tres")
const TANK := preload("res://resources/enemies/tank.tres")
const DT := 1.0 / 60.0

const S := EnemyBrain.State


func _run(brain: EnemyBrain, seconds: float, seen: bool, pos: Vector3 = Vector3.ZERO, distance: float = 5.0) -> void:
    for i in range(int(round(seconds / DT))):
        brain.tick(DT, seen, pos, distance)


func test_three_archetype_resources_are_valid_and_use_balance_hypotheses() -> void:
    for data in [SQUISHY, RANGED, TANK]:
        assert_array(data.validation_errors()).is_empty()
    assert_str(String(SQUISHY.id)).is_equal("squishy")
    assert_str(String(RANGED.id)).is_equal("ranged")
    assert_str(String(TANK.id)).is_equal("tank")
    assert_float(SQUISHY.max_health).is_equal(60.0)
    assert_float(RANGED.max_health).is_equal(80.0)
    assert_float(TANK.max_health).is_equal(150.0)
    assert_float(TANK.armor).is_equal(100.0)
    assert_int(SQUISHY.attack).is_equal(EnemyArchetype.Attack.MELEE)
    assert_int(RANGED.attack).is_equal(EnemyArchetype.Attack.PROJECTILE)
    assert_int(TANK.attack).is_equal(EnemyArchetype.Attack.SLAM)
    for data in [SQUISHY, RANGED, TANK]:
        assert_float(data.windup_s).is_greater_equal(0.5)  # every attack is telegraphed


func test_invalid_archetype_values_are_rejected() -> void:
    var data := EnemyArchetype.new()
    assert_array(data.validation_errors()).is_empty()
    data.vision_range_m = 0.0
    data.detect_time_near_s = 3.0
    data.detect_time_far_s = 1.0
    data.run_speed_mps = 0.5
    data.aim_freeze_s = 5.0
    data.armor = -1.0
    var errors := data.validation_errors()
    assert_int(errors.size()).is_greater_equal(5)


func test_detection_is_faster_close_than_far_and_deterministic() -> void:
    var near := EnemyBrain.new(SQUISHY)
    var far := EnemyBrain.new(SQUISHY)
    _run(near, 0.3, true, Vector3.ZERO, 2.0)
    _run(far, 0.3, true, Vector3.ZERO, 16.0)
    assert_float(near.awareness).is_greater(far.awareness)
    var again := EnemyBrain.new(SQUISHY)
    _run(again, 0.3, true, Vector3.ZERO, 2.0)
    assert_float(again.awareness).is_equal(near.awareness)
    assert_int(again.state).is_equal(near.state)


func test_patrol_to_suspicious_to_combat_by_continuous_sight() -> void:
    var brain := EnemyBrain.new(SQUISHY)
    assert_int(brain.state).is_equal(S.PATROL)
    brain.tick(DT, true, Vector3(1, 0, 2), 10.0)
    assert_int(brain.state).is_equal(S.SUSPICIOUS)
    assert_bool(brain.is_alerted()).is_true()
    _run(brain, SQUISHY.detect_time_at(10.0) + 0.1, true, Vector3(1, 0, 2), 10.0)
    assert_int(brain.state).is_equal(S.COMBAT)
    assert_float(brain.awareness).is_equal(1.0)
    assert_vector(brain.last_known_position).is_equal(Vector3(1, 0, 2))


func test_glimpse_decays_gradually_without_instant_reset() -> void:
    var brain := EnemyBrain.new(SQUISHY)
    _run(brain, 0.5, true, Vector3.ZERO, 12.0)
    var peak := brain.awareness
    assert_float(peak).is_greater(0.0)
    assert_int(brain.state).is_equal(S.SUSPICIOUS)
    brain.tick(DT, false)
    assert_float(brain.awareness).is_greater(peak - 0.05)  # one tick later it is still there
    assert_int(brain.state).is_not_equal(S.PATROL)


func test_combat_keeps_memory_after_losing_sight_then_leaves_combat() -> void:
    var brain := EnemyBrain.new(SQUISHY)
    brain.on_damaged(Vector3(3, 0, 3))
    assert_int(brain.state).is_equal(S.COMBAT)
    _run(brain, SQUISHY.memory_s - 0.2, false)
    assert_int(brain.state).is_equal(S.COMBAT)
    assert_vector(brain.last_known_position).is_equal(Vector3(3, 0, 3))
    _run(brain, 0.4, false)
    assert_int(brain.state).is_not_equal(S.COMBAT)
    assert_int(brain.state).is_not_equal(S.PATROL)  # no instant reset to calm patrol


func test_damage_reveals_attacker_and_death_is_absorbing() -> void:
    var brain := EnemyBrain.new(TANK)
    brain.on_damaged(Vector3(0, 0, 8))
    assert_int(brain.state).is_equal(S.COMBAT)
    brain.kill()
    assert_int(brain.state).is_equal(S.DEAD)
    brain.tick(DT, true, Vector3.ZERO, 1.0)
    brain.on_damaged(Vector3.ONE)
    brain.on_arrived()
    brain.on_route_failed()
    assert_int(brain.state).is_equal(S.DEAD)
    var logged := brain.history.size()
    brain.kill()
    assert_int(brain.history.size()).is_equal(logged)


func test_invalid_ticks_change_nothing() -> void:
    var brain := EnemyBrain.new(RANGED)
    brain.tick(0.0, true, Vector3.ONE, 1.0)
    brain.tick(-1.0, true, Vector3.ONE, 1.0)
    brain.tick(INF, true, Vector3.ONE, 1.0)
    brain.tick(NAN, true, Vector3.ONE, 1.0)
    assert_int(brain.state).is_equal(S.PATROL)
    assert_float(brain.awareness).is_equal(0.0)


func test_view_cone_math() -> void:
    var eye := Vector3(0, 1.6, 0)
    var fwd := Vector3.FORWARD
    assert_bool(EnemyPerception.in_view_cone(eye, fwd, Vector3(0, 1.6, -10), 90.0, 18.0)).is_true()
    assert_bool(EnemyPerception.in_view_cone(eye, fwd, Vector3(0, 1.6, 10), 90.0, 18.0)).is_false()  # behind
    assert_bool(EnemyPerception.in_view_cone(eye, fwd, Vector3(9, 1.6, -9.5), 90.0, 18.0)).is_true()  # 43.5°
    assert_bool(EnemyPerception.in_view_cone(eye, fwd, Vector3(10, 1.6, -9), 90.0, 18.0)).is_false()  # 48°
    assert_bool(EnemyPerception.in_view_cone(eye, fwd, Vector3(0, 1.6, -19), 90.0, 18.0)).is_false()  # range
    assert_bool(EnemyPerception.in_view_cone(eye, fwd, Vector3(0, 1.6, 10), 360.0, 18.0)).is_true()

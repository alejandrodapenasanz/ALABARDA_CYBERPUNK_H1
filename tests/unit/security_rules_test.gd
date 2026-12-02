extends GdUnitTestSuite
## H12 · Pure rules: general alarm in the brain (stealth not recoverable, immediate detection),
## corpse clue, security config validation and default values.

const S := EnemyBrain.State


func _brain() -> EnemyBrain:
    return EnemyBrain.new(load("res://resources/enemies/squishy.tres"))


func test_general_alarm_searches_forever_and_detects_immediately() -> void:
    var brain := _brain()
    brain.set_general_alarm(Vector3(4, 0, 4))
    assert_int(brain.state).is_equal(S.SEARCH)
    assert_int(brain.alert_level).is_equal(brain.archetype.max_alert_level)
    var calmed := 0
    for i in range(60 * 120):
        brain.tick(1.0 / 60.0, false)
        brain.on_arrived()
        if brain.state == S.RETURN or brain.state == S.PATROL:
            calmed += 1
    assert_int(calmed).is_equal(0)
    brain.tick(1.0 / 60.0, true, Vector3(1, 0, 1), 15.0)
    assert_int(brain.state).is_equal(S.COMBAT)


func test_general_alarm_keeps_combat_and_ignores_dead() -> void:
    var brain := _brain()
    brain.on_damaged(Vector3.ZERO)
    brain.set_general_alarm(Vector3(9, 0, 9))
    assert_int(brain.state).is_equal(S.COMBAT)
    var dead := _brain()
    dead.kill()
    dead.set_general_alarm(Vector3.ZERO)
    assert_int(dead.state).is_equal(S.DEAD)
    assert_bool(dead.general_alarm).is_false()


func test_corpse_clue_investigates_and_raises_alert_level() -> void:
    var brain := _brain()
    brain.notify(Vector3(2, 0, 2), EnemyBrain.Clue.CORPSE)
    assert_int(brain.state).is_equal(S.INVESTIGATE)
    assert_int(brain.alert_level).is_equal(1)
    assert_int(brain.last_clue).is_equal(EnemyBrain.Clue.CORPSE)


func test_security_config_default_is_valid_and_rejects_bad_values() -> void:
    var config: SecurityConfig = load("res://resources/ai/security_default.tres")
    assert_array(config.validation_errors()).is_empty()
    assert_float(config.alarm_arm_s).is_equal(3.0)
    assert_float(config.camera_detect_time_at(0.0)).is_equal(config.camera_detect_time_near_s)
    assert_float(config.camera_detect_time_at(999.0)).is_equal(config.camera_detect_time_far_s)
    var bad := SecurityConfig.new()
    bad.alarm_arm_s = 0.0
    bad.camera_fov_deg = 200.0
    bad.camera_detect_time_near_s = 5.0
    bad.camera_pitch_deg = NAN
    assert_int(bad.validation_errors().size()).is_equal(4)


func test_health_component_without_kill_credit_does_not_notify_the_source() -> void:
    var source: KillSink = auto_free(KillSink.new())
    var health := HealthComponent.new()
    health.max_health = 10.0
    health.credits_kills = false
    add_child(health)
    health.apply_damage(DamageInfo.create(20.0, DamageInfo.HITSCAN, source))
    assert_bool(health.is_dead()).is_true()
    assert_int(source.kills).is_equal(0)
    health.queue_free()


class KillSink:
    extends Node
    var kills := 0

    func register_kill(_victim: HealthComponent, _info: DamageInfo) -> float:
        kills += 1
        return 0.0

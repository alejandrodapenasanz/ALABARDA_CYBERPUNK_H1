extends GdUnitTestSuite
## H09 · Pure rules: duration from energy before consumption (6..10 s, linear, monotonic, clamped),
## world clock scaling/reset, ultimate catalog.

const Config = preload("res://scripts/combat/energy_config.gd")
const Ultimate = preload("res://scripts/combat/ultimate_controller.gd")
const PLAYER_ENERGY = preload("res://resources/combat/player_energy.tres")


func after_test() -> void:
    WorldClock.reset()


func test_duration_scales_linearly_with_energy_before() -> void:
    assert_float(PLAYER_ENERGY.ultimate_duration(100.0)).is_equal_approx(6.0, 0.0001)
    assert_float(PLAYER_ENERGY.ultimate_duration(125.0)).is_equal_approx(8.0, 0.0001)
    assert_float(PLAYER_ENERGY.ultimate_duration(150.0)).is_equal_approx(10.0, 0.0001)
    assert_float(PLAYER_ENERGY.ultimate_duration(160.0)).is_equal_approx(10.0, 0.0001)
    assert_float(PLAYER_ENERGY.ultimate_duration(40.0)).is_equal_approx(6.0, 0.0001)


func test_duration_is_monotonic() -> void:
    var previous := 0.0
    for energy in range(100, 151):
        var value := PLAYER_ENERGY.ultimate_duration(float(energy))
        assert_float(value).is_greater_equal(previous)
        previous = value


func test_threshold_is_the_approved_rule() -> void:
    assert_float(PLAYER_ENERGY.ultimate_activation_min).is_equal(100.0)
    assert_float(Config.APPROVED_ULTIMATE_MIN).is_equal(100.0)


func test_world_clock_scales_and_resets() -> void:
    assert_float(WorldClock.world_delta(1.0)).is_equal(1.0)
    WorldClock.set_scale(0.5)
    assert_float(WorldClock.world_delta(1.0)).is_equal(0.5)
    for invalid in [0.0, -1.0, 2.0, NAN]:
        WorldClock.set_scale(invalid)
        assert_float(WorldClock.scale).is_equal(0.5)
    WorldClock.reset()
    assert_float(WorldClock.scale).is_equal(1.0)


func test_three_independent_ultimates() -> void:
    assert_int(Ultimate.ORDER.size()).is_equal(3)
    assert_bool(Ultimate.ORDER == [&"dead_eye", &"aimbot", &"overdrive"]).is_true()
    var probe: UltimateController = Ultimate.new()
    assert_float(probe.dead_eye_world_scale).is_equal(0.5)
    assert_str(probe.display_name(&"overdrive")).is_equal("OVERDRIVE")
    probe.free()

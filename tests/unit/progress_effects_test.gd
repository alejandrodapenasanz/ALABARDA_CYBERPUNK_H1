extends GdUnitTestSuite
## H13 · Difficulty profiles and ProgressEffects: scaled DUPLICATES, base Resources never modified,
## normal = approved B3 data, deterministic combination of effects.

const SQUISHY = preload("res://resources/enemies/squishy.tres")
const RANGED = preload("res://resources/enemies/ranged.tres")
const SECURITY = preload("res://resources/ai/security_default.tres")
const STEALTH = preload("res://resources/ai/stealth_default.tres")


func test_three_profiles_are_valid_and_ordered() -> void:
    var easy := DifficultyProfile.load_profile("easy")
    var normal := DifficultyProfile.load_profile("normal")
    var hard := DifficultyProfile.load_profile("hard")
    for profile in [easy, normal, hard]:
        assert_array(profile.validation_errors()).is_empty()
    assert_float(easy.enemy_damage_scale).is_less(normal.enemy_damage_scale)
    assert_float(hard.enemy_damage_scale).is_greater(normal.enemy_damage_scale)
    assert_float(easy.enemy_detect_time_scale).is_greater(hard.enemy_detect_time_scale)
    assert_str(String(DifficultyProfile.load_profile("unknown").id)).is_equal("normal")


func test_normal_profile_keeps_b3_values() -> void:
    var effects := ProgressEffects.new(DifficultyProfile.load_profile("normal"))
    var squishy := effects.archetype(SQUISHY)
    assert_float(squishy.max_health).is_equal(SQUISHY.max_health)
    assert_float(squishy.attack_damage).is_equal(SQUISHY.attack_damage)
    assert_float(squishy.detect_time_far_s).is_equal(SQUISHY.detect_time_far_s)
    var security := effects.security(SECURITY)
    assert_float(security.camera_detect_time_near_s).is_equal(SECURITY.camera_detect_time_near_s)
    assert_float(security.alarm_arm_s).is_equal(SECURITY.alarm_arm_s)


func test_hard_scales_copies_and_never_touches_base() -> void:
    var base_hp := RANGED.max_health
    var base_damage := RANGED.attack_damage
    var effects := ProgressEffects.new(DifficultyProfile.load_profile("hard"))
    var ranged := effects.archetype(RANGED)
    assert_object(ranged).is_not_same(RANGED)
    assert_float(ranged.max_health).is_equal_approx(base_hp * 1.25, 0.001)
    assert_float(ranged.attack_damage).is_equal_approx(base_damage * 1.4, 0.001)
    assert_float(ranged.detect_time_near_s).is_equal_approx(RANGED.detect_time_near_s * 0.75, 0.0001)
    assert_array(ranged.validation_errors()).is_empty()
    assert_float(RANGED.max_health).is_equal(base_hp)
    assert_float(RANGED.attack_damage).is_equal(base_damage)
    var security := effects.security(SECURITY)
    assert_float(security.camera_detect_time_far_s).is_equal_approx(SECURITY.camera_detect_time_far_s * 0.75, 0.0001)
    assert_array(security.validation_errors()).is_empty()


func test_effects_apply_set_then_mul_regardless_of_order() -> void:
    var a := ProgressEffects.new()
    a.add_source("Z", [{"stat": "footstep_noise", "target": "global", "op": "mul", "value": 0.5}])
    a.add_source("A", [{"stat": "footstep_noise", "target": "global", "op": "set", "value": 2.0}])
    var b := ProgressEffects.new()
    b.add_source("A", [{"stat": "footstep_noise", "target": "global", "op": "set", "value": 2.0}])
    b.add_source("Z", [{"stat": "footstep_noise", "target": "global", "op": "mul", "value": 0.5}])
    assert_float(a.global("footstep_noise")).is_equal(1.0)
    assert_float(b.global("footstep_noise")).is_equal(1.0)


func test_same_source_applies_only_once() -> void:
    var effects := ProgressEffects.new()
    var list := [{"stat": "footstep_noise", "target": "global", "op": "mul", "value": 0.7}]
    effects.add_source("R1", list)
    effects.add_source("R1", list)
    assert_float(effects.global("footstep_noise")).is_equal_approx(0.7, 0.0001)
    var stealth := effects.stealth(STEALTH)
    assert_float(stealth.sprint_step_radius_m).is_equal_approx(STEALTH.sprint_step_radius_m * 0.7, 0.0001)
    assert_float(STEALTH.sprint_step_radius_m).is_equal(8.0)


func test_invalid_effects_are_rejected() -> void:
    for bad in [{"stat": "health_max", "target": "global", "op": "mul", "value": 2.0},
            {"stat": "damage", "target": "bazooka", "op": "mul", "value": 2.0},
            {"stat": "damage", "target": "melee", "op": "add", "value": 2.0},
            {"stat": "damage", "target": "melee", "op": "mul", "value": 0.0},
            {"stat": "damage", "target": "melee", "op": "mul", "value": NAN}, "text"]:
        assert_str(ProgressEffects.effect_error(bad)).is_not_empty()
    assert_str(ProgressEffects.effect_error({"stat": "damage", "target": "katana", "op": "mul", "value": 1.2})).is_empty()


func test_weapon_effects_on_copies() -> void:
    var katana := WeaponSlots.data_for(&"katana")
    var pistol := WeaponSlots.data_for(&"pistol_suppressed")
    var effects := ProgressEffects.new()
    effects.add_source("melee", [{"stat": "damage", "target": "melee", "op": "mul", "value": 1.2}])
    effects.add_source("mag", [{"stat": "magazine_size", "target": "pistol_suppressed", "op": "set", "value": 16}])
    var modified := effects.weapon_data(katana)
    assert_float(modified.damage).is_equal_approx(katana.damage * 1.2, 0.0001)
    assert_float(katana.damage).is_equal(35.0)
    assert_int(effects.weapon_data(pistol).magazine_size).is_equal(16)
    assert_float(effects.weapon_data(pistol).damage).is_equal(pistol.damage)
    assert_int(effects.weapon_data(katana).magazine_size).is_equal(0)
    assert_array(effects.weapon_data(pistol).validation_errors()).is_empty()

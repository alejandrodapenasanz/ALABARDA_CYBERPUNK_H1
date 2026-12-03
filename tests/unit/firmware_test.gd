extends GdUnitTestSuite
## H14 · Firmware tree (12 nodes approved in D-042): DAG/prerequisites, buying never activates, single
## installation, exact refund on (repeated) respec, save/load without orphan effects, no limit on buys.

const Fixture = preload("res://tests/support/save_fixture.gd")
const TREE := preload("res://resources/progress/firmware_tree.tres")
const APPROVED := {
    "R1": [300, []], "R2": [500, ["R1"]], "R3": [700, ["R2"]], "R4": [800, ["R1"]],
    "A1": [300, []], "A2": [500, ["A1"]], "A3": [600, ["A1"]], "A4": [900, ["A2"]],
    "S1": [300, []], "S2": [500, ["S1"]], "S3": [600, ["S1"]], "S4": [1000, ["S2"]],
}

var dir := ""


func before_test() -> void:
    dir = Fixture.new_dir("firmware")


func after_test() -> void:
    Fixture.cleanup(dir)


func _state(credits: int = 2000) -> GameState:
    var state := GameState.open(Fixture.path_in(dir))
    if credits > 2000:
        state.grant_credits(credits - 2000, "seed")
    return state


func _node(id: String, requires: Array = [], stat: String = "footstep_noise") -> FirmwareNode:
    var item := FirmwareNode.new()
    item.id = id
    item.branch = "REFLEX"
    item.cost = 100
    item.requires = PackedStringArray(requires)
    item.effects = [{"stat": stat, "target": "global", "op": "mul", "value": 0.9}]
    return item


func test_approved_tree_is_valid_and_matches_d042() -> void:
    assert_array(TREE.validation_errors()).is_empty()
    assert_int(TREE.nodes.size()).is_equal(12)
    for branch in FirmwareTree.BRANCHES:
        assert_int(TREE.branch_nodes(branch).size()).is_equal(4)
    for id in APPROVED:
        var item := TREE.node(id)
        assert_object(item).is_not_null()
        assert_int(item.cost).is_equal(APPROVED[id][0])
        assert_array(Array(item.requires)).is_equal(APPROVED[id][1])


func test_tree_never_touches_health_energy_or_dash() -> void:
    for item in TREE.nodes:
        for effect in item.effects:
            for word in ["health", "hp", "energy", "dash", "heal"]:
                assert_bool(String(effect.stat).contains(word)).is_false()


func test_validation_rejects_cycles_unknown_prerequisites_and_bad_effects() -> void:
    var cyclic := FirmwareTree.new()
    cyclic.nodes = [_node("X", ["Y"]), _node("Y", ["X"])]
    assert_array(cyclic.validation_errors()).contains(["prerequisites contain a cycle"])
    var unknown := FirmwareTree.new()
    unknown.nodes = [_node("X", ["NOPE"])]
    assert_array(unknown.validation_errors()).is_not_empty()
    var bad := FirmwareTree.new()
    bad.nodes = [_node("X", [], "energy_max")]
    assert_array(bad.validation_errors()).is_not_empty()
    var duplicated := FirmwareTree.new()
    duplicated.nodes = [_node("X"), _node("X")]
    assert_array(duplicated.validation_errors()).is_not_empty()


func test_buying_needs_prerequisites_and_credits_and_does_not_activate() -> void:
    var state := _state()
    assert_str(state.firmware_status("R2")).is_equal(GameState.LOCKED)
    assert_str(state.buy_firmware("R2").code).is_equal("MISSING_PREREQUISITE")
    assert_bool(state.buy_firmware("R1", "b1").ok).is_true()
    assert_int(state.credits()).is_equal(1700)
    assert_str(state.firmware_status("R1")).is_equal(SaveData.PURCHASED)
    assert_str(state.firmware_status("R2")).is_equal(GameState.AVAILABLE)
    assert_bool(state.buy_firmware("R1", "b1").duplicate).is_true()  # same transaction: no second charge
    assert_str(state.buy_firmware("R1").code).is_equal("ALREADY_OWNED")
    assert_int(state.credits()).is_equal(1700)
    assert_array(Array(state.build_effects().sources)).is_empty()  # bought, not installed: no effect
    assert_float(state.build_effects().global("footstep_noise")).is_equal(1.0)
    assert_str(state.buy_firmware("NOPE").code).is_equal("UNKNOWN_ITEM")


func test_insufficient_credits_never_charges() -> void:
    var state := _state()
    for id in ["S1", "S2"]:
        assert_bool(state.buy_firmware(id).ok).is_true()
    assert_int(state.credits()).is_equal(1200)
    assert_bool(state.buy_firmware("S4").ok).is_true()  # 1000
    assert_str(state.buy_firmware("S3").code).is_equal("INSUFFICIENT_CREDITS")
    assert_int(state.credits()).is_equal(200)
    assert_int(state.credits()).is_greater_equal(0)


func test_install_once_with_installed_prerequisites() -> void:
    var state := _state()
    state.buy_firmware("R1")
    state.buy_firmware("R2")
    assert_str(state.install_firmware("R3").code).is_equal("NOT_PURCHASED")
    assert_array(Array(state.installable_firmware())).is_equal(["R1"])
    assert_str(state.install_firmware("R2").code).is_equal("PREREQUISITE_NOT_INSTALLED")
    assert_bool(state.install_firmware("R1", "i1").ok).is_true()
    assert_str(state.install_firmware("R1").code).is_equal("ALREADY_INSTALLED")
    assert_bool(state.install_firmware("R1", "i1").duplicate).is_true()
    assert_bool(state.install_firmware("R2").ok).is_true()
    var effects := state.build_effects()
    assert_array(Array(effects.sources)).is_equal(["firmware:R1", "firmware:R2"])
    assert_float(effects.global("footstep_noise")).is_equal_approx(0.7, 0.0001)
    assert_int(state.credits()).is_equal(1200)  # installing is free


func test_respec_refunds_exactly_and_is_safe_to_repeat() -> void:
    var state := _state(5000)
    for id in ["A1", "A2", "A3", "S1"]:
        assert_bool(state.buy_firmware(id).ok).is_true()
    state.install_firmware("A1")
    state.install_firmware("A2")
    assert_int(state.credits()).is_equal(5000 - 1700)
    assert_int(state.firmware_refund_total()).is_equal(1700)
    var result := state.respec_firmware("r1")
    assert_bool(result.ok).is_true()
    assert_int(result.delta).is_equal(1700)
    assert_int(state.credits()).is_equal(5000)
    assert_dict(state.data.firmware).is_empty()
    assert_array(Array(state.build_effects().sources)).is_empty()
    assert_str(state.respec_firmware().code).is_equal("NOTHING_TO_REFUND")
    assert_bool(state.respec_firmware("r1").duplicate).is_true()
    assert_int(state.credits()).is_equal(5000)


func test_refund_uses_price_paid_not_current_price() -> void:
    var state := _state()
    state.buy_firmware("R1")
    var custom: FirmwareTree = TREE.duplicate(true)
    custom.node("R1").cost = 999
    state.firmware_tree = custom
    assert_int(state.respec_firmware().delta).is_equal(300)
    assert_int(state.credits()).is_equal(2000)


func test_save_load_keeps_installed_effects_and_no_orphans_after_respec() -> void:
    var state := _state()
    state.buy_firmware("S1")
    state.install_firmware("S1")
    state.buy_firmware("S2")  # bought, never installed
    var reopened := GameState.open(Fixture.path_in(dir))
    var effects := reopened.build_effects()
    assert_array(Array(effects.sources)).is_equal(["firmware:S1"])
    assert_float(effects.global("camera_detect_time")).is_equal_approx(1.3, 0.0001)
    assert_float(effects.global("alarm_arm_time")).is_equal(1.0)
    reopened.respec_firmware()
    var after := GameState.open(Fixture.path_in(dir)).build_effects()
    assert_array(Array(after.sources)).is_empty()
    for stat in ProgressEffects.GLOBAL_STATS:
        assert_float(after.global(stat)).is_equal(ProgressEffects.GLOBAL_DEFAULTS[stat])


func test_no_limit_on_bought_perks() -> void:
    var state := _state(20000)
    for item in TREE.nodes:  # tree order respects prerequisites
        assert_bool(state.buy_firmware(item.id).ok).override_failure_message(item.id).is_true()
    assert_int(state.data.firmware.size()).is_equal(12)
    for item in TREE.nodes:
        assert_bool(state.install_firmware(item.id).ok).is_true()
    assert_int(state.build_effects().sources.size()).is_equal(12)
    assert_int(state.build_effects().ghost_charges()).is_equal(1)


func test_armor_multiplier_scales_only_armor_damage() -> void:
    var health := HealthComponent.new()
    health.max_health = 150.0
    health.armor = 100.0
    add_child(health)
    var info := DamageInfo.create(30.0, DamageInfo.HITSCAN)
    info.armor_multiplier = 1.5
    health.apply_damage(info)
    assert_float(health.armor).is_equal_approx(55.0, 0.0001)
    assert_float(health.health).is_equal(150.0)
    var big := DamageInfo.create(80.0, DamageInfo.HITSCAN)
    big.armor_multiplier = 1.5
    health.apply_damage(big)  # 55 armor = 36.67 damage at x1.5, the rest hits HP
    assert_float(health.armor).is_equal(0.0)
    assert_float(health.health).is_equal_approx(150.0 - (80.0 - 55.0 / 1.5), 0.001)
    var plain := HealthComponent.new()
    plain.max_health = 150.0
    plain.armor = 100.0
    add_child(plain)
    plain.apply_damage(DamageInfo.create(30.0, DamageInfo.HITSCAN))
    assert_float(plain.armor).is_equal(70.0)  # multiplier 1.0 = B3 behaviour
    health.free()
    plain.free()

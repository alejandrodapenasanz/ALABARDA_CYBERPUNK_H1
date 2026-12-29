extends GdUnitTestSuite
## B6 · H21 · Contract economy (ContractConfig + contract_yakuza.tres, PROVISIONAL D-055): shipped data is
## valid, payout maths per difficulty, unknown/repeated objectives pay nothing, invalid data is detected,
## the four objectives are compatible in ONE run (no contradictory bonuses) and only a victory pays.

const CONFIG_PATH := "res://resources/progress/contract_yakuza.tres"


func _config() -> ContractConfig:
    return load(CONFIG_PATH)


func _all_ids() -> Array:
    return ContractRun.OBJECTIVE_IDS.duplicate()


func test_shipped_config_is_valid_and_matches_d055() -> void:
    var config := _config()
    assert_array(config.validation_errors()).is_empty()
    assert_int(config.base_for("easy")).is_equal(800)
    assert_int(config.base_for("normal")).is_equal(1200)
    assert_int(config.base_for("hard")).is_equal(1700)
    assert_int(config.objectives.size()).is_equal(4)
    var bonus := {}
    for objective in config.objectives:
        bonus[objective.id] = objective.bonus
    assert_dict(bonus).is_equal({"ghost_floor_1": 400, "no_general_alarm": 300, "floor_2_cleared": 300, "boss_no_heal": 300})
    # every objective measured by the run has data, and vice versa
    for id in ContractRun.OBJECTIVE_IDS:
        assert_object(config.objective(id)).override_failure_message(id).is_not_null()


func test_payout_maths_per_difficulty() -> void:
    var config := _config()
    assert_dict(config.payout("normal", [])).is_equal({"base": 1200, "bonuses": [], "total": 1200})
    assert_int(config.payout("normal", _all_ids()).total).is_equal(2500)
    assert_int(config.payout("easy", _all_ids()).total).is_equal(800 + 300 + 225 + 225 + 225)
    assert_int(config.payout("hard", _all_ids()).total).is_equal(1700 + 560 + 420 + 420 + 420)
    assert_int(config.max_payout("hard")).is_equal(3520)
    # the harder the contract, the better every line pays
    assert_bool(config.max_payout("easy") < config.max_payout("normal")).is_true()
    assert_bool(config.max_payout("normal") < config.max_payout("hard")).is_true()
    var partial := config.payout("normal", ["ghost_floor_1"])
    assert_int(partial.total).is_equal(1600)
    assert_str(partial.bonuses[0].name).is_equal("GHOST IN THE BATHHOUSE")


func test_unknown_and_repeated_objectives_pay_nothing() -> void:
    var config := _config()
    var result := config.payout("normal", ["boss_no_heal", "boss_no_heal", "cheat", ""])
    assert_int(result.total).is_equal(1500)
    assert_int(result.bonuses.size()).is_equal(1)
    assert_int(config.payout("nightmare", _all_ids()).total).is_equal(0)


func test_invalid_configs_are_detected() -> void:
    var bad := _config().duplicate(true) as ContractConfig
    bad.base_pay = {"easy": 0, "normal": 1200.5, "hard": "x"}
    bad.bonus_scale = {"easy": -1.0, "normal": INF, "hard": 1.0}
    var errors := bad.validation_errors()
    assert_bool(errors.size() >= 5).override_failure_message(str(errors)).is_true()
    var dup := _config().duplicate(true) as ContractConfig
    var extra := ContractObjective.new()
    extra.id = "ghost_floor_1"
    extra.display_name = "X"
    extra.bonus = 0
    dup.objectives.append(extra)
    var unknown := ContractObjective.new()
    unknown.id = "speedrun"
    unknown.display_name = "Y"
    unknown.bonus = 10
    dup.objectives.append(unknown)
    var listing := " ".join(dup.validation_errors())
    assert_str(listing).contains("duplicated objective ghost_floor_1")
    assert_str(listing).contains("speedrun is not measured")
    assert_str(listing).contains("bonus > 0")


func test_all_objectives_can_be_achieved_in_one_run() -> void:
    # D-107 · the contract is five attempts: the bathhouse (ghost) carried into the tower
    var bath := ContractRun.start("normal", "one-run")
    for to_floor in range(2, ContractRun.level_last_floor(1) + 1):
        assert_bool(bath.ride_elevator(to_floor, 0)).is_true()
    bath.mark_target_down()
    assert_bool(bath.complete_level()).is_true()
    var run := ContractRun.start("normal", "one-run-tower", ContractRun.LEVEL_COUNT)
    run.carry(bath.progress_after_level())
    for to_floor in range(ContractRun.TOWER_FIRST_FLOOR + 1, ContractRun.BOSS_FLOOR + 1):
        assert_bool(run.ride_elevator(to_floor, 0)).is_true()  # combat floor left cleared
    run.start_boss_fight()
    assert_bool(run.win()).is_true()
    var completed := run.completed_objectives()
    assert_array(completed).contains_exactly_in_any_order(_all_ids())
    assert_int(_config().payout(run.difficulty_id, completed).total).is_equal(2500)


func test_only_a_victory_has_objectives_to_pay() -> void:
    var failed := ContractRun.start("hard", "f")
    failed.ride_elevator(2)
    failed.fail()
    assert_array(failed.completed_objectives()).is_empty()
    var abandoned := ContractRun.start("hard", "a")
    abandoned.abandon()
    assert_array(abandoned.completed_objectives()).is_empty()
    var stained := ContractRun.start("easy", "s", ContractRun.LEVEL_COUNT)
    stained.carry({"ghost_failed": true})  # D-107: spotted in the bathhouse, three levels ago
    stained.mark_general_alarm()
    stained.ride_elevator(ContractRun.TOWER_FIRST_FLOOR + 1)
    stained.ride_elevator(ContractRun.COMBAT_FLOOR)
    stained.ride_elevator(ContractRun.BOSS_FLOOR, 2)
    stained.start_boss_fight()
    stained.mark_boss_heal()
    assert_bool(stained.win()).is_true()
    assert_array(stained.completed_objectives()).is_empty()
    assert_dict(_config().payout("easy", stained.completed_objectives())).is_equal({"base": 800, "bonuses": [], "total": 800})

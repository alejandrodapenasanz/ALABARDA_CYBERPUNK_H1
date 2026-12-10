extends GdUnitTestSuite
## B6 · H19/H21 · ContractRun (one attempt of the Yakuza contract): floors only go up (P-013, D-055),
## single final outcome, objectives measured per attempt, and the P-011 start rule (D-055).

const Fixture = preload("res://tests/support/save_fixture.gd")

var save_dir := ""


func before_test() -> void:
    save_dir = Fixture.new_dir("contract_run")


func after_test() -> void:
    Fixture.cleanup(save_dir)


func test_floors_only_go_up_one_at_a_time() -> void:
    var run := ContractRun.start("normal")
    assert_int(run.floor).is_equal(1)
    assert_bool(run.ride_elevator(3)).is_false()  # no skipping
    assert_bool(run.ride_elevator(1)).is_false()  # no staying / going back
    assert_bool(run.ride_elevator(2)).is_true()
    assert_bool(run.ride_elevator(1)).is_false()  # P-013: never back down
    assert_bool(run.ride_elevator(3, 0)).is_true()
    assert_int(run.next_floor()).is_equal(0)  # the last floor has no elevator up
    assert_bool(run.ride_elevator(4)).is_false()
    assert_bool(run.ride_elevator(0)).is_false()  # "no next floor" is not a destination
    assert_array(run.floor_history).is_equal([1, 2, 3])


func test_outcome_is_single_and_final() -> void:
    var run := ContractRun.start("hard")
    assert_bool(run.win()).is_false()  # the boss is on floor 3
    run.ride_elevator(2)
    run.ride_elevator(3, 1)
    assert_bool(run.win()).is_true()
    assert_bool(run.win()).is_false()
    assert_bool(run.fail()).is_false()  # a death after the victory changes nothing
    assert_bool(run.abandon()).is_false()
    assert_int(run.outcome).is_equal(ContractRun.Outcome.WON)
    assert_bool(run.ride_elevator(4)).is_false()
    var lost := ContractRun.start("easy")
    assert_bool(lost.fail()).is_true()
    assert_bool(lost.win()).is_false()
    assert_array(lost.completed_objectives()).is_empty()


func test_attempts_have_unique_ids_and_valid_difficulty() -> void:
    var a := ContractRun.start("normal")
    var b := ContractRun.start("normal")
    assert_str(a.attempt_id).is_not_equal(b.attempt_id)
    assert_str(ContractRun.start("nightmare").difficulty_id).is_equal("normal")
    assert_str(ContractRun.start("easy", "fixed").attempt_id).is_equal("fixed")


func test_objectives_are_measured_on_their_own_floor() -> void:
    var run := ContractRun.start("normal")
    assert_str(run.objective_status(ContractRun.GHOST_FLOOR_1)).is_equal("pending")
    run.ride_elevator(2)
    run.mark_detected(1)  # a floor-1 event after leaving it does not count
    run.mark_detected(2)
    assert_str(run.objective_status(ContractRun.GHOST_FLOOR_1)).is_equal("done")
    assert_str(run.objective_status(ContractRun.FLOOR_2_CLEARED)).is_equal("pending")
    run.ride_elevator(3, 2)  # two guards still alive on floor 2
    assert_str(run.objective_status(ContractRun.FLOOR_2_CLEARED)).is_equal("failed")
    run.mark_boss_heal()  # healing before the fight starts is free
    assert_bool(run.boss_fight_healed).is_false()
    run.start_boss_fight()
    run.win()
    assert_array(run.completed_objectives()).is_equal([ContractRun.GHOST_FLOOR_1, ContractRun.NO_GENERAL_ALARM,
            ContractRun.BOSS_NO_HEAL])


func test_failed_objectives_stay_failed() -> void:
    var run := ContractRun.start("normal")
    run.mark_detected(1)
    run.mark_general_alarm()
    run.ride_elevator(2)
    run.ride_elevator(3, 0)
    run.start_boss_fight()
    run.mark_boss_heal()
    run.win()
    assert_array(run.completed_objectives()).is_equal([ContractRun.FLOOR_2_CLEARED])
    for id in [ContractRun.GHOST_FLOOR_1, ContractRun.NO_GENERAL_ALARM, ContractRun.BOSS_NO_HEAL]:
        assert_str(run.objective_status(id)).is_equal("failed")


func test_p011_one_weapon_is_enough_and_zero_is_refused() -> void:
    var state := GameState.open(Fixture.path_in(save_dir))
    assert_str(state.contract_start_blocker()).is_equal("")  # new game: three initial weapons
    assert_bool(state.set_loadout(["", "katana", ""]).ok).is_true()
    assert_str(state.contract_start_blocker()).is_equal("")
    assert_bool(state.set_loadout(["", "", ""]).ok).is_true()
    assert_str(state.contract_start_blocker()).is_equal("NO_WEAPONS")

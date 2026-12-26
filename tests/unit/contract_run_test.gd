extends GdUnitTestSuite
## B6 · H19/H21 · ContractRun (one attempt of the Yakuza contract): floors only go up (P-013, D-055),
## single final outcome, objectives measured per attempt, and the P-011 start rule (D-055). D-090: four
## floors (bathhouse + tower), tests written against the floor-role constants.

const Fixture = preload("res://tests/support/save_fixture.gd")

var save_dir := ""


func before_test() -> void:
    save_dir = Fixture.new_dir("contract_run")


func after_test() -> void:
    Fixture.cleanup(save_dir)


## Rides every elevator from the current floor up to `target` (combat floor left with `alive` guards).
func _ride_to(run: ContractRun, target: int, alive: int = 0) -> void:
    while run.floor < target:
        run.ride_elevator(run.floor + 1, alive)


func test_floors_only_go_up_one_at_a_time() -> void:
    var run := ContractRun.start("normal")
    assert_int(run.floor).is_equal(1)
    assert_bool(run.ride_elevator(3)).is_false()  # no skipping
    assert_bool(run.ride_elevator(1)).is_false()  # no staying / going back
    assert_bool(run.ride_elevator(2)).is_true()
    assert_bool(run.ride_elevator(1)).is_false()  # P-013: never back down
    var expected: Array[int] = [1, 2]
    for to_floor in range(3, ContractRun.FLOOR_COUNT + 1):
        assert_bool(run.ride_elevator(to_floor, 0)).is_true()
        expected.append(to_floor)
    assert_int(run.next_floor()).is_equal(0)  # the last floor has no elevator up
    assert_bool(run.ride_elevator(ContractRun.FLOOR_COUNT + 1)).is_false()
    assert_bool(run.ride_elevator(0)).is_false()  # "no next floor" is not a destination
    assert_array(run.floor_history).is_equal(expected)


## D-090 · Roles of the floors in contract v2: bathhouse first, then the tower with the boss on top.
func test_floor_roles_follow_the_contract_v2_route() -> void:
    assert_int(ContractRun.FLOOR_COUNT).is_equal(4)
    assert_int(ContractRun.GHOST_FLOOR).is_equal(1)
    assert_int(ContractRun.OFFICE_FIRST_FLOOR).is_equal(2)
    assert_int(ContractRun.COMBAT_FLOOR).is_greater(ContractRun.OFFICE_FIRST_FLOOR)
    assert_int(ContractRun.BOSS_FLOOR).is_equal(ContractRun.FLOOR_COUNT)


func test_outcome_is_single_and_final() -> void:
    var run := ContractRun.start("hard")
    assert_bool(run.win()).is_false()  # the boss is on the last floor
    _ride_to(run, ContractRun.BOSS_FLOOR - 1)
    assert_bool(run.win()).is_false()
    _ride_to(run, ContractRun.BOSS_FLOOR, 1)
    assert_bool(run.win()).is_true()
    assert_bool(run.win()).is_false()
    assert_bool(run.fail()).is_false()  # a death after the victory changes nothing
    assert_bool(run.abandon()).is_false()
    assert_int(run.outcome).is_equal(ContractRun.Outcome.WON)
    assert_bool(run.ride_elevator(ContractRun.FLOOR_COUNT + 1)).is_false()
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
    run.ride_elevator(ContractRun.GHOST_FLOOR + 1)
    run.mark_detected(ContractRun.GHOST_FLOOR)  # an event of the ghost floor after leaving it does not count
    run.mark_detected(run.floor)
    assert_str(run.objective_status(ContractRun.GHOST_FLOOR_1)).is_equal("done")
    _ride_to(run, ContractRun.COMBAT_FLOOR)
    assert_str(run.objective_status(ContractRun.FLOOR_2_CLEARED)).is_equal("pending")
    run.ride_elevator(ContractRun.COMBAT_FLOOR + 1, 2)  # two guards still alive on the combat floor
    assert_str(run.objective_status(ContractRun.FLOOR_2_CLEARED)).is_equal("failed")
    _ride_to(run, ContractRun.BOSS_FLOOR)
    run.mark_boss_heal()  # healing before the fight starts is free
    assert_bool(run.boss_fight_healed).is_false()
    run.start_boss_fight()
    run.win()
    assert_array(run.completed_objectives()).is_equal([ContractRun.GHOST_FLOOR_1, ContractRun.NO_GENERAL_ALARM,
            ContractRun.BOSS_NO_HEAL])


func test_failed_objectives_stay_failed() -> void:
    var run := ContractRun.start("normal")
    run.mark_detected(ContractRun.GHOST_FLOOR)
    run.mark_general_alarm()
    _ride_to(run, ContractRun.BOSS_FLOOR, 0)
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

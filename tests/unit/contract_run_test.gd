extends GdUnitTestSuite
## B6 · H19/H21 · ContractRun (one attempt of the Yakuza contract): floors only go up (P-013, D-055),
## single final outcome, objectives measured per attempt, and the P-011 start rule (D-055). D-107: five
## levels (one attempt each), level exit, saved progress carried between levels.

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


## D-107 · Inside a level the floors only go up one at a time; the level's last floor has no elevator.
func test_floors_only_go_up_one_at_a_time_inside_the_level() -> void:
    var run := ContractRun.start("normal")
    assert_int(run.level).is_equal(1)
    assert_int(run.floor).is_equal(1)
    assert_bool(run.ride_elevator(3)).is_false()  # no skipping
    assert_bool(run.ride_elevator(1)).is_false()  # no staying / going back
    assert_bool(run.ride_elevator(2)).is_true()
    assert_bool(run.ride_elevator(1)).is_false()  # P-013: never back down
    assert_bool(run.ride_elevator(3)).is_true()
    assert_int(run.next_floor()).is_equal(0)  # last floor of level 1: the exit, not an elevator
    assert_bool(run.ride_elevator(4)).is_false()  # the next level is another attempt
    assert_bool(run.ride_elevator(0)).is_false()
    var expected: Array[int] = [1, 2, 3]
    assert_array(run.floor_history).is_equal(expected)


## D-107 · Five levels with consecutive blocks of floors; the floor roles live in their levels.
func test_levels_own_consecutive_floor_blocks() -> void:
    assert_int(ContractRun.LEVEL_COUNT).is_equal(5)
    var total := 0
    for floors in ContractRun.LEVEL_FLOORS:
        total += floors
    assert_int(total).is_equal(ContractRun.FLOOR_COUNT)
    var firsts: Array[int] = []
    var lasts: Array[int] = []
    for level in range(1, ContractRun.LEVEL_COUNT + 1):
        firsts.append(ContractRun.level_first_floor(level))
        lasts.append(ContractRun.level_last_floor(level))
    assert_array(firsts).is_equal([1, 4, 7, 10, 13])
    assert_array(lasts).is_equal([3, 6, 9, 12, 16])
    for floor_index in range(1, ContractRun.FLOOR_COUNT + 1):
        var level := ContractRun.level_of(floor_index)
        assert_bool(floor_index >= ContractRun.level_first_floor(level) and floor_index <= ContractRun.level_last_floor(level)).is_true()
    assert_int(ContractRun.level_of(ContractRun.GHOST_FLOOR)).is_equal(1)
    assert_int(ContractRun.level_of(ContractRun.OFFICE_FIRST_FLOOR)).is_equal(5)
    assert_int(ContractRun.level_of(ContractRun.COMBAT_FLOOR)).is_equal(5)
    assert_int(ContractRun.BOSS_FLOOR).is_equal(ContractRun.FLOOR_COUNT)
    var later := ContractRun.start("normal", "", 3)
    assert_int(later.floor).is_equal(7)
    assert_int(ContractRun.start("normal", "", 99).level).is_equal(5)


## D-107 · The level exit only works on the level's last floor, with the target down, and never in the tower.
func test_level_exit_needs_the_target_down() -> void:
    var run := ContractRun.start("normal", "", 2)
    assert_bool(run.complete_level()).is_false()
    _ride_to(run, ContractRun.level_last_floor(2))
    assert_bool(run.complete_level()).is_false()  # Saito still alive
    run.mark_target_down()
    assert_bool(run.complete_level()).is_true()
    assert_int(run.outcome).is_equal(ContractRun.Outcome.LEVEL_COMPLETE)
    assert_bool(run.complete_level()).is_false()
    assert_bool(run.win()).is_false()
    assert_bool(run.fail()).is_false()
    assert_int(int(run.progress_after_level().level)).is_equal(3)
    var tower := ContractRun.start("normal", "", 5)
    _ride_to(tower, ContractRun.BOSS_FLOOR)
    tower.mark_target_down()
    assert_bool(tower.complete_level()).is_false()  # the boss ends the contract
    assert_bool(tower.win()).is_true()


## D-107 · A completed level hands the contract-wide state to the next level's attempt.
func test_progress_carries_objectives_kills_and_time() -> void:
    var first := ContractRun.start("hard")
    first.mark_detected(ContractRun.GHOST_FLOOR)
    first.add_kill()
    first.add_kill()
    first.mark_general_alarm()
    _ride_to(first, 3)
    first.mark_target_down()
    first.complete_level()
    var progress := first.progress_after_level()
    assert_int(int(progress.level)).is_equal(2)
    assert_str(String(progress.difficulty)).is_equal("hard")
    assert_bool(progress.ghost_failed).is_true()
    assert_bool(progress.general_alarm).is_true()
    assert_int(int(progress.kills)).is_equal(2)
    assert_dict(SaveData.normalized_progress(progress)).is_not_empty()
    var next := ContractRun.start("hard", "", int(progress.level))
    next.carry(progress)
    next.add_kill()
    var again := next.progress_after_level()
    assert_int(int(again.kills)).is_equal(3)
    assert_bool(again.ghost_failed).is_true()
    assert_str(next.objective_status(ContractRun.GHOST_FLOOR_1)).is_equal("failed")
    assert_str(next.objective_status(ContractRun.NO_GENERAL_ALARM)).is_equal("failed")


func test_saved_progress_is_validated() -> void:
    assert_dict(SaveData.normalized_progress({"level": 3, "difficulty": "easy"})).contains_key_value("level", 3)
    for bad in [null, [], {"level": 1, "difficulty": "easy"}, {"level": 6, "difficulty": "easy"},
            {"level": 2, "difficulty": "nightmare"}, {"level": 2.5, "difficulty": "easy"},
            {"level": 2, "difficulty": "easy", "kills": -1}, {"level": 2, "difficulty": "easy", "seconds": "x"}]:
        assert_dict(SaveData.normalized_progress(bad)).is_empty()


func test_keys_and_intel_belong_to_the_attempt() -> void:
    var run := ContractRun.start("normal")
    assert_bool(run.has_key("staff_card")).is_false()
    run.add_key("staff_card")
    assert_bool(run.has_key("staff_card")).is_true()
    assert_bool(run.add_intel("bath_ledger")).is_true()
    assert_bool(run.add_intel("bath_ledger")).is_false()  # read once
    run.fail()
    run.add_key("dojo_key")
    assert_bool(run.has_key("dojo_key")).is_false()


func test_outcome_is_single_and_final() -> void:
    var run := ContractRun.start("hard", "", 5)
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
    assert_bool(run.progress_after_level().ghost_failed).is_false()
    var tower := ContractRun.start("normal", "", 5)
    tower.carry(run.progress_after_level())
    _ride_to(tower, ContractRun.COMBAT_FLOOR)
    assert_str(tower.objective_status(ContractRun.FLOOR_2_CLEARED)).is_equal("pending")
    tower.ride_elevator(ContractRun.COMBAT_FLOOR + 1, 2)  # two guards still alive on the combat floor
    assert_str(tower.objective_status(ContractRun.FLOOR_2_CLEARED)).is_equal("failed")
    tower.mark_boss_heal()  # healing before the fight starts is free
    assert_bool(tower.boss_fight_healed).is_false()
    tower.start_boss_fight()
    tower.win()
    assert_array(tower.completed_objectives()).is_equal([ContractRun.GHOST_FLOOR_1, ContractRun.NO_GENERAL_ALARM,
            ContractRun.BOSS_NO_HEAL])


func test_failed_objectives_stay_failed() -> void:
    var run := ContractRun.start("normal", "", 5)
    run.carry({"ghost_failed": true})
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

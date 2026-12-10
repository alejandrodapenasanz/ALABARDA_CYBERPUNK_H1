extends GdUnitTestSuite
## B6 · H20/H21 · Persistence of contract victories: SaveData schema 3 (record of won contracts, migrated
## from schema 2), and GameState.complete_contract as ONE idempotent transaction (trophies, shuriken flag,
## credits, record) that never pays twice for the same attempt, survives close/reopen and changes nothing
## when the save fails.

const Fixture = preload("res://tests/support/save_fixture.gd")

var save_dir := ""


func before_test() -> void:
    save_dir = Fixture.new_dir("contract_reward")


func after_test() -> void:
    Fixture.cleanup(save_dir)


func test_schema_2_save_migrates_to_3_with_an_empty_record() -> void:
    var old := SaveData.new_game().to_dict()
    old.schema_version = 2
    old.erase("contracts")
    var parsed := SaveData.parse(old)
    assert_bool(parsed.ok).is_true()
    assert_int(parsed.migrated_from).is_equal(2)
    var data: SaveData = parsed.data
    assert_int(data.contracts.completed).is_equal(0)
    assert_dict(data.contracts.by_difficulty).is_equal({"easy": 0, "normal": 0, "hard": 0})
    assert_dict(data.contracts.last).is_empty()


func test_malformed_contract_record_is_rejected() -> void:
    for bad in [{"completed": -1, "by_difficulty": {}, "last": {}}, {"completed": 1, "by_difficulty": {"nightmare": 1}, "last": {}},
            {"completed": 1, "by_difficulty": {}, "last": []}, "nope"]:
        var dict := SaveData.new_game().to_dict()
        dict.contracts = bad
        assert_bool(SaveData.parse(dict).ok).override_failure_message(str(bad)).is_false()


func test_victory_records_everything_once_per_attempt() -> void:
    var state := GameState.open(Fixture.path_in(save_dir))
    var breakdown := {"base": 1200, "bonuses": [{"id": "no_general_alarm", "name": "SIN ALARMA GENERAL", "amount": 300}],
            "total": 1500}
    var first := state.complete_contract("attempt-a", "normal", breakdown, {"seconds": 900, "kills": 7})
    assert_bool(first.ok).is_true()
    assert_str(first.code).is_equal("FIRST_BOSS")
    assert_int(first.delta).is_equal(1500)
    assert_int(state.credits()).is_equal(3500)
    assert_array(state.data.trophies).contains_exactly(["yakuza_contract", "yakuza_boss"])
    assert_bool(state.data.flags.shuriken_unlocked).is_true()
    assert_int(state.contracts_completed()).is_equal(1)
    assert_int(state.last_contract().total).is_equal(1500)
    assert_int(state.last_contract().kills).is_equal(7)
    # same attempt again: no payment, no record
    var repeated := state.complete_contract("attempt-a", "normal", breakdown)
    assert_bool(repeated.duplicate).is_true()
    assert_int(state.credits()).is_equal(3500)
    assert_int(state.contracts_completed()).is_equal(1)
    # a NEW victory pays again; trophies are not duplicated
    var second := state.complete_contract("attempt-b", "hard", {"base": 1700, "bonuses": [], "total": 1700})
    assert_str(second.code).is_equal("OK")
    assert_int(state.credits()).is_equal(5200)
    assert_int(state.data.trophies.size()).is_equal(2)
    assert_int(state.data.contracts.by_difficulty.hard).is_equal(1)
    # persisted
    var reopened := GameState.open(Fixture.path_in(save_dir))
    assert_int(reopened.credits()).is_equal(5200)
    assert_int(reopened.contracts_completed()).is_equal(2)
    assert_str(reopened.last_contract().difficulty).is_equal("hard")
    assert_bool(reopened.data.has_transaction("contract-win-attempt-a")).is_true()


func test_invalid_victories_are_refused_without_changes() -> void:
    var state := GameState.open(Fixture.path_in(save_dir))
    assert_bool(state.complete_contract("", "normal").ok).is_false()
    assert_bool(state.complete_contract("x", "nightmare").ok).is_false()
    assert_bool(state.complete_contract("y", "normal", {"total": -5}).ok).is_false()
    assert_int(state.credits()).is_equal(2000)
    assert_array(state.data.trophies).is_empty()
    state.store.fail_at = "after_tmp"
    var failed := state.complete_contract("z", "normal", {"total": 100})
    state.store.fail_at = ""
    assert_bool(failed.ok).is_false()
    assert_int(state.credits()).is_equal(2000)
    assert_int(state.contracts_completed()).is_equal(0)
    assert_bool(state.data.flags.has("shuriken_unlocked")).is_false()
    # the failed attempt can still be recorded once the save works again
    assert_bool(state.complete_contract("z", "normal", {"total": 100}).ok).is_true()
    assert_int(state.credits()).is_equal(2100)

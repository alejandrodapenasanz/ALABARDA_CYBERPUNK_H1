extends GdUnitTestSuite
## H13 · GameState transactions: idempotency, non-negative credits, autosave + rollback on failed save,
## blocked writes, difficulty as a setting that never alters progress, recovery written back.

const Fixture = preload("res://tests/support/save_fixture.gd")

var dir := ""


func before_test() -> void:
    dir = Fixture.new_dir("state")


func after_test() -> void:
    Fixture.cleanup(dir)


func _open() -> GameState:
    return GameState.open(Fixture.path_in(dir))


func test_new_game_is_not_written_until_first_transaction() -> void:
    var state := _open()
    assert_int(state.credits()).is_equal(2000)
    assert_array(Fixture.files(dir)).is_empty()
    assert_bool(state.grant_credits(50).ok).is_true()
    assert_bool(Fixture.files(dir).has("progress.json")).is_true()
    assert_int(_open().credits()).is_equal(2050)


func test_transaction_id_is_idempotent() -> void:
    var state := _open()
    assert_bool(state.grant_credits(100, "reward-1").ok).is_true()
    var again := state.grant_credits(100, "reward-1")
    assert_bool(again.ok).is_true()
    assert_bool(again.duplicate).is_true()
    assert_int(state.credits()).is_equal(2100)
    # idempotency survives closing and reopening
    assert_bool(_open().grant_credits(100, "reward-1").duplicate).is_true()
    assert_int(_open().credits()).is_equal(2100)


func test_credits_never_go_negative() -> void:
    var state := _open()
    var result := state.transact("", "spend", "x", func(draft: SaveData) -> Dictionary:
        draft.credits -= 5000
        return {"ok": true, "delta": -5000})
    assert_bool(result.ok).is_false()
    assert_str(result.code).is_equal("NEGATIVE_CREDITS")
    assert_int(state.credits()).is_equal(2000)
    assert_bool(state.grant_credits(0).ok).is_false()
    assert_bool(state.grant_credits(-10).ok).is_false()
    assert_int(state.credits()).is_equal(2000)


func test_failed_save_rolls_back_the_change() -> void:
    var state := _open()
    state.store.fail_at = "after_tmp"
    var result := state.grant_credits(500, "t-fail")
    assert_bool(result.ok).is_false()
    assert_str(result.code).is_equal("SAVE_FAILED")
    assert_int(state.credits()).is_equal(2000)
    assert_bool(state.data.has_transaction("t-fail")).is_false()
    state.store.fail_at = ""
    assert_bool(state.grant_credits(500, "t-fail").ok).is_true()
    assert_int(state.credits()).is_equal(2500)


func test_blocked_save_refuses_mutations() -> void:
    var raw := SaveData.new_game().to_dict()
    raw.schema_version = SaveData.SCHEMA_VERSION + 1
    Fixture.write_text(Fixture.path_in(dir), JSON.stringify(raw))
    var state := _open()
    assert_bool(state.save_blocked).is_true()
    assert_str(state.grant_credits(10).code).is_equal("SAVE_BLOCKED")
    assert_bool(state.notices.size() > 0).is_true()


func test_three_difficulties_never_alter_progress() -> void:
    var state := _open()
    state.grant_credits(321, "seed")
    var before := state.data.to_dict()
    for id in ["easy", "hard", "normal"]:
        assert_bool(state.set_difficulty(id).ok).is_true()
        var now := _open().data.to_dict()
        assert_str(now.difficulty).is_equal(id)
        for key in ["credits", "weapons", "upgrades", "firmware", "loadout", "equipped_ultimate", "trophies", "flags"]:
            assert_bool(now[key] == before[key]).override_failure_message("%s changed with %s" % [key, id]).is_true()
    assert_str(state.set_difficulty("normal").code).is_equal("UNCHANGED")
    assert_str(state.set_difficulty("ultra").code).is_equal("UNKNOWN_DIFFICULTY")


func test_difficulty_cycle_order() -> void:
    var state := _open()
    assert_str(state.next_difficulty()).is_equal("hard")
    state.set_difficulty("hard")
    assert_str(state.next_difficulty()).is_equal("easy")


func test_recovered_state_is_written_back_as_main() -> void:
    var state := _open()
    state.grant_credits(10)
    state.grant_credits(20)  # main = 2030, bak = 2010
    Fixture.write_text(Fixture.path_in(dir), "broken")
    var recovered := _open()
    assert_str(recovered.source).is_equal("bak")
    assert_int(recovered.credits()).is_equal(2010)
    assert_str(SaveStore.new(Fixture.path_in(dir)).load_state().source).is_equal("main")
    assert_bool(Fixture.files(dir).has("progress.json.corrupt-1")).is_true()


func test_initial_weapons_are_always_owned() -> void:
    var state := _open()
    for id in ["katana", "pistol_suppressed", "shotgun_double"]:
        assert_bool(state.owns_weapon(id)).is_true()
    for id in ["rifle_suppressed", "chainsword", "revolver"]:
        assert_bool(state.owns_weapon(id)).is_false()


func test_run_state_freezes_difficulty_of_the_attempt() -> void:
    var state := _open()
    state.set_difficulty("hard")
    var run := RunState.start(state)
    state.set_difficulty("easy")
    assert_str(run.difficulty_id).is_equal("hard")
    assert_float(run.effects.difficulty.enemy_damage_scale).is_equal(1.4)
    assert_bool(run.has_method("to_dict")).is_false()

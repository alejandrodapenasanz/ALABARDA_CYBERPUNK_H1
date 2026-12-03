extends GdUnitTestSuite
## H13 · Atomic save and recovery policy (P-005/D-042) on isolated folders: missing, corrupt, interrupted
## writes, backups and future versions. Damaged files are never deleted.

const Fixture = preload("res://tests/support/save_fixture.gd")

var dir := ""


func before_test() -> void:
    dir = Fixture.new_dir("store")


func after_test() -> void:
    Fixture.cleanup(dir)


func _saved(credits: int) -> SaveData:
    var data := SaveData.new_game()
    data.credits = credits
    return data


func test_missing_file_starts_new_game_without_writing() -> void:
    var store := SaveStore.new(Fixture.path_in(dir))
    var loaded := store.load_state()
    assert_str(loaded.source).is_equal("new")
    assert_int(loaded.data.credits).is_equal(SaveData.STARTING_CREDITS)
    assert_bool(loaded.blocked).is_false()
    assert_array(Fixture.files(dir)).is_empty()


func test_atomic_save_roundtrip_keeps_previous_as_backup() -> void:
    var store := SaveStore.new(Fixture.path_in(dir))
    assert_int(store.save(_saved(100))).is_equal(OK)
    assert_int(store.save(_saved(200))).is_equal(OK)
    assert_array(Fixture.files(dir)).is_equal(PackedStringArray(["progress.json", "progress.json.bak"]))
    assert_int(store.load_state().data.credits).is_equal(200)
    var backup := SaveData.parse_json(FileAccess.get_file_as_string(store.bak_path()))
    assert_int(backup.data.credits).is_equal(100)


func test_corrupt_main_recovers_backup_and_preserves_damaged_file() -> void:
    var store := SaveStore.new(Fixture.path_in(dir))
    store.save(_saved(100))
    store.save(_saved(200))
    Fixture.write_text(store.path, "{\"credits\": 2")  # truncated
    var loaded := store.load_state()
    assert_str(loaded.source).is_equal("bak")
    assert_int(loaded.data.credits).is_equal(100)
    assert_bool(loaded.needs_write).is_true()
    assert_bool(Fixture.files(dir).has("progress.json.corrupt-1")).is_true()
    assert_str(FileAccess.get_file_as_string(store.path + ".corrupt-1")).is_equal("{\"credits\": 2")


func test_everything_corrupt_starts_new_game_and_keeps_all_files() -> void:
    var store := SaveStore.new(Fixture.path_in(dir))
    Fixture.write_text(store.path, "garbage")
    Fixture.write_text(store.bak_path(), "{\"schema_version\": 1}")
    var loaded := store.load_state()
    assert_str(loaded.source).is_equal("new")
    assert_int(loaded.data.credits).is_equal(SaveData.STARTING_CREDITS)
    assert_array(Fixture.files(dir)).is_equal(PackedStringArray(["progress.json.bak.corrupt-1", "progress.json.corrupt-1"]))
    assert_int(loaded.notices.size()).is_greater_equal(2)
    # a second corruption does not overwrite the first preserved copy
    Fixture.write_text(store.path, "garbage 2")
    store.load_state()
    assert_bool(Fixture.files(dir).has("progress.json.corrupt-2")).is_true()


func test_write_interrupted_after_tmp_keeps_old_main() -> void:
    var store := SaveStore.new(Fixture.path_in(dir))
    store.save(_saved(100))
    store.fail_at = "after_tmp"
    assert_int(store.save(_saved(999))).is_not_equal(OK)
    var loaded := SaveStore.new(Fixture.path_in(dir)).load_state()
    assert_str(loaded.source).is_equal("main")
    assert_int(loaded.data.credits).is_equal(100)


func test_write_interrupted_after_backup_recovers_complete_tmp() -> void:
    var store := SaveStore.new(Fixture.path_in(dir))
    store.save(_saved(100))
    store.fail_at = "after_backup"
    assert_int(store.save(_saved(300))).is_not_equal(OK)
    assert_bool(FileAccess.file_exists(store.path)).is_false()
    var loaded := SaveStore.new(Fixture.path_in(dir)).load_state()
    assert_str(loaded.source).is_equal("tmp")
    assert_int(loaded.data.credits).is_equal(300)


func test_partial_tmp_next_to_valid_main_is_ignored() -> void:
    var store := SaveStore.new(Fixture.path_in(dir))
    store.save(_saved(100))
    Fixture.write_text(store.tmp_path(), "{\"half")
    var loaded := store.load_state()
    assert_str(loaded.source).is_equal("main")
    assert_int(loaded.data.credits).is_equal(100)


func test_future_version_is_never_touched_and_blocks_writes() -> void:
    var store := SaveStore.new(Fixture.path_in(dir))
    var raw := SaveData.new_game().to_dict()
    raw.schema_version = SaveData.SCHEMA_VERSION + 1
    var text := JSON.stringify(raw)
    Fixture.write_text(store.path, text)
    var loaded := store.load_state()
    assert_bool(loaded.blocked).is_true()
    assert_str(FileAccess.get_file_as_string(store.path)).is_equal(text)
    assert_array(Fixture.files(dir)).is_equal(PackedStringArray(["progress.json"]))


func test_save_slot_argument_shape() -> void:
    assert_str(SaveStore.default_path()).starts_with("user://saves/")
    assert_str(SaveStore.default_path()).ends_with(".json")

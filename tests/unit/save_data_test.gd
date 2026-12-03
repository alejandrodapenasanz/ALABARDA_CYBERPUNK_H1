extends GdUnitTestSuite
## H13 · SaveData schema: new game (P-005/D-042), JSON roundtrip, migration, future versions and
## validation of malformed data. No attempt state is serialized.


func test_new_game_matches_approved_initial_state() -> void:
    var data := SaveData.new_game()
    assert_int(data.credits).is_equal(2000)
    assert_str(data.difficulty).is_equal("normal")
    assert_str(data.equipped_ultimate).is_equal("dead_eye")
    assert_array(data.weapons.keys()).contains_exactly_in_any_order(["katana", "pistol_suppressed", "shotgun_double"])
    for id in data.weapons:
        assert_str(data.weapons[id].state).is_equal(SaveData.OWNED)
    assert_dict(data.firmware).is_empty()
    assert_dict(data.upgrades).is_empty()
    assert_array(data.loadout).is_equal(["katana", "pistol_suppressed", "shotgun_double"])


func test_json_roundtrip_preserves_everything() -> void:
    var data := SaveData.new_game()
    data.credits = 1234
    data.difficulty = "hard"
    data.weapons["revolver"] = {"state": SaveData.PENDING_DELIVERY, "paid": 1000}
    data.upgrades["pistol_magazine"] = {"state": SaveData.PENDING_DELIVERY, "paid": 350}
    data.firmware["R1"] = {"state": SaveData.INSTALLED, "paid": 300}
    data.trophies = ["yakuza_boss"]
    data.flags = {"shuriken_unlocked": true}
    data.record_transaction("t-1", "buy", "revolver", -1000)
    data.save_counter = 7
    var parsed := SaveData.parse_json(data.to_json())
    assert_bool(parsed.ok).is_true()
    var back: SaveData = parsed.data
    assert_dict(back.to_dict()).is_equal(data.to_dict())
    assert_int(typeof(back.weapons["revolver"].paid)).is_equal(TYPE_INT)


func test_only_permanent_keys_are_serialized() -> void:
    var keys := SaveData.new_game().to_dict().keys()
    for forbidden in ["health", "hp", "energy", "alarm", "general_alarm", "corpses", "enemies", "stealth", "position"]:
        assert_bool(keys.has(forbidden)).is_false()


func test_unversioned_save_migrates_to_current_schema() -> void:
    var parsed := SaveData.parse({"credits": 500, "owned_weapons": ["katana", "revolver"]})
    assert_bool(parsed.ok).is_true()
    assert_int(parsed.migrated_from).is_equal(0)
    var data: SaveData = parsed.data
    assert_int(data.credits).is_equal(500)
    assert_str(data.item_state(data.weapons, "revolver")).is_equal(SaveData.OWNED)
    # missing initial weapons are restored so the game stays playable
    assert_str(data.item_state(data.weapons, "shotgun_double")).is_equal(SaveData.OWNED)
    assert_bool(data.to_dict().schema_version == SaveData.SCHEMA_VERSION).is_true()
    assert_bool(" ".join(data.repairs).contains("MIGRATED")).is_true()


func test_future_schema_is_refused_not_downgraded() -> void:
    var raw := SaveData.new_game().to_dict()
    raw.schema_version = SaveData.SCHEMA_VERSION + 1
    var parsed := SaveData.parse(raw)
    assert_bool(parsed.ok).is_false()
    assert_bool(parsed.get("future", false)).is_true()


func test_malformed_data_is_rejected() -> void:
    var base := SaveData.new_game().to_dict()
    var cases := [
        ["credits", -5], ["credits", 10.5], ["credits", "100"], ["difficulty", "nightmare"],
        ["weapons", []], ["firmware", {"R1": {"state": "active", "paid": 0}}],
        ["upgrades", {"x": {"state": SaveData.INSTALLED, "paid": -1}}], ["loadout", ["a", "b", "c", "d"]],
        ["transactions", [{"delta": 1}]], ["save_counter", -1],
    ]
    for case in cases:
        var raw := base.duplicate(true)
        raw[case[0]] = case[1]
        assert_bool(SaveData.parse(raw).ok).override_failure_message("%s=%s accepted" % case).is_false()
    assert_bool(SaveData.parse_json("{not json").ok).is_false()
    assert_bool(SaveData.parse_json("[1,2]").ok).is_false()


func test_ledger_is_bounded_and_detects_duplicates() -> void:
    var data := SaveData.new_game()
    for i in range(SaveData.LEDGER_LIMIT + 10):
        data.record_transaction("id-%d" % i, "grant", "x", 1)
    assert_int(data.transactions.size()).is_equal(SaveData.LEDGER_LIMIT)
    assert_bool(data.has_transaction("id-%d" % (SaveData.LEDGER_LIMIT + 9))).is_true()
    assert_bool(data.has_transaction("id-0")).is_false()
    assert_bool(data.has_transaction("")).is_false()

extends GdUnitTestSuite
## B5 · H18 · Saved loadout and ultimate (GameState): any three usable weapons in free slots, empty slots
## allowed, no duplicate model, weapons pending delivery/assembly or never bought refused, tampered saves
## sanitised, one valid ultimate, installed-firmware view and showcase data. No credits or items move.

const Fixture = preload("res://tests/support/save_fixture.gd")

var dir := ""


func before_test() -> void:
    dir = Fixture.new_dir("loadout")


func after_test() -> void:
    Fixture.cleanup(dir)


func _open() -> GameState:
    return GameState.open(Fixture.path_in(dir))


## Fixture: weapons assembled (OWNED) without going through the delivery flow.
func _owning(ids: Array) -> GameState:
    var state := _open()
    state.transact("fixture-own", "fixture", "weapons", func(draft: SaveData) -> Dictionary:
        for id in ids:
            draft.weapons[id] = {"state": SaveData.OWNED, "paid": 0}
        return {"ok": true, "delta": 0})
    return state


func test_new_game_loadout_and_ultimate_are_the_approved_defaults() -> void:
    var state := _open()
    assert_array(state.saved_loadout()).is_equal([&"katana", &"pistol_suppressed", &"shotgun_double"])
    assert_str(state.saved_ultimate()).is_equal("dead_eye")


func test_any_three_usable_weapons_in_any_order_are_saved() -> void:
    var state := _owning(["rifle_suppressed", "chainsword", "revolver"])
    var credits := state.credits()
    assert_bool(state.set_loadout(["chainsword", "rifle_suppressed", "revolver"]).ok).is_true()
    assert_array(_open().saved_loadout()).is_equal([&"chainsword", &"rifle_suppressed", &"revolver"])
    assert_bool(state.set_loadout(["katana", "chainsword", "pistol_suppressed"]).ok).is_true()  # two melee + one
    assert_int(state.credits()).is_equal(credits)
    assert_int(state.data.weapons.size()).is_equal(6)


func test_refused_loadouts_change_nothing() -> void:
    var state := _owning(["revolver"])
    state.grant_credits(5000, "seed")
    state.buy_weapon("rifle_suppressed")  # pending delivery
    var before := state.saved_loadout()
    for spec in [[["katana", "katana", "revolver"], "DUPLICATE_WEAPON"],
            [["katana", "rifle_suppressed", ""], "WEAPON_NOT_ASSEMBLED"],
            [["chainsword", "", ""], "NOT_OWNED_WEAPON"],
            [["shuriken", "", ""], "UNKNOWN_ITEM"],
            [["katana", "revolver"], "INVALID_LOADOUT"],
            [["katana", "pistol_suppressed", "shotgun_double"], "UNCHANGED"]]:
        var result := state.set_loadout(spec[0])
        assert_bool(result.ok).override_failure_message(str(spec)).is_false()
        assert_str(result.code).is_equal(spec[1])
    assert_array(_open().saved_loadout()).is_equal(before)


func test_empty_slots_are_allowed_and_kept() -> void:
    var state := _open()
    assert_bool(state.set_loadout(["", "katana", ""]).ok).is_true()
    assert_array(_open().saved_loadout()).is_equal([&"", &"katana", &""])
    assert_bool(state.set_loadout(["", "", ""]).ok).is_true()
    assert_array(_open().saved_loadout()).is_equal([&"", &"", &""])
    assert_int(WeaponSlots.start_slot_for([&"", &"", &"katana"])).is_equal(2)
    assert_int(WeaponSlots.start_slot_for([&"katana", &"pistol_suppressed", &""])).is_equal(1)
    assert_int(WeaponSlots.start_slot_for([&"", &"", &""])).is_equal(WeaponSlots.INITIAL_SLOT)


func test_tampered_save_loadout_is_sanitised_on_load() -> void:
    var data := SaveData.new_game()
    data.weapons["rifle_suppressed"] = {"state": SaveData.PENDING_DELIVERY, "paid": 1500}
    data.loadout = ["revolver", "katana", "katana"]
    assert_int(SaveStore.new(Fixture.path_in(dir)).save(data)).is_equal(OK)
    assert_array(_open().saved_loadout()).is_equal([&"", &"katana", &""])
    data.loadout = ["rifle_suppressed"]
    assert_int(SaveStore.new(Fixture.path_in(dir)).save(data)).is_equal(OK)
    assert_array(_open().saved_loadout()).is_equal([&"", &"", &""])


func test_assign_one_slot_keeps_the_others_and_refuses_a_second_copy() -> void:
    var state := _owning(["revolver"])
    assert_bool(state.assign_loadout_slot(2, "revolver").ok).is_true()
    assert_array(state.saved_loadout()).is_equal([&"katana", &"pistol_suppressed", &"revolver"])
    assert_str(state.assign_loadout_slot(0, "revolver").code).is_equal("DUPLICATE_WEAPON")
    assert_bool(state.assign_loadout_slot(1, "").ok).is_true()
    assert_array(state.saved_loadout()).is_equal([&"katana", &"", &"revolver"])
    assert_str(state.assign_loadout_slot(3, "katana").code).is_equal("INVALID_SLOT")


func test_one_valid_ultimate_is_saved() -> void:
    var state := _open()
    assert_bool(state.set_equipped_ultimate("aimbot").ok).is_true()
    assert_str(_open().saved_ultimate()).is_equal("aimbot")
    assert_str(state.set_equipped_ultimate("aimbot").code).is_equal("UNCHANGED")
    assert_str(state.set_equipped_ultimate("orbital_laser").code).is_equal("UNKNOWN_ITEM")
    var data := SaveData.new_game()
    data.equipped_ultimate = "orbital_laser"
    SaveStore.new(Fixture.path_in(dir)).save(data)
    assert_str(_open().saved_ultimate()).is_equal("dead_eye")


func test_save_layer_ultimates_mirror_the_controller() -> void:
    var ids: Array[String] = []
    for id in UltimateController.ORDER:
        ids.append(String(id))
    assert_array(SaveData.ULTIMATES).is_equal(ids)


func test_installed_firmware_view_lists_only_installed_perks() -> void:
    var state := _open()
    state.grant_credits(5000, "seed")
    state.buy_firmware("R1")
    state.buy_firmware("A1")
    assert_array(state.installed_firmware_ids()).is_empty()
    state.install_firmware("A1")
    assert_array(state.installed_firmware_ids()).is_equal(["A1"])


func test_showcase_data_is_valid_and_reads_persistent_trophies() -> void:
    var catalog: TrophyCatalog = load("res://resources/progress/trophies.tres")
    assert_array(catalog.validation_errors()).is_empty()
    var ids: Array = catalog.trophies.map(func(item): return item.id)
    assert_array(ids).contains(["yakuza_boss"])
    assert_bool(catalog.trophies.any(func(item): return item.unlock_flag == "shuriken_unlocked")).is_true()
    assert_bool(WeaponSlots.CATALOG.has(&"shuriken")).is_false()  # no playable shuriken
    var state := _open()
    assert_bool(state.has_trophy("yakuza_boss")).is_false()
    state.transact("fixture-trophy", "fixture", "trophy", func(draft: SaveData) -> Dictionary:
        draft.trophies.append("yakuza_boss")
        return {"ok": true, "delta": 0})
    assert_bool(_open().has_trophy("yakuza_boss")).is_true()
    var bad := TrophyCatalog.new()
    var item := TrophyItem.new()
    item.id = "x"
    item.unlock_flag = "flag"
    bad.trophies = [item, item]
    assert_int(bad.validation_errors().size()).is_greater_equal(3)

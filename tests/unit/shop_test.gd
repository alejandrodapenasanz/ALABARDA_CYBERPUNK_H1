extends GdUnitTestSuite
## H15 · Commercial catalog: approved data (D-042), unique purchases without double charge, no
## duplicated upgrades, weapon ownership dependency, products pending delivery (no access, no effect),
## save roundtrip, rollback on failed save and the always-playable initial weapons.

const Fixture = preload("res://tests/support/save_fixture.gd")

var dir := ""


func before_test() -> void:
    dir = Fixture.new_dir("shop")


func after_test() -> void:
    Fixture.cleanup(dir)


func _open() -> GameState:
    return GameState.open(Fixture.path_in(dir))


func _state(credits: int = 2000) -> GameState:
    var state := _open()
    if credits > state.credits():
        state.grant_credits(credits - state.credits(), "seed")
    return state


## Simulates the H17 mounting (out of B4 scope): an upgrade bought and delivered becomes INSTALLED.
func _fixture_install_upgrade(state: GameState, id: String) -> void:
    var result := state.transact("fixture-mount-" + id, "fixture_mount", id, func(draft: SaveData) -> Dictionary:
        draft.upgrades[id] = {"state": SaveData.INSTALLED, "paid": int(draft.upgrades[id].paid)}
        return {"ok": true, "delta": 0})
    assert_bool(result.ok).is_true()


func _item(id: String, kind: String, weapon: String, cost: int, effects: Array) -> ShopItem:
    var item := ShopItem.new()
    item.id = id
    item.kind = kind
    item.weapon_id = weapon
    item.display_name = id
    item.cost = cost
    item.effects = effects
    return item


func test_approved_catalog_is_valid_and_matches_d042() -> void:
    var catalog: ShopCatalog = load(GameState.SHOP_CATALOG_PATH)
    assert_array(catalog.validation_errors()).is_empty()
    var prices := {}
    for item in catalog.weapons():
        prices[item.id] = item.cost
    assert_dict(prices).is_equal({"rifle_suppressed": 1500, "chainsword": 1200, "revolver": 1000, "uzi": 1100,
            "smg_suppressed": 1300, "tec9": 900, "deagle": 1100, "mac10": 1000})  # D-106, provisional
    assert_int(catalog.upgrades().size()).is_equal(22)
    for id in WeaponSlots.CATALOG_ORDER:
        assert_int(catalog.upgrades_for(String(id)).size()).override_failure_message(String(id)).is_equal(2)
    assert_float(catalog.item("pistol_mag").effects[0].value).is_equal(16.0)
    assert_float(catalog.item("rifle_mag").effects[0].value).is_equal(7.0)
    assert_float(catalog.item("revolver_loader").effects[0].value).is_equal(0.7)
    assert_int(catalog.item("katana_carbon").cost).is_equal(400)


func test_catalog_validation_rejects_initial_weapons_foreign_targets_and_bad_stats() -> void:
    var catalog := ShopCatalog.new()
    catalog.items = [
        _item("katana", ShopItem.WEAPON, "katana", 500, []),
        _item("bad_target", ShopItem.UPGRADE, "revolver", 100,
                [{"stat": "damage", "target": "katana", "op": "mul", "value": 1.1}]),
        _item("heal", ShopItem.UPGRADE, "revolver", 100, [{"stat": "max_health", "target": "revolver", "op": "set", "value": 200}]),
        _item("free", ShopItem.UPGRADE, "revolver", 0, [{"stat": "damage", "target": "revolver", "op": "mul", "value": 1.1}]),
        _item("free", ShopItem.UPGRADE, "revolver", 10, []),
        _item("ghost", ShopItem.WEAPON, "plasma_gun", 10, []),
    ]
    var text := "\n".join(catalog.validation_errors())
    for expected in ["initial weapon katana", "must target revolver", "max_health", "cost must be > 0",
            "duplicated", "needs at least one effect", "unknown weapon plasma_gun"]:
        assert_str(text).contains(expected)


func test_buying_a_weapon_charges_once_and_leaves_it_pending_delivery() -> void:
    var state := _state()
    var result := state.buy_weapon("revolver", "buy-rev")
    assert_bool(result.ok).is_true()
    assert_int(result.delta).is_equal(-1000)
    assert_int(state.credits()).is_equal(1000)
    assert_str(state.weapon_shop_status("revolver")).is_equal(SaveData.PENDING_DELIVERY)
    assert_bool(state.owns_weapon("revolver")).is_false()  # no access until the H17 delivery
    assert_array(state.playable_weapon_ids()).not_contains(["revolver"])
    # same transaction again (double click / retry): no second charge
    assert_bool(state.buy_weapon("revolver", "buy-rev").duplicate).is_true()
    # a new purchase of the same weapon is refused without charging
    var again := state.buy_weapon("revolver", "buy-rev-2")
    assert_bool(again.ok).is_false()
    assert_str(again.code).is_equal("ALREADY_OWNED")
    assert_int(state.credits()).is_equal(1000)
    assert_int(state.data.weapons.revolver.paid).is_equal(1000)


func test_initial_unknown_and_foreign_ids_cannot_be_bought_as_weapons() -> void:
    var state := _state()
    for case in [["katana", "INITIAL_ITEM"], ["shotgun_double", "INITIAL_ITEM"], ["plasma_gun", "UNKNOWN_ITEM"],
            ["katana_carbon", "UNKNOWN_ITEM"], ["R1", "UNKNOWN_ITEM"]]:
        var result := state.buy_weapon(case[0])
        assert_bool(result.ok).override_failure_message(case[0]).is_false()
        assert_str(result.code).override_failure_message(case[0]).is_equal(case[1])
    assert_bool(state.buy_upgrade("revolver").ok).is_false()
    assert_int(state.credits()).is_equal(2000)
    assert_array(state.data.transactions).is_empty()


func test_insufficient_credits_never_charges() -> void:
    var state := _state()
    assert_bool(state.buy_weapon("rifle_suppressed").ok).is_true()  # 2000 → 500
    var weapon := state.buy_weapon("chainsword")
    assert_str(weapon.code).is_equal("INSUFFICIENT_CREDITS")
    assert_int(state.credits()).is_equal(500)
    assert_bool(state.buy_upgrade("rifle_bolt").ok).is_true()  # 450 ≤ 500
    assert_int(state.credits()).is_equal(50)
    var upgrade := state.buy_upgrade("rifle_mag")
    assert_str(upgrade.code).is_equal("INSUFFICIENT_CREDITS")
    assert_int(state.credits()).is_equal(50)
    assert_str(state.weapon_shop_status("chainsword")).is_equal(GameState.AVAILABLE)
    assert_str(state.upgrade_status("rifle_mag")).is_equal(GameState.AVAILABLE)


func test_upgrades_need_their_weapon_and_never_duplicate() -> void:
    var state := _state(5000)
    assert_str(state.upgrade_status("revolver_loader")).is_equal(GameState.LOCKED)
    var locked := state.buy_upgrade("revolver_loader")
    assert_str(locked.code).is_equal("NOT_OWNED_WEAPON")
    assert_int(state.credits()).is_equal(5000)
    # initial weapons are owned from the start: their upgrades are available at once
    assert_str(state.upgrade_status("katana_grip")).is_equal(GameState.AVAILABLE)
    state.buy_weapon("revolver")
    assert_str(state.upgrade_status("revolver_loader")).is_equal(GameState.AVAILABLE)
    assert_bool(state.buy_upgrade("revolver_loader", "up-1").ok).is_true()
    assert_int(state.credits()).is_equal(5000 - 1000 - 350)
    assert_bool(state.buy_upgrade("revolver_loader", "up-1").duplicate).is_true()
    assert_str(state.buy_upgrade("revolver_loader", "up-2").code).is_equal("ALREADY_OWNED")
    assert_int(state.credits()).is_equal(3650)
    assert_int(state.data.upgrades.size()).is_equal(1)
    assert_str(state.upgrade_status("revolver_loader")).is_equal(SaveData.PENDING_DELIVERY)


func test_purchases_survive_close_and_reopen() -> void:
    var state := _state(4000)
    state.buy_weapon("chainsword", "w1")
    state.buy_upgrade("chainsword_chain", "u1")
    state.buy_upgrade("pistol_mag", "u2")
    var reopened := _open()
    assert_int(reopened.credits()).is_equal(4000 - 1200 - 450 - 350)
    assert_str(reopened.weapon_shop_status("chainsword")).is_equal(SaveData.PENDING_DELIVERY)
    assert_str(reopened.upgrade_status("chainsword_chain")).is_equal(SaveData.PENDING_DELIVERY)
    assert_str(reopened.upgrade_status("pistol_mag")).is_equal(SaveData.PENDING_DELIVERY)
    for txn in ["w1", "u1", "u2"]:
        assert_bool(reopened.data.has_transaction(txn)).is_true()
    assert_bool(reopened.buy_weapon("chainsword", "w1").duplicate).is_true()
    assert_int(reopened.credits()).is_equal(2000)


func test_failed_save_during_purchase_changes_nothing() -> void:
    var state := _state()
    state.store.fail_at = "after_backup"
    var result := state.buy_weapon("revolver", "rev-fail")
    assert_str(result.code).is_equal("SAVE_FAILED")
    assert_int(state.credits()).is_equal(2000)
    assert_str(state.weapon_shop_status("revolver")).is_equal(GameState.AVAILABLE)
    state.store.fail_at = ""
    assert_bool(state.buy_weapon("revolver", "rev-fail").ok).is_true()  # retry with the same id works
    assert_int(_open().credits()).is_equal(1000)


func test_pending_upgrades_have_no_effect_and_installed_ones_apply() -> void:
    var state := _state(5000)
    state.buy_upgrade("katana_carbon")
    state.buy_upgrade("pistol_mag")
    var pending := state.build_effects()
    assert_float(pending.weapon_data(WeaponSlots.data_for(&"katana")).damage).is_equal(35.0)
    assert_int(pending.weapon_data(WeaponSlots.data_for(&"pistol_suppressed")).magazine_size).is_equal(12)
    _fixture_install_upgrade(state, "katana_carbon")
    _fixture_install_upgrade(state, "pistol_mag")
    var installed := _open().build_effects()  # from the saved state: no cached buffs
    assert_float(installed.weapon_data(WeaponSlots.data_for(&"katana")).damage).is_equal_approx(35.0 * 1.15, 0.0001)
    assert_int(installed.weapon_data(WeaponSlots.data_for(&"pistol_suppressed")).magazine_size).is_equal(16)
    # the upgrade only touches its own weapon, and the catalog data stays intact
    assert_float(installed.weapon_data(WeaponSlots.data_for(&"revolver")).damage).is_equal(75.0)
    assert_float(WeaponSlots.data_for(&"katana").damage).is_equal(35.0)


func test_upgrades_stack_with_firmware_and_survive_firmware_respec() -> void:
    var state := _state(5000)
    state.buy_upgrade("katana_carbon")
    _fixture_install_upgrade(state, "katana_carbon")
    state.buy_firmware("R1")
    state.buy_firmware("R2")
    state.install_firmware("R1")
    state.install_firmware("R2")
    var katana := WeaponSlots.data_for(&"katana")
    assert_float(state.build_effects().weapon_data(katana).damage).is_equal_approx(35.0 * 1.15 * 1.2, 0.0001)
    var refund := state.respec_firmware()
    assert_int(refund.delta).is_equal(800)  # firmware only: upgrades are not refunded by a respec
    assert_str(state.upgrade_status("katana_carbon")).is_equal(SaveData.INSTALLED)
    assert_float(state.build_effects().weapon_data(katana).damage).is_equal_approx(35.0 * 1.15, 0.0001)


func test_initial_weapons_stay_playable_when_credits_run_out() -> void:
    var state := _state()
    state.buy_weapon("revolver")
    state.buy_upgrade("revolver_barrel")
    state.buy_upgrade("shotgun_choke")
    assert_int(state.credits()).is_equal(2000 - 1000 - 450 - 400)
    for id in ["katana_grip", "pistol_spring", "chainsword"]:
        assert_bool(state.buy_upgrade(id).ok if id != "chainsword" else state.buy_weapon(id).ok).is_false()
    assert_int(state.credits()).is_equal(150)
    assert_array(state.playable_weapon_ids()).is_equal(["katana", "pistol_suppressed", "shotgun_double"])
    for id in SaveData.initial_weapon_ids():
        assert_str(state.weapon_shop_status(id)).is_equal(SaveData.OWNED)

extends GdUnitTestSuite
## B5 · H17 · Persistent delivery queue of GameState/SaveData: purchase order, doorbell arrivals with
## door capacity, single workbench, weapon assembly in 4 steps and upgrades in 3, firmware only through
## its delivered USB (once, prerequisites installed), nothing usable or active before completion,
## save/load at every stage, idempotent transaction ids, rollback on failed save, queue repair without
## loss or duplicates, schema 1 → 2 migration and respec without orphan USB packages.

const Fixture = preload("res://tests/support/save_fixture.gd")

var dir := ""


func before_test() -> void:
    dir = Fixture.new_dir("delivery")


func after_test() -> void:
    Fixture.cleanup(dir)


func _open() -> GameState:
    return GameState.open(Fixture.path_in(dir))


func _rich() -> GameState:
    var state := _open()
    state.grant_credits(20000, "seed")
    return state


func _keys(state: GameState) -> Array:
    return state.deliveries().map(func(entry): return entry.key)


## Brings `key` to the bench (arriving everything queued before it).
func _to_bench(state: GameState, key: String) -> void:
    while state.delivery(key).stage == SaveData.QUEUED:
        assert_bool(state.arrive_next_delivery().ok).is_true()
    assert_bool(state.place_on_bench(key).ok).is_true()


func _assemble(state: GameState, key: String) -> void:
    _to_bench(state, key)
    var last := {}
    for i in range(state.delivery_steps(key)):
        last = state.assembly_step(key)
        assert_bool(last.ok).is_true()
    assert_str(last.code).is_equal("COMPLETED")


func _assemble_from_door(state: GameState, key: String) -> void:
    assert_bool(state.place_on_bench(key).ok).is_true()
    for i in range(state.delivery_steps(key)):
        state.assembly_step(key)
    assert_dict(state.delivery(key)).is_empty()


func test_purchases_enqueue_one_delivery_each_in_purchase_order() -> void:
    var state := _rich()
    assert_bool(state.buy_weapon("rifle_suppressed").ok).is_true()
    assert_bool(state.buy_upgrade("katana_carbon").ok).is_true()
    assert_bool(state.buy_firmware("R1").ok).is_true()
    assert_array(_keys(state)).is_equal(["weapon:rifle_suppressed", "upgrade:katana_carbon", "firmware:R1"])
    for entry in state.deliveries():
        assert_str(entry.stage).is_equal(SaveData.QUEUED)
        assert_int(entry.step).is_equal(0)
    assert_bool(state.buy_weapon("rifle_suppressed").ok).is_false()  # second purchase: no second package
    assert_int(state.deliveries().size()).is_equal(3)


func test_arrivals_follow_the_queue_and_the_door_capacity() -> void:
    var state := _rich()
    for id in ["rifle_suppressed", "chainsword", "revolver"]:
        state.buy_weapon(id)
    state.buy_firmware("R1")
    var arrived: Array = []
    for i in range(GameState.DOOR_CAPACITY):
        var result := state.arrive_next_delivery()
        assert_bool(result.ok).is_true()
        arrived.append(result.key)
    assert_array(arrived).is_equal(["weapon:rifle_suppressed", "weapon:chainsword", "weapon:revolver"])
    assert_str(state.arrive_next_delivery().code).is_equal("DOOR_FULL")
    assert_str(state.delivery("firmware:R1").stage).is_equal(SaveData.QUEUED)
    assert_bool(state.place_on_bench("weapon:chainsword").ok).is_true()
    assert_str(state.arrive_next_delivery().key).is_equal("firmware:R1")
    assert_str(state.arrive_next_delivery().code).is_equal("DOOR_FULL")  # rifle, revolver and R1 wait at the door
    state.take_from_bench("weapon:chainsword")
    _assemble_from_door(state, "weapon:chainsword")
    state.place_on_bench("weapon:revolver")
    assert_str(state.arrive_next_delivery().code).is_equal("QUEUE_EMPTY")


func test_bench_holds_one_package_and_taking_it_back_keeps_its_steps() -> void:
    var state := _rich()
    state.buy_weapon("rifle_suppressed")
    state.buy_weapon("revolver")
    state.arrive_next_delivery()
    state.arrive_next_delivery()
    assert_str(state.place_on_bench("weapon:rifle_suppressed").code).is_equal("OK")
    assert_str(state.place_on_bench("weapon:revolver").code).is_equal("BENCH_OCCUPIED")
    state.assembly_step("weapon:rifle_suppressed")
    state.assembly_step("weapon:rifle_suppressed")
    assert_bool(state.take_from_bench("weapon:rifle_suppressed").ok).is_true()
    assert_str(state.delivery("weapon:rifle_suppressed").stage).is_equal(SaveData.DELIVERED)
    assert_int(state.delivery("weapon:rifle_suppressed").step).is_equal(2)
    assert_str(state.assembly_step("weapon:rifle_suppressed").code).is_equal("NOT_ON_BENCH")
    assert_str(state.place_on_bench("weapon:revolver").code).is_equal("OK")
    assert_str(state.take_from_bench("weapon:rifle_suppressed").code).is_equal("NOT_ON_BENCH")


func test_weapon_assembles_in_four_steps_and_only_then_is_usable() -> void:
    var state := _rich()
    state.buy_weapon("rifle_suppressed")
    var credits := state.credits()
    _to_bench(state, "weapon:rifle_suppressed")
    for step in range(1, 4):
        var result := state.assembly_step("weapon:rifle_suppressed")
        assert_str(result.code).is_equal("STEP")
        assert_int(state.delivery("weapon:rifle_suppressed").step).is_equal(step)
        assert_bool(state.owns_weapon("rifle_suppressed")).is_false()
        assert_array(state.playable_weapon_ids()).not_contains(["rifle_suppressed"])
    assert_str(state.assembly_step("weapon:rifle_suppressed").code).is_equal("COMPLETED")
    assert_bool(state.owns_weapon("rifle_suppressed")).is_true()
    assert_dict(state.delivery("weapon:rifle_suppressed")).is_empty()
    assert_str(state.assembly_step("weapon:rifle_suppressed").code).is_equal("UNKNOWN_DELIVERY")
    assert_int(state.credits()).is_equal(credits)  # assembling never charges
    assert_int(state.data.weapons["rifle_suppressed"].paid).is_equal(1500)


func test_upgrade_needs_its_weapon_assembled_then_mounts_in_three_steps() -> void:
    var state := _rich()
    state.buy_weapon("rifle_suppressed")
    state.buy_upgrade("rifle_bolt")
    state.arrive_next_delivery()
    state.arrive_next_delivery()
    assert_bool(state.place_on_bench("upgrade:rifle_bolt").ok).is_true()
    assert_str(state.bench_blocker("upgrade:rifle_bolt")).is_equal("WEAPON_NOT_ASSEMBLED")
    assert_str(state.assembly_step("upgrade:rifle_bolt").code).is_equal("WEAPON_NOT_ASSEMBLED")
    assert_int(state.delivery("upgrade:rifle_bolt").step).is_equal(0)
    state.take_from_bench("upgrade:rifle_bolt")
    _assemble(state, "weapon:rifle_suppressed")
    assert_bool(state.place_on_bench("upgrade:rifle_bolt").ok).is_true()
    assert_str(state.bench_blocker("upgrade:rifle_bolt")).is_equal("")
    assert_str(state.assembly_step("upgrade:rifle_bolt").code).is_equal("STEP")
    assert_str(state.assembly_step("upgrade:rifle_bolt").code).is_equal("STEP")
    assert_bool(state.build_effects().sources.has("upgrade:rifle_bolt")).is_false()
    assert_str(state.assembly_step("upgrade:rifle_bolt").code).is_equal("COMPLETED")
    assert_str(state.upgrade_status("rifle_bolt")).is_equal(SaveData.INSTALLED)
    assert_bool(state.build_effects().sources.has("upgrade:rifle_bolt")).is_true()


func test_firmware_installs_only_from_its_usb_on_the_bench_once_and_in_order() -> void:
    var state := _rich()
    state.buy_firmware("R1")
    state.buy_firmware("R2")  # requires R1
    assert_str(state.install_usb("firmware:R1").code).is_equal("NOT_ON_BENCH")  # still on its way
    assert_str(state.assembly_step("firmware:R1").code).is_equal("NOT_ON_BENCH")
    state.arrive_next_delivery()
    state.arrive_next_delivery()
    assert_bool(state.place_on_bench("firmware:R2").ok).is_true()
    assert_str(state.bench_blocker("firmware:R2")).is_equal("PREREQUISITE_NOT_INSTALLED")
    assert_str(state.install_usb("firmware:R2").code).is_equal("PREREQUISITE_NOT_INSTALLED")
    assert_str(state.assembly_step("firmware:R2").code).is_equal("USE_USB")
    state.take_from_bench("firmware:R2")
    state.place_on_bench("firmware:R1")
    assert_str(state.firmware_status("R1")).is_equal(SaveData.PURCHASED)
    assert_bool(state.build_effects().sources.has("firmware:R1")).is_false()
    assert_bool(state.install_usb("firmware:R1").ok).is_true()
    assert_str(state.firmware_status("R1")).is_equal(SaveData.INSTALLED)
    assert_bool(state.build_effects().sources.has("firmware:R1")).is_true()
    assert_str(state.install_usb("firmware:R1").code).is_equal("UNKNOWN_DELIVERY")  # no second install
    assert_str(state.install_firmware("R1").code).is_equal("ALREADY_INSTALLED")
    state.place_on_bench("firmware:R2")
    assert_bool(state.install_usb("firmware:R2").ok).is_true()
    assert_array(state.deliveries()).is_empty()


func test_every_stage_survives_close_and_reopen() -> void:
    var state := _rich()
    state.buy_weapon("rifle_suppressed")
    state.buy_weapon("revolver")
    state.buy_firmware("R1")
    state.arrive_next_delivery()
    state.arrive_next_delivery()
    state.place_on_bench("weapon:rifle_suppressed")
    state.assembly_step("weapon:rifle_suppressed")
    state.assembly_step("weapon:rifle_suppressed")
    var before := JSON.stringify(state.deliveries())
    var reopened := _open()
    assert_str(JSON.stringify(reopened.deliveries())).is_equal(before)
    assert_array(reopened.notices).is_empty()
    assert_str(reopened.delivery("weapon:rifle_suppressed").stage).is_equal(SaveData.BENCH)
    assert_int(reopened.delivery("weapon:rifle_suppressed").step).is_equal(2)
    assert_str(reopened.delivery("weapon:revolver").stage).is_equal(SaveData.DELIVERED)
    assert_str(reopened.delivery("firmware:R1").stage).is_equal(SaveData.QUEUED)
    assert_str(reopened.assembly_step("weapon:rifle_suppressed").code).is_equal("STEP")
    assert_str(reopened.assembly_step("weapon:rifle_suppressed").code).is_equal("COMPLETED")
    assert_bool(_open().owns_weapon("rifle_suppressed")).is_true()


func test_repeated_transaction_ids_never_advance_twice() -> void:
    var state := _rich()
    state.buy_weapon("rifle_suppressed", "buy-1")
    assert_bool(state.arrive_next_delivery("arrive-1").ok).is_true()
    assert_bool(state.place_on_bench("weapon:rifle_suppressed", "bench-1").ok).is_true()
    assert_bool(state.assembly_step("weapon:rifle_suppressed", "step-1").ok).is_true()
    var again := state.assembly_step("weapon:rifle_suppressed", "step-1")
    assert_bool(again.duplicate).is_true()
    assert_int(state.delivery("weapon:rifle_suppressed").step).is_equal(1)
    assert_bool(_open().assembly_step("weapon:rifle_suppressed", "step-1").duplicate).is_true()  # also after reload


func test_failed_save_during_a_step_changes_nothing() -> void:
    var state := _rich()
    state.buy_weapon("rifle_suppressed")
    _to_bench(state, "weapon:rifle_suppressed")
    state.store.fail_at = "after_backup"
    assert_str(state.assembly_step("weapon:rifle_suppressed", "s1").code).is_equal("SAVE_FAILED")
    assert_int(state.delivery("weapon:rifle_suppressed").step).is_equal(0)
    state.store.fail_at = ""
    assert_bool(state.assembly_step("weapon:rifle_suppressed", "s1").ok).is_true()  # retry works
    assert_int(state.delivery("weapon:rifle_suppressed").step).is_equal(1)
    assert_int(_open().delivery("weapon:rifle_suppressed").step).is_equal(1)  # one step, never two


func test_queue_is_repaired_from_the_inventory_without_loss_or_duplicates() -> void:
    var data := SaveData.new_game()
    data.credits = 100
    data.weapons["rifle_suppressed"] = {"state": SaveData.PENDING_DELIVERY, "paid": 1500}  # lost package
    data.weapons["revolver"] = {"state": SaveData.PENDING_DELIVERY, "paid": 1000}
    data.weapons["chainsword"] = {"state": SaveData.OWNED, "paid": 1200}
    data.deliveries = [
        {"key": "weapon:revolver", "kind": "weapon", "item": "revolver", "stage": "bench", "step": 9, "seq": 4},
        {"key": "weapon:revolver", "kind": "weapon", "item": "revolver", "stage": "queued", "step": 0, "seq": 5},
        {"key": "weapon:chainsword", "kind": "weapon", "item": "chainsword", "stage": "bench", "step": 1, "seq": 2},
        {"key": "firmware:R1", "kind": "firmware", "item": "R1", "stage": "delivered", "step": 0, "seq": 3},
    ]
    data.delivery_seq = 5
    var store := SaveStore.new(Fixture.path_in(dir))
    assert_int(store.save(data)).is_equal(OK)
    var state := _open()
    assert_array(state.notices).is_not_empty()
    assert_array(_keys(state)).is_equal(["weapon:revolver", "weapon:rifle_suppressed"])
    assert_str(state.delivery("weapon:revolver").stage).is_equal(SaveData.BENCH)  # first entry kept
    assert_int(state.delivery("weapon:revolver").step).is_equal(3)  # clamped below completion
    assert_str(state.delivery("weapon:rifle_suppressed").stage).is_equal(SaveData.QUEUED)
    assert_int(state.credits()).is_equal(100)  # repairs never charge or refund
    var again := _open()
    assert_array(again.notices).is_empty()  # repaired file was written back
    assert_str(JSON.stringify(again.deliveries())).is_equal(JSON.stringify(state.deliveries()))


func test_schema_1_save_migrates_and_queues_its_pending_items() -> void:
    var raw := SaveData.new_game().to_dict()
    raw.schema_version = 1
    raw.erase("deliveries")
    raw.erase("delivery_seq")
    raw.weapons["revolver"] = {"state": SaveData.PENDING_DELIVERY, "paid": 1000}
    raw.firmware["R1"] = {"state": SaveData.PURCHASED, "paid": 300}
    raw.firmware["A1"] = {"state": SaveData.INSTALLED, "paid": 300}
    Fixture.write_text(Fixture.path_in(dir), JSON.stringify(raw))
    var state := _open()
    assert_array(_keys(state)).contains_exactly_in_any_order(["weapon:revolver", "firmware:R1"])
    var saved: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Fixture.path_in(dir)))
    assert_int(int(saved.schema_version)).is_equal(SaveData.SCHEMA_VERSION)
    assert_int((saved.deliveries as Array).size()).is_equal(2)


func test_respec_removes_undelivered_usb_packages_and_refunds_exactly() -> void:
    var state := _rich()
    state.buy_firmware("R1")
    state.buy_weapon("revolver")
    state.arrive_next_delivery()  # the USB is at the door
    var credits := state.credits()
    assert_bool(state.respec_firmware().ok).is_true()
    assert_int(state.credits()).is_equal(credits + 300)
    assert_array(_keys(state)).is_equal(["weapon:revolver"])
    assert_array(_open().notices).is_empty()


func test_direct_install_used_by_fixtures_also_clears_its_package() -> void:
    var state := _rich()
    state.buy_firmware("R1")
    assert_bool(state.install_firmware("R1").ok).is_true()
    assert_array(state.deliveries()).is_empty()


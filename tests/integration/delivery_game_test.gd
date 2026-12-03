extends GdUnitTestSuite
## B5 · H17 · Physical deliveries in the real F5 game: purchase at the PC → doorbell and package at the
## safehouse door → F picks it up (weapon hidden, attacks blocked, E still heals) → F drops it or places
## it on the workbench → weapon assembly in 4 timed steps with cancel (walk away) and resume (also after
## reopening the game) → weapon usable, never auto-equipped; upgrade blocked until its weapon is
## assembled and applied from the next attempt; closing the game while carrying loses nothing and
## duplicates nothing; ENTREGAS tab shows the queue in order.

const World = preload("res://tests/support/test_world.gd")
const Fixture = preload("res://tests/support/save_fixture.gd")
const Main = preload("res://scripts/main.gd")
const BENCH_SIDE := Vector3(-33.6, 1.0, -7.0)

var save_dir := ""
var nodes: Array[Node] = []


func before_test() -> void:
    World.release_all()
    WorldClock.reset()
    Main.respawn_in_hideout = false
    save_dir = Fixture.new_dir("delivery_game")


func after_test() -> void:
    World.release_all()
    Main.respawn_in_hideout = false
    for node in nodes:
        if is_instance_valid(node):
            node.free()
    nodes.clear()
    Fixture.cleanup(save_dir)


func _frames(count: int) -> void:
    for i in range(count):
        await get_tree().physics_frame


func _press(code: Key) -> void:
    Input.parse_input_event(World.key_event(code, true))
    Input.parse_input_event(World.key_event(code, false))
    Input.flush_buffered_events()
    await get_tree().process_frame


func _game(fast: bool = true) -> Node:
    var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
    var game := scene.instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    add_child(game)
    nodes.append(game)
    if fast:
        var bay: DeliveryBay = game.hideout.bay
        bay.delivery_delay_s = 0.1
        bay.step_s = 0.1
        bay.usb_install_s = 0.1
    await _frames(5)
    return game


func _seed(credits: int, purchases: Array) -> void:
    var state := GameState.open(Fixture.path_in(save_dir))
    state.grant_credits(credits, "seed")
    for spec in purchases:
        var result: Dictionary = state.call("buy_" + spec[0], spec[1])
        assert_bool(result.ok).override_failure_message("buy %s" % [spec]).is_true()


func _stand_facing(game: Node, from: Vector3, target: Vector3) -> void:
    var player: PlayerController = game.player
    player.global_position = from
    player.velocity = Vector3.ZERO
    var flat := Vector3(target.x - from.x, 0, target.z - from.z)
    player.rotation = Vector3(0, atan2(-flat.x, -flat.z), 0)
    player.camera.rotation = Vector3.ZERO
    player.pitch = 0
    await _frames(2)
    var to := target - player.camera.global_position
    player.look(Vector2(0, -atan2(to.y, Vector2(to.x, to.z).length()) / player.config.mouse_sensitivity))
    await _frames(3)


func _wait_for_package(game: Node, key: String) -> DeliveryPackage:
    for i in range(60):
        var package: DeliveryPackage = game.hideout.bay.packages.get(key)
        if package != null and is_instance_valid(package):
            return package
        await get_tree().physics_frame
    return null


## Looks at the bench from beside it.
func _at_bench(game: Node) -> void:
    await _stand_facing(game, BENCH_SIDE, game.hideout.bench.global_position)


func _work_steps(_game: Node, count: int) -> void:
    for i in range(count):
        await _press(KEY_F)
        await _frames(12)


func test_purchase_rings_the_doorbell_and_the_package_waits_at_the_door() -> void:
    var game = await _game()
    var rang: Array = []
    game.hideout.bay.bell_rang.connect(func(key: String): rang.append(key))
    game.terminal.open(ShopTerminal.SHOP)
    game.terminal.select_tab(1)
    game.terminal.confirm()  # first catalog weapon: rifle
    game.terminal.close()
    assert_str(game.game_state.delivery("weapon:rifle_suppressed").stage).is_equal(SaveData.QUEUED)
    var package := await _wait_for_package(game, "weapon:rifle_suppressed")
    assert_object(package).is_not_null()
    assert_array(rang).is_equal(["weapon:rifle_suppressed"])
    assert_str(game.game_state.delivery("weapon:rifle_suppressed").stage).is_equal(SaveData.DELIVERED)
    assert_bool(game.hideout.contains(package.global_position)).is_true()
    assert_float(package.global_position.distance_to(game.hideout.to_world(DeliveryBay.DOOR_SPOTS[0]))).is_less(0.1)
    assert_str(game.hud_feedback.text).contains("DING-DONG")
    assert_object(game.hideout.bay.bell_player.stream).is_not_null()
    assert_array(game.player.weapon_slots.loadout).not_contains([&"rifle_suppressed"])


func test_f_carries_drops_and_places_on_the_bench_while_e_still_heals() -> void:
    _seed(0, [["weapon", "revolver"]])
    var game = await _game()
    var player: PlayerController = game.player
    var package := await _wait_for_package(game, "weapon:revolver")
    await _stand_facing(game, package.global_position + Vector3(-1.4, 1.0, 0), package.global_position + Vector3(0, 0.25, 0))
    assert_object(player.focused_interactable).is_same(package)
    await _press(KEY_F)
    assert_object(player.carried).is_same(package)
    assert_bool(player.weapon.visible).is_false()
    assert_bool(player.can_act()).is_false()
    var ammo: int = player.weapon.attack_machine.ammo
    assert_bool(player.fire()).is_false()
    assert_bool(player.select_slot(0)).is_false()
    assert_int(player.weapon.attack_machine.ammo).is_equal(ammo)
    player.health.auto_process = false
    player.take_damage(30)
    player.energy.set_energy(40)
    Input.parse_input_event(World.key_event(KEY_E, true))
    Input.flush_buffered_events()
    await _frames(8)
    Input.parse_input_event(World.key_event(KEY_E, false))
    Input.flush_buffered_events()
    await _frames(1)
    assert_float(player.energy.energy).is_less(40.0)  # E heals while carrying
    assert_object(player.carried).is_same(package)  # and never drops/interacts
    # F with nothing that accepts the package: dropped on the floor in front, stage unchanged
    player.rotation = Vector3(0, PI * 0.5, 0)
    await _frames(2)
    await _press(KEY_F)
    assert_object(player.carried).is_null()
    assert_bool(player.weapon.visible).is_true()
    assert_float(package.global_position.y).is_less(0.1)
    assert_float(package.global_position.distance_to(player.global_position)).is_less(1.6)
    assert_str(game.game_state.delivery("weapon:revolver").stage).is_equal(SaveData.DELIVERED)
    # pick it up again, carry it to the bench, F places it
    assert_bool(game.hideout.bay.pick_up(package, player)).is_true()
    await _at_bench(game)
    assert_object(player.focused_interactable).is_same(game.hideout.bench)
    await get_tree().process_frame
    assert_str(game.hud_prompt.text).contains("DEJAR")
    await _press(KEY_F)
    assert_object(player.carried).is_null()
    assert_str(game.game_state.delivery("weapon:revolver").stage).is_equal(SaveData.BENCH)
    assert_float(package.global_position.distance_to(game.hideout.to_world(DeliveryBay.BENCH_SPOT))).is_less(0.05)


func test_weapon_assembly_steps_cancel_resume_after_reopen_and_finish() -> void:
    _seed(0, [["weapon", "revolver"]])
    var game = await _game()
    var package := await _wait_for_package(game, "weapon:revolver")
    game.hideout.bay.pick_up(package, game.player)
    await _at_bench(game)
    await _press(KEY_F)  # place
    await _work_steps(game, 1)
    assert_int(game.game_state.delivery("weapon:revolver").step).is_equal(1)
    # start step 2 and walk away before it ends: cancelled, step 1 kept
    game.hideout.bay.step_s = 1.0
    await _press(KEY_F)
    assert_bool(game.hideout.bay.is_working()).is_true()
    game.player.global_position = game.hideout.to_world(Vector3(3, 1, 0))
    await _frames(3)
    assert_bool(game.hideout.bay.is_working()).is_false()
    assert_str(game.hud_feedback.text).contains("CANCELADO")
    assert_int(game.game_state.delivery("weapon:revolver").step).is_equal(1)
    # close and reopen the game: the package is still on the bench with its progress
    game.free()
    var reopened = await _game()
    var again: DeliveryPackage = reopened.hideout.bay.packages.get("weapon:revolver")
    assert_object(again).is_not_null()
    assert_float(again.global_position.distance_to(reopened.hideout.to_world(DeliveryBay.BENCH_SPOT))).is_less(0.05)
    assert_int(reopened.game_state.delivery("weapon:revolver").step).is_equal(1)
    await _at_bench(reopened)
    await _work_steps(reopened, 3)
    assert_bool(reopened.game_state.owns_weapon("revolver")).is_true()
    assert_dict(reopened.game_state.delivery("weapon:revolver")).is_empty()
    assert_bool(is_instance_valid(again) and not again.is_queued_for_deletion()).is_false()
    assert_str(reopened.hideout.wall_labels[&"revolver"].text).contains("EN PROPIEDAD")
    assert_array(reopened.player.weapon_slots.loadout).not_contains([&"revolver"])  # never auto-equipped
    assert_float(reopened.restart_left).is_less_equal(0.0)  # a weapon needs no restart


func test_closing_the_game_while_carrying_returns_the_package_to_the_door_once() -> void:
    _seed(0, [["weapon", "chainsword"]])
    var game = await _game()
    var package := await _wait_for_package(game, "weapon:chainsword")
    assert_bool(game.hideout.bay.pick_up(package, game.player)).is_true()
    game.player.global_position = game.hideout.to_world(Vector3(-2, 1, 2))
    await _frames(2)
    game.free()  # the game closes with the package in the hands
    var reopened = await _game()
    var packages: Array = reopened.hideout.bay.find_children("*", "DeliveryPackage", true, false)
    assert_int(packages.size()).is_equal(1)
    assert_str(packages[0].key).is_equal("weapon:chainsword")
    assert_float(packages[0].global_position.distance_to(reopened.hideout.to_world(DeliveryBay.DOOR_SPOTS[0]))).is_less(0.1)
    assert_str(reopened.game_state.delivery("weapon:chainsword").stage).is_equal(SaveData.DELIVERED)
    assert_int(reopened.game_state.credits()).is_equal(2000 - 1200)


func test_upgrade_waits_for_its_weapon_then_applies_from_the_next_attempt() -> void:
    _seed(5000, [["weapon", "rifle_suppressed"], ["upgrade", "rifle_mag"]])
    var game = await _game()
    var bay: DeliveryBay = game.hideout.bay
    var upgrade := await _wait_for_package(game, "upgrade:rifle_mag")
    var rifle := await _wait_for_package(game, "weapon:rifle_suppressed")
    bay.pick_up(upgrade, game.player)
    await _at_bench(game)
    await _press(KEY_F)  # upgrade on the bench
    await get_tree().process_frame
    assert_str(game.hud_prompt.text).contains("monta antes el arma")
    await _press(KEY_F)  # blocked: F takes it back to the hands
    assert_object(game.player.carried).is_same(upgrade)
    assert_int(game.game_state.delivery("upgrade:rifle_mag").step).is_equal(0)
    assert_str(game.game_state.delivery("upgrade:rifle_mag").stage).is_equal(SaveData.DELIVERED)
    assert_bool(bay.drop(upgrade, game.player)).is_true()
    bay.pick_up(rifle, game.player)
    await _at_bench(game)
    await _press(KEY_F)
    await _work_steps(game, 4)
    assert_bool(game.game_state.owns_weapon("rifle_suppressed")).is_true()
    bay.pick_up(upgrade, game.player)
    await _at_bench(game)
    await _press(KEY_F)
    await _work_steps(game, 3)
    assert_str(game.game_state.upgrade_status("rifle_mag")).is_equal(SaveData.INSTALLED)
    assert_float(game.restart_left).is_greater(0.0)  # effects apply from the next attempt
    var current: WeaponData = game.player.weapon_slots.data_provider.call(WeaponSlots.data_for(&"rifle_suppressed"))
    assert_int(current.magazine_size).is_equal(WeaponSlots.data_for(&"rifle_suppressed").magazine_size)
    game.restart_left = -1.0
    game.free()
    var next = await _game()
    var mounted: WeaponData = next.player.weapon_slots.data_provider.call(WeaponSlots.data_for(&"rifle_suppressed"))
    assert_int(mounted.magazine_size).is_equal(7)


func test_bought_firmware_has_no_effect_until_its_usb_is_installed() -> void:
    _seed(0, [["firmware", "R1"]])
    var game = await _game()
    var usb := await _wait_for_package(game, "firmware:R1")
    assert_float(game.player.stealth.walk_step_radius_m).is_equal(1.5)
    game.hideout.bay.pick_up(usb, game.player)
    await _at_bench(game)
    await _press(KEY_F)  # on the bench, not installed
    game.free()
    var waiting = await _game()
    assert_float(waiting.player.stealth.walk_step_radius_m).is_equal(1.5)
    assert_str(waiting.game_state.firmware_status("R1")).is_equal(SaveData.PURCHASED)
    await _at_bench(waiting)
    await get_tree().process_frame
    assert_str(waiting.hud_prompt.text).contains("INSTALAR USB")
    await _press(KEY_F)
    await _frames(12)
    assert_str(waiting.game_state.firmware_status("R1")).is_equal(SaveData.INSTALLED)
    assert_str(waiting.hud_feedback.text).contains("FIRMWARE R1 INSTALADO")
    waiting.restart_left = -1.0
    waiting.free()
    var applied = await _game()
    assert_float(applied.player.stealth.walk_step_radius_m).is_equal_approx(1.5 * 0.7, 0.0001)


func test_entregas_tab_lists_the_queue_in_order_with_where_each_package_is() -> void:
    _seed(5000, [["weapon", "revolver"], ["firmware", "R1"], ["weapon", "chainsword"]])
    var game = await _game(false)  # slow arrivals: everything still on its way
    var terminal: ShopTerminal = game.terminal
    terminal.open(ShopTerminal.SHOP)
    terminal.select_tab(terminal.tabs().find("ENTREGAS"))
    var texts: Array = terminal.rows.map(func(row): return row.text)
    assert_str(texts[1]).contains("REVÓLVER")
    assert_str(texts[1]).contains("#1 en cola")
    assert_str(texts[2]).contains("USB R1")
    assert_str(texts[3]).contains("#3 en cola")
    terminal.close()
    game.hideout.bay.delivery_delay_s = 0.05
    game.hideout.bay.arrival_left = 0.05
    await _wait_for_package(game, "weapon:revolver")
    terminal.open(ShopTerminal.SHOP)
    terminal.select_tab(terminal.tabs().find("ENTREGAS"))
    assert_str(terminal.rows[1].text).contains("EN LA PUERTA")
    terminal.select_tab(terminal.tabs().find("ARMAS"))
    var listing := "\n".join(terminal.rows.map(func(row): return row.text))
    assert_str(listing).contains("EN LA PUERTA")
    terminal.close()

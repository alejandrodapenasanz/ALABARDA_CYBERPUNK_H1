extends GdUnitTestSuite
## H15 · Catalog in the real F5 game: ARMAS/MEJORAS tabs of the safehouse PC (B5), purchases that do
## not hand anything over (loadout untouched, no restart), installed upgrades applied to the next
## attempt, and the free arena floor pickups kept as a test bench (D-034).

const World = preload("res://tests/support/test_world.gd")
const Fixture = preload("res://tests/support/save_fixture.gd")

var save_dir := ""
var nodes: Array[Node] = []


func before_test() -> void:
    World.release_all()
    WorldClock.reset()
    save_dir = Fixture.new_dir("shop_game")


func after_test() -> void:
    World.release_all()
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


func _game() -> Node:
    var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
    var game := scene.instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    add_child(game)
    nodes.append(game)
    game.hideout.pc_intro_enabled = false  # D-072: these tests exercise the shop, not the access animation
    await _frames(5)
    return game


func _slot_data(game: Node, id: StringName) -> WeaponData:
    for weapon in game.player.weapon_slots.weapons:
        if weapon != null and weapon.data.id == id:
            return weapon.data
    return null


func test_weapons_tab_shows_initials_and_buys_without_handing_over() -> void:
    var game = await _game()
    var terminal: ShopTerminal = game.terminal
    assert_bool(game.hideout.pc.action.call(game.player)).is_true()
    await _press(KEY_RIGHT)
    assert_str(terminal.tabs()[terminal.tab]).is_equal("ARMAS")
    var listing := "\n".join(terminal.rows.map(func(row): return row.text))
    for text in ["KATANA", "PISTOLA SILENCIADA", "ESCOPETA DOBLE", "EN PROPIEDAD", "1500 cr", "1200 cr", "1000 cr"]:
        assert_str(listing).contains(text)
    # first selectable row is the first catalog weapon (initial weapons are not selectable)
    assert_str(terminal.rows[terminal.cursor].text).contains("RIFLE SILENCIADO")
    await _press(KEY_F)
    assert_str(game.game_state.weapon_shop_status("rifle_suppressed")).is_equal(SaveData.PENDING_DELIVERY)
    assert_int(game.game_state.credits()).is_equal(500)
    # B5 · H17: the status shows where the package is (was the generic "PENDIENTE DE ENTREGA")
    assert_str(terminal.rows[terminal.cursor].text).contains("EN CAMINO")
    await _press(KEY_F)  # second purchase of the same weapon: refused, no charge
    assert_int(game.game_state.credits()).is_equal(500)
    assert_str(terminal.last_message).contains("YA COMPRADO")
    await _press(KEY_ESCAPE)
    assert_float(game.restart_left).is_less_equal(0.0)  # nothing changes in the running attempt
    assert_array(game.player.weapon_slots.loadout).is_equal([&"katana", &"pistol_suppressed", &"shotgun_double"])
    var reopened = await _game()
    assert_str(reopened.game_state.weapon_shop_status("rifle_suppressed")).is_equal(SaveData.PENDING_DELIVERY)
    assert_array(reopened.player.weapon_slots.loadout).not_contains([&"rifle_suppressed"])


func test_upgrades_tab_buys_once_and_installed_upgrade_applies_next_attempt() -> void:
    var game = await _game()
    var terminal: ShopTerminal = game.terminal
    terminal.open(ShopTerminal.SHOP)
    await _press(KEY_RIGHT)
    await _press(KEY_RIGHT)
    assert_str(terminal.tabs()[terminal.tab]).is_equal("MEJORAS")
    var listing := "\n".join(terminal.rows.map(func(row): return row.text))
    assert_str(listing).contains("NECESITA EL ARMA")  # upgrades of weapons never bought
    assert_str(terminal.rows[terminal.cursor].text).contains("FILO DE CARBONO")
    await _press(KEY_F)
    assert_str(game.game_state.upgrade_status("katana_carbon")).is_equal(SaveData.PENDING_DELIVERY)
    assert_int(game.game_state.credits()).is_equal(1600)
    await _press(KEY_F)
    assert_int(game.game_state.credits()).is_equal(1600)  # no duplicated upgrade
    assert_int(game.game_state.data.upgrades.size()).is_equal(1)
    terminal.close()
    assert_float(game.restart_left).is_less_equal(0.0)
    var pending = await _game()
    assert_float(_slot_data(pending, &"katana").damage).is_equal(35.0)  # bought ≠ mounted
    # H17 mounting simulated by a fixture: the next attempt uses the installed upgrade
    var state := GameState.open(Fixture.path_in(save_dir))
    state.transact("fixture-mount", "fixture_mount", "katana_carbon", func(draft: SaveData) -> Dictionary:
        draft.upgrades["katana_carbon"].state = SaveData.INSTALLED
        return {"ok": true, "delta": 0})
    var mounted = await _game()
    assert_float(_slot_data(mounted, &"katana").damage).is_equal_approx(35.0 * 1.15, 0.0001)
    assert_float(WeaponSlots.data_for(&"katana").damage).is_equal(35.0)


func test_locked_upgrade_is_refused_without_charge_from_the_terminal() -> void:
    var game = await _game()
    var terminal: ShopTerminal = game.terminal
    terminal.open(ShopTerminal.SHOP)
    terminal.change_tab(2)
    for index in range(terminal.rows.size()):
        if terminal.rows[index].text.contains("CARGADOR RÁPIDO"):
            terminal.cursor = index
    terminal.confirm()
    assert_str(terminal.last_message).contains("NECESITAS EL ARMA")
    assert_int(game.game_state.credits()).is_equal(2000)
    assert_dict(game.game_state.data.upgrades).is_empty()


func test_arena_floor_weapons_stay_free_without_ownership() -> void:
    var game = await _game()
    var pickups := game.get_children().filter(func(node): return node is WeaponPickup)
    var ids := pickups.map(func(pickup): return pickup.weapon_id)
    for id in [&"rifle_suppressed", &"chainsword", &"revolver"]:
        assert_bool(ids.has(id)).override_failure_message(String(id)).is_true()
        assert_bool(game.game_state.owns_weapon(String(id))).is_false()
    var revolver: WeaponPickup = pickups[ids.find(&"revolver")]
    var credits: int = game.game_state.credits()
    revolver.interact(game.player)
    await _frames(2)
    assert_bool(game.player.weapon_slots.loadout.has(&"revolver")).is_true()
    assert_int(game.game_state.credits()).is_equal(credits)  # free test bench, nothing saved
    assert_str(game.game_state.weapon_shop_status("revolver")).is_equal(GameState.AVAILABLE)

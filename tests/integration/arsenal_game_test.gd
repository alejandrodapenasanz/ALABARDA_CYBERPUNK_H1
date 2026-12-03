extends GdUnitTestSuite
## B5 · H18 · Arsenal and showcase in the real F5 game: F on the weapon wall opens the arsenal (mouse shown,
## ESC back to the FPS), any usable weapon goes into any free slot and applies at once, duplicates and
## weapons pending delivery are refused, empty slots stay robust, loadout and ultimate persist into the
## next attempt, installed firmware is only listed, the showcase follows saved trophies/flags, and the
## combat/health/energy contract is unchanged in the three difficulties. Isolated test saves only.

const World = preload("res://tests/support/test_world.gd")
const Fixture = preload("res://tests/support/save_fixture.gd")
const Main = preload("res://scripts/main.gd")

var save_dir := ""
var nodes: Array[Node] = []


func before_test() -> void:
    World.release_all()
    WorldClock.reset()
    Main.respawn_in_hideout = false
    save_dir = Fixture.new_dir("arsenal_game")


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


func _game() -> Node:
    var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
    var game := scene.instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    add_child(game)
    nodes.append(game)
    await _frames(5)
    return game


func _state() -> GameState:
    return GameState.open(Fixture.path_in(save_dir))


func _own(ids: Array) -> void:
    _state().transact("fixture-own", "fixture", "weapons", func(draft: SaveData) -> Dictionary:
        for id in ids:
            draft.weapons[id] = {"state": SaveData.OWNED, "paid": 0}
        return {"ok": true, "delta": 0})


func _row(panel: ShopTerminal, text: String) -> int:
    for index in range(panel.rows.size()):
        if panel.rows[index].text.contains(text):
            return index
    return -1


func _choose(panel: ShopTerminal, tab_name: String, text: String) -> void:
    panel.select_tab(panel.tabs().find(tab_name))
    panel.cursor = _row(panel, text)
    panel.confirm()


func test_f_on_the_weapon_wall_opens_the_arsenal_and_esc_returns_to_the_fps() -> void:
    var game = await _game()
    var player: PlayerController = game.player
    var wall: Vector3 = game.hideout.arsenal_wall.global_position
    player.global_position = Vector3(wall.x, 1.0, wall.z - 1.8)
    player.rotation = Vector3(0, PI, 0)  # facing +Z, the wall
    await _frames(4)
    assert_object(player.focused_interactable).is_same(game.hideout.arsenal_wall)
    await _press(KEY_F)
    assert_bool(game.arsenal.is_open()).is_true()
    assert_str(game.arsenal.title_text()).contains("ARSENAL")
    assert_int(game.arsenal.requested_mouse_mode).is_equal(Input.MOUSE_MODE_VISIBLE)
    assert_bool(player.input_enabled).is_false()
    await _press(KEY_ESCAPE)
    assert_bool(game.arsenal.is_open()).is_false()
    assert_bool(player.input_enabled).is_true()


func test_any_usable_weapon_goes_into_any_slot_at_once_and_persists() -> void:
    _own(["rifle_suppressed", "chainsword"])
    var game = await _game()
    var panel: ArsenalPanel = game.arsenal
    panel.open(ArsenalPanel.ARSENAL)
    _choose(panel, "SLOT 3", "RIFLE SILENCIADO")
    assert_array(game.player.weapon_slots.loadout).is_equal([&"katana", &"pistol_suppressed", &"rifle_suppressed"])
    _choose(panel, "SLOT 1", "ESPADA")
    assert_array(game.player.weapon_slots.loadout).is_equal([&"chainsword", &"pistol_suppressed", &"rifle_suppressed"])
    assert_str(String(game.player.weapon.data.id)).is_equal("pistol_suppressed")  # equipped slot untouched
    panel.close()
    assert_float(game.restart_left).is_less_equal(0.0)  # no restart needed
    game.free()
    var next = await _game()
    assert_array(next.player.weapon_slots.loadout).is_equal([&"chainsword", &"pistol_suppressed", &"rifle_suppressed"])


func test_duplicates_pending_and_unbought_weapons_are_refused() -> void:
    var state := _state()
    state.grant_credits(3000, "seed")
    state.buy_weapon("rifle_suppressed")  # bought, not assembled
    var game = await _game()
    var panel: ArsenalPanel = game.arsenal
    panel.open(ArsenalPanel.ARSENAL)
    panel.select_tab(2)
    assert_str(panel.rows[_row(panel, "RIFLE SILENCIADO")].text).contains("PENDIENTE")
    assert_str(panel.rows[_row(panel, "REVÓLVER")].text).contains("NO COMPRADA")
    assert_str(panel.rows[_row(panel, "KATANA")].text).contains("EN EL SLOT 1")
    var before: Array = game.player.weapon_slots.loadout.duplicate()
    _choose(panel, "SLOT 3", "RIFLE SILENCIADO")
    assert_str(panel.last_message).contains("pendiente")
    _choose(panel, "SLOT 3", "REVÓLVER")
    assert_str(panel.last_message).contains("no la tienes")
    _choose(panel, "SLOT 3", "KATANA")
    assert_str(panel.last_message).contains("sin duplicados")
    assert_bool(game.player.weapon_slots.loadout == before).is_true()
    assert_array(game.game_state.saved_loadout()).is_equal([&"katana", &"pistol_suppressed", &"shotgun_double"])
    panel.close()


func test_empty_slots_are_robust_now_and_in_the_next_attempt() -> void:
    var game = await _game()
    var panel: ArsenalPanel = game.arsenal
    panel.open(ArsenalPanel.ARSENAL)
    _choose(panel, "SLOT 2", "VACÍO")  # the equipped pistol slot
    assert_array(game.player.weapon_slots.loadout).is_equal([&"katana", &"", &"shotgun_double"])
    assert_object(game.player.weapon).is_null()  # unarmed, nothing broken
    assert_str(panel.rows[panel.rows.size() - 1].text).contains("P-011")
    panel.close()
    assert_bool(game.player.select_slot(1)).is_false()  # empty slot ignored
    assert_bool(game.player.select_slot(0)).is_true()
    game.free()
    var next = await _game()
    assert_array(next.player.weapon_slots.loadout).is_equal([&"katana", &"", &"shotgun_double"])
    assert_int(next.player.weapon_slots.equipped_slot).is_equal(0)  # first filled slot drawn
    assert_str(next.slots_text()).contains("2 ")


func test_ultimate_choice_applies_now_and_persists() -> void:
    var game = await _game()
    var panel: ArsenalPanel = game.arsenal
    panel.open(ArsenalPanel.ARSENAL)
    _choose(panel, "ULTIMATE", "AIMBOT")
    assert_str(String(game.player.ultimate.equipped)).is_equal("aimbot")
    assert_str(panel.rows[_row(panel, "AIMBOT")].text).contains("[EQUIPADA]")
    panel.close()
    game.free()
    var next = await _game()
    assert_str(String(next.player.ultimate.equipped)).is_equal("aimbot")


func test_firmware_tab_only_lists_installed_perks_and_activates_nothing() -> void:
    var state := _state()
    state.grant_credits(5000, "seed")
    state.buy_firmware("A1")
    state.buy_firmware("R1")
    state.install_firmware("A1")
    var game = await _game()
    var panel: ArsenalPanel = game.arsenal
    panel.open(ArsenalPanel.ARSENAL)
    panel.select_tab(panel.tabs().find("FIRMWARE"))
    var listing := "\n".join(panel.rows.map(func(row): return row.text))
    assert_str(listing).contains("A1")
    assert_str(listing).not_contains("R1 ")
    assert_bool(panel.rows.all(func(row): return not row.selectable)).is_true()
    panel.confirm()
    assert_str(game.game_state.firmware_status("R1")).is_equal(SaveData.PURCHASED)
    panel.close()
    assert_float(game.restart_left).is_less_equal(0.0)


func test_showcase_follows_saved_trophies_and_never_grants_them() -> void:
    var game = await _game()
    var lines := "\n".join(game.hideout.showcase_lines())
    assert_str(lines).contains("TROFEO DEL JEFE YAKUZA: BLOQUEADO")
    assert_str(lines).contains("SHURIKENS (arma futura, todavía no jugable): BLOQUEADO")
    assert_bool(game.hideout.trophy_lamps["yakuza_boss"].visible).is_false()
    assert_bool(game.hideout.showcase.action.call(game.player)).is_true()
    assert_str(game.hud_feedback.text).contains("VITRINA")
    assert_array(game.game_state.data.trophies).is_empty()  # looking never awards
    assert_dict(game.game_state.data.flags).is_empty()
    _state().transact("fixture-boss", "fixture", "trophy", func(draft: SaveData) -> Dictionary:
        draft.trophies.append("yakuza_boss")
        draft.flags["shuriken_unlocked"] = true
        return {"ok": true, "delta": 0})
    game.free()
    var next = await _game()
    var unlocked := "\n".join(next.hideout.showcase_lines())
    assert_str(unlocked).contains("TROFEO DEL JEFE YAKUZA: CONSEGUIDO")
    assert_str(unlocked).contains("DESBLOQUEO REGISTRADO")
    assert_str(unlocked).contains("SELLO DEL CONTRATO YAKUZA: BLOQUEADO")
    assert_bool(next.hideout.trophy_lamps["yakuza_boss"].visible).is_true()
    assert_str(next.hideout.showcase_labels["yakuza_boss"].text).contains("CONSEGUIDO")
    assert_bool(WeaponSlots.CATALOG.has(&"shuriken")).is_false()


func test_saved_loadout_and_combat_contract_in_the_three_difficulties() -> void:
    _own(["revolver"])
    _state().set_loadout(["revolver", "pistol_suppressed", ""])
    for difficulty in ["easy", "normal", "hard"]:
        var state := _state()
        if state.data.difficulty != difficulty:
            assert_bool(state.set_difficulty(difficulty).ok).is_true()
        var game = await _game()
        var player: PlayerController = game.player
        assert_str(game.run_state.difficulty_id).is_equal(difficulty)
        assert_array(player.weapon_slots.loadout).is_equal([&"revolver", &"pistol_suppressed", &""])
        assert_bool(player.fire()).is_true()  # the equipped weapon still fires
        player.health.auto_process = false
        player.take_damage(30)
        assert_float(player.health.health).is_equal(70.0)
        assert_float(player.energy.energy).is_equal(0.0)  # damage never touches energy
        player.energy.set_energy(50)
        Input.parse_input_event(World.key_event(KEY_E, true))
        Input.flush_buffered_events()
        await _frames(10)
        Input.parse_input_event(World.key_event(KEY_E, false))
        Input.flush_buffered_events()
        await _frames(1)
        assert_float(player.health.health).is_greater(70.0)  # E heals by spending energy
        assert_float(player.energy.energy).is_less(50.0)
        assert_int(game.sector.enemies.size()).is_greater(0)
        game.free()


func test_test_saves_never_touch_the_real_progress_file() -> void:
    var real := SaveStore.default_path()
    var existed := FileAccess.file_exists(real)
    var before := FileAccess.get_file_as_string(real) if existed else ""
    _own(["revolver"])
    var game = await _game()
    game.arsenal.open(ArsenalPanel.ARSENAL)
    _choose(game.arsenal, "SLOT 3", "REVÓLVER")
    game.arsenal.close()
    assert_bool(FileAccess.file_exists(real)).is_equal(existed)
    if existed:
        assert_str(FileAccess.get_file_as_string(real)).is_equal(before)
    assert_str(game.game_state.store.path).starts_with(Fixture.ROOT)

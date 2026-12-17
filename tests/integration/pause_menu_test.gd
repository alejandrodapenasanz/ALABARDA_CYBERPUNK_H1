extends GdUnitTestSuite
## B7 · H22 · Pause menu in the real game (D-055): Esc pauses the world and Esc resumes, nothing reaches
## the player while paused, options apply at once and persist, remapping works in play, the terminal
## keeps its own Esc, abandoning the contract pays nothing and goes to the safehouse, quitting asks for
## confirmation, F1 toggles the help and the contract clock skips the pause.

const World = preload("res://tests/support/test_world.gd")
const Fixture = preload("res://tests/support/save_fixture.gd")
const Main = preload("res://scripts/main.gd")

var save_dir := ""
var nodes: Array[Node] = []
var reloads := 0
var quits := 0


func before_test() -> void:
    World.release_all()
    Main.respawn_in_hideout = false
    Main.briefing_enabled = false  # D-087: these suites start on floor 1, without the intro
    Main.contract_session = {}
    reloads = 0
    quits = 0
    save_dir = Fixture.new_dir("pause_menu")


func after_test() -> void:
    get_tree().paused = false
    World.release_all()
    Main.respawn_in_hideout = false
    Main.briefing_enabled = true
    Main.contract_session = {}
    GameSettings.defaults().apply_bindings()
    GameSettings.current = null
    PsxLook.enabled = true
    for node in nodes:
        if is_instance_valid(node):
            node.free()
    nodes.clear()
    Fixture.cleanup(save_dir)


func _frames(count: int) -> void:
    for i in range(count):
        await get_tree().process_frame


func _press(code: Key) -> void:
    Input.parse_input_event(World.key_event(code, true))
    Input.parse_input_event(World.key_event(code, false))
    Input.flush_buffered_events()
    await get_tree().process_frame


func _game(in_contract: bool = false) -> Node:
    Main.contract_session = {"active": true} if in_contract else {}
    var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
    var game := scene.instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    game.reload_hook = func(): reloads += 1
    game.quit_hook = func(): quits += 1
    add_child(game)
    nodes.append(game)
    await _frames(5)
    return game


func test_escape_pauses_and_resumes_the_world() -> void:
    var game = await _game()
    var menu: PauseMenu = game.pause_menu
    await _press(KEY_ESCAPE)
    assert_bool(menu.is_open()).is_true()
    assert_bool(get_tree().paused).is_true()
    assert_str(menu.text()).contains("RESUME")
    assert_str(menu.text()).not_contains("ABANDON")  # no contract in progress
    # the world does not move or receive input while paused
    var position: Vector3 = game.player.global_position
    var slot: int = game.player.weapon_slots.selected_slot
    await _press(KEY_2)
    Input.parse_input_event(World.key_event(KEY_W, true))
    await _frames(10)
    Input.parse_input_event(World.key_event(KEY_W, false))
    assert_that(game.player.global_position).is_equal(position)
    assert_int(game.player.weapon_slots.selected_slot).is_equal(slot)
    await _press(KEY_ESCAPE)
    assert_bool(menu.is_open()).is_false()
    assert_bool(get_tree().paused).is_false()
    # CONTINUAR also resumes
    menu.open()
    menu.confirm()
    assert_bool(get_tree().paused).is_false()


func test_terminal_keeps_its_own_escape() -> void:
    var game = await _game()
    game.terminal.open(ShopTerminal.SHOP)
    await _press(KEY_ESCAPE)
    assert_bool(game.terminal.is_open()).is_false()
    assert_bool(game.pause_menu.is_open()).is_false()
    assert_bool(get_tree().paused).is_false()
    game.terminal.open(ShopTerminal.SHOP)
    assert_bool(game.pause_menu.open()).is_false()
    game.terminal.close()


func test_crosshair_tab_previews_saves_and_resets_the_hud_style() -> void:
    var game = await _game()
    var sight: GameCrosshair = game.crosshair
    var initial := sight.crosshairConfig.duplicate()
    var menu: PauseMenu = game.pause_menu
    assert_bool(sight.is_visible_in_tree()).is_true()
    assert_int(sight.mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)
    assert_bool(sight.get_global_transform_with_canvas().origin.is_equal_approx(
            get_viewport().get_visible_rect().get_center())).is_true()
    menu.open()
    assert_bool(sight.is_visible_in_tree()).is_false()
    menu.select_tab(PauseMenu.TABS.find("CROSSHAIR"))
    assert_bool(menu._preview.is_visible_in_tree()).is_true()
    for key in GameCrosshair.LABELS:
        menu.cursor = menu.rows.find_custom(func(row): return row.get("id") == key)
        menu.adjust(1)
        if GameCrosshair.LIMITS.has(key) and initial[key] == GameCrosshair.LIMITS[key].y:
            menu.adjust(-1)
        assert_bool(sight.crosshairConfig[key] != initial[key]).is_true()
        assert_that(sight.crosshairConfig).is_equal(menu._preview.crosshairConfig)
    if not sight.crosshairDynamic:
        menu.cursor = menu.rows.find_custom(func(row): return row.get("id") == "dynamic")
        menu.adjust(1)
    menu.close()
    assert_bool(sight.is_visible_in_tree()).is_true()
    assert_bool(sight.get_node("TopLine").visible).is_equal(not sight.crosshairTStyle)
    assert_bool(sight.get_node("RightLine").width_curve != null).is_equal(sight.crosshairLineStyle != 0)
    sight.set_motion(1.0)
    assert_float(sight.get_node("RightLine").position.x).is_greater(0.0)
    sight.set_motion(0.0)
    assert_float(sight.get_node("RightLine").position.x).is_equal(0.0)
    var reopened = await _game()
    assert_that(reopened.crosshair.crosshairConfig).is_equal(sight.crosshairConfig)
    menu = reopened.pause_menu
    menu.open()
    menu.select_tab(PauseMenu.TABS.find("CROSSHAIR"))
    menu.cursor = menu.rows.size() - 1
    menu.confirm()
    assert_that(reopened.crosshair.crosshairConfig).is_equal(initial)
    assert_bool(GameSettings.load_from(reopened.settings.path).crosshair.is_empty()).is_true()
    menu.close()


func test_crosshair_presets_are_editable_and_the_reference_survives_reload() -> void:
    var game = await _game()
    var menu: PauseMenu = game.pause_menu
    var sight: GameCrosshair = game.crosshair
    menu.open()
    menu.select_tab(PauseMenu.TABS.find("CROSSHAIR"))
    assert_int(menu._preset_tiles.size()).is_equal(GameCrosshair.PRESETS.size())
    for preset in GameCrosshair.PRESETS:
        assert_str(sight.preset_name()).is_equal(preset)
        if preset == "DOT":
            assert_bool(sight.crosshairDot).is_true()
            assert_bool(sight.get_node("RightLine").visible).is_false()
        menu.adjust(1)
    assert_str(sight.preset_name()).is_equal("CLASSIC")
    await _press(KEY_RIGHT)
    assert_str(sight.preset_name()).is_equal("BARS XL")
    assert_bool(sight.get_node("TopLine/topHorizontalLine").visible).is_true()
    assert_bool(sight.get_node("TopLine/topHorizontalLine/topHorizontalLineOutline").visible).is_true()
    assert_float(sight.crosshairSize).is_equal(48.0)
    assert_float(sight.crosshairThickness).is_equal(11.0)
    assert_float(sight.crosshairGap).is_equal(34.0)
    assert_float(sight.crosshairOutlineThickness).is_equal(2.0)
    assert_bool(sight.crosshairDot).is_false()
    var saved := GameSettings.load_from(game.settings.path)
    assert_that(saved.crosshair).is_equal(GameCrosshair.PRESETS["BARS XL"])
    menu.cursor = menu.rows.find_custom(func(row): return row.get("id") == "horizontalLinesThickness")
    menu.adjust(1)
    assert_float(sight.get_node("TopLine/topHorizontalLine").width).is_equal(1.0)
    assert_str(sight.preset_name()).is_equal("CUSTOM")
    assert_float(GameCrosshair.PRESETS["BARS XL"].horizontalLinesThickness).is_equal(0.0)
    menu.close()


func test_crosshair_hides_behind_modal_panels_and_returns_to_gameplay() -> void:
    var game = await _game()
    for panel in [game.terminal, game.arsenal, game.result_panel]:
        panel.show()
        assert_bool(game.crosshair.visible).is_false()
        panel.hide()
        assert_bool(game.crosshair.visible).is_true()


func test_gloves_option_preserves_hand_pose_and_works_with_both_render_modes() -> void:
    var game = await _game()
    var menu: PauseMenu = game.pause_menu
    var arms := game.player.weapon.model.find_child("FirstPersonArms", true, false) as Node3D
    var mesh: MeshInstance3D
    for child in arms.find_children("*", "MeshInstance3D", true, false):
        if child.get_meta("viewmodel_arms", false):
            mesh = child as MeshInstance3D
            break
    assert_object(mesh).is_not_null()
    if mesh == null:
        return
    var pose := arms.transform
    var skin := mesh.get_active_material(0) as ShaderMaterial
    assert_object(skin.get_shader_parameter("albedo_tex")).is_same(PsxLook.BARE_HANDS)
    menu.open()
    menu.select_tab(PauseMenu.TABS.find("OPTIONS"))
    menu.cursor = PauseMenu.OPTIONS.find("gloves_enabled")
    menu.confirm()
    assert_bool(game.settings.gloves_enabled).is_true()
    var gloves := mesh.get_active_material(0) as ShaderMaterial
    assert_object(gloves.get_shader_parameter("albedo_tex")).is_not_same(PsxLook.BARE_HANDS)
    assert_bool(GameSettings.load_from(game.settings.path).gloves_enabled).is_true()
    menu.cursor = PauseMenu.OPTIONS.find("psx_enabled")
    menu.confirm()
    assert_object(mesh.get_active_material(0)).is_same(mesh.mesh.surface_get_material(0))
    menu.cursor = PauseMenu.OPTIONS.find("gloves_enabled")
    menu.confirm()
    var plain := mesh.get_active_material(0) as BaseMaterial3D
    assert_object(plain.albedo_texture).is_same(PsxLook.BARE_HANDS)
    assert_bool(arms.transform.is_equal_approx(pose)).is_true()
    menu.close()


func test_options_apply_at_once_and_persist() -> void:
    var game = await _game()
    var menu: PauseMenu = game.pause_menu
    menu.open()
    menu.select_tab(PauseMenu.TABS.find("OPTIONS"))
    var listing := menu.text()
    for text in ["SENSITIVITY", "VOLUME", "FIELD OF VIEW", "WINDOW", "RESOLUTION", "PSX EFFECT", "HELP", "CAPTIONS"]:
        assert_str(listing).contains(text)
    # FOV: two steps up → 85
    menu.cursor = PauseMenu.OPTIONS.find("fov")
    await _press(KEY_RIGHT)
    await _press(KEY_D)
    assert_float(game.player.camera.fov).is_equal(85.0)
    assert_float(game.player.base_fov).is_equal(85.0)
    # sensitivity, volume, PSX, help
    menu.cursor = PauseMenu.OPTIONS.find("mouse_sensitivity")
    menu.adjust(1)
    assert_float(game.player.sensitivity_scale).is_equal(1.25)
    menu.cursor = PauseMenu.OPTIONS.find("master_volume")
    for i in range(8):
        menu.adjust(-1)
    assert_bool(AudioServer.is_bus_mute(0)).is_true()
    menu.cursor = PauseMenu.OPTIONS.find("psx_enabled")
    menu.confirm()
    assert_bool(PsxLook.enabled).is_false()
    assert_bool(game.psx_look.screen.visible).is_false()
    menu.cursor = PauseMenu.OPTIONS.find("help_visible")
    menu.confirm()
    assert_bool(game.help_label.visible).is_false()
    menu.close()
    # saved next to the save file and read by the next attempt
    var reopened = await _game()
    assert_float(reopened.player.base_fov).is_equal(85.0)
    assert_float(reopened.player.sensitivity_scale).is_equal(1.25)
    assert_bool(reopened.help_label.visible).is_false()
    assert_bool(PsxLook.enabled).is_false()
    # reset
    reopened.pause_menu.open()
    reopened.pause_menu.select_tab(1)
    reopened.pause_menu.cursor = PauseMenu.OPTIONS.size()  # RESTABLECER OPCIONES
    reopened.pause_menu.confirm()
    assert_float(reopened.player.base_fov).is_equal(75.0)
    assert_bool(AudioServer.is_bus_mute(0)).is_false()
    assert_bool(PsxLook.enabled).is_true()
    reopened.pause_menu.close()


func test_remapping_in_play() -> void:
    var game = await _game()
    var menu: PauseMenu = game.pause_menu
    menu.open()
    menu.select_tab(PauseMenu.TABS.find("CONTROLS"))
    assert_str(menu.text()).contains("INTERACT")
    menu.cursor = GameSettings.REMAPPABLE.find(InputActions.RELOAD)
    await _press(KEY_ENTER)
    assert_str(String(menu.capturing)).is_equal("reload")
    await _press(KEY_F)  # already INTERACT
    assert_str(menu.message).contains("already used by %s" % GameSettings.ACTION_NAMES[&"interact"])
    assert_int(game.settings.bindings[InputActions.RELOAD]).is_equal(KEY_R)
    menu.confirm()
    await _press(KEY_ESCAPE)  # cancels the capture, keeps the menu open
    assert_bool(menu.is_open()).is_true()
    assert_str(menu.message).contains("cancelled")
    menu.confirm()
    await _press(KEY_T)
    assert_int(game.settings.bindings[InputActions.RELOAD]).is_equal(KEY_T)
    assert_str(menu.text()).contains("RELOAD")
    menu.close()
    var t := InputEventKey.new()
    t.keycode = KEY_T
    assert_bool(t.is_action(InputActions.RELOAD)).is_true()
    var reopened = await _game()
    assert_int(reopened.settings.bindings[InputActions.RELOAD]).is_equal(KEY_T)


func test_abandon_contract_pays_nothing_and_returns_home() -> void:
    var game = await _game(true)
    var menu: PauseMenu = game.pause_menu
    menu.open()
    assert_str(menu.text()).contains("ABANDON CONTRACT")
    menu.cursor = 1
    menu.confirm()
    assert_bool(menu.is_open()).is_true()  # first press only arms it
    assert_str(menu.message).contains("no pay")
    assert_int(reloads).is_equal(0)
    menu.confirm()
    assert_bool(get_tree().paused).is_false()
    assert_int(game.contract.run.outcome).is_equal(ContractRun.Outcome.ABANDONED)
    assert_int(reloads).is_equal(1)
    assert_bool(Main.contract_session.is_empty()).is_true()
    assert_int(game.game_state.credits()).is_equal(2000)
    assert_bool(Main.respawn_in_hideout).is_true()


func test_quit_asks_for_confirmation() -> void:
    var game = await _game()
    var menu: PauseMenu = game.pause_menu
    menu.open()
    menu.cursor = 1  # SALIR DEL JUEGO (no contract)
    menu.confirm()
    assert_int(quits).is_equal(0)
    menu.move_cursor(-1)  # moving away disarms it
    menu.move_cursor(1)
    menu.confirm()
    assert_int(quits).is_equal(0)
    menu.confirm()
    assert_int(quits).is_equal(1)
    assert_bool(get_tree().paused).is_false()


func test_f1_toggles_help_and_contract_clock_skips_the_pause() -> void:
    var game = await _game(true)
    assert_bool(game.help_label.visible).is_true()
    assert_str(game.help_label.text).contains("WELCOME")  # first launch onboarding
    await _press(KEY_F1)
    assert_bool(game.help_label.visible).is_false()
    await _press(KEY_F1)
    assert_bool(game.help_label.visible).is_true()
    var run: ContractRun = game.contract.run
    game.pause_menu.open()
    var before := run.elapsed_s()
    await _frames(30)
    await get_tree().create_timer(0.5, true, false, true).timeout
    assert_float(run.elapsed_s() - before).is_less(0.05)
    game.pause_menu.close()
    var second = await _game()
    assert_str(second.help_label.text).not_contains("WELCOME")  # gone once an option was saved (F1)


## D-079 · The low-health screen glitch can be turned off in OPTIONS, at once and persistently.
func test_screen_glitch_option_turns_the_effect_off() -> void:
    var game = await _game()
    var menu: PauseMenu = game.pause_menu
    var fx: CyborgDamageFx = game.damage_fx
    var glitch: ColorRect = fx.get_node("ScreenGlitch")
    fx.set_health(10.0, 100.0)
    await get_tree().process_frame
    assert_bool(glitch.visible).is_true()
    menu.open()
    menu.select_tab(PauseMenu.TABS.find("OPTIONS"))
    menu.cursor = PauseMenu.OPTIONS.find("glitch_enabled")
    menu.confirm()
    assert_bool(game.settings.glitch_enabled).is_false()
    assert_bool(GameSettings.load_from(game.settings.path).glitch_enabled).is_false()
    menu.close()
    await get_tree().process_frame
    assert_bool(glitch.visible).is_false()
    fx.set_health(100.0, 100.0)

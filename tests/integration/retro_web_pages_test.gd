extends GdUnitTestSuite
## D-095 / D-096 · Laptop web pages and fonts in the real F5 game.
## - Every desktop option opens as a web page (KAGEWARE firmware, KAGE ARMS, STREET STEEL upgrades,
##   SILENT RUNNER deliveries, The Black Ledger), each with period ads whose pop-up is modal.
## - FIRMWARE buys like the terminal row and "Uninstall all" is the same respec after a confirm dialog.
## - UPGRADES buys parts of owned weapons only; DELIVERIES lists the real queue with tracking numbers.
## - Fonts: HomeVideo is the project font (HUD, ultimates), the web pages use period system fonts.

const World = preload("res://tests/support/test_world.gd")
const Fixture = preload("res://tests/support/save_fixture.gd")
const PAGE_RECT := Rect2(100, 60, 800, 480)
const HOME_VIDEO_PATH := "res://resources/art_samples/font/HomeVideo-Regular.ttf"

var save_dir := ""
var nodes: Array[Node] = []


func before_test() -> void:
	World.release_all()
	WorldClock.reset()
	save_dir = Fixture.new_dir("retro_web_pages")


func after_test() -> void:
	World.release_all()
	for node in nodes:
		if is_instance_valid(node):
			node.free()
	nodes.clear()
	Fixture.cleanup(save_dir)


func _frames(count: int) -> void:
	for i in range(count):
		await get_tree().process_frame


func _game() -> Node:
	var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
	var game := scene.instantiate()
	game.capture_mouse_on_start = false
	game.save_path = Fixture.path_in(save_dir)
	add_child(game)
	nodes.append(game)
	game.hideout.pc_intro_enabled = false
	await _frames(5)
	return game


func _open(game: Node, tab_name: String) -> Control:
	var terminal: ShopTerminal = game.terminal
	if terminal.is_open():
		terminal.close_window()
	terminal.fit_to(PAGE_RECT)
	assert_bool(terminal.open_window(tab_name)).is_true()
	await _frames(2)  # the page registers its links when it draws
	return terminal.web_page


func _click(page: Control, key: String) -> void:
	assert_bool(page.has_hit(key)).override_failure_message("no clickable '%s'" % key).is_true()
	assert_bool(page.handle_click(page.hit_center(key))).is_true()
	await _frames(2)


func test_every_desktop_option_is_a_web_page_with_ads() -> void:
	var game = await _game()
	var expected := {"FIRMWARE": "FirmwarePage", "WEAPONS": "WeaponShopPage", "UPGRADES": "UpgradesPage",
			"DELIVERIES": "DeliveriesPage", "CONTRACTS": "ContractBoardPage"}
	for option in PcDesktop.OPTIONS:
		assert_bool(ShopTerminal.has_web_page(option.tab)).is_true()
		var page := await _open(game, option.tab)
		assert_object(page).is_not_null()
		assert_str(String(page.name)).is_equal(expected[option.tab])
		assert_bool(page.visible).is_true()
		assert_bool(game.terminal.panel_rect() == PAGE_RECT).is_true()
		assert_bool(page.has_hit("ad_banner")).override_failure_message("%s: no banner ad" % option.tab).is_true()
		assert_bool(page.has_hit("ad_side")).override_failure_message("%s: no side ad" % option.tab).is_true()


func test_an_ad_opens_a_modal_popup_that_ok_closes() -> void:
	var game = await _game()
	var page := await _open(game, "FIRMWARE") as FirmwarePage
	await _click(page, "ad_banner")
	assert_bool(page.ads.is_open()).is_true()
	assert_bool(page.has_hit("popup_ok")).is_true()
	assert_bool(page.has_hit("buy_R1")).is_false()  # modal: the page behind does not answer
	await _click(page, "popup_ok")
	assert_bool(page.ads.is_open()).is_false()
	assert_bool(page.has_hit("buy_R1")).is_true()
	# Same on the existing pages.
	var shop := await _open(game, "WEAPONS") as WeaponShopPage
	await _click(shop, "ad_side")
	assert_bool(shop.ads.is_open()).is_true()
	assert_bool(shop.has_hit("card_uzi")).is_false()
	await _click(shop, "popup_close")
	assert_bool(shop.ads.is_open()).is_false()
	var board := await _open(game, "CONTRACTS") as ContractBoardPage
	await _click(board, "ad_banner")
	assert_bool(board.has_hit("accept_easy")).is_false()
	await _click(board, "popup_ok")
	assert_bool(board.has_hit("accept_easy")).is_true()


func test_firmware_page_buys_like_the_terminal_and_unlocks_the_next_file() -> void:
	var game = await _game()
	var state: GameState = game.game_state
	var page := await _open(game, "FIRMWARE") as FirmwarePage
	assert_str(page.branch).is_equal("REFLEX")
	assert_bool(page.has_hit("buy_R2")).is_false()  # locked: needs R1
	var credits := state.credits()
	await _click(page, "buy_R1")
	assert_str(state.firmware_status("R1")).is_equal(SaveData.PURCHASED)
	assert_int(state.credits()).is_equal(credits - state.firmware_tree.node("R1").cost)
	assert_str(page.notice).contains("BOUGHT")
	assert_bool(page.has_hit("buy_R1")).is_false()
	assert_bool(page.has_hit("buy_R2")).is_true()
	assert_bool(state.delivery(SaveData.delivery_key(SaveData.KIND_FIRMWARE, "R1")).is_empty()).is_false()
	await _click(page, "branch_SYSTEM")
	assert_str(page.branch).is_equal("SYSTEM")
	assert_bool(page.has_hit("buy_S1")).is_true()


func test_firmware_uninstall_all_asks_and_refunds_exactly() -> void:
	var game = await _game()
	var state: GameState = game.game_state
	var page := await _open(game, "FIRMWARE") as FirmwarePage
	var credits := state.credits()
	await _click(page, "buy_R1")
	await _click(page, "uninstall")
	assert_bool(page.dialog.is_empty()).is_false()
	await _click(page, "abort")
	assert_str(state.firmware_status("R1")).is_equal(SaveData.PURCHASED)  # cancel changes nothing
	await _click(page, "uninstall")
	await _click(page, "confirm")
	assert_str(state.firmware_status("R1")).is_equal(GameState.AVAILABLE)
	assert_int(state.credits()).is_equal(credits)
	assert_str(page.notice).contains("RESPEC COMPLETE")
	assert_bool(state.delivery(SaveData.delivery_key(SaveData.KIND_FIRMWARE, "R1")).is_empty()).is_true()


func test_upgrades_page_sells_parts_of_owned_weapons_only() -> void:
	var game = await _game()
	var state: GameState = game.game_state
	var page := await _open(game, "UPGRADES") as UpgradesPage
	assert_bool(page.owns(page.weapon)).is_true()  # starts on a weapon you own
	await _click(page, "weapon_uzi")
	assert_str(page.weapon).is_equal("uzi")
	assert_bool(page.has_hit("buy_uzi_mag")).is_false()  # not in the arsenal
	await _click(page, "weapon_katana")
	var credits := state.credits()
	await _click(page, "buy_katana_carbon")
	assert_str(state.upgrade_status("katana_carbon")).is_equal(SaveData.PENDING_DELIVERY)
	assert_int(state.credits()).is_equal(credits - state.catalog.item("katana_carbon").cost)
	assert_str(page.notice).contains("BOUGHT")
	assert_bool(page.has_hit("buy_katana_carbon")).is_false()
	await _click(page, "nav_dyno")
	assert_str(page.notice).is_equal(UpgradesPage.UNDER_CONSTRUCTION)


func test_deliveries_page_tracks_the_real_queue() -> void:
	var game = await _game()
	var state: GameState = game.game_state
	var page := await _open(game, "DELIVERIES") as DeliveriesPage
	assert_bool(page.entries().is_empty()).is_true()
	assert_bool(page.has_hit("row_0")).is_false()
	assert_bool(state.buy_firmware("R1", state.next_transaction_id("fw")).ok).is_true()
	assert_bool(state.buy_upgrade("katana_grip", state.next_transaction_id("up")).ok).is_true()
	page = await _open(game, "DELIVERIES") as DeliveriesPage
	assert_int(page.entries().size()).is_equal(2)
	assert_bool(page.has_hit("row_1")).is_true()
	var first: Dictionary = page.entries()[0]
	assert_str(page.current().key).is_equal(first.key)  # the first package by default
	assert_int(page.queue_positions()[first.key]).is_equal(1)
	assert_str(DeliveriesPage.tracking_number(first)).starts_with("SR-")
	await _click(page, "row_1")
	assert_str(page.current().key).is_equal(page.entries()[1].key)
	assert_str(page.history_lines(page.current())[1][1]).contains("#2")
	await _click(page, "nav_ship")
	assert_str(page.notice).is_equal(DeliveriesPage.UNAVAILABLE)


func test_hud_and_ultimates_use_home_video_and_the_web_uses_period_fonts() -> void:
	var game = await _game()
	assert_str(ProjectSettings.get_setting("gui/theme/custom_font")).is_equal(HOME_VIDEO_PATH)
	for label in [game.hud_ultimate, game.health_label, game.energy_label, game.hud_slots, game.hud_stealth]:
		assert_str((label as Label).get_theme_font("font").resource_path).is_equal(HOME_VIDEO_PATH)
	# Right column anchored to the right edge and growing leftwards: long lines never leave the screen.
	for label in [game.hud_stealth, game.hud_alarm, game.hud_progress, game.hud_contract]:
		assert_float((label as Label).anchor_left).is_equal(1.0)
		assert_int((label as Label).grow_horizontal).is_equal(Control.GROW_DIRECTION_BEGIN)
	for tab_name in ["FIRMWARE", "WEAPONS", "CONTRACTS"]:
		var page := await _open(game, tab_name)
		assert_object(page._font).is_instanceof(SystemFont)
		assert_object(page._bold).is_instanceof(SystemFont)


func test_ads_rotate_and_every_ad_has_a_popup() -> void:
	var pool := ["drone", "virus"]
	assert_str(RetroAds.rotating(pool, 0.0)).is_equal("drone")
	assert_str(RetroAds.rotating(pool, RetroAds.ROTATE_S + 0.1)).is_equal("virus")
	assert_str(RetroAds.rotating(pool, 0.0, 1)).is_equal("virus")
	for id in RetroAds.ids():
		var ad: Dictionary = RetroAds.ADS[id]
		assert_int(ad.popup.size()).is_equal(3)
		assert_bool(ad.lines.is_empty()).is_false()
	assert_object(WebFonts.verdana()).is_same(WebFonts.verdana())  # cached
	assert_bool(Array(WebFonts.get_font(WebFonts.COURIER).font_names).has("Courier New")).is_true()

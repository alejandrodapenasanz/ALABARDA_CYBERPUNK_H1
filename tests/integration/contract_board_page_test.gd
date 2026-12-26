extends GdUnitTestSuite
## D-094 · THE BLACK LEDGER: the CONTRACTS desktop window as a dark-web board in the real F5 game.
## Three offers from ContractConfig/DifficultyProfile, ACCEPT asks to confirm (modal), ABORT goes back,
## CONFIRM sends the same contract_requested as the terminal row, and an empty loadout is refused with
## the reason on the page. The browser bar shows a .onion address. A listing title opens its page
## (terms, objectives, its own Order button); the other sections of the site are "offline".

const World = preload("res://tests/support/test_world.gd")
const Fixture = preload("res://tests/support/save_fixture.gd")
const PAGE_RECT := Rect2(100, 60, 800, 480)

var save_dir := ""
var nodes: Array[Node] = []


func before_test() -> void:
    World.release_all()
    WorldClock.reset()
    save_dir = Fixture.new_dir("contract_board_page")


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


## Opens the board with the game's contract start detached: requests are only recorded.
func _open_board(game: Node, requests: Array) -> ContractBoardPage:
    var terminal: ShopTerminal = game.terminal
    var start := Callable(game, "_on_contract_requested")
    if terminal.contract_requested.is_connected(start):
        terminal.contract_requested.disconnect(start)
    terminal.contract_requested.connect(func(difficulty: String): requests.append(difficulty))
    terminal.fit_to(PAGE_RECT)
    assert_bool(terminal.open_window("CONTRACTS")).is_true()
    await _frames(2)
    return terminal.web_page as ContractBoardPage


func _click(page: ContractBoardPage, key: String) -> void:
    assert_bool(page.has_hit(key)).override_failure_message("no clickable '%s'" % key).is_true()
    assert_bool(page.handle_click(page.hit_center(key))).is_true()
    await _frames(2)


func test_contracts_window_is_the_dark_web_board_with_three_offers() -> void:
    var game = await _game()
    var page := await _open_board(game, [])
    assert_object(page).is_not_null()
    assert_bool(page.visible).is_true()
    for difficulty in SaveData.DIFFICULTIES:
        assert_bool(page.has_hit("accept_%s" % difficulty)).is_true()
    assert_bool(page.can_deploy()).is_true()  # starting loadout
    assert_int(page.loadout_names().size()).is_equal(WeaponSlots.SLOT_COUNT)
    var desktop := PcDesktop.new()
    assert_str(desktop.url_of("CONTRACTS")).contains(".onion")
    assert_str(desktop.url_of("WEAPONS")).contains("kagemori.net")
    desktop.free()


func test_accept_asks_to_confirm_and_abort_goes_back() -> void:
    var game = await _game()
    var requests := []
    var page := await _open_board(game, requests)
    await _click(page, "accept_hard")
    assert_str(page.pending).is_equal("hard")
    assert_bool(page.has_hit("confirm")).is_true()
    assert_bool(page.has_hit("accept_easy")).is_false()  # modal: the board behind does not answer
    await _click(page, "abort")
    assert_str(page.pending).is_equal("")
    assert_bool(requests.is_empty()).is_true()
    assert_bool(page.has_hit("accept_easy")).is_true()


func test_confirm_requests_the_contract_like_the_terminal_row() -> void:
    var game = await _game()
    var requests := []
    var page := await _open_board(game, requests)
    await _click(page, "accept_normal")
    await _click(page, "confirm")
    assert_bool(requests == ["normal"]).is_true()
    assert_str(page.notice).contains("ACCEPTED")


func test_empty_loadout_is_refused_on_the_page() -> void:
    var game = await _game()
    var requests := []
    var emptied: Dictionary = game.game_state.set_loadout(["", "", ""], game.game_state.next_transaction_id("loadout"))
    assert_bool(emptied.ok).is_true()
    var page := await _open_board(game, requests)
    assert_bool(page.can_deploy()).is_false()
    await _click(page, "accept_easy")
    await _click(page, "confirm")
    assert_bool(requests.is_empty()).is_true()
    assert_str(page.notice).contains("REJECTED")
    assert_bool(game.terminal.is_open()).is_true()  # still on the board


func test_listing_page_orders_and_links_back() -> void:
    var game = await _game()
    var requests := []
    var page := await _open_board(game, requests)
    await _click(page, "listing_hard")
    assert_str(page.listing).is_equal("hard")
    assert_bool(page.has_hit("accept_hard")).is_true()
    assert_bool(page.has_hit("accept_easy")).is_false()
    await _click(page, "accept_hard")
    assert_str(page.pending).is_equal("hard")
    await _click(page, "dialog_close")
    assert_str(page.pending).is_equal("")
    await _click(page, "crumb_home")
    assert_str(page.listing).is_equal("")
    await _click(page, "nav_forum")
    assert_str(page.notice).is_equal(ContractBoardPage.OFFLINE)
    assert_bool(requests.is_empty()).is_true()


func test_multiplier_text() -> void:
    assert_str(ContractBoardPage.scale_text(1.0)).is_equal("×1")
    assert_str(ContractBoardPage.scale_text(0.75)).is_equal("×0.75")
    assert_str(ContractBoardPage.scale_text(1.4)).is_equal("×1.4")
    assert_str(ContractBoardPage.credits_text(1700)).is_equal("1,700 cr")

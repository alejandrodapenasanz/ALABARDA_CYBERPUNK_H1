extends GdUnitTestSuite
## D-093 · KAGE ARMS: the WEAPONS desktop window as an early-2000s web shop in the real F5 game.
## Categories filter the product grid, a card opens its product page (specs from WeaponData, price,
## status), BUY NOW! makes the same GameState purchase as the text terminal, starting weapons are shown
## as standard issue, every product has its own photo viewport, and ESC closes only the window.

const World = preload("res://tests/support/test_world.gd")
const Fixture = preload("res://tests/support/save_fixture.gd")
const PAGE_RECT := Rect2(100, 60, 800, 480)

var save_dir := ""
var nodes: Array[Node] = []


func before_test() -> void:
    World.release_all()
    WorldClock.reset()
    save_dir = Fixture.new_dir("weapon_shop_page")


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


func _open_shop(game: Node) -> WeaponShopPage:
    var terminal: ShopTerminal = game.terminal
    terminal.fit_to(PAGE_RECT)
    assert_bool(terminal.open_window("WEAPONS")).is_true()
    await _frames(2)  # the page registers its links when it draws
    return terminal.web_page as WeaponShopPage


## Clicks the page's area registered as `key` and waits for the redraw.
func _click(page: WeaponShopPage, key: String) -> void:
    assert_bool(page.has_hit(key)).override_failure_message("no clickable '%s'" % key).is_true()
    assert_bool(page.handle_click(page.hit_center(key))).is_true()
    await _frames(2)


func test_weapons_window_shows_the_web_shop_instead_of_the_text_panel() -> void:
    var game = await _game()
    var terminal: ShopTerminal = game.terminal
    var page := await _open_shop(game)
    assert_object(page).is_not_null()
    assert_bool(page.visible).is_true()
    assert_bool(terminal.panel_rect() == PAGE_RECT).is_true()
    assert_str(page.category).is_equal("all")
    assert_int(page.products().size()).is_equal(WeaponSlots.CATALOG_ORDER.size())
    for id in WeaponSlots.CATALOG_ORDER:
        assert_bool(page.has_hit("card_%s" % String(id))).is_true()
        assert_object(page._photos.get(id)).is_not_null()  # one photo viewport per product
    # D-096: the other options are web pages of their own; the classic open() keeps the text panel.
    terminal.close_window()
    assert_bool(page.visible).is_false()
    assert_bool(terminal.open_window("FIRMWARE")).is_true()
    assert_object(terminal.web_page).is_instanceof(FirmwarePage)
    terminal.close()
    assert_bool(terminal.open()).is_true()
    assert_object(terminal.web_page).is_null()


func test_categories_filter_the_grid() -> void:
    var game = await _game()
    var page := await _open_shop(game)
    await _click(page, "category_melee")
    assert_str(page.category).is_equal("melee")
    assert_int(page.products().size()).is_equal(2)
    assert_bool(page.products().has(&"katana") and page.products().has(&"chainsword")).is_true()
    assert_bool(page.has_hit("card_katana")).is_true()
    assert_bool(page.has_hit("card_uzi")).is_false()
    await _click(page, "category_sidearms")
    assert_int(page.products().size()).is_equal(4)  # D-106: + TEC-9 and Desert Eagle
    for id in [&"pistol_suppressed", &"revolver", &"tec9", &"deagle"]:
        assert_bool(page.products().has(id)).is_true()
    await _click(page, "crumb_home")
    assert_str(page.category).is_equal("all")


func test_product_page_specs_and_buy_now() -> void:
    var game = await _game()
    var page := await _open_shop(game)
    await _click(page, "card_rifle_suppressed")
    assert_str(String(page.product)).is_equal("rifle_suppressed")
    var rows := WeaponShopPage.specs(WeaponSlots.data_for(&"rifle_suppressed"))
    assert_bool(rows.has(["Right button", "Scope (hold)"])).is_true()
    assert_bool(rows.has(["Noise", "Suppressed"])).is_true()
    assert_str(page.status_of(&"rifle_suppressed")[0]).is_equal("IN STOCK")
    await _click(page, "buy")
    assert_str(game.game_state.weapon_shop_status("rifle_suppressed")).is_equal(SaveData.PENDING_DELIVERY)
    assert_int(game.game_state.credits()).is_equal(500)
    assert_str(page.notice).contains("BOUGHT")
    assert_bool(page.has_hit("buy")).is_false()  # bought: no second purchase from the page
    assert_bool(page.can_buy(&"rifle_suppressed")).is_false()
    await _click(page, "back")
    assert_str(String(page.product)).is_equal("")


func test_starting_weapons_are_standard_issue_and_not_for_sale() -> void:
    var game = await _game()
    var page := await _open_shop(game)
    await _click(page, "card_katana")
    assert_bool(page.can_buy(&"katana")).is_false()
    assert_str(page.status_of(&"katana")[0]).contains("STANDARD ISSUE")
    assert_bool(page.has_hit("buy")).is_false()
    var credits: int = game.game_state.credits()
    page.buy(&"katana")
    assert_int(game.game_state.credits()).is_equal(credits)
    var melee := WeaponShopPage.specs(WeaponSlots.data_for(&"katana"))
    assert_bool(melee.has(["Ammo", "None needed"])).is_true()
    assert_bool(melee.has(["Right button", "Deflect bullets (hold)"])).is_true()


func test_prices_and_shotgun_pellets_read_like_the_data() -> void:
    assert_str(WeaponShopPage.price_text(1500)).is_equal("1,500 cr")
    assert_str(WeaponShopPage.price_text(950)).is_equal("950 cr")
    assert_str(WeaponShopPage.price_text(12000)).is_equal("12,000 cr")
    var shotgun := WeaponShopPage.specs(WeaponSlots.data_for(&"shotgun_double"))
    assert_bool(shotgun.has(["Damage", "12 × 8 pellets"])).is_true()
    assert_bool(shotgun.has(["Right button", "Both barrels"])).is_true()


func test_escape_closes_only_the_window() -> void:
    var game = await _game()
    var terminal: ShopTerminal = game.terminal
    var page := await _open_shop(game)
    Input.parse_input_event(World.key_event(KEY_ESCAPE, true))
    Input.parse_input_event(World.key_event(KEY_ESCAPE, false))
    Input.flush_buffered_events()
    await _frames(1)
    assert_bool(terminal.is_open()).is_false()
    assert_bool(terminal.session).is_true()  # still at the PC desktop
    assert_bool(page.visible).is_false()
    terminal.close()
    assert_bool(terminal.session).is_false()

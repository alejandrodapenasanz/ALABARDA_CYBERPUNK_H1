extends GdUnitTestSuite
## D-072 · Laptop access in the real F5 game: only from the front; F glides a separate camera to a
## close-up of the laptop screen, hides weapon/hands and the HUD, swallows every input (no skip, no pause),
## plays the login animation on the laptop screen and then opens the existing shop panel; closing it glides
## back and gives the FPS back exactly as before.
## D-092 · After the login a vintage desktop fills the laptop screen; each option is an icon that opens
## (double click) as a page in a browser window; closing the window returns to the desktop and SHUT DOWN
## (or ESC on the desktop) leaves the PC.

const World = preload("res://tests/support/test_world.gd")
const Fixture = preload("res://tests/support/save_fixture.gd")
const Main = preload("res://scripts/main.gd")

var save_dir := ""
var nodes: Array[Node] = []


func before_test() -> void:
    World.release_all()
    WorldClock.reset()
    Main.respawn_in_hideout = false
    Main.contract_session = {}
    save_dir = Fixture.new_dir("pc_access")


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


func _game() -> Node:
    var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
    var game := scene.instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    add_child(game)
    nodes.append(game)
    await _frames(5)
    return game


func _stand(game: Node, offset: Vector3) -> void:
    var player: PlayerController = game.player
    var pc: Vector3 = game.hideout.pc.global_position
    player.global_position = pc + offset
    player.velocity = Vector3.ZERO
    await _frames(2)


## Runs the sequence by hand (deterministic): `seconds` of animation in 1/60 steps.
func _advance(access: PcAccessSequence, seconds: float) -> void:
    var steps := int(ceil(seconds * 60.0))
    for i in steps:
        access.advance(1.0 / 60.0)


func test_only_from_the_front() -> void:
    var game = await _game()
    var hideout: Hideout = game.hideout
    var pc: Vector3 = hideout.pc.global_position
    assert_bool(hideout.pc_from_front(pc + Vector3(0, 0, 1.6))).is_true()
    assert_bool(hideout.pc_from_front(pc + Vector3(0.6, 0, 1.6))).is_true()
    assert_bool(hideout.pc_from_front(pc + Vector3(1.6, 0, 0.6))).is_false()  # from the side
    assert_bool(hideout.pc_from_front(pc + Vector3(-1.6, 0, 0.2))).is_false()
    await _stand(game, Vector3(1.6, -0.6, 0.5))
    assert_bool(hideout.pc.action.call(game.player)).is_false()
    assert_bool(hideout.pc_access.busy()).is_false()
    assert_bool(game.terminal.is_open()).is_false()
    assert_object(game.terminal.panel_rect().position).is_equal(ShopTerminal.PANEL_POS)  # classic panel again


func test_close_up_login_panel_and_back() -> void:
    var game = await _game()
    var hideout: Hideout = game.hideout
    var access: PcAccessSequence = hideout.pc_access
    var player: PlayerController = game.player
    access.set_process(false)  # driven by _advance
    await _stand(game, Vector3(0, -0.6, 1.7))
    var view_before: Transform3D = player.camera.global_transform
    var feed: Texture2D = hideout.workstation.laptop_material.albedo_texture
    assert_bool(hideout.pc.action.call(player)).is_true()
    # Cinematic camera, nothing of the FPS or HUD on screen, no control.
    assert_bool(access.busy()).is_true()
    assert_bool(get_tree().paused).is_true()  # D-075: the world is frozen at the PC
    assert_bool(game.player.can_process()).is_false()
    assert_bool(hideout.bay.can_process()).is_false()  # deliveries wait too
    assert_bool(game.terminal.can_process()).is_true()
    assert_bool(access.can_process()).is_true()
    assert_object(get_viewport().get_camera_3d()).is_same(access.camera)
    assert_bool(player.camera.visible).is_false()
    assert_bool(player.input_enabled).is_false()
    assert_bool(game.health_bar.visible).is_false()
    assert_bool(game.crosshair.visible).is_false()
    assert_object(hideout.workstation.laptop_material.albedo_texture).is_not_same(feed)  # login on the laptop
    # The close-up looks straight at the laptop screen from in front of it.
    _advance(access, PcAccessSequence.APPROACH_S + 0.1)
    assert_int(access.state).is_equal(PcAccessSequence.State.LOGIN)
    var frame: Dictionary = hideout.workstation.laptop_screen_frame()
    var to_screen: Vector3 = (frame.center - access.camera.global_position).normalized()
    assert_float((-access.camera.global_transform.basis.z).dot(to_screen)).is_greater(0.999)
    assert_float(access.camera.global_position.distance_to(frame.center)).is_less(0.6)
    # The login cannot be skipped: ESC/F do nothing until the animation ends.
    Input.parse_input_event(World.key_event(KEY_ESCAPE, true))
    Input.parse_input_event(World.key_event(KEY_ESCAPE, false))
    Input.flush_buffered_events()
    await get_tree().process_frame
    assert_bool(game.pause_menu.visible).is_false()
    assert_bool(game.terminal.is_open()).is_false()
    assert_object(game.terminal.panel_rect().position).is_equal(ShopTerminal.PANEL_POS)  # classic panel again
    _advance(access, PcLoginScreen.DONE_S - 0.2)
    assert_bool(game.terminal.is_open()).is_false()
    assert_object(game.terminal.panel_rect().position).is_equal(ShopTerminal.PANEL_POS)  # classic panel again
    _advance(access, 0.3)
    # D-092: the desktop, not the shop, follows the login.
    var desktop: PcDesktop = access.desktop
    assert_int(access.state).is_equal(PcAccessSequence.State.PANEL)
    assert_bool(get_tree().paused).is_true()
    assert_bool(desktop.visible).is_true()
    assert_bool(desktop.can_process()).is_true()
    assert_bool(game.terminal.is_open()).is_false()
    assert_bool(desktop.has_wallpaper()).is_true()
    var whole_screen := access.laptop_screen_rect(0.0).grow(1.0)
    for index in range(PcDesktop.OPTIONS.size()):
        assert_bool(whole_screen.encloses(desktop.icon_rect(index))).is_true()
    assert_bool(whole_screen.encloses(desktop.shutdown_button_rect())).is_true()
    # One click selects an icon, a double click opens its page in the browser window.
    var icon := desktop.icon_rect(1).get_center()
    assert_bool(desktop.handle_click(icon, false)).is_true()
    assert_int(desktop.selected).is_equal(1)
    assert_bool(game.terminal.is_open()).is_false()
    assert_bool(desktop.handle_click(icon, true)).is_true()
    assert_bool(game.terminal.is_open()).is_true()
    assert_str(desktop.window_tab).is_equal("WEAPONS")
    assert_int(game.terminal.tabs().size()).is_equal(1)  # one option per window
    assert_str(game.terminal.tabs()[0]).is_equal("WEAPONS")
    assert_bool(desktop.handle_click(desktop.content_rect().get_center(), false)).is_false()  # the page's click
    # The page sits inside the window, inside the laptop screen; the close-up holds still (no sway).
    assert_bool(desktop.content_rect().grow(1.0).encloses(game.terminal.panel_rect())).override_failure_message(
            "%s outside %s" % [game.terminal.panel_rect(), desktop.content_rect()]).is_true()
    assert_bool(whole_screen.encloses(desktop.window_rect())).is_true()
    var held: Transform3D = access.camera.global_transform
    _advance(access, 1.0)
    assert_bool(access.camera.global_transform.is_equal_approx(held)).is_true()
    # ESC closes the window only: back on the desktop, still at the PC. Another icon opens another page.
    game.terminal.close_window()
    assert_bool(game.terminal.is_open()).is_false()
    assert_str(desktop.window_tab).is_equal("")
    assert_int(access.state).is_equal(PcAccessSequence.State.PANEL)
    assert_bool(access.open_option("CONTRACTS")).is_true()
    assert_str(game.terminal.tabs()[0]).is_equal("CONTRACTS")
    assert_bool(desktop.handle_click(desktop.close_button_rect().get_center(), false)).is_true()  # window X
    assert_bool(game.terminal.is_open()).is_false()
    assert_int(access.state).is_equal(PcAccessSequence.State.PANEL)
    # SHUT DOWN glides back and restores the FPS.
    assert_bool(desktop.handle_click(desktop.shutdown_button_rect().get_center(), false)).is_true()
    assert_bool(desktop.visible).is_false()
    assert_int(access.state).is_equal(PcAccessSequence.State.RETURN)
    assert_bool(player.input_enabled).is_false()
    _advance(access, PcAccessSequence.RETURN_S + 0.1)
    assert_bool(access.busy()).is_false()
    assert_bool(get_tree().paused).is_false()
    assert_object(get_viewport().get_camera_3d()).is_same(player.camera)
    assert_bool(player.camera.visible).is_true()
    assert_bool(player.input_enabled).is_true()
    assert_bool(game.health_bar.visible).is_true()
    assert_bool(game.crosshair.visible).is_true()
    # The glide ends exactly on the player's view (the body may have settled on the floor meanwhile).
    assert_float(access.camera.global_position.distance_to(player.camera.global_position)).is_less(0.001)
    assert_float(player.camera.global_position.distance_to(view_before.origin)).is_less(0.5)
    assert_object(hideout.workstation.laptop_material.albedo_texture).is_same(feed)
    assert_bool(game.terminal.is_open()).is_false()
    assert_object(game.terminal.panel_rect().position).is_equal(ShopTerminal.PANEL_POS)  # classic panel again

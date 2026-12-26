extends GdUnitTestSuite
## B5 · H16 · Safehouse in the real F5 game: reachable through the arena west door, out of the turret's
## range, PC terminal opened only by F at close range (walls block it, E keeps healing), mouse shown while
## open and the FPS restored on ESC, mouse + keyboard purchases through the B4 transactions, contract
## board without a contract, and a restart issued from inside respawning at the safehouse entrance.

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
    save_dir = Fixture.new_dir("hideout")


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
    game.hideout.pc_intro_enabled = false  # D-072: these tests exercise the shop, not the access animation
    await _frames(5)
    return game


## Places the player at `from` (feet height + 1) looking at `target`.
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


func _at_pc(game: Node) -> void:
    var pc: Vector3 = game.hideout.pc.global_position
    await _stand_facing(game, pc + Vector3(0, -0.15, 1.7), pc)


func test_safehouse_is_built_beside_the_arena_and_out_of_turret_range() -> void:
    var game = await _game()
    var hideout: Hideout = game.hideout
    assert_object(hideout).is_not_null()
    for station in [hideout.pc, hideout.arsenal_wall, hideout.showcase, hideout.bench]:
        assert_bool(station.is_in_group(&"interactable")).is_true()
        assert_bool(hideout.contains(station.global_position)).override_failure_message(station.name).is_true()
        assert_float(station.global_position.distance_to(Vector3(15, 0.6, 15))).is_greater(22.0)
    assert_bool(hideout.contains(Hideout.ENTRY_SPAWN)).is_true()
    assert_bool(hideout.contains(Vector3(0, 1, 10))).is_false()  # F5 still starts in the arena
    assert_int(hideout.wall_labels.size()).is_equal(WeaponSlots.CATALOG_ORDER.size())  # D-106: 11
    # nothing of the safehouse joins the AI navigation of the sector
    for node in hideout.find_children("*", "StaticBody3D", true, false):
        assert_bool(node.is_in_group(InfiltrationSector.NAV_GROUP)).is_false()


func test_walking_west_through_the_arena_door_enters_the_safehouse() -> void:
    var game = await _game()
    var player: PlayerController = game.player
    player.global_position = Vector3(-17, 1.0, -8)
    player.rotation = Vector3(0, PI * 0.5, 0)  # facing west
    await _frames(3)
    Input.action_press(InputActions.MOVE_FORWARD)
    for i in range(150):
        await get_tree().physics_frame
        if game.hideout.contains(player.global_position):
            break
    Input.action_release(InputActions.MOVE_FORWARD)
    assert_bool(game.hideout.contains(player.global_position)).is_true()
    assert_float(player.global_position.y).is_greater(0.5)  # walked on the floor, did not fall


func test_west_wall_still_blocks_outside_the_door() -> void:
    var game = await _game()
    var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
    var through_door := PhysicsRayQueryParameters3D.create(Vector3(-18, 1.2, -8), Vector3(-23, 1.2, -8), PhysicsLayers.WORLD)
    assert_dict(space.intersect_ray(through_door)).is_empty()
    var through_wall := PhysicsRayQueryParameters3D.create(Vector3(-18, 1.2, -3), Vector3(-23, 1.2, -3), PhysicsLayers.WORLD)
    assert_dict(space.intersect_ray(through_wall)).is_not_empty()


func test_player_inside_takes_no_turret_fire() -> void:
    var game = await _game()
    game.player.global_position = Hideout.ENTRY_SPAWN
    await _frames(200)  # > 3 turret intervals
    assert_float(game.player.health.health).is_equal(100.0)


func test_pc_opens_with_f_only_at_close_range_and_shows_its_prompt() -> void:
    var game = await _game()
    await _at_pc(game)
    assert_object(game.player.focused_interactable).is_same(game.hideout.pc)
    await get_tree().process_frame
    assert_str(game.hud_prompt.text).contains("PC")
    # E heals, never interacts
    game.player.health.auto_process = false
    game.player.take_damage(40)
    game.player.energy.set_energy(50)
    Input.parse_input_event(World.key_event(KEY_E, true))
    Input.flush_buffered_events()
    await _frames(10)
    Input.parse_input_event(World.key_event(KEY_E, false))
    Input.flush_buffered_events()
    await _frames(1)
    assert_bool(game.terminal.is_open()).is_false()
    assert_float(game.player.energy.energy).is_less(50.0)
    await _press(KEY_F)
    assert_bool(game.terminal.is_open()).is_true()
    assert_str(game.terminal.title_text()).contains("PC")
    await _press(KEY_ESCAPE)
    assert_bool(game.terminal.is_open()).is_false()
    # too far away: nothing opens, nothing can be bought
    var pc: Vector3 = game.hideout.pc.global_position
    await _stand_facing(game, pc + Vector3(0, -0.15, 4.5), pc)
    assert_bool(game.player.try_interact()).is_false()
    assert_bool(game.terminal.is_open()).is_false()


func test_a_wall_between_player_and_pc_blocks_the_interaction() -> void:
    var game = await _game()
    var pc: Vector3 = game.hideout.pc.global_position
    var blocker: StaticBody3D = game.hideout.solid(Vector3(0, 1.2, -6.9), Vector3(2.0, 2.4, 0.2), StandardMaterial3D.new())
    await _at_pc(game)
    assert_object(game.player.focused_interactable).is_null()
    assert_bool(game.player.try_interact()).is_false()
    assert_bool(game.terminal.is_open()).is_false()
    blocker.free()
    await _stand_facing(game, pc + Vector3(0, -0.15, 1.7), pc)
    assert_bool(game.player.try_interact()).is_true()


func test_only_the_central_monitor_opens_the_shop_and_session_clears_on_exit() -> void:
    var game = await _game()
    for x in [-1.04, 1.04]:
        for y in [1.25, 1.95]:
            var target := Hideout.ORIGIN + Vector3(x, y, -8.1)
            await _stand_facing(game, Hideout.ORIGIN + Vector3(x, 1.0, -6.3), target)
            assert_bool(game.player.try_interact()).is_false()
            assert_bool(game.terminal.is_open()).is_false()
    await _at_pc(game)
    assert_bool(game.player.try_interact()).is_true()
    assert_bool(game.hideout.workstation.displays[0].session_active).is_true()
    game.terminal.close()
    assert_bool(game.hideout.workstation.displays[0].session_active).is_false()
    assert_bool(game.player.input_enabled).is_true()


func test_terminal_frees_the_mouse_blocks_the_world_and_restores_the_fps() -> void:
    var game = await _game()
    var player: PlayerController = game.player
    player.capture_mouse_on_ready = true  # behave like the real game for the mouse bookkeeping
    await _at_pc(game)
    var ammo: int = player.weapon.attack_machine.ammo
    assert_bool(player.try_interact()).is_true()
    assert_int(game.terminal.requested_mouse_mode).is_equal(Input.MOUSE_MODE_VISIBLE)
    assert_bool(player.input_enabled).is_false()
    var yaw := player.rotation.y
    var motion := InputEventMouseMotion.new()
    motion.relative = Vector2(300, 0)
    Input.parse_input_event(motion)
    var click := InputEventMouseButton.new()
    click.button_index = MOUSE_BUTTON_LEFT
    click.pressed = true
    click.position = Vector2(5, 5)
    Input.parse_input_event(click)
    Input.flush_buffered_events()
    await _frames(5)
    assert_float(player.rotation.y).is_equal(yaw)  # no camera look behind the panel
    assert_int(player.weapon.attack_machine.ammo).is_equal(ammo)  # no shot
    assert_bool(game.terminal.is_open()).is_true()
    await _press(KEY_ESCAPE)
    assert_bool(game.terminal.is_open()).is_false()
    assert_bool(player.input_enabled).is_true()
    assert_int(game.terminal.requested_mouse_mode).is_equal(Input.MOUSE_MODE_CAPTURED)
    player.capture_mouse_on_ready = false
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func test_mouse_click_selects_then_confirms_a_purchase_through_the_b4_transaction() -> void:
    var game = await _game()
    var terminal: ShopTerminal = game.terminal
    assert_bool(game.hideout.pc.action.call(game.player)).is_true()
    await get_tree().process_frame  # containers lay out the tab labels on the next frame
    terminal.handle_click(terminal.tab_center(1))
    assert_str(terminal.tabs()[terminal.tab]).is_equal("WEAPONS")
    var rifle := -1
    for index in range(terminal.rows.size()):
        if terminal.rows[index].text.contains("SUPPRESSED RIFLE"):
            rifle = index
    assert_int(rifle).is_greater_equal(0)
    terminal.cursor = 0
    terminal.handle_click(terminal.row_center(rifle))
    assert_int(terminal.cursor).is_equal(rifle)
    assert_int(game.game_state.credits()).is_equal(2000)  # first click only selects
    terminal.handle_click(terminal.row_center(rifle))
    assert_int(game.game_state.credits()).is_equal(500)
    assert_str(game.game_state.weapon_shop_status("rifle_suppressed")).is_equal(SaveData.PENDING_DELIVERY)
    terminal.handle_click(terminal.row_center(rifle))  # no double charge
    assert_int(game.game_state.credits()).is_equal(500)
    terminal.close()
    assert_str(game.hideout.wall_labels[&"rifle_suppressed"].text).contains("PENDING")
    assert_array(game.player.weapon_slots.loadout).not_contains([&"rifle_suppressed"])


func test_wheel_scrolls_and_keyboard_still_works() -> void:
    var game = await _game()
    var terminal: ShopTerminal = game.terminal
    terminal.open(ShopTerminal.SHOP)
    var start := terminal.cursor
    var wheel := InputEventMouseButton.new()
    wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
    wheel.pressed = true
    Input.parse_input_event(wheel)
    Input.flush_buffered_events()
    await get_tree().process_frame
    assert_int(terminal.cursor).is_not_equal(start)
    await _press(KEY_UP)
    assert_int(terminal.cursor).is_equal(start)
    terminal.close()


## B6 · H19 replaces the B5 expectation "board without a contract": the board now offers the Yakuza
## contract at each difficulty and accepting it schedules the contract attempt (P-011: one weapon is enough).
func test_contract_board_offers_the_yakuza_contract_at_three_difficulties() -> void:
    var game = await _game()
    game.reload_hook = func(): pass
    var terminal: ShopTerminal = game.terminal
    terminal.open(ShopTerminal.SHOP)
    terminal.select_tab(terminal.tabs().find("CONTRACTS"))
    var listing := "\n".join(terminal.rows.map(func(row): return row.text))
    for text in ["YAKUZA", "EASY", "NORMAL", "HARD", "(3/3)", "P-011"]:
        assert_str(listing).contains(text)
    assert_int(game.game_state.credits()).is_equal(2000)
    terminal.confirm()  # first selectable row: EASY
    assert_bool(terminal.is_open()).is_false()
    assert_bool(Main.contract_session.get("active", false)).is_true()
    assert_str(game.game_state.data.difficulty).is_equal("easy")
    assert_int(game.game_state.credits()).is_equal(2000)  # accepting costs nothing
    assert_float(game.restart_left).is_greater(0.0)
    game.restart_left = -1.0
    Main.contract_session = {}


func test_arena_terminal_consoles_were_moved_to_the_safehouse() -> void:
    var game = await _game()
    for node in game.get_children():
        if node is ActionConsole:
            assert_str(node.prompt).not_contains("COMPRAS")
            assert_str(node.prompt).not_contains("USB")
    # H17: no USB shortcut any more; an empty workbench opens nothing
    assert_bool(game.hideout.bench.action.call(game.player)).is_false()
    assert_bool(game.terminal.is_open()).is_false()


func test_restart_requested_inside_respawns_at_the_safehouse_entrance() -> void:
    var game = await _game()
    game.player.global_position = Hideout.ENTRY_SPAWN
    await _frames(2)
    assert_bool(game.hideout.contains(game.player.global_position)).is_true()
    Main.respawn_in_hideout = true  # what restart_attempt() records before reloading the scene
    var next = await _game()
    assert_bool(next.hideout.contains(next.player.global_position)).is_true()
    assert_bool(Main.respawn_in_hideout).is_false()  # consumed once
    var normal = await _game()
    assert_bool(normal.hideout.contains(normal.player.global_position)).is_false()


## D-084 · A candle stands on the front-right corner of the desk top, clear of the laptop and the
## Radar CRT, with its flame animation looping and a small warm light that flickers but never goes dark.
func test_candle_stands_on_the_front_right_corner_of_the_desk() -> void:
    var game = await _game()
    var workstation: HideoutWorkstation = game.hideout.workstation
    assert_object(workstation.candle_node).is_not_null()
    var candle := workstation.skinned_bounds(workstation.candle_node)
    assert_float(candle.position.y).is_equal_approx(HideoutWorkstation.DESK_TOP, 0.005)
    assert_float(candle.size.y).is_equal_approx(HideoutWorkstation.CANDLE_HEIGHT, 0.005)
    var desk := workstation._local_bounds(workstation.get_child(0))
    assert_bool(candle.position.x > 0.9 and candle.end.x < desk.end.x).is_true()
    assert_bool(candle.position.z > 0.0 and candle.end.z < desk.end.z).is_true()
    for label in ["Central", "Radar"]:
        assert_bool(candle.intersects(workstation._local_bounds(workstation.get_node(label)))).is_false()
    # D-085 · a smaller candle beside it, also on the desk top, touching neither the big one nor the screens.
    assert_object(workstation.small_candle_node).is_not_null()
    var small := workstation.skinned_bounds(workstation.small_candle_node)
    assert_float(small.position.y).is_equal_approx(HideoutWorkstation.DESK_TOP, 0.005)
    assert_float(small.size.y).is_equal_approx(HideoutWorkstation.SMALL_CANDLE_HEIGHT, 0.005)
    assert_float(small.size.y).is_less(candle.size.y)
    assert_bool(small.end.x < desk.end.x and small.end.z < desk.end.z and small.position.x > 0.9).is_true()
    assert_bool(small.intersects(candle)).is_false()
    assert_float(Vector2(small.get_center().x - candle.get_center().x, small.get_center().z - candle.get_center().z).length()).is_less(0.2)
    for label in ["Central", "Radar"]:
        assert_bool(small.intersects(workstation._local_bounds(workstation.get_node(label)))).is_false()
    # D-086 · melted wax puddle around the small candle's base, flat on the desk, with the candle's texture.
    var puddle: MeshInstance3D = workstation.wax_puddle
    assert_object(puddle).is_not_null()
    var wax := (workstation.global_transform.affine_inverse() * puddle.global_transform) * puddle.get_aabb()
    assert_float(wax.position.y).is_between(HideoutWorkstation.DESK_TOP, HideoutWorkstation.DESK_TOP + 0.002)
    assert_float(wax.size.y).is_less(0.006)
    assert_bool(wax.position.x < small.position.x and wax.end.x > small.end.x).is_true()
    assert_bool(wax.position.z < small.position.z and wax.end.z > small.end.z).is_true()
    assert_bool(wax.end.z < desk.end.z).is_true()
    assert_bool(wax.intersects(candle)).is_false()
    var candle_mesh: MeshInstance3D = workstation.small_candle_node.find_children("*", "MeshInstance3D", true, false)[0]
    var source := candle_mesh.mesh.surface_get_material(0) as BaseMaterial3D
    assert_object((puddle.material_override as BaseMaterial3D).albedo_texture).is_same(source.albedo_texture)
    var normals: PackedVector3Array = puddle.mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
    assert_float(normals[0].y).is_greater(0.5)  # faces up (Godot front faces wind clockwise)
    for node in [workstation.candle_node, workstation.small_candle_node]:
        var players: Array = node.find_children("*", "AnimationPlayer", true, false)
        assert_int(players.size()).is_equal(1)
        assert_str(String(players[0].current_animation)).is_equal("idle")
        assert_bool(players[0].is_playing()).is_true()
        assert_int(players[0].get_animation("idle").loop_mode).is_equal(Animation.LOOP_LINEAR)
    var energies := {}
    for i in range(20):
        workstation._process(0.05)
        energies[snappedf(workstation.candle_light.light_energy, 0.001)] = true
        assert_float(workstation.candle_light.light_energy).is_greater(0.0)
    assert_int(energies.size()).is_greater(3)

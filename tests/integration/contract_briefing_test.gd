extends GdUnitTestSuite
## D-087 · Part 2 · Contract intro in the real F5 game: a fixed-camera briefing in a dark office before
## floor 1. One light only (the lamp over the desk) and the client's face kept out of it; the player,
## every floor and the contract clock wait while it plays; F/click advance the text, SPACE skips; at the
## end the player stands on floor 1 exactly as without the intro. It plays on every attempt and the pause
## menu still works over it.

const World = preload("res://tests/support/test_world.gd")
const Fixture = preload("res://tests/support/save_fixture.gd")
const Main = preload("res://scripts/main.gd")

var save_dir := ""
var nodes: Array[Node] = []


func before_test() -> void:
    World.release_all()
    WorldClock.reset()
    Main.respawn_in_hideout = false
    Main.briefing_enabled = true
    Main.contract_session = {}
    save_dir = Fixture.new_dir("briefing")


func after_test() -> void:
    World.release_all()
    get_tree().paused = false
    Main.respawn_in_hideout = false
    Main.briefing_enabled = true
    Main.contract_session = {}
    for node in nodes:
        if is_instance_valid(node):
            node.free()
    nodes.clear()
    Fixture.cleanup(save_dir)


func _frames(count: int) -> void:
    for i in range(count):
        await get_tree().process_frame


func _game(level: int = 1) -> Node:
    Main.contract_session = {"active": true, "level": level}
    var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
    var game := scene.instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    game.reload_hook = func(): pass
    add_child(game)
    nodes.append(game)
    await _frames(5)
    return game


func _key(code: Key) -> void:
    Input.parse_input_event(World.key_event(code, true))
    Input.parse_input_event(World.key_event(code, false))
    Input.flush_buffered_events()
    await get_tree().process_frame


## Waits for the closing fade (BriefingDialog.FADE_S) and the hand-over to floor 1.
func _until_finished(game: Node) -> void:
    for i in range(240):
        if game.briefing == null:
            return
        await get_tree().process_frame


func _assert_on_floor_1(game: Node) -> void:
    var contract: YakuzaContract = game.contract
    var player: PlayerController = game.player
    assert_object(game.briefing).is_null()
    assert_bool(contract.floors[0].visible).is_true()
    assert_int(contract.floors[0].process_mode).is_equal(Node.PROCESS_MODE_INHERIT)
    assert_bool(player.input_enabled).is_true()
    assert_int(player.process_mode).is_equal(Node.PROCESS_MODE_INHERIT)
    assert_object(get_viewport().get_camera_3d()).is_same(player.camera)
    var spawn := contract.current_floor().spawn_position()  # horizontally exact; it may have settled onto the floor
    assert_float(Vector2(player.global_position.x - spawn.x, player.global_position.z - spawn.z).length()).is_less(0.05)
    assert_float(absf(player.global_position.y - spawn.y)).is_less(0.3)
    assert_bool(game.hud_prompt.is_visible_in_tree()).is_true()


func test_intro_plays_before_floor_1_with_one_light_and_no_face() -> void:
    var game = await _game()
    var briefing: ContractBriefing = game.briefing
    assert_object(briefing).is_not_null()
    assert_bool(briefing.active).is_true()
    assert_object(get_viewport().get_camera_3d()).is_same(briefing.camera)
    # The camera really is in the office, looking at the client (not at some point of the arena).
    assert_float(briefing.to_local(briefing.camera.global_position).distance_to(ContractBriefing.CAMERA_AT)).is_less(0.01)
    assert_bool(briefing.camera.is_position_in_frustum(briefing.to_global(ContractBriefing.HEAD))).is_true()
    assert_bool(briefing.camera.is_position_in_frustum(briefing.to_global(ContractBriefing.LAMP))).is_true()
    # A single light in the room, and the camera's own environment keeps the rest dark.
    assert_int(briefing.find_children("*", "Light3D", true, false).size()).is_equal(1)
    var suns: Array = game.find_children("*", "DirectionalLight3D", true, false)
    assert_bool(suns.is_empty()).is_false()
    for sun in suns:  # the world's sun would cross the office ceiling
        assert_bool(sun.visible).is_false()
    assert_float(briefing.camera.environment.ambient_light_color.get_luminance()).is_less(0.12)
    # Body seen, face never: hands and lower torso inside the cone, head outside it.
    assert_bool(briefing.lit_by_lamp(briefing.HEAD)).is_false()
    for hand in ["HandLeft", "HandRight"]:
        assert_bool(briefing.lit_by_lamp(briefing.figure.get_node(hand).position)).is_true()
    assert_bool(briefing.lit_by_lamp(Vector3(0, 0.95, -0.62))).is_true()
    # Everything else waits: player, floors, HUD and the contract clock.
    var player: PlayerController = game.player
    assert_bool(player.input_enabled).is_false()
    assert_int(player.process_mode).is_equal(Node.PROCESS_MODE_DISABLED)
    for floor_node in game.contract.floors:
        assert_bool(floor_node.visible).is_false()
        assert_int(floor_node.process_mode).is_equal(Node.PROCESS_MODE_DISABLED)
    assert_bool(game.hud_prompt.is_visible_in_tree()).is_false()
    assert_bool(game.crosshair.visible).is_false()
    var clock: float = game.contract.run.elapsed_s()
    await _frames(30)
    assert_float(game.contract.run.elapsed_s()).is_equal_approx(clock, 0.02)
    # F first completes the line being typed, then moves to the next one, until the last.
    var dialog: BriefingDialog = briefing.dialog
    assert_int(dialog.index).is_equal(0)
    assert_str(dialog.text_label.text).is_equal(ContractBriefing.LINES[0])
    await _key(KEY_ESCAPE)  # the pause menu still opens over the intro…
    assert_bool(game.pause_menu.is_open()).is_true()
    await _key(KEY_ESCAPE)
    assert_bool(game.pause_menu.is_open()).is_false()
    assert_float(game.contract.run.elapsed_s()).is_equal_approx(clock, 0.02)  # …without starting the clock
    assert_bool(dialog.is_line_complete()).is_false()
    await _key(KEY_F)
    assert_bool(dialog.is_line_complete()).is_true()
    assert_int(dialog.index).is_equal(0)
    for i in range(1, ContractBriefing.LINES.size()):
        await _key(KEY_F)
        assert_int(dialog.index).is_equal(i)
        dialog.advance()  # complete it
    await _key(KEY_F)  # past the last line
    await _until_finished(game)
    _assert_on_floor_1(game)
    assert_bool(game.crosshair.visible).is_true()
    for sun in suns:
        assert_bool(sun.visible).is_true()


func test_space_skips_the_whole_intro() -> void:
    var game = await _game()
    var skipped: Array = []
    game.briefing.finished.connect(func(was_skipped: bool): skipped.append(was_skipped))
    await _key(KEY_SPACE)
    await _until_finished(game)
    assert_array(skipped).is_equal([true])
    _assert_on_floor_1(game)


func test_without_the_intro_the_attempt_starts_on_floor_1_directly() -> void:
    Main.briefing_enabled = false
    var game = await _game()
    _assert_on_floor_1(game)


## D-088 · The intro and the Yakuza tower are furnished with the OFFICE pack (A-006): the client's desk
## top matches DESK_TOP (the hands rest on it), the chair stays behind him and out of the lamp's light on
## the face, and on the floors the big pieces carry a collider of their footprint (cover and navigation).
func test_office_pack_furnishes_the_intro_and_the_tower() -> void:
    var game: Node = await _game()
    var briefing: ContractBriefing = game.briefing
    assert_object(briefing.desk).is_not_null()
    assert_object(briefing.chair).is_not_null()
    assert_str(briefing.desk.get_meta("model")).is_equal(ContractBriefing.DESK_MODEL)
    assert_float(OfficeProps.footprint(briefing.desk).y).is_equal_approx(ContractBriefing.DESK_TOP, 0.01)
    assert_float(briefing.chair.position.z).is_less(briefing.HEAD.z)
    assert_int(briefing.find_children("*", "Light3D", true, false).size()).is_equal(1)
    var contract: YakuzaContract = game.contract
    var tower: Node = await _game(ContractRun.LEVEL_COUNT)  # D-107: the tower is level 5
    var tower_contract: YakuzaContract = tower.contract
    for index in [1, ContractRun.OFFICE_FIRST_FLOOR, ContractRun.BOSS_FLOOR]:
        var floor_node := contract.floor_node(index) if index == 1 else tower_contract.floor_node(index)
        var pieces := 0
        for child in floor_node.get_children():
            if child.has_meta("model"):
                pieces += 1
                var body := floor_node.get_node_or_null(NodePath(String(child.name) + "Body")) as StaticBody3D
                if body != null:
                    assert_bool(body.is_in_group(InfiltrationSector.NAV_GROUP)).is_true()
                    assert_int(body.collision_layer).is_equal(PhysicsLayers.WORLD)
        assert_int(pieces).is_greater(10)
    for model in ["conference_desk", "office_chair_fancy", "couch_red", "book_case_with_back"]:
        var found := false
        for child in tower_contract.floor_node(ContractRun.BOSS_FLOOR).get_children():
            found = found or (child.has_meta("model") and child.get_meta("model") == model)
        assert_bool(found).override_failure_message("boss floor lacks " + model).is_true()

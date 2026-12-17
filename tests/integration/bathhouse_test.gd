extends GdUnitTestSuite
## D-090 · Floor 1 of the contract is the Kuroda bathhouse (Bathhouse), laid out like a sento: lobby with
## the receptionist, men's and women's changing rooms with lockers, steam baths with pools, bathers and
## the Mount Fuji mural, and the service elevator up at the back. The steam shortens the guards' sight;
## the arrival is out of every guard's view; both sides lead to the elevator on the baked navigation.

const World = preload("res://tests/support/test_world.gd")
const Fixture = preload("res://tests/support/save_fixture.gd")
const Main = preload("res://scripts/main.gd")

var save_dir := ""
var nodes: Array[Node] = []


func before_test() -> void:
    World.release_all()
    WorldClock.reset()
    Main.respawn_in_hideout = false
    Main.briefing_enabled = false
    Main.contract_session = {}
    save_dir = Fixture.new_dir("bathhouse")


func after_test() -> void:
    World.release_all()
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
        await get_tree().physics_frame


func _game() -> Node:
    Main.contract_session = {"active": true}
    var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
    var game := scene.instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    game.reload_hook = func(): pass
    add_child(game)
    nodes.append(game)
    await _frames(5)
    return game


func _named(root: Node, prefix: String) -> Array[Node]:
    var found: Array[Node] = []
    for child in root.get_children():
        if String(child.name).begins_with(prefix):
            found.append(child)
    return found


func test_the_bathhouse_is_laid_out_like_a_sento() -> void:
    var game = await _game()
    var bath: ContractFloor = game.contract.floors[0]
    assert_str(bath.title).contains("BATHHOUSE")
    assert_int(game.contract.run.floor).is_equal(ContractRun.GHOST_FLOOR)
    # reception: the receptionist stands behind the counter, between it and the back wall
    var receptionist := bath.get_node_or_null("Receptionist") as Node3D
    var counter := bath.get_node_or_null("ReceptionCounter") as Node3D
    assert_object(receptionist).is_not_null()
    assert_object(counter).is_not_null()
    assert_float(receptionist.position.z).is_less(counter.position.z)
    assert_float(receptionist.position.z).is_greater(Bathhouse.LOBBY_Z)
    # changing rooms: two rows of lockers per side
    var lockers := _named(bath, "Lockers")
    assert_int(lockers.size()).is_equal(4)
    for row: Node3D in lockers:
        assert_float(row.position.z).is_between(Bathhouse.BATH_Z, Bathhouse.LOBBY_Z)
    # baths: pools with water and steam, bathers soaking, the mural, a steam zone per hall
    var pools := 0
    for name_part in ["Pool", "HotBath", "ColdPlunge"]:
        for pool: Node3D in _named(bath, name_part):
            if pool is StaticBody3D:
                pools += 1
                assert_float(pool.position.z).is_less(Bathhouse.BATH_Z)
    assert_int(pools).is_equal(4)
    assert_int(_named(bath, "Bather").size()).is_greater_equal(5)
    assert_int(_named(bath, "FujiMural").size()).is_equal(2)
    assert_int(bath.find_children("*", "CPUParticles3D", false, false).size()).is_equal(4)  # steam over each pool
    var zones: Array = bath.find_children("*", "SteamZone", false, false)
    assert_int(zones.size()).is_equal(2)
    assert_object(bath.get_node_or_null("Sauna")).is_not_null()
    # the service elevator stands at the back, beyond the baths
    assert_float(bath.elevator.position.z).is_less(Bathhouse.PARTITION_END_Z)
    var signs := []
    for label: Label3D in bath.find_children("*", "Label3D", false, false):
        signs.append(label.text)
    for text in ["RECEPTION", "MEN", "WOMEN", "BATH", "SAUNA"]:
        assert_bool(signs.has(text)).override_failure_message("missing sign " + text).is_true()


func test_nobody_sees_the_player_on_arrival() -> void:
    var game = await _game()
    var bath: ContractFloor = game.contract.floors[0]
    await _frames(240)
    for enemy in bath.enemies:
        assert_int(enemy.state()).override_failure_message("%s saw the arrival" % enemy.name) \
                .is_equal(EnemyBrain.State.PATROL)
    assert_bool(game.contract.run.floor_1_detected).is_false()
    assert_bool(bath.network.general_alarm).is_false()


func test_steam_shortens_the_guards_sight() -> void:
    var game = await _game()
    var bath: ContractFloor = game.contract.floors[0]
    var tree := get_tree()
    var in_bath := bath.to_world(Vector3(-11.0, 1.0, -5.0))
    var lobby := bath.to_world(Vector3(-11.0, 1.0, 12.0))
    assert_float(SteamZone.vision_factor_between(tree, lobby, lobby + Vector3(1, 0, 0))).is_equal(1.0)
    assert_float(SteamZone.vision_factor_between(tree, lobby, in_bath)).is_equal(SteamZone.DEFAULT_FACTOR)
    assert_float(SteamZone.vision_factor_between(tree, in_bath, lobby)).is_equal(SteamZone.DEFAULT_FACTOR)
    # a real bath guard with the player in the steam: shorter sight on its perception tick
    var guard: Enemy = null
    for enemy in bath.enemies:
        if SteamZone.vision_factor_between(tree, enemy.eye_position(), enemy.eye_position()) < 1.0:
            guard = enemy
            break
    assert_object(guard).is_not_null()
    game.player.global_position = in_bath
    await _frames(10)
    assert_float(guard.sight_range).is_equal_approx(guard.archetype.vision_range_m * SteamZone.DEFAULT_FACTOR, 0.01)
    # hidden floors do not steam: the same points on the tower floors are clear
    game.contract.use_elevator(1)
    assert_float(SteamZone.vision_factor_between(tree, lobby, in_bath)).is_equal(1.0)


func test_both_sides_lead_to_the_service_elevator() -> void:
    var game = await _game()
    var bath: ContractFloor = game.contract.floors[0]
    await _frames(10)
    var map: RID = game.get_world_3d().navigation_map
    var start := bath.spawn_position() + Vector3(0, -1.0, 0)
    var goal := bath.to_world(Vector3(0, 0, -12.2))
    for via in [Vector3(-10.0, 0, 3.0), Vector3(10.0, 0, 3.0)]:
        var middle := bath.to_world(via)
        var first := NavigationServer3D.map_get_path(map, start, middle, true)
        var second := NavigationServer3D.map_get_path(map, middle, goal, true)
        assert_int(first.size()).is_greater(1)
        assert_int(second.size()).is_greater(1)
        assert_float(Vector2(first[-1].x - middle.x, first[-1].z - middle.z).length()).override_failure_message(
                "cannot reach %s" % via).is_less(0.8)
        assert_float(Vector2(second[-1].x - goal.x, second[-1].z - goal.z).length()).override_failure_message(
                "no way to the elevator from %s" % via).is_less(0.8)

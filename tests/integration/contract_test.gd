extends GdUnitTestSuite
## B6 · H19 · Yakuza contract in the real F5 game: session started from the safehouse PC, closed floors
## with their own security, elevators only up (P-013, D-055) setting energy 150 without touching HP
## (SB-27 on the real elevator), death restarting on floor 1, abandon back to the safehouse, D-003 general
## alarm carried to later floors of the same building, and the three difficulties. D-090: floor 1 is the
## bathhouse, the tower follows; floors are named by their ContractRun role constants.

const World = preload("res://tests/support/test_world.gd")
const Fixture = preload("res://tests/support/save_fixture.gd")
const Main = preload("res://scripts/main.gd")

var save_dir := ""
var nodes: Array[Node] = []
var reloads := 0


func before_test() -> void:
    World.release_all()
    WorldClock.reset()
    Main.respawn_in_hideout = false
    Main.briefing_enabled = false  # D-087: these suites start on floor 1, without the intro
    Main.contract_session = {}
    reloads = 0
    save_dir = Fixture.new_dir("contract")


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


func _game(in_contract: bool = true) -> Node:
    Main.contract_session = {"active": true} if in_contract else {}
    var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
    var game := scene.instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    game.reload_hook = func(): reloads += 1
    add_child(game)
    nodes.append(game)
    await _frames(5)
    return game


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


func test_contract_attempt_builds_closed_floors_and_starts_in_the_bathhouse() -> void:
    var game = await _game()
    var contract: YakuzaContract = game.contract
    assert_object(contract).is_not_null()
    assert_int(contract.floors.size()).is_equal(ContractRun.FLOOR_COUNT)
    assert_int(contract.run.floor).is_equal(1)
    assert_bool(contract.floors[0].contains(game.player.global_position)).is_true()
    assert_float(game.player.global_position.distance_to(contract.floors[0].spawn_position())).is_less(0.6)
    assert_bool(contract.floors[0].visible).is_true()
    for i in range(1, ContractRun.FLOOR_COUNT):
        assert_bool(contract.floors[i].visible).is_false()
        assert_int(contract.floors[i].process_mode).is_equal(Node.PROCESS_MODE_DISABLED)
    # bathhouse, offices, servers (combat), anteroom (boss)
    var guards: Array[int] = [5, 4, 6, 2]
    for i in range(ContractRun.FLOOR_COUNT):
        assert_int(contract.floors[i].enemies.size()).override_failure_message("floor %d" % (i + 1)).is_equal(guards[i])
    assert_int(contract.floors[0].cameras.size()).is_equal(2)
    assert_int(contract.floors[0].panels.size()).is_equal(2)
    for i in range(ContractRun.FLOOR_COUNT - 1):
        assert_object(contract.floors[i].elevator).is_not_null()
    var top: ContractFloor = contract.floor_node(ContractRun.BOSS_FLOOR)
    assert_object(top.elevator).is_null()  # top floor: no way up, no way down
    # the HUD follows the contract floor and its network
    await get_tree().process_frame
    assert_str(game.hud_contract.text).contains("FLOOR 1/%d" % ContractRun.FLOOR_COUNT)
    assert_str(game.hud_contract.text).contains("BATHHOUSE")
    assert_object(game.active_network()).is_same(contract.floors[0].network)


func test_outside_a_contract_session_nothing_is_built() -> void:
    var game = await _game(false)
    assert_object(game.contract).is_null()
    assert_str(game.hud_contract.text).is_equal("")


func test_floors_are_closed_rooms() -> void:
    var game = await _game()
    var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
    for floor_node in game.contract.floors:
        # a frozen floor is out of the physics space until the player arrives: check each one active
        game.contract._activate(floor_node.index)
        await _frames(2)
        var spawn: Vector3 = floor_node.spawn_position() + Vector3(0, 0.3, 0)
        for dir in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
            var ray := PhysicsRayQueryParameters3D.create(spawn, spawn + dir * 60.0, PhysicsLayers.WORLD)
            assert_dict(space.intersect_ray(ray)).override_failure_message("%s %s" % [floor_node.name, dir]).is_not_empty()
        var down := PhysicsRayQueryParameters3D.create(spawn, spawn + Vector3.DOWN * 5.0, PhysicsLayers.WORLD)
        assert_dict(space.intersect_ray(down)).is_not_empty()


func test_floor_1_guards_patrol_on_the_baked_navigation() -> void:
    var game = await _game()
    var guards: Array[Enemy] = game.contract.floors[0].enemies
    var start: Array[Vector3] = []
    for enemy in guards:
        start.append(enemy.global_position)
    await _frames(180)
    var moved := 0
    for i in range(guards.size()):
        if guards[i].global_position.distance_to(start[i]) > 1.0:
            moved += 1
        assert_bool(guards[i].route_failed_flag).override_failure_message("guard %d route failed" % i).is_false()
    assert_int(moved).is_greater_equal(3)
    # frozen floors do not think
    for enemy in game.contract.floors[1].enemies:
        assert_int(enemy.state()).is_equal(EnemyBrain.State.PATROL)


## SB-27 on the real elevator: energy 0 / 99 / 110 / 150 → 150; HP 30 / 100 unchanged.
func test_sb27_real_elevator_sets_energy_150_and_keeps_health() -> void:
    for case in [[0.0, 30.0], [99.0, 100.0], [110.0, 30.0], [150.0, 100.0]]:
        var game = await _game()
        var player: PlayerController = game.player
        player.health.auto_process = false
        player.energy.set_energy(case[0])
        player.health.health = case[1]
        assert_bool(game.contract.use_elevator(1)).is_true()
        assert_float(player.energy.energy).is_equal(150.0)
        assert_float(player.health.health).is_equal(case[1])
        assert_int(game.contract.run.floor).is_equal(2)
        assert_bool(game.contract.floors[1].contains(player.global_position)).is_true()
        assert_bool(game.contract.floors[0].visible).is_false()
        assert_bool(game.contract.floors[1].visible).is_true()
        game.free()


func test_elevators_only_go_up_and_reach_the_boss_floor() -> void:
    var game = await _game()
    var contract: YakuzaContract = game.contract
    assert_bool(contract.use_elevator(2)).is_false()  # floor 2's elevator while on floor 1
    assert_bool(contract.use_elevator(1)).is_true()
    assert_bool(contract.use_elevator(1)).is_false()  # floor 1's elevator is behind: no way back (P-013)
    var expected: Array[int] = [1, 2]
    for from_floor in range(2, ContractRun.BOSS_FLOOR):
        assert_bool(contract.use_elevator(from_floor)).is_true()
        expected.append(from_floor + 1)
    assert_int(contract.run.floor).is_equal(ContractRun.BOSS_FLOOR)
    assert_bool(contract.use_elevator(ContractRun.BOSS_FLOOR)).is_false()
    assert_array(contract.run.floor_history).is_equal(expected)
    assert_bool(contract.floor_node(ContractRun.BOSS_FLOOR).contains(game.player.global_position)).is_true()
    assert_str(contract.run.objective_status(ContractRun.FLOOR_2_CLEARED)).is_equal("failed")  # guards alive


func test_f_on_the_elevator_panel_rides_and_e_never_does() -> void:
    var game = await _game()
    var panel: HideoutStation = game.contract.floors[0].elevator
    await _stand_facing(game, panel.global_position + Vector3(0, -0.3, 1.6), panel.global_position)
    assert_object(game.player.focused_interactable).is_same(panel)
    await get_tree().process_frame
    assert_str(game.hud_prompt.text).contains("ELEVATOR")
    Input.parse_input_event(World.key_event(KEY_E, true))
    Input.flush_buffered_events()
    await _frames(5)
    Input.parse_input_event(World.key_event(KEY_E, false))
    Input.flush_buffered_events()
    assert_int(game.contract.run.floor).is_equal(1)
    Input.parse_input_event(World.key_event(KEY_F, true))
    Input.flush_buffered_events()
    await _frames(2)
    Input.parse_input_event(World.key_event(KEY_F, false))
    Input.flush_buffered_events()
    assert_int(game.contract.run.floor).is_equal(2)
    assert_float(game.player.energy.energy).is_equal(150.0)


func test_death_fails_the_attempt_and_the_next_attempt_restarts_on_floor_1() -> void:
    var game = await _game()
    game.contract.use_elevator(1)
    game.player.take_damage(500)
    assert_int(game.contract.run.outcome).is_equal(ContractRun.Outcome.FAILED)
    assert_float(game.restart_left).is_greater(0.0)
    game.restart_left = 0.01
    await _frames(3)
    assert_int(reloads).is_equal(1)
    assert_bool(Main.contract_session.get("active", false)).is_true()  # the session survives the death
    assert_bool(Main.respawn_in_hideout).is_false()
    var retry = await _game()
    assert_int(retry.contract.run.floor).is_equal(1)
    assert_str(retry.contract.run.attempt_id).is_not_equal(game.contract.run.attempt_id)
    assert_bool(retry.contract.floors[0].contains(retry.player.global_position)).is_true()
    assert_float(retry.player.health.health).is_equal(100.0)
    assert_int(retry.game_state.credits()).is_equal(2000)  # nothing paid, nothing lost


func test_abandon_returns_to_the_safehouse_without_reward() -> void:
    var game = await _game()
    assert_bool(game.abandon_contract()).is_true()
    assert_int(game.contract.run.outcome).is_equal(ContractRun.Outcome.ABANDONED)
    assert_int(reloads).is_equal(1)
    assert_bool(Main.contract_session.is_empty()).is_true()
    assert_bool(Main.respawn_in_hideout).is_true()
    var back = await _game(false)
    assert_bool(back.hideout.contains(back.player.global_position)).is_true()
    assert_int(back.game_state.credits()).is_equal(2000)


func test_p011_start_needs_one_weapon_and_saves_the_chosen_difficulty() -> void:
    var game = await _game(false)
    assert_bool(game.game_state.set_loadout(["", "", ""]).ok).is_true()
    var refused: Dictionary = game.start_contract("hard")
    assert_bool(refused.ok).is_false()
    assert_str(refused.code).is_equal("NO_WEAPONS")
    assert_bool(Main.contract_session.is_empty()).is_true()
    assert_str(game.game_state.data.difficulty).is_equal("normal")
    assert_bool(game.game_state.set_loadout(["", "revolver_unused", ""]).ok).is_false()
    assert_bool(game.game_state.set_loadout(["", "katana", ""]).ok).is_true()
    var accepted: Dictionary = game.start_contract("hard")
    assert_bool(accepted.ok).is_true()
    assert_str(game.game_state.data.difficulty).is_equal("hard")
    assert_bool(Main.contract_session.get("active", false)).is_true()
    game.restart_left = -1.0
    var contract_game = await _game()
    assert_str(contract_game.contract.run.difficulty_id).is_equal("hard")
    assert_array(contract_game.player.weapon_slots.loadout).is_equal([&"", &"katana", &""])


func test_floor_1_detection_fails_the_ghost_objective() -> void:
    var game = await _game()
    var guard: Enemy = game.contract.floors[0].enemies[0]
    guard.brain.notify(game.player.global_position)
    guard.brain.tick(0.1, true, game.player.global_position, 2.0)
    for i in range(60):
        guard.brain.tick(0.1, true, game.player.global_position, 2.0)
    assert_int(guard.state()).is_equal(EnemyBrain.State.COMBAT)
    assert_bool(game.contract.run.floor_1_detected).is_true()
    assert_str(game.contract.run.objective_status(ContractRun.GHOST_FLOOR_1)).is_equal("failed")


## D-003 · a general alarm keeps the next floors of the same building on general alarm (stealth not
## recoverable). D-087 §6 · the tower is another building: it starts calm after a bathhouse alarm, but
## the no_general_alarm objective is lost for the whole contract.
func test_general_alarm_follows_the_player_to_the_next_floors() -> void:
    var game = await _game()
    var contract: YakuzaContract = game.contract
    contract.floors[0].network.raise_general_alarm(game.player.global_position)
    assert_bool(contract.run.general_alarm).is_true()
    contract.use_elevator(1)
    var offices: ContractFloor = contract.floor_node(ContractRun.OFFICE_FIRST_FLOOR)
    assert_bool(offices.network.general_alarm).is_false()  # new building, calm
    assert_str(contract.run.objective_status(ContractRun.NO_GENERAL_ALARM)).is_equal("failed")
    offices.network.raise_general_alarm(game.player.global_position)
    contract.use_elevator(ContractRun.OFFICE_FIRST_FLOOR)
    assert_bool(contract.current_network().general_alarm).is_true()  # same building: carried up
    await get_tree().process_frame
    await get_tree().process_frame
    assert_str(game.hud_stealth.text).contains("LOST")
    var clean = await _game()
    clean.contract.use_elevator(1)
    clean.contract.use_elevator(ContractRun.OFFICE_FIRST_FLOOR)
    assert_bool(clean.contract.current_network().general_alarm).is_false()  # retry = clean security


func test_three_difficulties_scale_the_contract_guards() -> void:
    var health := {}
    for difficulty in SaveData.DIFFICULTIES:
        var game = await _game()
        if game.game_state.data.difficulty != difficulty:
            game.game_state.set_difficulty(difficulty)
            game.free()
            game = await _game()
        assert_str(game.contract.run.difficulty_id).is_equal(difficulty)
        health[difficulty] = game.contract.floors[0].enemies[0].health.max_health
        game.free()
    assert_float(health.easy).is_less(health.normal)
    assert_float(health.normal).is_less(health.hard)

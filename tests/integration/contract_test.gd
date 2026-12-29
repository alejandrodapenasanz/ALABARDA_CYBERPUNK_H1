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


func _game(in_contract: bool = true, level: int = 1) -> Node:
    Main.contract_session = {"active": true, "level": level} if in_contract else {}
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
    # D-107 · only the floors of level 1 (the bathhouse) are built for this attempt
    var count: int = ContractRun.LEVEL_FLOORS[0]
    assert_int(contract.floors.size()).is_equal(count)
    assert_int(contract.run.level).is_equal(1)
    assert_int(contract.run.floor).is_equal(1)
    assert_bool(contract.floors[0].contains(game.player.global_position)).is_true()
    assert_float(game.player.global_position.distance_to(contract.floors[0].spawn_position())).is_less(0.6)
    assert_bool(contract.floors[0].visible).is_true()
    for i in range(1, count):
        assert_bool(contract.floors[i].visible).is_false()
        assert_int(contract.floors[i].process_mode).is_equal(Node.PROCESS_MODE_DISABLED)
    # sento, service floor, dojo (the five kneeling ninjas included; Kage comes with the set piece)
    var guards: Array[int] = [6, 10, 12]
    for i in range(count):
        assert_int(contract.floors[i].enemies.size()).override_failure_message("floor %d" % (i + 1)).is_equal(guards[i])
    assert_int(contract.floors[0].cameras.size()).is_equal(2)
    assert_int(contract.floors[0].panels.size()).is_equal(2)
    for i in range(count - 1):
        assert_object(contract.floors[i].elevator).is_not_null()
        assert_object(contract.floors[i].level_exit).is_null()
    var top: ContractFloor = contract.floors[count - 1]
    assert_object(top.elevator).is_null()  # last floor of the level: the exit, no elevator
    assert_object(top.level_exit).is_not_null()
    assert_object(contract.target).is_null()  # Kage only appears in the dojo set piece
    # the HUD follows the contract level, floor and network
    await get_tree().process_frame
    assert_str(game.hud_contract.text).contains("LEVEL 1/%d" % ContractRun.LEVEL_COUNT)
    assert_str(game.hud_contract.text).contains("FLOOR 1/%d" % count)
    assert_str(game.hud_contract.text).contains("BATHHOUSE")
    assert_str(game.hud_contract.text).contains("SENSEI KAGE")
    assert_object(game.active_network()).is_same(contract.floors[0].network)


func test_outside_a_contract_session_nothing_is_built() -> void:
    var game = await _game(false)
    assert_object(game.contract).is_null()
    assert_str(game.hud_contract.text).is_equal("")


func test_floors_are_closed_rooms() -> void:
    for level in range(1, ContractRun.LEVEL_COUNT + 1):
        await _assert_closed_rooms(level)


func _assert_closed_rooms(level: int) -> void:
    var game = await _game(true, level)
    assert_int(game.contract.floors.size()).is_equal(ContractRun.LEVEL_FLOORS[level - 1])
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
    game.free()
    nodes.clear()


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
    assert_bool(contract.use_elevator(2)).is_true()
    assert_bool(contract.use_elevator(3)).is_false()  # the dojo has the level exit, not an elevator
    assert_array(contract.run.floor_history).is_equal([1, 2, 3])
    assert_bool(contract.floors[2].contains(game.player.global_position)).is_true()
    # D-107 · the tower (level 5) climbs its four floors up to the boss
    game.free()
    nodes.clear()
    var tower = await _game(true, ContractRun.LEVEL_COUNT)
    var top: YakuzaContract = tower.contract
    assert_int(top.run.floor).is_equal(ContractRun.TOWER_FIRST_FLOOR)
    var expected: Array[int] = [ContractRun.TOWER_FIRST_FLOOR]
    for from_floor in range(ContractRun.TOWER_FIRST_FLOOR, ContractRun.BOSS_FLOOR):
        assert_bool(top.use_elevator(from_floor)).is_true()
        expected.append(from_floor + 1)
    assert_bool(top.use_elevator(ContractRun.BOSS_FLOOR)).is_false()
    assert_array(top.run.floor_history).is_equal(expected)
    assert_bool(top.floor_node(ContractRun.BOSS_FLOOR).contains(tower.player.global_position)).is_true()
    assert_str(top.run.objective_status(ContractRun.FLOOR_2_CLEARED)).is_equal("failed")  # guards alive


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
    # D-107 · the service elevator of the sento needs the staff keycard (towel shelf)
    Input.parse_input_event(World.key_event(KEY_F, true))
    Input.flush_buffered_events()
    await _frames(2)
    Input.parse_input_event(World.key_event(KEY_F, false))
    Input.flush_buffered_events()
    await _frames(2)
    assert_int(game.contract.run.floor).is_equal(1)
    await get_tree().process_frame
    assert_str(game.hud_prompt.text).contains("STAFF KEYCARD")
    game.contract.run.add_key("staff_card")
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


## D-108 · The red button of the grey room starts the contract with F, like the safehouse board.
func test_grey_room_red_button_starts_the_contract() -> void:
    var game = await _game(false)
    var button: ActionConsole = game.contract_console
    assert_object(button).is_not_null()
    assert_object(button.find_child("ContractButton", false, false)).is_not_null()
    assert_bool(game.hideout.contains(button.global_position)).is_false()  # in the grey room, not the safehouse
    await _stand_facing(game, button.global_position + Vector3(0, -0.3, 1.6), button.global_position)
    assert_object(game.player.focused_interactable).is_same(button)
    await get_tree().process_frame
    assert_str(game.hud_prompt.text).contains("YAKUZA CONTRACT")
    Input.parse_input_event(World.key_event(KEY_F, true))
    Input.flush_buffered_events()
    await _frames(2)
    Input.parse_input_event(World.key_event(KEY_F, false))
    Input.flush_buffered_events()
    assert_bool(button.last_success).is_true()
    assert_bool(Main.contract_session.get("active", false)).is_true()
    assert_int(int(Main.contract_session.level)).is_equal(1)
    assert_float(game.restart_left).is_greater(0.0)
    game.restart_left = -1.0
    var contract_game = await _game()
    assert_object(contract_game.contract).is_not_null()
    assert_int(contract_game.contract.run.floor).is_equal(1)
    # P-011 still applies: an empty loadout is refused and nothing starts
    contract_game.free()
    Main.contract_session = {}
    var empty = await _game(false)
    assert_bool(empty.game_state.set_loadout(["", "", ""]).ok).is_true()
    Main.contract_session = {}
    assert_bool(empty.contract_console.action.call(empty.player)).is_false()
    assert_bool(Main.contract_session.is_empty()).is_true()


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


## D-003 · a general alarm keeps the next floors of the same level (one building) on general alarm (stealth
## not recoverable). D-107 · the next level is another building and another attempt: it starts calm, but the
## no_general_alarm objective stays lost for the whole contract (saved progress).
func test_general_alarm_follows_the_player_to_the_next_floors() -> void:
    var game = await _game()
    var contract: YakuzaContract = game.contract
    contract.floors[0].network.raise_general_alarm(game.player.global_position)
    assert_bool(contract.run.general_alarm).is_true()
    contract.use_elevator(1)
    assert_bool(contract.current_network().general_alarm).is_true()  # same building: carried up
    assert_str(contract.run.objective_status(ContractRun.NO_GENERAL_ALARM)).is_equal("failed")
    await get_tree().process_frame
    await get_tree().process_frame
    assert_str(game.hud_stealth.text).contains("LOST")
    var clean = await _game()
    clean.contract.use_elevator(1)
    assert_bool(clean.contract.current_network().general_alarm).is_false()  # retry = clean security
    clean.free()
    Main.contract_session = {}
    var later = await _game(true, 2)
    later.contract.run.carry(contract.run.progress_after_level())
    assert_bool(later.contract.current_network().general_alarm).is_false()  # new building, calm
    assert_str(later.contract.run.objective_status(ContractRun.NO_GENERAL_ALARM)).is_equal("failed")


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


func _kill(enemy: Node, attacker: Node) -> void:
    enemy.health.invulnerable = false
    enemy.health.apply_damage(DamageInfo.create(99999, DamageInfo.HITSCAN, attacker))


## D-107 · Every floor of every level: the elevator panel (or the level exit), each terminal, door and
## guard can be reached on the baked navigation from the arrival.
func test_every_floor_is_navigable_from_its_arrival() -> void:
    for level in range(1, ContractRun.LEVEL_COUNT + 1):
        var game = await _game(true, level)
        var map: RID = game.get_world_3d().navigation_map
        for floor_node: ContractFloor in game.contract.floors:
            game.contract._activate(floor_node.index)
            await _frames(3)
            NavigationServer3D.map_force_update(map)
            var start := floor_node.spawn_position() + Vector3(0, -1.0, 0)
            var goals: Array[Vector3] = []
            for station in [floor_node.elevator, floor_node.level_exit]:
                if station != null:
                    goals.append(station.global_position)
            for hack: HackTerminal in floor_node.hacks:
                goals.append(hack.global_position)
            for door: Node3D in floor_node.doors.values():
                goals.append(door.global_position)
            for enemy in floor_node.enemies:
                goals.append(enemy.global_position)
            for goal in goals:
                var target := Vector3(goal.x, floor_node.global_position.y, goal.z)
                var path := NavigationServer3D.map_get_path(map, start, target, true)
                assert_int(path.size()).override_failure_message("floor %d: no path to %s" % [floor_node.index, goal]).is_greater(1)
                var end: Vector3 = path[-1]
                assert_float(Vector2(end.x - target.x, end.z - target.z).length()) \
                        .override_failure_message("floor %d: %s out of reach" % [floor_node.index, goal]).is_less(2.6)
        game.free()
        nodes.clear()


## D-107 · Each level has its two intel files, and its last floor a target (lieutenant) or the boss.
func test_every_level_has_its_intel_and_its_target() -> void:
    for level in range(1, ContractRun.LEVEL_COUNT + 1):
        var game = await _game(true, level)
        var intel := 0
        for floor_node: ContractFloor in game.contract.floors:
            intel += floor_node.find_children("Intel_*", "", false, false).size()
        assert_int(intel).override_failure_message("level %d intel" % level).is_equal(YakuzaContract.INTEL_PER_LEVEL)
        if level == 1:
            assert_object(game.contract.target).is_null()  # Kage comes with the dojo set piece
        elif level < ContractRun.LEVEL_COUNT:
            assert_object(game.contract.target).override_failure_message("level %d target" % level).is_not_null()
            assert_bool(game.contract.floors[-1].enemies.has(game.contract.target)).is_true()
        else:
            assert_object(game.contract.boss).is_not_null()
        game.free()
        nodes.clear()


## D-107 · The exit needs the finger; leaving saves the progress and the next attempt is the next level.
func test_level_exit_saves_progress_and_the_next_attempt_is_the_next_level() -> void:
    var game = await _game(true, 2)
    var contract: YakuzaContract = game.contract
    assert_int(contract.run.floor).is_equal(4)
    contract.use_elevator(4)
    contract.use_elevator(5)
    assert_bool(contract.exit_level()).is_false()
    assert_bool(contract.floors[-1].level_exit.action.call(game.player)).is_false()
    game.player.take_damage(10)  # damage taken during the level does not matter for the exit
    _kill(contract.target, game.player)
    await _frames(2)
    assert_bool(contract.run.target_down).is_true()
    await get_tree().process_frame
    assert_str(game.hud_contract.text).contains("[OK] TARGET: GORO SAITO")
    assert_bool(contract.floors[-1].level_exit.action.call(game.player)).is_true()
    assert_int(contract.run.outcome).is_equal(ContractRun.Outcome.LEVEL_COMPLETE)
    var progress: Dictionary = game.game_state.contract_progress()
    assert_int(int(progress.level)).is_equal(3)
    assert_int(int(Main.contract_session.level)).is_equal(3)
    assert_float(game.restart_left).is_greater(0.0)
    game.player.take_damage(500)  # nothing turns a finished level into a defeat
    assert_bool(game.player.is_dead()).is_false()
    game.restart_left = 0.01
    await _frames(3)
    assert_int(reloads).is_equal(1)
    var next = await _game(true, int(Main.contract_session.level))
    assert_int(next.contract.run.level).is_equal(3)
    assert_int(next.contract.run.floor).is_equal(7)
    assert_str(next.contract.level_name()).is_equal("RED LOTUS")


## D-107 · Death restarts the CURRENT level (not the contract): same level, first floor, fresh attempt.
func test_death_restarts_the_current_level() -> void:
    Main.contract_session = {"active": true, "level": 3, "progress": {"level": 3, "difficulty": "normal", "kills": 7}}
    var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
    var game: Node = scene.instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    game.reload_hook = func(): reloads += 1
    add_child(game)
    nodes.append(game)
    await _frames(5)
    assert_int(game.contract.run.carried_kills).is_equal(7)
    game.contract.use_elevator(7)
    game.player.take_damage(500)
    assert_int(game.contract.run.outcome).is_equal(ContractRun.Outcome.FAILED)
    game.restart_left = 0.01
    await _frames(3)
    assert_int(reloads).is_equal(1)
    assert_int(int(Main.contract_session.level)).is_equal(3)
    var retry: Node = scene.instantiate()
    retry.capture_mouse_on_start = false
    retry.save_path = Fixture.path_in(save_dir)
    retry.reload_hook = func(): pass
    add_child(retry)
    nodes.append(retry)
    await _frames(5)
    assert_int(retry.contract.run.level).is_equal(3)
    assert_int(retry.contract.run.floor).is_equal(7)
    assert_int(retry.contract.run.carried_kills).is_equal(7)
    assert_bool(retry.contract.floors[0].contains(retry.player.global_position)).is_true()


## D-107 · A contract left halfway continues from its saved level, at its saved difficulty.
func test_the_board_continues_a_saved_contract() -> void:
    var home = await _game(false)
    assert_bool(home.game_state.save_contract_progress("x1", {"level": 4, "difficulty": "hard"}).ok).is_true()
    var started: Dictionary = home.start_contract("easy")
    assert_bool(started.ok).is_true()
    assert_int(int(Main.contract_session.level)).is_equal(4)
    assert_str(home.game_state.data.difficulty).is_equal("hard")
    home.restart_left = -1.0
    var game = await _game(true, 4)
    assert_int(game.contract.run.floor).is_equal(10)


## D-107 · Doors open with their key; a hack only advances while the player stays close, then opens it.
func test_locked_doors_open_with_the_key_or_the_hack() -> void:
    var game = await _game()
    var contract: YakuzaContract = game.contract
    contract.use_elevator(1)
    var service: ContractFloor = contract.floors[1]
    var door: HideoutStation = service.doors.values()[0]
    assert_bool(door.action.call(game.player)).is_false()  # no dojo key yet
    assert_bool(service.is_door_open("dojo")).is_false()
    var hack: HackTerminal = service.hacks[0]
    hack.action.call(game.player)
    assert_bool(hack.running).is_true()
    game.player.global_position = hack.global_position + Vector3(10, 0, 0)
    hack.step(5.0)
    assert_float(hack.progress).is_equal(0.0)  # too far: paused
    game.player.global_position = hack.global_position + Vector3(0, -1.0, 1.0)
    for i in range(int(hack.seconds) + 1):
        hack.step(1.0)
    assert_bool(hack.done).is_true()
    await _frames(2)
    assert_bool(service.is_door_open("dojo")).is_true()
    var again = await _game()
    again.contract.use_elevator(1)
    var keyed: ContractFloor = again.contract.floors[1]
    again.contract.run.add_key("dojo_key")
    assert_bool(keyed.doors.values()[0].action.call(again.player)).is_true()
    await _frames(2)
    assert_bool(keyed.is_door_open("dojo")).is_true()


## D-107 · Public area: holstered, the player blends in; a drawn weapon or the staff band gives the game away.
func test_holstered_player_blends_into_the_public_area() -> void:
    var game = await _game(true, 2)
    var floor_node: ContractFloor = game.contract.floors[0]
    var player: PlayerController = game.player
    var tree := get_tree()
    player.global_position = floor_node.to_world(Vector3(0, 1.0, 4.0))
    await _frames(2)
    assert_object(player.weapon).is_not_null()
    assert_bool(PublicZone.blends_in(tree, player)).is_false()  # weapon drawn
    assert_bool(player.select_slot(player.weapon_slots.equipped_slot)).is_true()
    for i in range(120):
        if player.weapon == null:
            break
        await get_tree().physics_frame
    assert_object(player.weapon).is_null()
    assert_bool(PublicZone.blends_in(tree, player)).is_true()
    player.global_position = floor_node.to_world(Vector3(-10, 1.0, -10.0))  # staff corridor
    assert_bool(PublicZone.blends_in(tree, player)).is_false()
    # a real bouncer looks at the holstered customer and keeps patrolling
    var bouncer: Enemy = floor_node.enemies[0]
    var ahead := -bouncer.global_transform.basis.z
    player.global_position = bouncer.global_position + Vector3(ahead.x, 0, ahead.z).normalized() * 3.0 + Vector3(0, 0.1, 0)
    for i in range(90):
        await get_tree().physics_frame
    assert_int(bouncer.state()).is_equal(EnemyBrain.State.PATROL)


## D-107 · A living netrunner jams the ultimates within 22 m; its death frees them.
func test_netrunner_jams_the_ultimate_until_it_dies() -> void:
    var game = await _game(true, 4)
    var contract: YakuzaContract = game.contract
    contract.use_elevator(10)
    var netrunner: Enemy = null
    for enemy in contract.current_floor().enemies:
        if enemy.archetype.id == &"netrunner":
            netrunner = enemy
    assert_object(netrunner).is_not_null()
    assert_bool(contract.jammer_near(netrunner.global_position + Vector3(10, 0, 0))).is_true()
    assert_bool(contract.jammer_near(netrunner.global_position + Vector3(40, 0, 0))).is_false()
    game.player.energy.set_energy(150.0)
    game.player.global_position = netrunner.global_position + Vector3(0, 0.2, 3.0)
    await _frames(2)
    assert_bool(game.player.ultimate.jammed).is_true()
    assert_bool(game.player.ultimate.can_activate()).is_false()
    await get_tree().process_frame
    assert_str(game.hud_contract.text).contains("JAMMED")
    _kill(netrunner, game.player)
    await _frames(2)
    assert_bool(game.player.ultimate.jammed).is_false()

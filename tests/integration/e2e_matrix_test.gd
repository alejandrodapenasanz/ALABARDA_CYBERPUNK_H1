extends GdUnitTestSuite
## B7 · H22 · End-to-end matrix in the three difficulties, through the real game loop and scene reloads:
## safehouse → arsenal loadout and ultimate (different per difficulty) → contract board → level 1 →
## elevator (energy 150) → each level's target and exit (D-107, one reload per level) → tower: combat
## floor cleared → boss → payout → back to the safehouse → reopen.
## Checks the saved state after every reload and that no step leaves the player stuck (input enabled,
## alive, pause menu usable). Difficulty data must stay ordered easy < normal < hard everywhere.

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
    Main.briefing_enabled = true  # D-087: the real loop, intro included
    Main.contract_session = {}
    reloads = 0
    save_dir = Fixture.new_dir("e2e_matrix")


func after_test() -> void:
    get_tree().paused = false
    World.release_all()
    WorldClock.reset()
    Main.respawn_in_hideout = false
    Main.contract_session = {}
    GameSettings.current = null
    for node in nodes:
        if is_instance_valid(node):
            node.free()
    nodes.clear()
    Fixture.cleanup(save_dir)


func _frames(count: int) -> void:
    for i in range(count):
        await get_tree().physics_frame


## A new attempt exactly as the game builds it after a reload (statics decide where it starts).
func _attempt() -> Node:
    for node in nodes:
        if is_instance_valid(node):
            node.free()
    nodes.clear()
    var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
    var game := scene.instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    game.reload_hook = func(): reloads += 1
    add_child(game)
    nodes.append(game)
    await _frames(5)
    return game


func _assert_not_stuck(game: Node, where: String) -> void:
    assert_bool(game.player.is_dead()).override_failure_message("dead at " + where).is_false()
    assert_bool(game.player.input_enabled).override_failure_message("no input at " + where).is_true()
    assert_bool(game.pause_menu.open()).override_failure_message("no pause at " + where).is_true()
    game.pause_menu.close()
    assert_bool(get_tree().paused).is_false()


func _kill(target: Node, attacker: Node) -> void:
    target.health.invulnerable = false
    target.health.apply_damage(DamageInfo.create(99999, DamageInfo.HITSCAN, attacker))


## D-087 · every contract attempt opens with the intro (fixed camera, no control); the player skips it.
func _skip_briefing(game: Node) -> void:
    assert_object(game.briefing).is_not_null()
    assert_bool(game.player.input_enabled).is_false()
    game.briefing.dialog.skip()
    for i in range(240):
        if game.briefing == null:
            break
        await get_tree().process_frame
    assert_object(game.briefing).is_null()


## D-107 · Climbs the level, cuts the finger (its target), takes the exit and reloads into the next level.
func _clear_level(game: Node, difficulty: String) -> Node:
    var contract: YakuzaContract = game.contract
    var level := contract.run.level
    while contract.run.next_floor() != 0:
        assert_bool(contract.use_elevator(contract.run.floor)).is_true()
        await _frames(3)
        await _assert_not_stuck(game, "floor %d %s" % [contract.run.floor, difficulty])
    if contract.target == null:
        # the bathhouse: Kage only steps in once three of the dojo's five shadows have fallen
        for enemy: Enemy in contract.current_floor().enemies.duplicate():
            if contract.target != null:
                break
            if not enemy.is_dead():
                _kill(enemy, game.player)
                await _frames(1)
    assert_object(contract.target).override_failure_message("level %d target" % level).is_not_null()
    assert_bool(contract.exit_level()).is_false()  # the exit needs the finger first
    _kill(contract.target, game.player)
    await _frames(2)
    assert_bool(contract.run.target_down).is_true()
    assert_bool(contract.exit_level()).is_true()
    assert_int(int(game.game_state.contract_progress().get("level", 0))).is_equal(level + 1)
    assert_str(String(game.game_state.contract_progress().difficulty)).is_equal(difficulty)
    var before := reloads
    assert_float(game.restart_left).is_greater(0.0)
    game.restart_left = 0.01
    await _frames(3)
    assert_int(reloads).is_equal(before + 1)
    var next = await _attempt()
    assert_int(next.contract.run.level).is_equal(level + 1)
    assert_int(next.contract.run.floor).is_equal(ContractRun.level_first_floor(level + 1))
    assert_str(next.contract.run.difficulty_id).is_equal(difficulty)
    await _skip_briefing(next)
    await _assert_not_stuck(next, "level %d %s" % [level + 1, difficulty])
    return next


func test_full_loop_in_the_three_difficulties() -> void:
    var config: ContractConfig = load(YakuzaContract.CONFIG_PATH)
    var expected_credits := SaveData.STARTING_CREDITS
    var ultimates := {"easy": "aimbot", "normal": "overdrive", "hard": "dead_eye"}
    var completed := 0
    for difficulty in SaveData.DIFFICULTIES:
        # 1 · safehouse: loadout and ultimate in the arsenal (different each round), accept the contract
        Main.respawn_in_hideout = true
        var home = await _attempt()
        assert_bool(home.hideout.contains(home.player.global_position)).is_true()
        var owned: Array = home.game_state.saved_loadout().filter(func(id): return id != &"")
        assert_int(owned.size()).override_failure_message("starting weapons").is_greater(0)
        var loadout := ["", "", ""]
        loadout[completed % 3] = String(owned[completed % owned.size()])
        home.game_state.set_loadout(loadout)
        home.game_state.set_equipped_ultimate(ultimates[difficulty])
        var terminal: ShopTerminal = home.terminal
        terminal.open(ShopTerminal.SHOP)
        terminal.select_tab(terminal.tabs().find("CONTRACTS"))
        var name := DifficultyProfile.load_profile(difficulty).display_name
        terminal.cursor = terminal.rows.find_custom(func(row): return row.selectable and row.text.contains(name))
        assert_int(terminal.cursor).is_greater_equal(0)
        terminal.confirm()
        assert_bool(Main.contract_session.get("active", false)).is_true()
        assert_str(home.game_state.data.difficulty).is_equal(difficulty)
        await _assert_not_stuck(home, "safehouse " + difficulty)
        var before_accept := reloads
        assert_float(home.restart_left).is_greater(0.0)  # the contract starts with the next attempt
        home.restart_left = 0.01
        await _frames(3)
        assert_int(reloads).is_equal(before_accept + 1)
        # 2 · the contract attempt, built after the reload
        var game = await _attempt()
        var contract: YakuzaContract = game.contract
        assert_object(contract).is_not_null()
        assert_str(contract.run.difficulty_id).is_equal(difficulty)
        assert_int(contract.run.floor).is_equal(1)
        assert_str(String(game.player.weapon_slots.loadout[completed % 3])).is_equal(loadout[completed % 3])
        assert_str(String(game.player.ultimate.equipped)).is_equal(ultimates[difficulty])
        await _skip_briefing(game)
        await _assert_not_stuck(game, "floor 1 " + difficulty)
        game.player.energy.set_energy(10.0)
        assert_bool(contract.use_elevator(1)).is_true()
        assert_float(game.player.energy.energy).is_equal(150.0)
        await _frames(3)
        await _assert_not_stuck(game, "floor 2 " + difficulty)
        # D-107 · levels 1-4: climb, cut the finger, take the exit; the next level is the next attempt
        for level in range(1, ContractRun.LEVEL_COUNT):
            game = await _clear_level(game, difficulty)
        contract = game.contract
        assert_int(contract.run.level).is_equal(ContractRun.LEVEL_COUNT)
        # the tower: lobby and offices, then the combat floor cleared, then the boss
        for from_floor in range(ContractRun.TOWER_FIRST_FLOOR, ContractRun.COMBAT_FLOOR):
            assert_bool(contract.use_elevator(from_floor)).is_true()
            await _frames(3)
            await _assert_not_stuck(game, "floor %d %s" % [from_floor + 1, difficulty])
        var combat: ContractFloor = contract.floor_node(ContractRun.COMBAT_FLOOR)
        for enemy in combat.enemies:
            _kill(enemy, game.player)
        await _frames(2)
        assert_int(combat.alive_enemies()).is_equal(0)
        for from_floor in range(ContractRun.COMBAT_FLOOR, ContractRun.BOSS_FLOOR):
            assert_bool(contract.use_elevator(from_floor)).is_true()
        assert_bool(contract.use_elevator(ContractRun.BOSS_FLOOR)).is_false()  # no elevator above the boss floor
        game.player.global_position = contract.floor_node(ContractRun.BOSS_FLOOR).to_world(Vector3(0, 1.0, 3.0))
        await _frames(3)
        assert_bool(contract.boss.is_active()).is_true()
        await _assert_not_stuck(game, "boss " + difficulty)
        var boss: YakuzaBoss = contract.boss
        boss.health.apply_damage(DamageInfo.create(boss.health.max_health * 0.6, DamageInfo.HITSCAN, game.player))
        _kill(boss, game.player)
        await _frames(2)
        # 3 · payout = data of this difficulty for the objectives of this run
        var run: ContractRun = contract.run
        assert_int(run.outcome).is_equal(ContractRun.Outcome.WON)
        assert_array(run.completed_objectives()).contains([ContractRun.FLOOR_2_CLEARED, ContractRun.BOSS_NO_HEAL])
        var expected: Dictionary = config.payout(difficulty, run.completed_objectives())
        assert_int(game.contract_result.breakdown.total).is_equal(expected.total)
        assert_int(game.contract_result.breakdown.base).is_equal(config.base_for(difficulty))
        expected_credits += int(expected.total)
        completed += 1
        assert_int(game.game_state.credits()).is_equal(expected_credits)
        assert_bool(game.result_panel.visible).is_true()
        game.result_panel.continue_requested.emit()
        assert_bool(Main.contract_session.is_empty()).is_true()
        assert_bool(Main.respawn_in_hideout).is_true()
        assert_dict(game.game_state.contract_progress()).is_empty()  # the finished contract leaves no level saved
    # 4 · reopen: everything persisted
    Main.respawn_in_hideout = false
    var reopened = await _attempt()
    var state: GameState = reopened.game_state
    assert_int(state.credits()).is_equal(expected_credits)
    assert_int(state.contracts_completed()).is_equal(3)
    assert_dict(state.data.contracts.by_difficulty).is_equal({"easy": 1, "normal": 1, "hard": 1})
    assert_str(state.last_contract().difficulty).is_equal("hard")
    assert_bool(state.has_trophy("yakuza_boss")).is_true()
    assert_int(state.data.trophies.size()).is_equal(2)
    assert_str(state.saved_ultimate()).is_equal("dead_eye")
    assert_int(reloads).is_equal(18)  # accept + four level exits + return, three times
    await _assert_not_stuck(reopened, "reopen")


func test_difficulty_data_is_ordered() -> void:
    var config: ContractConfig = load(YakuzaContract.CONFIG_PATH)
    var boss: BossConfig = load("res://resources/enemies/yakuza_boss.tres")
    var previous := {}
    for difficulty in SaveData.DIFFICULTIES:
        var profile := DifficultyProfile.load_profile(difficulty)
        var scaled: BossConfig = boss.duplicate()
        scaled.max_health = boss.max_health * profile.enemy_health_scale
        var row := {"enemy_health": profile.enemy_health_scale, "enemy_damage": profile.enemy_damage_scale,
                "boss_health": scaled.max_health, "base": config.base_for(difficulty), "max": config.max_payout(difficulty)}
        for key in previous:
            assert_float(float(row[key])).override_failure_message("%s %s" % [difficulty, key]).is_greater(float(previous[key]))
        previous = row

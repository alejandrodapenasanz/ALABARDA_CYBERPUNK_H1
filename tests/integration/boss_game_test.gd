extends GdUnitTestSuite
## B6 · H20 · Boss inside the real contract: the fight starts at the arena gate, victory is recorded once
## (trophies + shuriken flag persistent, no playable shuriken, no HP), defeat records nothing, a retry
## builds a clean boss, a death after the victory cannot turn it into a defeat, the game goes back to the
## safehouse, and the boss can be beaten in the three difficulties.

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
    save_dir = Fixture.new_dir("boss_game")


func after_test() -> void:
    World.release_all()
    WorldClock.reset()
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
    Main.contract_session = {"active": true, "level": ContractRun.LEVEL_COUNT} if in_contract else {}  # D-107: the tower
    var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
    var game := scene.instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    game.reload_hook = func(): reloads += 1
    add_child(game)
    nodes.append(game)
    await _frames(5)
    return game


## Rides to floor 3 and walks the player through the gate into the arena.
func _enter_arena(game: Node) -> void:
    for from_floor in range(ContractRun.TOWER_FIRST_FLOOR, ContractRun.BOSS_FLOOR):
        game.contract.use_elevator(from_floor)
    game.player.global_position = game.contract.floor_node(ContractRun.BOSS_FLOOR).to_world(Vector3(0, 1.0, 3.0))
    await _frames(3)


func _kill_boss(game: Node) -> void:
    var boss: YakuzaBoss = game.contract.boss
    boss.health.apply_damage(DamageInfo.create(boss.health.max_health * 0.6, DamageInfo.HITSCAN, game.player))
    boss.health.invulnerable = false  # skip the phase transition wait
    boss.health.apply_damage(DamageInfo.create(boss.health.max_health, DamageInfo.HITSCAN, game.player))
    await _frames(2)


func test_fight_starts_only_at_the_arena_gate() -> void:
    var game = await _game()
    var boss: YakuzaBoss = game.contract.boss
    assert_object(boss).is_not_null()
    for from_floor in range(ContractRun.TOWER_FIRST_FLOOR, ContractRun.BOSS_FLOOR):
        game.contract.use_elevator(from_floor)
    await _frames(30)  # in the antechamber
    assert_int(boss.state).is_equal(YakuzaBoss.State.INACTIVE)
    assert_bool(game.contract.run.boss_fight_started).is_false()
    game.player.global_position = game.contract.floor_node(ContractRun.BOSS_FLOOR).to_world(Vector3(0, 1.0, 3.0))
    await _frames(3)
    assert_bool(boss.is_active()).is_true()
    assert_bool(game.contract.run.boss_fight_started).is_true()


func test_victory_awards_trophies_and_flag_once_and_returns_to_the_safehouse() -> void:
    var game = await _game()
    await _enter_arena(game)
    var hp_before: float = game.player.health.health
    await _kill_boss(game)
    var run: ContractRun = game.contract.run
    assert_int(run.outcome).is_equal(ContractRun.Outcome.WON)
    assert_bool(game.contract_result.ok).is_true()
    var state: GameState = game.game_state
    assert_bool(state.has_trophy("yakuza_contract")).is_true()
    assert_bool(state.has_trophy("yakuza_boss")).is_true()
    assert_bool(state.data.flags.get("shuriken_unlocked", false)).is_true()
    assert_int(state.contracts_completed()).is_equal(1)
    assert_float(game.player.health.health).is_equal(hp_before)  # the reward heals nothing
    assert_bool(WeaponSlots.CATALOG.has(&"shuriken")).is_false()  # flag only, no playable weapon (D-010)
    # the same victory can never be recorded twice
    var again: Dictionary = state.complete_contract(run.attempt_id, run.difficulty_id, {"total": 999})
    assert_bool(again.duplicate).is_true()
    assert_int(state.contracts_completed()).is_equal(1)
    # a death after the victory changes nothing
    game.player.take_damage(500)
    assert_bool(game.player.is_dead()).is_false()
    assert_int(run.outcome).is_equal(ContractRun.Outcome.WON)
    assert_float(game.restart_left).is_less_equal(0.0)
    # back to the safehouse after the breakdown
    assert_float(game.contract_return_left).is_greater(0.0)
    game.contract_return_left = 0.01
    await _frames(2)
    await get_tree().process_frame
    assert_int(reloads).is_equal(1)
    assert_bool(Main.contract_session.is_empty()).is_true()
    var home = await _game(false)
    assert_bool(home.hideout.contains(home.player.global_position)).is_true()
    assert_bool(home.game_state.has_trophy("yakuza_boss")).is_true()  # persisted on disk
    assert_bool(home.hideout.trophy_lamps.size() >= 2).is_true()
    assert_str(" ".join(home.hideout.showcase_lines())).contains("SHURIKENS")


func test_defeat_records_nothing_and_the_retry_boss_is_clean() -> void:
    var game = await _game()
    await _enter_arena(game)
    var boss: YakuzaBoss = game.contract.boss
    boss.health.apply_damage(DamageInfo.create(boss.health.max_health * 0.6, DamageInfo.HITSCAN, game.player))
    assert_int(boss.phase).is_equal(2)
    game.player.take_damage(500)
    assert_int(game.contract.run.outcome).is_equal(ContractRun.Outcome.FAILED)
    assert_bool(game.game_state.has_trophy("yakuza_boss")).is_false()
    assert_int(game.game_state.contracts_completed()).is_equal(0)
    assert_int(game.game_state.credits()).is_equal(2000)
    # killing the boss after dying does not win either
    boss.health.invulnerable = false
    boss.health.apply_damage(DamageInfo.create(99999, DamageInfo.HITSCAN, game.player))
    assert_int(game.contract.run.outcome).is_equal(ContractRun.Outcome.FAILED)
    assert_dict(game.contract_result).is_empty()
    var retry = await _game()
    var fresh: YakuzaBoss = retry.contract.boss
    assert_int(fresh.state).is_equal(YakuzaBoss.State.INACTIVE)
    assert_int(fresh.phase).is_equal(1)
    assert_float(fresh.health.health).is_equal(fresh.health.max_health)
    assert_int(retry.contract.run.floor).is_equal(ContractRun.TOWER_FIRST_FLOOR)  # D-107: the tower restarts


func test_boss_is_beatable_in_the_three_difficulties() -> void:
    var hp := {}
    for difficulty in SaveData.DIFFICULTIES:
        var game = await _game()
        if game.game_state.data.difficulty != difficulty:
            game.game_state.set_difficulty(difficulty)
            game.free()
            game = await _game()
        await _enter_arena(game)
        hp[difficulty] = game.contract.boss.health.max_health
        await _kill_boss(game)
        assert_int(game.contract.run.outcome).is_equal(ContractRun.Outcome.WON)
        assert_int(game.game_state.data.contracts.by_difficulty[difficulty]).is_equal(1)
        game.free()
    assert_float(hp.easy).is_less(hp.normal)
    assert_float(hp.normal).is_less(hp.hard)


## D-089 · The boss health bar appears when the fight starts, follows the boss's health (with the phase-2
## notch while in phase 1) and goes away when the boss is down.
func test_boss_health_bar_shows_during_the_fight_only() -> void:
    var game = await _game()
    var bar: BossHealthBar = game.boss_bar
    var boss: YakuzaBoss = game.contract.boss
    assert_object(bar).is_not_null()
    assert_object(bar.boss).is_same(boss)
    await get_tree().process_frame
    assert_bool(bar.visible).is_false()
    await _enter_arena(game)
    await get_tree().process_frame
    assert_bool(bar.visible).is_true()
    assert_float(bar.ratio).is_equal_approx(1.0, 0.001)
    boss.health.apply_damage(DamageInfo.create(boss.health.max_health * 0.3, DamageInfo.HITSCAN, game.player))
    await get_tree().process_frame
    assert_float(bar.ratio).is_equal_approx(boss.health.health / boss.health.max_health, 0.001)
    assert_float(bar.ratio).is_less(0.75)
    assert_float(bar.trail).is_greater(bar.ratio)  # the trail lags behind the hit
    var rect: Rect2 = bar.bar_rect()
    assert_float(rect.get_center().x).is_equal_approx(bar.get_viewport_rect().size.x * 0.5, 1.0)
    await _kill_boss(game)
    await get_tree().process_frame
    assert_bool(bar.visible).is_false()

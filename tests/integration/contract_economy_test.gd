extends GdUnitTestSuite
## B6 · H21 · Contract economy inside the game: a victory pays base + bonuses of THAT attempt once and shows
## the breakdown panel (F returns early), detection/heal remove their bonus, defeat and abandon pay 0, a
## new victory pays again, credits never go negative and the contract board shows pay, objectives and the
## last result after reopening.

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
    save_dir = Fixture.new_dir("contract_economy")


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


## Every floor up to the boss (combat-floor guards left alive, so FLOOR CLEARED is lost), arena, boss down.
func _win(game: Node) -> void:
    for from_floor in range(ContractRun.TOWER_FIRST_FLOOR, ContractRun.BOSS_FLOOR):
        game.contract.use_elevator(from_floor)
    game.player.global_position = game.contract.floor_node(ContractRun.BOSS_FLOOR).to_world(Vector3(0, 1.0, 3.0))
    await _frames(3)
    var boss: YakuzaBoss = game.contract.boss
    boss.health.apply_damage(DamageInfo.create(boss.health.max_health * 0.6, DamageInfo.HITSCAN, game.player))
    boss.health.invulnerable = false
    boss.health.apply_damage(DamageInfo.create(boss.health.max_health, DamageInfo.HITSCAN, game.player))
    await _frames(2)


func _press(game: Node, key: Key) -> void:
    var event := InputEventKey.new()
    event.keycode = key
    event.pressed = true
    game.result_panel._input(event)


func test_victory_pays_the_breakdown_once_and_shows_it() -> void:
    var game = await _game()
    await _win(game)
    # normal: 1200 + ghost 400 + no alarm 300 + no heal 300; floor 2 was not cleared
    var breakdown: Dictionary = game.contract_result.breakdown
    assert_int(breakdown.base).is_equal(1200)
    assert_int(breakdown.total).is_equal(2200)
    var paid_ids: Array = breakdown.bonuses.map(func(entry): return entry.id)
    assert_array(paid_ids).contains_exactly_in_any_order(["ghost_floor_1", "no_general_alarm", "boss_no_heal"])
    assert_int(game.game_state.credits()).is_equal(4200)
    assert_int(game.contract_result.delta).is_equal(2200)
    var panel: ContractResultPanel = game.result_panel
    assert_bool(panel.visible).is_true()
    for text in ["BASE PAY", "1200", "[X]  FLOOR CLEARED", "[OK] GHOST IN THE BATHHOUSE", "2200", "CREDITS: 4200", "F / ENTER"]:
        assert_str(panel.text).contains(text)
    # the run cannot pay a second time
    game._on_contract_won(game.contract.run)
    assert_int(game.game_state.credits()).is_equal(4200)
    # F skips the 8 s wait and goes back to the safehouse
    _press(game, KEY_F)
    assert_int(reloads).is_equal(1)
    assert_bool(Main.contract_session.is_empty()).is_true()
    _press(game, KEY_F)
    assert_int(reloads).is_equal(1)


func test_detection_alarm_and_healing_remove_their_bonus() -> void:
    var game = await _game()
    var run: ContractRun = game.contract.run
    run.carry({"ghost_failed": true})  # D-107: the bathhouse (level 1) was not a ghost run
    run.mark_general_alarm()
    for from_floor in range(ContractRun.TOWER_FIRST_FLOOR, ContractRun.BOSS_FLOOR):
        game.contract.use_elevator(from_floor)
    game.player.global_position = game.contract.floor_node(ContractRun.BOSS_FLOOR).to_world(Vector3(0, 1.0, 3.0))
    await _frames(3)
    run.mark_boss_heal()
    var boss: YakuzaBoss = game.contract.boss
    boss.health.invulnerable = false
    boss.health.apply_damage(DamageInfo.create(boss.health.max_health * 0.6, DamageInfo.HITSCAN, game.player))
    boss.health.invulnerable = false
    boss.health.apply_damage(DamageInfo.create(boss.health.max_health, DamageInfo.HITSCAN, game.player))
    await _frames(2)
    assert_int(run.outcome).is_equal(ContractRun.Outcome.WON)
    assert_int(game.contract_result.breakdown.total).is_equal(1200)
    assert_array(game.contract_result.breakdown.bonuses).is_empty()
    assert_int(game.game_state.credits()).is_equal(3200)


func test_defeat_and_abandon_pay_nothing() -> void:
    var game = await _game()
    game.contract.use_elevator(ContractRun.TOWER_FIRST_FLOOR)
    game.player.take_damage(500)
    assert_int(game.contract.run.outcome).is_equal(ContractRun.Outcome.FAILED)
    assert_int(game.game_state.credits()).is_equal(2000)
    assert_bool(game.result_panel.visible).is_false()
    var again = await _game()
    assert_bool(again.abandon_contract()).is_true()
    assert_int(again.contract.run.outcome).is_equal(ContractRun.Outcome.ABANDONED)
    assert_int(again.game_state.credits()).is_equal(2000)
    assert_int(again.game_state.contracts_completed()).is_equal(0)
    assert_bool(Main.contract_session.is_empty()).is_true()


func test_each_new_victory_pays_again_and_the_board_shows_it() -> void:
    var first = await _game()
    await _win(first)
    first.free()
    var second = await _game()
    await _win(second)
    assert_str(second.contract.run.attempt_id).is_not_equal("")
    assert_int(second.game_state.credits()).is_equal(2000 + 2200 + 2200)
    assert_int(second.game_state.contracts_completed()).is_equal(2)
    second.free()
    var home = await _game(false)
    home.reload_hook = func(): pass
    assert_int(home.game_state.credits()).is_equal(6400)
    assert_bool(home.game_state.credits() >= 0).is_true()
    var terminal: ShopTerminal = home.terminal
    terminal.open(ShopTerminal.SHOP)
    terminal.select_tab(terminal.tabs().find("CONTRACTS"))
    var listing := "\n".join(terminal.rows.map(func(row): return row.text))
    for text in ["base 800 cr", "max 1775 cr", "base 1200 cr", "max 2500 cr", "base 1700 cr", "max 3520 cr",
            "GHOST IN THE BATHHOUSE", "NO GENERAL ALARM", "FLOOR CLEARED", "BOSS WITHOUT HEALING",
            "2 contracts completed", "base 1200 + bonus 1000 = 2200 cr", "pays 0"]:
        assert_str(listing).contains(text)
    terminal.close()

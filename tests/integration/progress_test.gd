extends GdUnitTestSuite
## H13 · Persistent progress in the real game: difficulty applied per attempt to the sector, AI/stealth
## and weapons/energy repeated in the three profiles, death/retry keeps progress and resets the attempt.

const World = preload("res://tests/support/test_world.gd")
const Fixture = preload("res://tests/support/save_fixture.gd")
const SQUISHY := preload("res://resources/enemies/squishy.tres")
const DT := 1.0 / 60.0
const S := EnemyBrain.State
const PROFILES: Array[String] = ["easy", "normal", "hard"]

var save_dir := ""
var nodes: Array[Node] = []


func before_test() -> void:
    World.release_all()
    WorldClock.reset()
    save_dir = Fixture.new_dir("progress")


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


func _world() -> World:
    var world: World = World.new()
    add_child(world)
    nodes.append(world)
    world.add_floor()
    return world


## Same encounter in the three profiles: the AI sees, hunts and is killed with one +15 energy reward.
func test_ai_stealth_and_kill_reward_in_three_profiles() -> void:
    var awareness := {}
    for id in PROFILES:
        var world := _world()
        var effects := ProgressEffects.new(DifficultyProfile.load_profile(id))
        var player := world.spawn_player(Vector3(0, 1.0, -8))
        await _frames(10)
        var enemy := world.spawn_enemy(effects.archetype(SQUISHY), Vector3(0, 0, 0))
        await _frames(2)
        var to := player.global_position - enemy.global_position
        enemy.rotation.y = atan2(-to.x, -to.z)
        for i in range(30):
            enemy.step(DT)
        awareness[id] = enemy.brain.awareness
        for i in range(180):
            enemy.step(DT)
        assert_int(enemy.state()).override_failure_message("%s did not engage" % id).is_equal(S.COMBAT)
        assert_float(enemy.health.max_health).is_equal_approx(SQUISHY.max_health * effects.difficulty.enemy_health_scale, 0.001)
        var hits := 0
        while not enemy.is_dead() and hits < 10:
            enemy.body_hitbox.receive_hit(DamageInfo.create(30.0, DamageInfo.HITSCAN, player))
            hits += 1
        assert_bool(enemy.is_dead()).is_true()
        assert_float(player.energy.energy).is_equal(15.0)
        world.free()
        await _frames(2)
    assert_float(awareness["easy"]).is_less(awareness["normal"])
    assert_float(awareness["normal"]).is_less(awareness["hard"])


func test_enemy_hit_on_player_scales_with_difficulty() -> void:
    for id in PROFILES:
        var world := _world()
        var effects := ProgressEffects.new(DifficultyProfile.load_profile(id))
        var player := world.spawn_player(Vector3(0, 1.0, -1.2))
        await _frames(10)
        var enemy := world.spawn_enemy(effects.archetype(SQUISHY), Vector3(0, 0, 0))
        await _frames(2)
        var info := DamageInfo.create(enemy.archetype.attack_damage, DamageInfo.MELEE, enemy)
        var applied := player.hitbox.receive_hit(info, player.global_position)
        assert_float(applied).is_equal_approx(15.0 * effects.difficulty.enemy_damage_scale, 0.001)
        world.free()
        await _frames(2)


func test_sector_uses_saved_difficulty_and_retry_keeps_progress() -> void:
    var state := GameState.open(Fixture.path_in(save_dir))
    assert_bool(state.grant_credits(500, "seed").ok).is_true()
    assert_bool(state.set_difficulty("hard").ok).is_true()
    var game = await _game()
    assert_str(game.run_state.difficulty_id).is_equal("hard")
    for enemy in game.sector.enemies:
        var base: EnemyArchetype = load("res://resources/enemies/%s.tres" % String(enemy.archetype.id))
        assert_float(enemy.health.max_health).is_equal_approx(base.max_health * 1.25, 0.001)
    assert_float(game.sector.network.config.camera_detect_time_near_s).is_equal_approx(0.8 * 0.75, 0.0001)
    assert_str(game.progress_text()).contains("CRÉDITOS 2500")
    assert_str(game.progress_text()).contains("DIFÍCIL")
    # attempt damage/alarm, then retry (new scene instance, what the death restart reloads)
    game.player.take_damage(40)
    game.sector.network.raise_general_alarm(Vector3.ZERO)
    game.free()
    nodes.clear()
    var retry = await _game()
    assert_int(retry.game_state.credits()).is_equal(2500)
    assert_str(retry.game_state.data.difficulty).is_equal("hard")
    assert_float(retry.player.health.health).is_equal(100.0)
    assert_float(retry.player.energy.energy).is_equal(0.0)
    assert_bool(retry.sector.network.general_alarm).is_false()


func test_difficulty_console_saves_setting_without_touching_progress() -> void:
    var game = await _game()
    var before: Dictionary = game.game_state.data.to_dict()
    assert_bool(game._on_difficulty_console(game.player)).is_true()
    assert_str(game.game_state.data.difficulty).is_equal("hard")
    assert_str(game.run_state.difficulty_id).is_equal("normal")  # applies from the next attempt
    assert_str(game.progress_text()).contains("→ DIFÍCIL")
    assert_float(game.restart_left).is_greater(0.0)
    var after: Dictionary = GameState.open(Fixture.path_in(save_dir)).data.to_dict()
    for key in ["credits", "weapons", "upgrades", "firmware"]:
        assert_bool(after[key] == before[key]).is_true()
    game.restart_left = -1.0  # do not reload the test tree


func test_opening_the_game_does_not_create_a_save_file() -> void:
    await _game()
    assert_array(Fixture.files(save_dir)).is_empty()

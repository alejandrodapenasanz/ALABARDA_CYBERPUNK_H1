extends GdUnitTestSuite
## H14 · Installed firmware in the real game: weapon/stealth/security effects, tactical reload, network
## ghost, respec restoring base data, and the PC terminal + USB station of the safehouse (B5 moved them from
## the F5 arena) (input blocked while open, buy ≠ install, restart to apply).

const World = preload("res://tests/support/test_world.gd")
const Fixture = preload("res://tests/support/save_fixture.gd")

var save_dir := ""
var nodes: Array[Node] = []


func before_test() -> void:
    World.release_all()
    WorldClock.reset()
    save_dir = Fixture.new_dir("firmware_game")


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


func _state_with(installed: Array) -> GameState:
    var state := GameState.open(Fixture.path_in(save_dir))
    state.grant_credits(20000, "seed")
    for item in state.firmware_tree.nodes:
        if installed.has(item.id) or installed.any(func(id): return _needs(state, id, item.id)):
            state.buy_firmware(item.id)
            state.install_firmware(item.id)
    return state


func _needs(state: GameState, id: String, requirement: String) -> bool:
    var item := state.firmware_tree.node(id)
    if item == null:
        return false
    return item.requires.has(requirement) or Array(item.requires).any(func(r): return _needs(state, r, requirement))


func _player(effects: ProgressEffects) -> PlayerController:
    var world: World = World.new()
    add_child(world)
    nodes.append(world)
    world.add_floor()
    var player: PlayerController = World.PLAYER_SCENE.instantiate()
    player.capture_mouse_on_ready = false
    player.effects = effects
    world.add_child(player)
    player.global_position = Vector3(0, 1.0, 0)
    await _frames(5)
    return player


func _slot_data(player: PlayerController, id: StringName) -> WeaponData:
    for weapon in player.weapon_slots.weapons:
        if weapon != null and weapon.data.id == id:
            return weapon.data
    return null


func test_installed_perks_change_player_weapons_and_noise_respec_restores() -> void:
    var state := _state_with(["R3", "A2", "R1"])
    var player := await _player(state.build_effects())
    assert_float(_slot_data(player, &"katana").damage).is_equal_approx(35.0 * 1.2, 0.001)
    assert_float(_slot_data(player, &"katana").deflect_cone_deg).is_equal(160.0)
    assert_float(_slot_data(player, &"pistol_suppressed").reload_anim_s).is_equal_approx(0.9 * 0.8, 0.0001)
    assert_float(_slot_data(player, &"shotgun_double").spread_deg).is_equal_approx(6.0 * 0.6, 0.0001)
    assert_float(player.stealth.sprint_step_radius_m).is_equal_approx(8.0 * 0.7, 0.0001)
    assert_float(WeaponSlots.data_for(&"katana").damage).is_equal(35.0)  # catalog intact
    state.respec_firmware()
    var fresh := await _player(state.build_effects())
    assert_float(_slot_data(fresh, &"katana").damage).is_equal(35.0)
    assert_float(_slot_data(fresh, &"katana").deflect_cone_deg).is_equal(120.0)
    assert_float(fresh.stealth.sprint_step_radius_m).is_equal(8.0)


func test_bought_but_not_installed_firmware_has_no_effect_in_game() -> void:
    var state := GameState.open(Fixture.path_in(save_dir))
    state.buy_firmware("R1")
    state.buy_firmware("R2")
    var player := await _player(state.build_effects())
    assert_float(_slot_data(player, &"katana").damage).is_equal(35.0)
    assert_float(player.stealth.walk_step_radius_m).is_equal(1.5)


func test_tactical_reload_refills_holstered_firearm_only_with_a4() -> void:
    for installed in [[], ["A4"]]:
        var player := await _player(_state_with(installed).build_effects())
        var pistol: Weapon = player.weapon_slots.weapons[1]
        pistol.attack_machine.ammo = 3
        player.weapon_slots.select(0)  # switch to the katana: pistol holstered
        for i in range(150):
            player.weapon_slots.tick_tactical_reload(1.0 / 60.0)
        var expected := 12 if installed.has("A4") else 3
        assert_int(pistol.attack_machine.ammo).override_failure_message(str(installed)).is_equal(expected)
        Fixture.cleanup(save_dir)
        save_dir = Fixture.new_dir("firmware_game")


func test_perforante_firearm_breaks_tank_armor_faster() -> void:
    var player := await _player(_state_with(["A3"]).build_effects())
    var data := _slot_data(player, &"pistol_suppressed")
    assert_float(data.armor_damage_scale).is_equal(1.5)
    assert_float(_slot_data(player, &"katana").armor_damage_scale).is_equal(1.0)
    var tank: Enemy = Enemy.new()
    tank.archetype = load("res://resources/enemies/tank.tres")
    tank.auto_process = false
    player.get_parent().add_child(tank)
    tank.global_position = Vector3(0, 0, -5)
    await _frames(2)
    var info := DamageInfo.create(data.damage, DamageInfo.HITSCAN, player)
    info.armor_multiplier = data.armor_damage_scale
    tank.body_hitbox.receive_hit(info)
    assert_float(tank.health.armor).is_equal_approx(100.0 - 30.0 * 1.5, 0.001)


func test_network_ghost_cancels_first_general_alarm_once_per_attempt() -> void:
    var world: World = World.new()
    add_child(world)
    nodes.append(world)
    world.add_floor()
    var network := SecurityNetwork.new()
    network.ghost_charges = _state_with(["S4"]).build_effects().ghost_charges()
    world.add_child(network)
    var first := world.spawn_panel(Vector3(0, 1.2, -5))
    var second := world.spawn_panel(Vector3(5, 1.2, -5))
    network.register_panel(first)
    network.register_panel(second)
    var ghosted := [0]
    network.alarm_ghosted.connect(func(_p: AlarmPanel): ghosted[0] += 1)
    await _frames(2)
    first.arm(null)
    first.step(5.0)
    assert_bool(network.general_alarm).is_false()
    assert_int(first.state).is_equal(AlarmPanel.State.DISABLED)
    assert_int(ghosted[0]).is_equal(1)
    second.arm(null)
    second.step(5.0)
    assert_bool(network.general_alarm).is_true()
    assert_int(ghosted[0]).is_equal(1)


func test_security_effects_scale_sector_configs() -> void:
    var effects := _state_with(["S2", "S3"]).build_effects()
    var config := effects.security(SecurityNetwork.DEFAULT_CONFIG)
    assert_float(config.alarm_arm_s).is_equal_approx(4.5, 0.0001)
    assert_float(config.camera_detect_time_near_s).is_equal_approx(0.8 * 1.3, 0.0001)
    assert_float(config.local_alert_radius_m).is_equal_approx(14.0 * 0.7, 0.0001)
    var squishy := effects.archetype(load("res://resources/enemies/squishy.tres"))
    assert_float(squishy.comm_radius_m).is_equal_approx(12.0 * 0.7, 0.0001)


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


func _press(code: Key) -> void:
    Input.parse_input_event(World.key_event(code, true))
    Input.parse_input_event(World.key_event(code, false))
    Input.flush_buffered_events()
    await get_tree().process_frame


## B5 · H17: the USB of a bought perk is delivered to the safehouse door and installed on the workbench
## (was: provisional arena USB station of B4).
func test_pc_buys_then_delivered_usb_installs_on_the_bench_and_restart_applies() -> void:
    var game = await _game()
    var terminal: ShopTerminal = game.terminal
    var bay: DeliveryBay = game.hideout.bay
    bay.delivery_delay_s = 0.1
    bay.usb_install_s = 0.2
    assert_bool(game.hideout.pc.action.call(game.player)).is_true()
    assert_bool(terminal.is_open()).is_true()
    assert_bool(game.player.input_enabled).is_false()
    # first firmware row is R1 (REFLEX header is skipped)
    await _press(KEY_F)
    assert_str(game.game_state.firmware_status("R1")).is_equal(SaveData.PURCHASED)
    assert_int(game.game_state.credits()).is_equal(1700)
    await _press(KEY_ESCAPE)
    assert_bool(terminal.is_open()).is_false()
    assert_bool(game.player.input_enabled).is_true()
    assert_float(game.restart_left).is_less_equal(0.0)  # buying alone changes nothing in game
    await _frames(15)  # the USB arrives at the door
    var package: DeliveryPackage = bay.packages.get("firmware:R1")
    assert_object(package).is_not_null()
    game.player.global_position = Vector3(-33.6, 1.0, -7.0)  # beside the workbench
    await _frames(2)
    assert_bool(bay.pick_up(package, game.player)).is_true()
    game.hideout.bench.interact(game.player)  # place the USB on the bench
    assert_str(game.game_state.delivery("firmware:R1").stage).is_equal(SaveData.BENCH)
    game.hideout.bench.interact(game.player)  # start the install
    assert_str(game.game_state.firmware_status("R1")).is_equal(SaveData.PURCHASED)
    await _frames(30)
    assert_str(game.game_state.firmware_status("R1")).is_equal(SaveData.INSTALLED)
    assert_float(game.player.stealth.walk_step_radius_m).is_equal(1.5)  # not mid-attempt
    assert_float(game.restart_left).is_greater(0.0)
    game.restart_left = -1.0
    var retry = await _game()  # next attempt = new scene instance
    assert_float(retry.player.stealth.walk_step_radius_m).is_equal_approx(1.5 * 0.7, 0.0001)


func test_terminal_swallows_world_keys_and_respec_needs_two_presses() -> void:
    var state := GameState.open(Fixture.path_in(save_dir))
    state.buy_firmware("A1")
    var game = await _game()
    game.player.health.auto_process = false
    game.player.take_damage(50)
    game.player.energy.set_energy(100)
    game.terminal.open(ShopTerminal.SHOP)
    Input.parse_input_event(World.key_event(KEY_E, true))
    Input.flush_buffered_events()
    await _frames(10)
    assert_float(game.player.health.health).is_equal(50.0)  # E does not heal behind the terminal
    assert_float(game.player.energy.energy).is_equal(100.0)
    Input.parse_input_event(World.key_event(KEY_E, false))
    await _press(KEY_R)
    assert_bool(game.terminal.respec_armed).is_true()
    assert_int(game.game_state.credits()).is_equal(1700)
    await _press(KEY_R)
    assert_int(game.game_state.credits()).is_equal(2000)
    assert_dict(game.game_state.data.firmware).is_empty()
    game.terminal.close()
    assert_float(game.restart_left).is_greater(0.0)
    game.restart_left = -1.0

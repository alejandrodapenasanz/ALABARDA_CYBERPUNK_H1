extends GdUnitTestSuite
## H08 · Energy and manual heal on the live player: hold E with real input, E next to objects never
## interacts while F does, kill rewards credited only to the player (weapon or deflected bullet), one
## per victim life, nothing while dead, no F extraction (SB-15, SB-18, SB-26, SB-28).

const World = preload("res://tests/gameplay/support/test_world.gd")
const Switch = preload("res://scripts/interaction/interactable_switch.gd")

var world: World
var player: PlayerController


func before_test() -> void:
    World.release_all()
    world = auto_free(World.new())
    add_child(world)
    world.add_floor()
    player = world.spawn_player()
    await _frames(15)


func after_test() -> void:
    World.release_all()


func _frames(count: int) -> void:
    for i in range(count):
        await get_tree().physics_frame


func _dummy(pos: Vector3, max_hp: float = 30.0) -> TargetDummy:
    var dummy := TargetDummy.new()
    dummy.max_health = max_hp
    world.add_child(dummy)
    dummy.global_position = pos
    return dummy


func _shoot_pistol() -> void:
    var pistol := player.weapon
    pistol.animation_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
    assert_bool(player.fire()).is_true()
    for step in range(40):
        pistol.animation_player.advance(1.0 / 120.0)
    await get_tree().process_frame


func test_hold_e_heals_with_real_input_and_spends_energy() -> void:
    player.take_damage(50.0)
    player.energy.set_energy(100.0)
    Input.action_press(InputActions.HEAL)
    await _frames(30)
    Input.action_release(InputActions.HEAL)
    await _frames(2)
    assert_float(player.health.health).is_between(60.0, 64.0)
    assert_float(player.energy.energy).is_between(86.0, 90.0)
    assert_float(player.health.health + player.energy.energy).is_equal_approx(150.0, 0.01)
    assert_bool(player.is_healing()).is_false()


func test_sb15_e_heals_next_to_object_and_never_interacts() -> void:
    var console: InteractableSwitch = Switch.new()
    world.add_child(console)
    console.global_position = Vector3(0, 1.5, -1.5)
    player.take_damage(20.0)
    player.energy.set_energy(50.0)
    await _frames(3)
    assert_object(player.focused_interactable).is_same(console)
    Input.action_press(InputActions.HEAL)
    await _frames(20)
    Input.action_release(InputActions.HEAL)
    assert_int(console.interaction_count).is_equal(0)
    assert_float(player.health.health).is_greater(80.0)
    assert_bool(player.try_interact()).is_true()
    assert_int(console.interaction_count).is_equal(1)


func test_sb18_player_kill_rewards_energy_once_per_life() -> void:
    var dummy := _dummy(Vector3(0, 0, -5))
    await _frames(2)
    var rewards := []
    player.kill_confirmed.connect(func(_v: HealthComponent, gained: float): rewards.append(gained))
    await _shoot_pistol()  # 30 damage = lethal for 30 HP (body shot at camera height hits head: also lethal)
    assert_bool(dummy.health.is_dead()).is_true()
    assert_float(player.energy.energy).is_equal(15.0)
    await _shoot_pistol()  # dead dummy: hitboxes disabled, no second reward
    assert_float(player.energy.energy).is_equal(15.0)
    dummy.revive()
    await _frames(2)
    await _shoot_pistol()
    assert_float(player.energy.energy).is_equal(30.0)
    assert_bool(rewards == [15.0, 15.0]).is_true()


func test_kills_by_other_sources_are_not_credited() -> void:
    var dummy := _dummy(Vector3(0, 0, -5))
    dummy.health.apply_damage(DamageInfo.create(100.0, DamageInfo.PROJECTILE, world))
    assert_bool(dummy.health.is_dead()).is_true()
    assert_float(player.energy.energy).is_equal(0.0)


func test_deflected_bullet_kill_is_credited_to_player() -> void:
    player.select_slot(0)
    for frame in range(60):
        if not player.weapon.attack_machine.is_busy():
            break
        await get_tree().process_frame
    var dummy := _dummy(Vector3(0, 0, -12), 10.0)
    await _frames(2)
    var shot := DamageProjectile.new()
    world.add_child(shot)
    shot.launch(Vector3(0, 1.5, -6), Vector3(0, 0, 1), DamageInfo.create(8.0, DamageInfo.PROJECTILE, null))
    player.set_secondary_held(true)
    for i in range(200):
        if not is_instance_valid(shot) or shot.finished:
            break
        shot.step(1.0 / 60.0)
    assert_bool(dummy.health.is_dead()).is_true()
    assert_float(player.energy.energy).is_equal(15.0)


func test_sb26_dead_player_gains_no_energy_and_cannot_heal() -> void:
    player.energy.set_energy(60.0)
    var dummy := _dummy(Vector3(0, 0, -5))
    player.take_damage(1000.0)
    dummy.health.apply_damage(DamageInfo.create(100.0, DamageInfo.HITSCAN, player))
    assert_float(player.energy.energy).is_equal(60.0)
    Input.action_press(InputActions.HEAL)
    await _frames(30)
    Input.action_release(InputActions.HEAL)
    assert_float(player.health.health).is_equal(0.0)
    assert_float(player.energy.energy).is_equal(60.0)
    assert_float(player.refill_from_elevator()).is_equal(0.0)


func test_sb27_elevator_interface_keeps_health() -> void:
    player.take_damage(70.0)
    player.energy.set_energy(20.0)
    player.refill_from_elevator()
    assert_float(player.energy.energy).is_equal(150.0)
    assert_float(player.health.health).is_equal(30.0)


func test_sb28_no_f_extraction_and_no_passive_energy() -> void:
    var dummy := _dummy(Vector3(0, 0, -1.5))
    await _frames(2)
    Input.action_press(InputActions.INTERACT)
    await _frames(60)
    Input.action_release(InputActions.INTERACT)
    assert_float(player.energy.energy).is_equal(0.0)
    assert_float(dummy.health.health).is_equal(30.0)


func test_live_frame_order_pauses_auto_regen_from_the_first_heal_frame() -> void:
    player.take_damage(50.0)
    player.energy.set_energy(100.0)
    player.health.time_since_damage = 10.0  # auto regen already eligible
    Input.action_press(InputActions.HEAL)
    await _frames(30)
    Input.action_release(InputActions.HEAL)
    # Every HP came from manual heal (1:1 with energy): no auto regen frame leaked in.
    assert_float(player.health.health + player.energy.energy).is_equal_approx(150.0, 0.01)

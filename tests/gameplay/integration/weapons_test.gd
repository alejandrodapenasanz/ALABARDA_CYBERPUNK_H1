extends GdUnitTestSuite
## H07 · Each weapon in a physics world: damage, pellets, double barrel, partial reload, infinite
## reserve, blocked fire during reload, melee reach/once per swing, headshots. Animations advanced
## manually so cadence is driven only by them.

const World = preload("res://tests/gameplay/support/test_world.gd")
const WeaponScript = preload("res://scripts/combat/weapon.gd")
const Slots = preload("res://scripts/player/weapon_slots.gd")

var world: World


func before_test() -> void:
    World.release_all()
    world = auto_free(World.new())
    add_child(world)
    world.add_floor()
    await _frames(2)


func after_test() -> void:
    World.release_all()


func _frames(count: int) -> void:
    for i in range(count):
        await get_tree().physics_frame


func _dummy(pos: Vector3, max_hp: float = 500.0) -> TargetDummy:
    var dummy := TargetDummy.new()
    dummy.max_health = max_hp
    world.add_child(dummy)
    dummy.global_position = pos
    return dummy


func _weapon(id: StringName, height: float = 0.8) -> Weapon:
    var weapon: Weapon = WeaponScript.new()
    weapon.data = Slots.data_for(id)
    world.add_child(weapon)
    weapon.global_position = Vector3(0, height, 0)
    weapon.animation_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
    return weapon


func _advance(weapon: Weapon, seconds: float) -> void:
    var step := 1.0 / 120.0
    var elapsed := 0.0
    while elapsed < seconds - 0.00001:
        weapon.animation_player.advance(step)
        elapsed += step
        await get_tree().process_frame


func _cycle(weapon: Weapon) -> void:
    await _advance(weapon, weapon.data.attack_anim_s + weapon.data.recovery_anim_s + 0.05)


func test_every_weapon_smoke_damages_target() -> void:
    var expected := {&"katana": 35.0, &"pistol_suppressed": 30.0, &"rifle_suppressed": 90.0,
            &"chainsword": 60.0, &"revolver": 75.0, &"shotgun_double": 96.0}
    for id in expected:
        var dummy := _dummy(Vector3(0, 0, -1.8))
        var weapon := _weapon(id)
        await _frames(2)
        var results := []
        weapon.fired.connect(func(r: Dictionary): results.append(r))
        assert_bool(weapon.trigger()).is_true()
        await _cycle(weapon)
        assert_int(results.size()).is_equal(1)
        assert_float(results[0].applied).is_equal(expected[id])
        assert_float(dummy.health.health).is_equal(500.0 - expected[id])
        assert_int(weapon.attack_machine.state).is_equal(AttackStateMachine.State.READY)
        weapon.free()
        dummy.free()
        await _frames(1)


func test_shotgun_both_barrels_and_single_shell() -> void:
    var dummy := _dummy(Vector3(0, 0, -1.8), 1000.0)
    var weapon := _weapon(&"shotgun_double")
    await _frames(2)
    var results := []
    weapon.fired.connect(func(r: Dictionary): results.append(r))
    assert_bool(weapon.secondary_fire()).is_true()
    await _cycle(weapon)
    assert_int(results[0].pellets).is_equal(16)
    assert_float(results[0].applied).is_equal(192.0)
    assert_int(weapon.attack_machine.ammo).is_equal(0)
    assert_bool(weapon.secondary_fire()).is_false()  # empty: starts reload instead
    assert_int(weapon.attack_machine.state).is_equal(AttackStateMachine.State.RELOAD)
    await _advance(weapon, weapon.data.reload_anim_s + 0.02)
    assert_int(weapon.attack_machine.ammo).is_equal(2)
    assert_bool(weapon.trigger()).is_true()  # one barrel
    await _cycle(weapon)
    assert_int(weapon.attack_machine.ammo).is_equal(1)
    assert_bool(weapon.secondary_fire()).is_true()  # only one shell left: fires one barrel
    await _cycle(weapon)
    assert_int(results[2].pellets).is_equal(8)
    assert_float(results[2].applied).is_equal(96.0)
    assert_int(weapon.attack_machine.ammo).is_equal(0)
    assert_float(dummy.health.health).is_equal(1000.0 - 192.0 - 96.0 - 96.0)


func test_secondary_does_nothing_on_weapons_without_double_barrel() -> void:
    for id in [&"pistol_suppressed", &"rifle_suppressed", &"revolver", &"katana", &"chainsword"]:
        var weapon := _weapon(id)
        assert_bool(weapon.secondary_fire()).is_false()
        assert_int(weapon.attack_machine.state).is_equal(AttackStateMachine.State.READY)
        weapon.free()


func test_partial_reload_and_infinite_reserve() -> void:
    var weapon := _weapon(&"pistol_suppressed")
    for shot in range(3):
        weapon.trigger()
        await _cycle(weapon)
    assert_int(weapon.attack_machine.ammo).is_equal(9)
    assert_bool(weapon.request_reload()).is_true()
    await _advance(weapon, weapon.data.reload_anim_s + 0.02)
    assert_int(weapon.attack_machine.ammo).is_equal(12)
    assert_bool(weapon.request_reload()).is_false()  # already full
    for cycle in range(15):  # reserve never runs out
        weapon.attack_machine.ammo = 0
        assert_bool(weapon.trigger()).is_false()
        await _advance(weapon, weapon.data.reload_anim_s + 0.02)
        assert_int(weapon.attack_machine.ammo).is_equal(12)


func test_fire_is_blocked_during_reload() -> void:
    var weapon := _weapon(&"revolver")
    weapon.attack_machine.ammo = 2
    assert_bool(weapon.request_reload()).is_true()
    await _advance(weapon, 0.3)
    assert_bool(weapon.trigger()).is_false()
    assert_int(weapon.attack_machine.ammo).is_equal(2)
    assert_int(weapon.attack_machine.state).is_equal(AttackStateMachine.State.RELOAD)


func test_interrupted_reload_adds_nothing() -> void:
    var weapon := _weapon(&"rifle_suppressed")
    weapon.attack_machine.ammo = 1
    weapon.request_reload()
    await _advance(weapon, weapon.data.reload_anim_s * 0.5)
    weapon.interrupt()
    await _advance(weapon, weapon.data.reload_anim_s)
    assert_int(weapon.attack_machine.ammo).is_equal(1)
    assert_int(weapon.attack_machine.state).is_equal(AttackStateMachine.State.READY)


func test_melee_needs_no_ammo_and_never_reloads() -> void:
    var weapon := _weapon(&"katana")
    assert_bool(weapon.request_reload()).is_false()
    for swing in range(10):
        assert_bool(weapon.trigger()).is_true()
        await _cycle(weapon)
    assert_int(weapon.attack_machine.state).is_equal(AttackStateMachine.State.READY)


func test_melee_reach_is_limited() -> void:
    var dummy := _dummy(Vector3(0, 0, -4.0))
    var weapon := _weapon(&"chainsword")
    await _frames(2)
    weapon.trigger()
    await _cycle(weapon)
    assert_float(dummy.health.health).is_equal(500.0)


func test_melee_hits_each_target_once_per_swing() -> void:
    var left := _dummy(Vector3(-0.5, 0, -1.6))
    var right := _dummy(Vector3(0.5, 0, -1.6))
    var weapon := _weapon(&"katana")
    await _frames(2)
    weapon.trigger()
    await _cycle(weapon)
    assert_float(left.health.health).is_equal(465.0)
    assert_float(right.health.health).is_equal(465.0)


func test_headshots_use_the_head_zone_multiplier() -> void:
    for pair in [[&"pistol_suppressed", 60.0], [&"revolver", 150.0], [&"rifle_suppressed", 180.0]]:
        var dummy := _dummy(Vector3(0, 0, -5))
        var weapon := _weapon(pair[0], 1.72)
        await _frames(2)
        weapon.trigger()
        await _cycle(weapon)
        assert_float(dummy.health.health).is_equal(500.0 - pair[1])
        weapon.free()
        dummy.free()
        await _frames(1)


func test_shotgun_spread_loses_pellets_at_long_range() -> void:
    var dummy := _dummy(Vector3(0, 0, -25), 1000.0)
    var weapon := _weapon(&"shotgun_double")
    await _frames(2)
    var results := []
    weapon.fired.connect(func(r: Dictionary): results.append(r))
    weapon.trigger()
    await _cycle(weapon)
    assert_int(results[0].hits).is_less(8)
    assert_int(results[0].hits).is_greater(0)

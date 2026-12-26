extends GdUnitTestSuite
## D-106 · Syringe heal in first person: holding E (while HP is recovered) brings the left hand with
## the syringe up; a two-handed weapon releases its left hand and cannot fire or reload, a one-handed
## weapon keeps firing; on release the syringe lowers and the left hand returns to the grip.

const World = preload("res://tests/support/test_world.gd")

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


func _equip(id: StringName) -> void:
    var slots := player.weapon_slots
    var idx: int = slots.loadout.find(id)
    if idx < 0:
        slots.assign(0, id)
        idx = 0
    if slots.equipped_slot != idx:
        slots.select(idx)
    await _frames(40)


func _start_heal() -> void:
    player.take_damage(60.0)
    player.energy.set_energy(150.0)
    Input.action_press(InputActions.HEAL)
    await _frames(20)


func test_syringe_hidden_until_heal_and_raised_while_healing() -> void:
    assert_object(player.heal_syringe).is_not_null()
    assert_bool(player.heal_syringe.visible).is_false()
    assert_object(player.heal_syringe.syringe).is_not_null()
    await _start_heal()
    assert_bool(player.is_healing()).is_true()
    assert_bool(player.heal_syringe.visible).is_true()
    assert_bool(player.heal_syringe.is_raised()).is_true()
    Input.action_release(InputActions.HEAL)
    await _frames(30)
    assert_bool(player.heal_syringe.visible).is_false()


func test_syringe_shows_on_e_even_with_nothing_to_heal() -> void:
    # full HP and no energy: nothing is healed, but pressing E still brings the syringe up
    player.energy.set_energy(0.0)
    Input.action_press(InputActions.HEAL)
    await _frames(20)
    assert_bool(player.is_healing()).is_false()
    assert_bool(player.is_using_syringe()).is_true()
    assert_bool(player.heal_syringe.visible).is_true()
    assert_float(player.health.health).is_equal(100.0)
    Input.action_release(InputActions.HEAL)
    await _frames(30)
    assert_bool(player.heal_syringe.visible).is_false()


func test_two_handed_weapon_releases_left_hand_and_cannot_fire() -> void:
    await _equip(&"shotgun_double")
    assert_bool(player.weapon.is_one_handed()).is_false()
    await _start_heal()
    assert_bool(player.hands_busy()).is_true()
    assert_bool(player.weapon.is_support_hand_free()).is_true()
    assert_bool(player.fire()).is_false()
    assert_bool(player.reload()).is_false()
    Input.action_release(InputActions.HEAL)
    await _frames(30)
    assert_bool(player.hands_busy()).is_false()
    assert_bool(player.weapon.is_support_hand_free()).is_false()


func test_one_handed_weapon_keeps_firing_while_healing() -> void:
    await _equip(&"pistol_suppressed")
    assert_bool(player.weapon.is_one_handed()).is_true()
    await _start_heal()
    assert_bool(player.heal_syringe.visible).is_true()
    assert_bool(player.hands_busy()).is_false()
    assert_bool(player.fire()).is_true()
    Input.action_release(InputActions.HEAL)


func test_new_one_handed_pistols_count_as_one_handed() -> void:
    for id: StringName in [&"tec9", &"deagle"]:
        await _equip(id)
        assert_bool(player.weapon.is_one_handed()).override_failure_message(str(id)).is_true()
    for id: StringName in [&"mac10", &"smg_suppressed"]:
        await _equip(id)
        assert_bool(player.weapon.is_one_handed()).override_failure_message(str(id)).is_false()

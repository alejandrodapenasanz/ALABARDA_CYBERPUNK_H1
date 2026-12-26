extends GdUnitTestSuite
## H07 · Slots 1/2/3 on the live player (CT-07..CT-10): initial loadout, holster to unarmed, draw,
## direct switch without forced unarmed state, ignored presses mid-transition, empty slot, no
## duplicates (D-033), ammo per weapon, interrupted reload, wall-blocked switch (D-030), armory.

const World = preload("res://tests/support/test_world.gd")
const Slots = preload("res://scripts/player/weapon_slots.gd")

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


func _settle() -> void:
    for frame in range(90):
        if player.weapon == null or not player.weapon.attack_machine.is_busy():
            return
        await get_tree().process_frame


func test_ct07_initial_loadout_and_spawn_slot() -> void:
    var slots := player.weapon_slots
    assert_bool(slots.loadout == [&"katana", &"pistol_suppressed", &"shotgun_double"]).is_true()
    assert_int(slots.equipped_slot).is_equal(1)
    assert_str(String(player.weapon.data.id)).is_equal("pistol_suppressed")
    assert_bool(player.weapon.visible).is_true()
    assert_bool(slots.weapons[0].visible).is_false()
    assert_bool(slots.weapons[2].visible).is_false()
    assert_vector(player.weapon.position).is_equal_approx(Vector3(0.32, -0.28, -0.55), Vector3.ONE * 0.00001)


func test_ct07_same_slot_holsters_then_draws() -> void:
    var changes := []
    player.weapon_equipped.connect(func(slot: int, _w: Weapon): changes.append(slot))
    assert_bool(player.select_slot(1)).is_true()
    assert_int(player.weapon.attack_machine.state).is_equal(AttackStateMachine.State.HOLSTER)
    await _settle()
    await _frames(2)
    assert_object(player.weapon).is_null()
    assert_int(player.weapon_slots.equipped_slot).is_equal(-1)
    assert_bool(player.fire()).is_false()
    assert_bool(player.reload()).is_false()
    assert_bool(player.select_slot(0)).is_true()
    assert_str(String(player.weapon.data.id)).is_equal("katana")
    assert_int(player.weapon.attack_machine.state).is_equal(AttackStateMachine.State.DRAW)
    await _settle()
    assert_int(player.weapon.attack_machine.state).is_equal(AttackStateMachine.State.READY)
    assert_bool(changes == [-1, 0]).is_true()


func test_ct08_direct_switch_has_no_unarmed_step() -> void:
    var changes := []
    player.weapon_equipped.connect(func(slot: int, _w: Weapon): changes.append(slot))
    var pistol := player.weapon
    assert_bool(player.select_slot(2)).is_true()
    assert_str(String(player.weapon.data.id)).is_equal("shotgun_double")
    assert_bool(pistol.visible).is_false()
    assert_int(pistol.attack_machine.state).is_equal(AttackStateMachine.State.READY)
    await _settle()
    assert_bool(player.select_slot(0)).is_true()
    await _settle()
    assert_bool(changes == [2, 0]).is_true()


func test_ct09_presses_mid_transition_are_ignored() -> void:
    assert_bool(player.select_slot(2)).is_true()
    assert_int(player.weapon.attack_machine.state).is_equal(AttackStateMachine.State.DRAW)
    assert_bool(player.select_slot(0)).is_false()
    assert_bool(player.select_slot(2)).is_false()
    assert_str(String(player.weapon.data.id)).is_equal("shotgun_double")
    await _settle()
    player.weapon.animation_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
    assert_bool(player.fire()).is_true()
    assert_bool(player.select_slot(1)).is_false()  # not during ATTACK
    assert_int(player.weapon_slots.equipped_slot).is_equal(2)


func test_ct09_empty_slot_does_not_block() -> void:
    var mount := Node3D.new()
    world.add_child(mount)
    var slots: WeaponSlots = Slots.new()
    world.add_child(slots)
    var excluded: Array[RID] = []
    var loadout: Array[StringName] = [&"katana", &"", &"revolver"]
    slots.setup(mount, mount, null, excluded, loadout, 0)
    assert_bool(slots.select(1)).is_false()
    assert_int(slots.equipped_slot).is_equal(0)
    assert_str(slots.display_name(1)).is_equal("EMPTY")
    assert_bool(slots.select(-1)).is_false()
    assert_bool(slots.select(3)).is_false()


func test_duplicates_are_rejected() -> void:
    var slots := player.weapon_slots
    assert_bool(slots.assign(0, &"pistol_suppressed")).is_false()
    assert_bool(slots.assign(2, &"katana")).is_false()
    assert_bool(slots.assign(1, &"unknown")).is_false()
    for slot in range(3):
        var candidate := slots.next_free_id(slot)
        for other in range(3):
            if other != slot:
                assert_str(String(candidate)).is_not_equal(String(slots.loadout[other]))
    assert_bool(slots.assign(2, &"chainsword")).is_true()
    assert_str(slots.display_name(2)).is_equal("CHAINSWORD")


func test_three_melee_weapons_are_allowed() -> void:
    var slots := player.weapon_slots
    assert_bool(slots.assign(2, &"chainsword")).is_true()
    assert_bool(slots.assign(1, &"rifle_suppressed")).is_true()
    var mount := Node3D.new()
    world.add_child(mount)
    var free_slots: WeaponSlots = Slots.new()
    world.add_child(free_slots)
    var excluded: Array[RID] = []
    var melee: Array[StringName] = [&"katana", &"chainsword", &""]
    free_slots.setup(mount, mount, null, excluded, melee, 0)
    assert_bool(free_slots.loadout == [&"katana", &"chainsword", &""]).is_true()


func test_ct10_ammo_persists_per_weapon_and_reload_is_cancelled_by_switch() -> void:
    var pistol := player.weapon
    pistol.animation_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
    for shot in range(2):
        player.fire()
        for step in range(40):
            pistol.animation_player.advance(1.0 / 120.0)
        await get_tree().process_frame
    assert_int(pistol.attack_machine.ammo).is_equal(10)
    assert_bool(player.reload()).is_true()
    pistol.animation_player.advance(0.3)
    assert_bool(player.select_slot(2)).is_true()  # switch mid-reload
    await _settle()
    assert_bool(player.select_slot(1)).is_true()
    await _settle()
    assert_object(player.weapon).is_same(pistol)
    assert_int(pistol.attack_machine.ammo).is_equal(10)


func test_switch_is_refused_when_longer_weapon_would_cross_wall() -> void:
    world.add_block(Vector3(0, 1.5, -1.25), Vector3(6, 3, 0.1))
    await _frames(2)
    Input.action_press(InputActions.MOVE_FORWARD)
    await _frames(40)
    Input.action_release(InputActions.MOVE_FORWARD)
    await _frames(2)
    var blocked := []
    player.weapon_switch_blocked.connect(func(slot: int): blocked.append(slot))
    assert_bool(player.select_slot(2)).is_false()  # shotgun is longer than the pistol
    assert_bool(blocked == [2]).is_true()
    assert_str(String(player.weapon.data.id)).is_equal("pistol_suppressed")
    Input.action_press(InputActions.MOVE_BACK)
    await _frames(30)
    Input.action_release(InputActions.MOVE_BACK)
    assert_bool(player.select_slot(2)).is_true()


func test_armory_cycles_equipped_slot_without_duplicates() -> void:
    assert_bool(player.cycle_equipped_weapon()).is_true()
    assert_str(String(player.weapon.data.id)).is_equal("rifle_suppressed")
    await _settle()
    assert_bool(player.cycle_equipped_weapon()).is_true()
    assert_str(String(player.weapon.data.id)).is_equal("chainsword")
    await _settle()
    assert_bool(player.cycle_equipped_weapon()).is_true()
    assert_str(String(player.weapon.data.id)).is_equal("revolver")
    await _settle()
    assert_bool(player.cycle_equipped_weapon()).is_true()  # skips shotgun (slot 3)
    assert_str(String(player.weapon.data.id)).is_equal("uzi")
    await _settle()
    for id in ["smg_suppressed", "tec9", "deagle", "mac10"]:  # D-106
        assert_bool(player.cycle_equipped_weapon()).is_true()
        assert_str(String(player.weapon.data.id)).is_equal(id)
        await _settle()
    assert_bool(player.cycle_equipped_weapon()).is_true()  # skips katana (slot 1)
    assert_str(String(player.weapon.data.id)).is_equal("pistol_suppressed")


func test_rifle_scope_while_held_and_slower_look() -> void:
    player.weapon_slots.assign(1, &"rifle_suppressed")
    await _settle()
    player.set_secondary_held(true)
    assert_bool(player.is_scoped()).is_true()
    assert_float(player.camera.fov).is_equal(30.0)
    var yaw := player.rotation.y
    player.look(Vector2(100, 0))
    var scoped_turn := absf(player.rotation.y - yaw)
    player.set_secondary_held(false)
    assert_bool(player.is_scoped()).is_false()
    yaw = player.rotation.y
    player.look(Vector2(100, 0))
    assert_float(scoped_turn).is_less(absf(player.rotation.y - yaw))
    player.weapon.attack_machine.ammo = 2
    player.reload()
    player.set_secondary_held(true)
    assert_bool(player.is_scoped()).is_false()  # no scope while reloading


func test_dead_player_cannot_switch_or_reload() -> void:
    player.take_damage(1000.0)
    assert_bool(player.select_slot(0)).is_false()
    assert_bool(player.reload()).is_false()
    assert_bool(player.secondary_fire()).is_false()
    assert_bool(player.cycle_equipped_weapon()).is_false()


func test_each_pistol_emits_one_temporary_casing_only_on_a_confirmed_shot() -> void:
    var ids: Array[StringName] = [&"pistol_suppressed"]
    ids.append_array(Slots.extra_range_pistols())
    for id in ids:
        assert_bool(player.pick_up_weapon(id)).is_true()
        await _settle()
        var weapon := player.weapon
        var animator := weapon.animation_player
        animator.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
        weapon.attack_machine.ammo = 1
        assert_bool(weapon.trigger()).is_true()
        assert_object(weapon.get_node_or_null("PistolCasing")).is_null()
        animator.advance(weapon.data.hit_time_s + 0.001)
        var casing := weapon.get_node_or_null("PistolCasing") as MeshInstance3D
        assert_object(casing).is_not_null()
        if casing == null:
            return
        assert_bool(casing.top_level).is_true()
        assert_bool(casing.get_meta("viewmodel_effect", false)).is_true()
        var start := casing.global_transform
        weapon.attack_machine.anim_hit_event()
        assert_bool(weapon.trigger()).is_false()
        await _frames(4)
        assert_int(weapon.get_children().filter(func(node): return node.get_meta("viewmodel_effect", false)).size()).is_equal(1)
        assert_bool(casing.global_position.is_equal_approx(start.origin)).is_false()
        assert_bool(casing.global_basis.is_equal_approx(start.basis)).is_false()
        weapon.interrupt()
        assert_bool(weapon.trigger()).is_false()
        await _frames(42)
        assert_bool(is_instance_valid(casing)).is_false()
        assert_object(weapon.get_node_or_null("PistolCasing")).is_null()
        weapon.interrupt()


func test_heavy_framing_follows_fov_and_restores_the_same_grip_and_wall_bounds() -> void:
    var settings := GameSettings.defaults()
    # D-089 · the Hudson is the default suppressed pistol: it is already in hand at spawn
    assert_str(player.weapon.data.pistol_model).is_equal("HUDSON")
    await _settle()
    var hudson := player.weapon.rigged_viewmodel.bounds as AABB
    settings.set_fov(GameSettings.FOV_RANGE.x)
    player.apply_settings(settings)
    assert_bool(hudson.is_equal_approx(player.weapon.rigged_viewmodel.bounds)).is_true()
    assert_bool(player.pick_up_weapon(&"heavy_pistol")).is_true()
    await _settle()
    var heavy := player.weapon
    var rig := heavy.rigged_viewmodel as Weapon.RiggedViewmodel
    var view := heavy.model.get_node("Local_pistol_suppressed") as Node3D
    var narrow := view.transform
    var narrow_bounds := rig.bounds
    var wall_corner: Vector3 = player.wall_guard.points[0]
    settings.set_fov(PlayerController.DEFAULT_FOV)
    player.apply_settings(settings)
    var shift := view.position - narrow.origin
    assert_float(shift.x).is_greater(0.0)
    assert_bool(shift.is_equal_approx(rig.bounds.position - narrow_bounds.position)).is_true()
    assert_bool(shift.is_equal_approx(player.wall_guard.points[0] - wall_corner)).is_true()
    settings.set_fov(GameSettings.FOV_RANGE.x)
    player.apply_settings(settings)
    player.apply_settings(settings)
    assert_bool(view.transform.is_equal_approx(narrow)).is_true()
    assert_bool(rig.bounds.is_equal_approx(narrow_bounds)).is_true()
    assert_bool(wall_corner.is_equal_approx(player.wall_guard.points[0])).is_true()


func test_hudson_laser_dot_lands_on_the_camera_ray_and_other_pistols_have_none() -> void:
    # D-089 · the Hudson is the default pistol (slot 2); the other two range pistols carry no laser
    for id in Slots.extra_range_pistols():
        assert_bool(player.pick_up_weapon(id)).is_true()
        await _settle()
        assert_object(player.weapon.rigged_viewmodel.get("laser")).override_failure_message(String(id)).is_null()
    assert_bool(player.pick_up_weapon(&"pistol_suppressed")).is_true()
    await _settle()
    assert_str(player.weapon.data.pistol_model).is_equal("HUDSON")
    world.add_block(Vector3(0, 1.5, -6.0), Vector3(12, 6, 0.2))
    await _frames(2)
    var laser: Node3D = player.weapon.rigged_viewmodel.laser
    assert_object(laser).is_not_null()
    assert_str(laser.get_parent().name).is_equal("Kick")
    laser.update_aim()
    var camera := player.weapon.aim_node
    var ray := -camera.global_basis.z.normalized()
    var offset: Vector3 = laser.dot.global_position - camera.global_position
    assert_bool(laser.dot.visible).is_true()
    assert_bool(laser.beam.visible).is_true()
    assert_float(offset.cross(ray).length()).is_less(0.03)
    assert_float(offset.dot(ray)).is_between(4.0, 6.5)
    # D-082 fix: the beam must point at the dot whatever the player's yaw (it skewed sideways).
    world.add_block(Vector3(-6.0, 1.5, 0), Vector3(0.2, 6, 12))
    for yaw in [0.0, PI * 0.5, PI * 0.25]:
        player.rotation.y = yaw
        await _frames(2)
        laser.update_aim()
        var start: Vector3 = laser.beam.global_position
        var tip: Vector3 = laser.beam.global_transform * Vector3(0, 0, -1)
        var toward: Vector3 = (laser.dot.global_position - start).normalized()
        assert_bool(laser.dot.visible).is_true()
        assert_float((tip - start).normalized().dot(toward)).is_greater(0.999)
        assert_float(laser.beam.global_basis.x.length()).is_less(0.01)
    player.weapon.visible = false
    laser.dot.visible = false
    laser.update_aim()
    assert_bool(laser.dot.visible).is_false()


func test_range_pistols_can_share_a_loadout_without_changing_the_catalog() -> void:
    var slots := player.weapon_slots
    var primary := Slots.data_for(&"pistol_suppressed")
    var original := primary.pistol_model
    var extras := Slots.extra_range_pistols()
    assert_int(extras.size()).is_equal(2)
    assert_bool(slots.assign(0, extras[0])).is_true()
    assert_bool(slots.assign(2, extras[1])).is_true()
    var models: Array[String] = []
    for weapon in slots.weapons:
        models.append(weapon.data.pistol_model)
    for model in ["BERETTA_M9", "HEAVY_PISTOL", "HUDSON"]:
        assert_int(models.count(model)).is_equal(1)
    assert_bool(slots.is_valid_assignment(2, extras[0])).is_false()
    assert_bool(slots.is_valid_assignment(0, StringName(original.to_lower()))).is_false()
    assert_bool(slots.replace_loadout(slots.loadout)).is_false()
    assert_str(primary.pistol_model).is_equal(original)


func test_selected_slot_survives_holster_and_receives_pickup() -> void:
    assert_bool(player.select_slot(0)).is_true()
    await _settle()
    assert_bool(player.select_slot(0)).is_true()
    await _settle()
    await _frames(2)
    assert_object(player.weapon).is_null()
    assert_int(player.weapon_slots.selected_slot).is_equal(0)
    assert_bool(player.pick_up_weapon(&"revolver")).is_true()
    assert_int(player.weapon_slots.equipped_slot).is_equal(0)
    assert_str(String(player.weapon.data.id)).is_equal("revolver")
    assert_str(String(player.weapon_slots.loadout[1])).is_equal("pistol_suppressed")


func test_pickup_rejects_duplicate_busy_dead_and_wall_without_losing_loadout() -> void:
    var before := player.weapon_slots.loadout.duplicate()
    assert_bool(player.pick_up_weapon(&"katana")).is_false()
    assert_bool(player.weapon_slots.loadout == before).is_true()
    player.weapon.animation_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
    player.fire()
    assert_bool(player.pick_up_weapon(&"revolver")).is_false()
    player.weapon.interrupt()
    world.add_block(Vector3(0, 1.5, -1.25), Vector3(6, 3, 0.1))
    await _frames(2)
    Input.action_press(InputActions.MOVE_FORWARD)
    await _frames(40)
    Input.action_release(InputActions.MOVE_FORWARD)
    await _frames(2)
    assert_bool(player.pick_up_weapon(&"rifle_suppressed")).is_false()
    assert_bool(player.weapon_slots.loadout == before).is_true()
    player.take_damage(1000)
    assert_bool(player.pick_up_weapon(&"revolver")).is_false()

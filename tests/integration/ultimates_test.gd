extends GdUnitTestSuite
## H09 · Ultimates on the live player: threshold 99/100/150, consume all, duration only, one active,
## Dead Eye separate clocks (projectiles slow, player normal), Aimbot occlusion/cone/no auto-fire,
## Overdrive firearms only with animation cadence, restoration on end, death and tree exit (SB-23/24/26).
## D-091 · Dead Eye with a firearm is mark-and-execute (world 10 %, player still, LMB marks, Q or time
## out fires one shot per mark, no magazine round); with melee/unarmed it keeps the D-009 slowdown.
## Living targets get a white outline (material_overlay) that is removed on end.

const World = preload("res://tests/support/test_world.gd")

var world: World
var player: PlayerController


func before_test() -> void:
    World.release_all()
    WorldClock.reset()
    world = auto_free(World.new())
    add_child(world)
    world.add_floor()
    player = world.spawn_player()
    await _frames(15)


func after_test() -> void:
    World.release_all()
    WorldClock.reset()


func _frames(count: int) -> void:
    for i in range(count):
        await get_tree().physics_frame


func _dummy(pos: Vector3, max_hp: float = 500.0) -> TargetDummy:
    var dummy := TargetDummy.new()
    dummy.max_health = max_hp
    world.add_child(dummy)
    dummy.global_position = pos
    return dummy


func test_sb23_threshold_99_100_and_hp_independent() -> void:
    player.energy.set_energy(99.0)
    assert_bool(player.activate_ultimate()).is_false()
    assert_float(player.energy.energy).is_equal(99.0)
    player.take_damage(99.0)  # 1 HP left: still allowed
    player.energy.set_energy(100.0)
    assert_bool(player.activate_ultimate()).is_true()
    assert_float(player.energy.energy).is_equal(0.0)
    assert_float(player.ultimate.duration).is_equal_approx(6.0, 0.0001)


func test_sb24_consumes_all_and_duration_uses_energy_before() -> void:
    for pair in [[100.0, 6.0], [125.0, 8.0], [150.0, 10.0]]:
        player.ultimate.end()
        player.energy.set_energy(pair[0])
        var seen := []
        var callback := func(_id: StringName, seconds: float, before: float): seen.append([seconds, before])
        player.ultimate.activated.connect(callback)
        assert_bool(player.activate_ultimate()).is_true()
        player.ultimate.activated.disconnect(callback)
        assert_float(player.energy.energy).is_equal(0.0)
        assert_float(seen[0][0]).is_equal_approx(pair[1], 0.0001)
        assert_float(seen[0][1]).is_equal(pair[0])


func test_only_one_ultimate_active_and_no_switch_while_active() -> void:
    player.energy.set_energy(150.0)
    assert_bool(player.activate_ultimate()).is_true()
    # D-091: Q during Dead Eye marking now fires the marks, so the second activation is checked on the controller.
    assert_bool(player.ultimate.activate()).is_false()
    assert_bool(player.ultimate.cycle_equipped()).is_false()
    player.ultimate.end()
    assert_bool(player.ultimate.cycle_equipped()).is_true()
    assert_str(String(player.ultimate.equipped)).is_equal("aimbot")


func test_ultimate_ends_after_duration_and_restores() -> void:
    player.energy.set_energy(100.0)
    player.activate_ultimate()  # pistol equipped: Dead Eye marking (D-091); no marks → ends at time out
    assert_float(WorldClock.scale).is_equal(0.1)
    var ended := []
    player.ultimate.ended.connect(func(id: StringName): ended.append(id))
    player.ultimate.tick(5.9)
    assert_bool(player.ultimate.is_active()).is_true()
    player.ultimate.tick(0.2)
    assert_bool(player.ultimate.is_active()).is_false()
    assert_float(WorldClock.scale).is_equal(1.0)
    assert_bool(ended == [&"dead_eye"]).is_true()


func _equip_melee() -> void:
    player.select_slot(0)
    for frame in range(60):
        if not player.weapon.attack_machine.is_busy():
            break
        await get_tree().process_frame


func test_dead_eye_slows_projectiles_but_not_player() -> void:
    await _equip_melee()  # D-091: the classic slowdown with a free player is the melee/unarmed mode
    var normal := DamageProjectile.new()
    world.add_child(normal)
    normal.launch(Vector3(0, 5, 0), Vector3(1, 0, 0), DamageInfo.create(1.0, DamageInfo.PROJECTILE))
    for i in range(30):
        normal.step(1.0 / 60.0)
    var normal_distance := normal.global_position.distance_to(Vector3(0, 5, 0))
    var start := player.global_position
    Input.action_press(InputActions.MOVE_FORWARD)
    await _frames(20)
    Input.action_release(InputActions.MOVE_FORWARD)
    await _frames(15)
    var walk_normal := player.global_position.distance_to(start)
    player.energy.set_energy(150.0)
    player.activate_ultimate()  # Dead Eye with the katana: classic slowdown (D-009/D-091)
    var slow := DamageProjectile.new()
    world.add_child(slow)
    slow.launch(Vector3(0, 5, 0), Vector3(1, 0, 0), DamageInfo.create(1.0, DamageInfo.PROJECTILE))
    for i in range(30):
        slow.step(1.0 / 60.0)
    assert_float(slow.global_position.distance_to(Vector3(0, 5, 0))).is_equal_approx(normal_distance * 0.5, 0.001)
    start = player.global_position
    Input.action_press(InputActions.MOVE_FORWARD)
    await _frames(20)
    Input.action_release(InputActions.MOVE_FORWARD)
    await _frames(15)
    assert_float(player.global_position.distance_to(start)).is_equal_approx(walk_normal, 0.15)
    assert_float(player.ultimate.time_left).is_less(10.0)  # its own timer runs in real time


func test_dead_eye_works_with_melee_too() -> void:
    await _equip_melee()
    player.energy.set_energy(100.0)
    assert_bool(player.activate_ultimate()).is_true()
    assert_float(WorldClock.scale).is_equal(0.5)
    assert_bool(player.ultimate.is_marking()).is_false()
    assert_bool(player.ultimate.locks_player()).is_false()
    assert_bool(player.mark_dead_eye()).is_false()


func _aim_at(point: Vector3) -> void:
    for i in range(6):
        player.ultimate._turn_toward(point, PI)


func _dead_eye_marking() -> void:
    player.energy.set_energy(150.0)
    assert_bool(player.activate_ultimate()).is_true()
    assert_bool(player.ultimate.is_marking()).is_true()


func _await_ultimate_end(max_frames: int = 120) -> void:
    for frame in range(max_frames):
        if not player.ultimate.is_active():
            return
        await get_tree().physics_frame


func test_dead_eye_firearm_marks_then_q_fires_one_shot_per_mark() -> void:
    var dummy := _dummy(Vector3(0, 0, -10))
    await _frames(2)
    var ammo_before: int = player.weapon.attack_machine.ammo
    await _dead_eye_marking()
    assert_float(WorldClock.scale).is_equal(0.1)
    assert_bool(player.ultimate.locks_player()).is_true()
    _aim_at(dummy.head_hitbox.aim_point())
    assert_bool(player.mark_dead_eye()).is_true()
    _aim_at(dummy.body_hitbox.aim_point())
    assert_bool(player.mark_dead_eye()).is_true()
    assert_int(player.ultimate.marks.size()).is_equal(2)
    assert_bool(player.ultimate.marks[0].target == dummy.head_hitbox).is_true()
    assert_float(dummy.health.health).is_equal(500.0)  # marking never shoots
    var fired := []
    player.ultimate.mark_fired.connect(func(_mark: Dictionary, result: Dictionary): fired.append(result))
    assert_bool(player.activate_ultimate()).is_true()  # Q again: fire now
    assert_bool(player.ultimate.is_executing()).is_true()
    await _await_ultimate_end()
    assert_bool(player.ultimate.is_active()).is_false()
    assert_int(fired.size()).is_equal(2)
    assert_str(String(fired[0].zone)).is_equal(String(DamageInfo.ZONE_HEAD))
    assert_str(String(fired[1].zone)).is_equal(String(DamageInfo.ZONE_BODY))
    assert_float(dummy.health.health).is_equal_approx(500.0 - 30.0 * Hitbox.HEAD_MULTIPLIER_PROVISIONAL - 30.0, 0.01)
    assert_int(player.weapon.attack_machine.ammo).is_equal(ammo_before)  # the burst spends no rounds
    assert_float(WorldClock.scale).is_equal(1.0)


func test_dead_eye_unlimited_marks() -> void:
    var dummy := _dummy(Vector3(0, 0, -10))
    await _frames(2)
    await _dead_eye_marking()
    _aim_at(dummy.body_hitbox.aim_point())
    for i in range(player.weapon.attack_machine.magazine_size + 5):
        assert_bool(player.mark_dead_eye()).is_true()
    assert_int(player.ultimate.marks.size()).is_equal(player.weapon.attack_machine.magazine_size + 5)


func test_dead_eye_time_out_fires_the_marks() -> void:
    var dummy := _dummy(Vector3(0, 0, -10))
    await _frames(2)
    await _dead_eye_marking()
    _aim_at(dummy.body_hitbox.aim_point())
    player.mark_dead_eye()
    player.ultimate.tick(player.ultimate.duration + 0.05)
    assert_bool(player.ultimate.is_executing()).is_true()
    await _await_ultimate_end()
    assert_float(dummy.health.health).is_equal_approx(470.0, 0.01)


func test_dead_eye_without_marks_ends_on_q() -> void:
    await _dead_eye_marking()
    assert_bool(player.activate_ultimate()).is_true()
    assert_bool(player.ultimate.is_active()).is_false()
    assert_float(WorldClock.scale).is_equal(1.0)


func test_dead_eye_skips_marks_on_targets_already_dead() -> void:
    var dummy := _dummy(Vector3(0, 0, -10), 40.0)
    await _frames(2)
    await _dead_eye_marking()
    _aim_at(dummy.head_hitbox.aim_point())
    player.mark_dead_eye()
    player.mark_dead_eye()
    var fired := []
    player.ultimate.mark_fired.connect(func(mark: Dictionary, _result: Dictionary): fired.append(mark))
    player.activate_ultimate()
    var marks := player.ultimate.marks.duplicate()
    await _await_ultimate_end()
    assert_bool(dummy.health.is_dead()).is_true()
    assert_int(fired.size()).is_equal(1)
    assert_bool(marks[1].skipped).is_true()


func test_dead_eye_mark_rides_on_its_target() -> void:
    var dummy := _dummy(Vector3(0, 0, -10))
    await _frames(2)
    await _dead_eye_marking()
    _aim_at(dummy.head_hitbox.aim_point())
    player.mark_dead_eye()
    var before := player.ultimate.mark_point(player.ultimate.marks[0])
    dummy.global_position += Vector3(1.0, 0.0, 0.0)
    var after := player.ultimate.mark_point(player.ultimate.marks[0])
    assert_float(after.x - before.x).is_equal_approx(1.0, 0.001)


func test_dead_eye_marking_holds_the_player_still() -> void:
    await _dead_eye_marking()
    var start := player.global_position
    Input.action_press(InputActions.MOVE_FORWARD)
    await _frames(20)
    Input.action_release(InputActions.MOVE_FORWARD)
    assert_float(Vector2(player.global_position.x - start.x, player.global_position.z - start.z).length()).is_less(0.05)
    assert_bool(player.select_slot(0)).is_false()
    assert_bool(player.reload()).is_false()
    assert_bool(player.ultimate.is_marking()).is_true()


func test_dead_eye_outlines_living_targets_and_restores() -> void:
    var dummy := _dummy(Vector3(0, 0, -10))
    var corpse := _dummy(Vector3(3, 0, -10), 10.0)
    await _frames(2)
    corpse.health.apply_damage(DamageInfo.create(100.0, DamageInfo.HITSCAN))
    var meshes: Array = []
    for child in dummy.get_children():
        if child is MeshInstance3D:
            meshes.append(child)
    await _dead_eye_marking()
    assert_bool(player.ultimate.is_outlined(dummy)).is_true()
    assert_bool(player.ultimate.is_outlined(corpse)).is_false()
    for mesh in meshes:
        assert_object(mesh.material_overlay).is_not_null()
    player.ultimate.end()
    for mesh in meshes:
        assert_object(mesh.material_overlay).is_null()


func test_sb26_death_ends_ultimate_and_restores_clock() -> void:
    player.energy.set_energy(150.0)
    player.activate_ultimate()
    player.take_damage(1000.0)
    assert_bool(player.ultimate.is_active()).is_false()
    assert_float(WorldClock.scale).is_equal(1.0)
    player.energy.blocked = false
    player.energy.set_energy(150.0)
    assert_bool(player.activate_ultimate()).is_false()


func test_leaving_tree_restores_world_clock() -> void:
    player.energy.set_energy(150.0)
    player.activate_ultimate()
    player.get_parent().remove_child(player)
    assert_float(WorldClock.scale).is_equal(1.0)
    player.free()


func _aimbot() -> void:
    player.ultimate.set_equipped(UltimateController.AIMBOT)
    player.energy.set_energy(150.0)
    assert_bool(player.activate_ultimate()).is_true()


func test_mouse_releases_target_then_reacquires_another_without_ending_ultimate() -> void:
    var first := _dummy(Vector3(0, 0, -10))
    var second := _dummy(Vector3(5, 0, -10))
    await _frames(2)
    _aimbot()
    player.ultimate.set_physics_process(false)
    player.ultimate.tick(0.1)
    assert_object(player.ultimate.locked_head).is_same(first.head_hitbox)
    var before := player.ultimate.time_left
    # Several small mouse events must overcome assist even when each one is corrected back.
    for step in range(10):
        player.look(Vector2(10, 0))
        player.ultimate.tick(1.0 / 60.0)
    assert_object(player.ultimate.locked_head).is_null()
    assert_bool(player.ultimate.is_active()).is_true()
    assert_float(player.ultimate.time_left).is_less(before)
    assert_float(player.energy.energy).is_equal(0.0)
    var yaw := player.rotation.y
    player.ultimate.tick(0.1)
    assert_float(player.rotation.y).is_equal_approx(yaw, 0.00001)
    # Aim near a different diamond using the actual mouse-look path.
    var local := player.camera.global_transform.basis.inverse() * (
            second.head_hitbox.aim_point() - player.camera.global_position).normalized()
    var yaw_delta := atan2(-local.x, -local.z)
    var pitch_delta := atan2(local.y, Vector2(local.x, local.z).length())
    player.look(Vector2(-yaw_delta, -pitch_delta) / player.config.mouse_sensitivity)
    player.ultimate.tick(0.1)
    assert_object(player.ultimate.locked_head).is_same(second.head_hitbox)
    assert_bool(player.ultimate.is_active()).is_true()
    assert_str(String(player.ultimate.active_id)).is_equal("aimbot")


func test_aimbot_tracks_moving_head_and_releases_dead_target() -> void:
    var dummy := _dummy(Vector3(0, 0, -10))
    dummy.motion_amplitude_m = 2.0
    dummy._home_position = dummy.position
    await _frames(2)
    _aimbot()
    var start := dummy.position
    await _frames(60)
    assert_float(dummy.position.distance_to(start)).is_greater(0.5)
    assert_object(player.ultimate.locked_head).is_same(dummy.head_hitbox)
    var angle := (-player.camera.global_transform.basis.z).angle_to(
            dummy.head_hitbox.aim_point() - player.camera.global_position)
    assert_float(angle).is_less(deg_to_rad(3))
    dummy.health.apply_damage(DamageInfo.create(10000))
    await _frames(2)
    assert_object(player.ultimate.locked_head).is_null()
    assert_int(player.ultimate.visible_heads.size()).is_equal(0)


func test_training_motion_respects_world_clock_and_head_shares_health_appearance() -> void:
    var dummy := _dummy(Vector3(0, 0, -10))
    dummy.set_physics_process(false)
    dummy.motion_amplitude_m = 2.0
    dummy._home_position = dummy.position
    dummy._physics_process(0.5)
    var normal := dummy.position
    dummy._motion_time = 0
    WorldClock.set_scale(0.5)
    dummy._physics_process(1.0)
    assert_vector(dummy.position).is_equal_approx(normal, Vector3.ONE * 0.0001)
    assert_object(dummy.head_hitbox.health).is_same(dummy.health)
    assert_object(dummy._head_mesh.material_override).is_same(dummy._mesh.material_override)
    dummy.health.apply_damage(DamageInfo.create(10000))
    assert_object(dummy._head_mesh.material_override).is_same(dummy._mesh.material_override)
    var stopped := dummy.position
    dummy._physics_process(1.0)
    assert_vector(dummy.position).is_equal(stopped)
    dummy.revive()
    assert_object(dummy._head_mesh.material_override).is_same(dummy._mesh.material_override)


func test_aimbot_turns_toward_visible_head_without_firing() -> void:
    var dummy := _dummy(Vector3(2.0, 0, -10))
    await _frames(2)
    var ammo := player.weapon.attack_machine.ammo
    _aimbot()
    var head := dummy.head_hitbox.aim_point()
    var before := (-player.camera.global_transform.basis.z).angle_to(head - player.camera.global_position)
    for i in range(30):
        player.ultimate.tick(1.0 / 60.0)
    var after := (-player.camera.global_transform.basis.z).angle_to(head - player.camera.global_position)
    assert_float(after).is_less(before * 0.2)
    assert_int(player.ultimate.visible_heads.size()).is_equal(1)
    assert_float(dummy.health.health).is_equal(500.0)
    assert_int(player.weapon.attack_machine.ammo).is_equal(ammo)
    assert_int(player.weapon.attack_machine.state).is_equal(AttackStateMachine.State.READY)


func test_aimbot_respects_occlusion() -> void:
    _dummy(Vector3(2.0, 0, -10))
    world.add_block(Vector3(1.0, 1.5, -5), Vector3(3, 3, 0.3))
    await _frames(2)
    var yaw := player.rotation.y
    _aimbot()
    for i in range(30):
        player.ultimate.tick(1.0 / 60.0)
    assert_int(player.ultimate.visible_heads.size()).is_equal(0)
    assert_float(player.rotation.y).is_equal_approx(yaw, 0.0001)


func test_aimbot_ignores_heads_outside_cone_and_dead_targets() -> void:
    _dummy(Vector3(0, 0, 10))  # behind the player
    var dead := _dummy(Vector3(1.0, 0, -8), 10.0)
    dead.health.apply_damage(DamageInfo.create(100.0))
    await _frames(2)
    var yaw := player.rotation.y
    _aimbot()
    for i in range(30):
        player.ultimate.tick(1.0 / 60.0)
    assert_float(player.rotation.y).is_equal_approx(yaw, 0.0001)


func test_overdrive_buffs_firearms_only_and_restores() -> void:
    var dummy := _dummy(Vector3(0, 0, -5))
    await _frames(2)
    player.ultimate.set_equipped(UltimateController.OVERDRIVE)
    player.energy.set_energy(100.0)
    assert_bool(player.activate_ultimate()).is_true()
    var pistol := player.weapon
    assert_float(pistol.attack_machine.attack_speed).is_equal(1.5)
    assert_float(pistol.damage_scale).is_equal(1.5)
    var katana: Weapon = player.weapon_slots.weapons[0]
    assert_float(katana.attack_machine.attack_speed).is_equal(1.0)
    assert_float(katana.damage_scale).is_equal(1.0)
    pistol.animation_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
    player.fire()
    var cycle := (pistol.data.attack_anim_s + pistol.data.recovery_anim_s) / 1.5
    var elapsed := 0.0
    while elapsed < cycle + 0.01:
        pistol.animation_player.advance(1.0 / 240.0)
        elapsed += 1.0 / 240.0
    await get_tree().process_frame
    assert_int(pistol.attack_machine.state).is_equal(AttackStateMachine.State.READY)  # faster cadence
    assert_float(dummy.health.health).is_equal(500.0 - 30.0 * 1.5 * 2.0)  # head zone at camera height
    player.ultimate.end()
    assert_float(pistol.attack_machine.attack_speed).is_equal(1.0)
    assert_float(pistol.damage_scale).is_equal(1.0)


func test_overdrive_power_does_not_scale_with_energy() -> void:
    player.ultimate.set_equipped(UltimateController.OVERDRIVE)
    for value in [100.0, 150.0]:
        player.ultimate.end()
        player.energy.set_energy(value)
        player.activate_ultimate()
        assert_float(player.weapon.damage_scale).is_equal(1.5)
        assert_float(player.weapon.attack_machine.attack_speed).is_equal(1.5)


func test_overdrive_applies_to_firearm_assigned_during_it() -> void:
    player.ultimate.set_equipped(UltimateController.OVERDRIVE)
    player.energy.set_energy(100.0)
    player.activate_ultimate()
    assert_bool(player.weapon_slots.assign(1, &"revolver")).is_true()
    assert_float(player.weapon.damage_scale).is_equal(1.5)


func test_heal_and_ultimate_share_energy() -> void:
    player.take_damage(40.0)
    player.energy.set_energy(110.0)
    Input.action_press(InputActions.HEAL)
    await _frames(30)
    Input.action_release(InputActions.HEAL)
    assert_float(player.energy.energy).is_less(100.0)
    assert_bool(player.activate_ultimate()).is_false()

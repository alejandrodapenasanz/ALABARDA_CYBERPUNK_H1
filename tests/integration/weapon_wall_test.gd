extends GdUnitTestSuite
## D-030/D-036/D-037: solid walls, pass-through enemies and free look with temporary contact pose.

const World = preload("res://tests/support/test_world.gd")
const SkinnedBounds = preload("res://tests/support/skinned_bounds.gd")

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


func _meshes_clear(mask: int = PhysicsLayers.WORLD) -> bool:
    # Query weapon surfaces independently of the collision envelope. Viewmodel hands belong
    # to the player's capsule and must not enlarge the weapon's world collision hull.
    var query := PhysicsShapeQueryParameters3D.new()
    query.collision_mask = mask
    query.exclude = [player.get_rid()]
    for child in player.weapon.model.find_children("*", "MeshInstance3D", true, false):
        var mesh := child as MeshInstance3D
        if mesh.get_meta("viewmodel_arms", false) or mesh.get_meta("viewmodel_effect", false):
            continue
        var bounds := SkinnedBounds.local_bounds(mesh)
        var box := BoxShape3D.new()
        box.size = bounds.size
        query.shape = box
        query.transform = mesh.global_transform.translated_local(bounds.get_center())
        if not world.get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty():
            return false
    return true


func _animation_poses_clear() -> bool:
    var animator := player.weapon.animation_player
    animator.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
    var clear := true
    for animation_name in animator.get_animation_list():
        # D-051: the "source" library holds raw rig clips the runtime never plays (e.g. the
        # A3000 *_unsil clips park the silencer off-screen); only the default library is played.
        if String(animation_name).begins_with("source/"):
            continue
        var animation := animator.get_animation(animation_name)
        animator.play(animation_name)
        for pose in range(21):
            animator.seek(animation.length * pose / 20.0, true)
            clear = _meshes_clear() and clear
    animator.stop()
    return clear


func test_dash_stops_weapon_at_wall_including_recoil_and_reload() -> void:
    world.add_block(Vector3(0, 1.5, -3), Vector3(6, 3, 0.1))
    await _frames(2)
    var clear := true
    for attempt in range(3):
        player.dash.cooldown_left = 0.0
        player.request_dash(&"move_forward")
        for frame in range(20):
            await _frames(1)
            clear = _meshes_clear() and clear
    assert_bool(clear).is_true()
    assert_bool(_animation_poses_clear()).is_true()
    assert_bool(player.is_on_floor()).is_true()
    assert_bool(player.dash.is_dashing()).is_false()


func test_strafe_stops_weapon_but_can_slide_and_back_away() -> void:
    world.add_block(Vector3(1, 1.5, 0), Vector3(0.1, 3, 12))
    await _frames(2)
    Input.action_press(InputActions.MOVE_RIGHT)
    await _frames(30)
    assert_bool(_animation_poses_clear()).is_true()
    var contact := player.global_position
    Input.action_press(InputActions.MOVE_FORWARD)
    await _frames(20)
    assert_float(player.global_position.z).is_less(contact.z - 0.5)
    assert_bool(_meshes_clear()).is_true()
    World.release_all()
    Input.action_press(InputActions.MOVE_LEFT)
    await _frames(20)
    assert_float(player.global_position.x).is_less(contact.x - 0.5)


func test_fast_yaw_folds_weapon_instead_of_locking_camera_at_thin_wall() -> void:
    # D-037 supersedes the old expectation that the camera stops; geometry must stay clear.
    world.add_block(Vector3(0.7, 1.5, 0), Vector3(0.02, 3, 8))
    await _frames(2)
    player.look(Vector2(PI / player.config.mouse_sensitivity, 0))
    assert_float(absf(player.rotation.y)).is_equal_approx(PI, 0.001)
    assert_bool(_animation_poses_clear()).is_true()
    var before := player.global_basis
    player.look(Vector2(-0.25 / player.config.mouse_sensitivity, 0))
    assert_bool(player.global_basis.is_equal_approx(before)).is_false()
    assert_bool(_meshes_clear()).is_true()


func test_pitch_folds_weapon_at_ceiling_without_limiting_camera() -> void:
    world.add_block(Vector3(0, 2.2, 0), Vector3(6, 0.05, 6))
    await _frames(2)
    player.look(Vector2(0, -10000))
    assert_float(player.pitch).is_equal_approx(1.45, 0.001)
    assert_bool(_animation_poses_clear()).is_true()
    player.look(Vector2(0, player.pitch / player.config.mouse_sensitivity))
    assert_float(player.pitch).is_equal_approx(0.0, 0.001)
    assert_bool(_meshes_clear()).is_true()


func test_diagonal_movement_against_corner_keeps_animated_meshes_clear() -> void:
    world.add_block(Vector3(1, 1.5, -2), Vector3(0.1, 3, 6))
    world.add_block(Vector3(0, 1.5, -2), Vector3(6, 3, 0.1))
    await _frames(2)
    Input.action_press(InputActions.MOVE_FORWARD)
    Input.action_press(InputActions.MOVE_RIGHT)
    var clear := true
    for frame in range(45):
        await _frames(1)
        clear = _meshes_clear() and clear
    assert_bool(clear).is_true()
    assert_bool(_animation_poses_clear()).is_true()


func test_forward_weapon_fits_narrow_corridor_without_enlarging_body_radius() -> void:
    world.add_block(Vector3(-0.6, 1.5, -2), Vector3(0.1, 3, 12))
    world.add_block(Vector3(0.6, 1.5, -2), Vector3(0.1, 3, 12))
    await _frames(2)
    var start := player.global_position.z
    Input.action_press(InputActions.MOVE_FORWARD)
    await _frames(30)
    assert_float(player.global_position.z).is_less(start - 2.0)
    assert_bool(_meshes_clear()).is_true()


func test_weapon_local_transform_and_animations_stay_unchanged() -> void:
    assert_vector(player.weapon.position).is_equal_approx(Vector3(0.32, -0.28, -0.55), Vector3.ONE * 0.00001)
    assert_vector(player.weapon.scale).is_equal(Vector3.ONE)
    var original := player.weapon.transform
    player.look(Vector2(200, -10000))
    assert_float(player.pitch).is_equal_approx(1.45, 0.0001)
    player.look(Vector2(-200, 20000))
    assert_float(player.pitch).is_equal_approx(-1.45, 0.0001)
    assert_bool(player.weapon.transform.is_equal_approx(original)).is_true()
    var animator := player.weapon.animation_player
    animator.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
    animator.play(AttackStateMachine.ANIM_RELOAD)
    var middle := player.weapon.reload_anim_s * 0.5
    animator.seek(middle, true)
    # The Model pose is exactly what the reload clip keys (D-051 rigs leave Model at rest).
    var reload := animator.get_animation(AttackStateMachine.ANIM_RELOAD)
    var track := reload.find_track(NodePath("Model:position"), Animation.TYPE_VALUE)
    var expected: Vector3 = reload.value_track_interpolate(track, middle) if track >= 0 else Vector3.ZERO
    assert_vector(player.weapon.model.position).is_equal_approx(expected, Vector3.ONE * 0.00001)
    animator.stop()

func _equip(id: StringName) -> void:
    var slots := player.weapon_slots
    var slot := slots.loadout.find(id)
    if slot == -1:
        slot = 1
        assert_bool(slots.assign(1, id)).is_true()
    if slots.equipped_slot != slot:
        assert_bool(player.select_slot(slot)).is_true()
    for frame in range(90):
        if not player.weapon.attack_machine.is_busy():
            break
        await get_tree().process_frame
    assert_str(String(player.weapon.data.id)).is_equal(String(id))


## H07: the envelope is rebuilt for each of the six weapons and its own draw/attack/reload poses.
func test_every_weapon_envelope_stops_at_wall() -> void:
    world.add_block(Vector3(0, 1.5, -4), Vector3(6, 3, 0.1))
    await _frames(2)
    for id in WeaponSlots.CATALOG_ORDER:
        player.global_position = Vector3(0, 0.91, 0)
        player.velocity = Vector3.ZERO
        await _frames(2)
        await _equip(id)
        var clear := true
        for attempt in range(3):
            player.dash.cooldown_left = 0.0
            player.request_dash(&"move_forward")
            for frame in range(20):
                await _frames(1)
                clear = _meshes_clear() and clear
        assert_bool(clear).is_true()
        assert_bool(_animation_poses_clear()).is_true()
        assert_float(player.global_position.z).is_greater(-4.0)


## H07: unarmed, only the body capsule collides (no stale weapon envelope).
func test_unarmed_disables_weapon_envelope() -> void:
    assert_bool(player.select_slot(1)).is_true()
    for frame in range(60):
        if player.weapon == null:
            break
        await get_tree().process_frame
    assert_object(player.weapon).is_null()
    assert_bool(player.wall_guard.collider.disabled).is_true()


## D-036: all six visible weapons can overlap an enemy; the player's capsule still stops.
func test_weapons_pass_into_enemy_while_body_still_collides() -> void:
    var target := TargetDummy.new()
    target.position = Vector3(0, 0, -3)
    world.add_child(target)
    await _frames(2)
    for id in WeaponSlots.CATALOG_ORDER:
        World.release_all()
        player.global_position = Vector3(0, 0.91, 0)
        player.velocity = Vector3.ZERO
        await _frames(2)
        await _equip(id)
        player.dash.cooldown_left = 0.0
        player.request_dash(&"move_forward")
        Input.action_press(InputActions.MOVE_FORWARD)
        await _frames(35)
        assert_float(player.global_position.z).is_between(-2.42, -2.35)
        assert_bool(_meshes_clear(PhysicsLayers.ENEMY)).is_false()
        assert_bool(player.is_on_floor()).is_true()
        assert_bool(player.dash.is_dashing()).is_false()


func test_enemy_does_not_block_mouse_or_assisted_turn() -> void:
    var enemy := world.add_block(Vector3(0.7, 1.5, 0), Vector3(0.02, 3, 8))
    enemy.collision_layer = PhysicsLayers.ENEMY
    await _frames(2)
    player.look(Vector2(PI / player.config.mouse_sensitivity, 0))
    assert_float(absf(player.rotation.y)).is_equal_approx(PI, 0.001)
    player.assist_turn(PI, 0.0)
    assert_float(player.rotation.y).is_equal_approx(0.0, 0.001)


func test_enemy_overlap_never_disables_wall_blocking() -> void:
    var target := TargetDummy.new()
    target.position = Vector3(0, 0, -3)
    world.add_child(target)
    world.add_block(Vector3(0, 1.5, -3.35), Vector3(6, 3, 0.1))
    await _frames(2)
    for id in WeaponSlots.CATALOG_ORDER:
        player.global_position = Vector3(0, 0.91, 0)
        player.velocity = Vector3.ZERO
        await _frames(2)
        await _equip(id)
        player.dash.cooldown_left = 0.0
        player.request_dash(&"move_forward")
        for frame in range(25):
            await _frames(1)
            assert_bool(_meshes_clear()).is_true()
        assert_bool(_animation_poses_clear()).is_true()
        assert_float(player.global_position.z).is_greater(-2.42)


func test_point_blank_damage_still_works_with_weapon_inside_enemy() -> void:
    var target := TargetDummy.new()
    target.max_health = 10000.0
    target.position = Vector3(0, 0, -3)
    world.add_child(target)
    await _frames(2)
    for id in [&"pistol_suppressed", &"katana"]:
        World.release_all()
        player.global_position = Vector3(0, 0.91, 0)
        player.velocity = Vector3.ZERO
        await _frames(2)
        await _equip(id)
        Input.action_press(InputActions.MOVE_FORWARD)
        await _frames(40)
        World.release_all()
        assert_bool(_meshes_clear(PhysicsLayers.ENEMY)).is_false()
        var health_before := target.health.health
        assert_bool(player.fire()).is_true()
        for frame in range(90):
            if target.health.health < health_before:
                break
            await get_tree().process_frame
        assert_float(target.health.health).is_less(health_before)
        while player.weapon.attack_machine.is_busy():
            await get_tree().process_frame


func test_all_weapons_allow_full_turn_with_back_against_wall() -> void:
    world.add_block(Vector3(0, 1.5, 0.4), Vector3(12, 3, 0.1))
    await _frames(2)
    for id in WeaponSlots.CATALOG_ORDER:
        await _equip(id)
        var adapted := false
        var start_position := player.global_position
        for direction in [-1.0, 1.0]:
            for step in range(1, 73):
                var angle: float = direction * TAU / 72.0
                if direction < 0:
                    player.look(Vector2(-angle / player.config.mouse_sensitivity, 0))
                else:
                    player.assist_turn(angle, 0.0)
                var expected := Basis(Vector3.UP, angle * step) * Vector3.FORWARD
                assert_vector(-player.camera.global_basis.z).is_equal_approx(expected, Vector3.ONE * 0.002)
                assert_bool(_meshes_clear()).is_true()
                adapted = adapted or not player.weapon.transform.is_equal_approx(WeaponSlots.MOUNT)
                await _frames(1)
        assert_bool(adapted).is_true()
        assert_bool(_animation_poses_clear()).is_true()
        assert_vector(player.global_position).is_equal_approx(start_position, Vector3.ONE * 0.002)


func test_revolver_pickup_looking_down_restores_the_mount_above_the_floor() -> void:
    player.look(Vector2(0, deg_to_rad(45) / player.config.mouse_sensitivity))
    await _frames(4)
    assert_bool(player.pick_up_weapon(&"revolver")).is_true()
    await _frames(24)
    assert_bool(player.weapon.transform.is_equal_approx(WeaponSlots.MOUNT)).is_true()
    assert_bool(_meshes_clear()).is_true()
    player.look(Vector2(0, player.pitch / player.config.mouse_sensitivity))
    await _frames(8)
    assert_bool(player.weapon.transform.is_equal_approx(WeaponSlots.MOUNT)).is_true()
    assert_bool(_animation_poses_clear()).is_true()


func test_contact_pose_restores_mount_and_keeps_animation_envelope_clear() -> void:
    world.add_block(Vector3(0, 1.5, 0.4), Vector3(12, 3, 0.1))
    await _frames(2)
    await _equip(&"rifle_suppressed")
    player.look(Vector2(PI / player.config.mouse_sensitivity, 0))
    assert_bool(player.weapon.transform.is_equal_approx(WeaponSlots.MOUNT)).is_false()
    assert_bool(_animation_poses_clear()).is_true()
    player.global_position.z = -3.0
    player.velocity = Vector3.ZERO
    await _frames(3)
    assert_bool(player.weapon.transform.is_equal_approx(WeaponSlots.MOUNT)).is_true()
    assert_vector(player.weapon.scale).is_equal_approx(Vector3.ONE, Vector3.ONE * 0.00001)
    assert_bool(_animation_poses_clear()).is_true()

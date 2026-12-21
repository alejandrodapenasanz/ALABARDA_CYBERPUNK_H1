extends SceneTree
## D-086: actual F5 model, isolated save, sampled grip and rendered combat poses.

const Fixture := preload("res://tests/support/save_fixture.gd")
var output := ""
var failures: Array[String] = []
var game: Node3D


func _initialize() -> void:
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("--output="):
            output = arg.trim_prefix("--output=")
    if output.is_empty():
        quit(2)
        return
    DirAccess.make_dir_recursive_absolute(output)
    _run.call_deferred()


func _run() -> void:
    var save_dir := Fixture.new_dir("ninja_graphics")
    game = load("res://scenes/main.tscn").instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    root.add_child(game)
    game.player.health.invulnerable = true
    game.player.input_enabled = false
    game.help_label.visible = false
    game.player.set_physics_process(false)
    var ninja: NinjaEnemy = game.ninja_range.enemy
    ninja.auto_process = false
    ninja.rotation.y = PI
    var animator := ninja.animator
    var skeleton := ninja.skeleton
    _check(skeleton.get_bone_count() == 67, "67 supplied bones retained")
    var clips := animator.get_animation_list()
    for clip in [&"guard", &"defense", &"parry", &"walk", &"run", &"attack_slash", &"attack_sweep", &"attack_thrust", &"hit", &"death"]:
        _check(animator.has_animation(clip), "clip exists: " + clip)
    var wrist := skeleton.find_bone("Left hand_09")
    var prop := skeleton.find_bone("prop_katana_025")
    var support := skeleton.find_bone("Right hand_029")
    animator.play(&"guard", 0.0)
    animator.seek(0.0, true)
    skeleton.force_update_all_bone_transforms()
    var grip := skeleton.get_bone_global_pose(wrist).affine_inverse() * skeleton.get_bone_global_pose(prop)
    var right_grip := skeleton.get_bone_global_pose(support).affine_inverse() * skeleton.get_bone_global_pose(prop)
    var maximum_left := 0.0
    var maximum_right := 0.0
    var grip_samples := {}
    for clip in clips:
        if clip == &"RESET":
            continue
        animator.play(clip, 0.0)
        var clip_error := 0.0
        var worst_time := 0.0
        for sample in range(31):
            animator.seek(animator.get_animation(clip).length * sample / 30.0, true)
            skeleton.force_update_all_bone_transforms()
            var actual := skeleton.get_bone_global_pose(wrist).affine_inverse() * skeleton.get_bone_global_pose(prop)
            var other := skeleton.get_bone_global_pose(support).affine_inverse() * skeleton.get_bone_global_pose(prop)
            maximum_left = maxf(maximum_left, actual.origin.distance_to(grip.origin))
            maximum_right = maxf(maximum_right, other.origin.distance_to(right_grip.origin))
            if other.origin.distance_to(right_grip.origin) > clip_error:
                clip_error = other.origin.distance_to(right_grip.origin)
                worst_time = animator.current_animation_position
        grip_samples[clip] = {"error": clip_error, "time": worst_time}
    # Also sample the blends used during gameplay, where a two-hand grip can drift.
    for clip in [&"walk", &"defense", &"attack_slash", &"attack_sweep", &"attack_thrust"]:
        animator.play(&"guard", 0.0)
        animator.seek(0.0, true)
        animator.play(clip, 0.1)
        for sample in range(15):
            animator.advance(1.0 / 120.0)
            skeleton.force_update_all_bone_transforms()
            var actual := skeleton.get_bone_global_pose(wrist).affine_inverse() * skeleton.get_bone_global_pose(prop)
            var other := skeleton.get_bone_global_pose(support).affine_inverse() * skeleton.get_bone_global_pose(prop)
            maximum_left = maxf(maximum_left, actual.origin.distance_to(grip.origin))
            maximum_right = maxf(maximum_right, other.origin.distance_to(right_grip.origin))
    _check(maximum_left < 0.003, "sword remains in holding palm in every clip")
    _check(maximum_right < 0.015, "support hand remains on hilt in every clip")
    game.player.global_position = ninja.global_position + Vector3(1.0, 0.91, 4.0)
    game.player.camera.look_at(ninja.global_position + Vector3(0, 1.1, 0))
    await _frames(3)
    for clip in [&"guard", &"defense", &"attack_slash", &"attack_sweep", &"attack_thrust", &"death"]:
        animator.play(clip, 0.0)
        animator.seek(0.55 if String(clip).begins_with("attack") else 1.0 if clip == &"death" else 0.0, true)
        await _capture(String(clip) + ".png")
    animator.play(&"guard", 0.0)
    animator.seek(0.0, true)
    skeleton.force_update_all_bone_transforms()
    var hand := skeleton.global_transform * skeleton.get_bone_global_pose(prop).origin
    game.player.camera.global_position = hand + Vector3(0.35, 0.25, 0.95)
    game.player.camera.look_at(hand)
    game.player.camera.fov = 48.0
    await _capture("grip.png")
    # Real block, with a returned travelling bullet and a contact spark.
    game.player.camera.fov = 75.0
    game.player.global_position = ninja.global_position + Vector3(1.0, 0.91, 4.0)
    game.player.camera.position = Vector3(0, 0.65, 0)
    game.player.camera.look_at(ninja.global_position + Vector3(0, 1.1, 0))
    ninja.brain.on_damaged(game.player.global_position)
    ninja.guard_cooldown = 0.0
    for frame in range(14):
        ninja.step(1.0 / 60.0)
    await _frames(2)
    _check(ninja.is_defending(), "real defense window")
    var from: Vector3 = game.player.camera.global_position
    var target := ninja.head_hitbox.aim_point()
    var excluded: Array[RID] = [game.player.hitbox.get_rid()]
    var hit := Hitscan.fire(game.get_world_3d().direct_space_state, from, target + (target-from).normalized(),
        DamageInfo.create(10, DamageInfo.HITSCAN, game.player), excluded)
    _check(hit.get("deflected", false), "head hit blocked through real hitscan")
    _check(ninja.last_reflected != null, "visible return projectile spawned")
    await _capture("parry.png")
    # Pause must freeze this same animated enemy, including guard timers.
    ninja.auto_process = true
    var age := ninja.guard_age
    var time := animator.current_animation_position
    paused = true
    await _frames(5)
    _check(is_equal_approx(age, ninja.guard_age), "pause freezes guard")
    _check(is_equal_approx(time, animator.current_animation_position), "pause freezes animation")
    paused = false
    ninja.auto_process = false
    var report := {"status": "PASS" if failures.is_empty() else "FAIL", "failures": failures,
        "clips": clips, "bones": skeleton.get_bone_count(), "max_left_grip_error_m": maximum_left,
        "max_right_grip_error_m": maximum_right, "grip_samples": grip_samples,
        "renderer": RenderingServer.get_video_adapter_name()}
    var file := FileAccess.open(output.path_join("probe.json"), FileAccess.WRITE)
    file.store_string(JSON.stringify(report, "  "))
    print(JSON.stringify(report))
    game.free()
    Fixture.cleanup(save_dir)
    quit(0 if failures.is_empty() else 1)


func _check(value: bool, label: String) -> void:
    if not value:
        failures.append(label)


func _frames(count: int) -> void:
    for frame in range(count):
        await process_frame


func _capture(filename: String) -> void:
    await _frames(2)
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(output.path_join(filename))

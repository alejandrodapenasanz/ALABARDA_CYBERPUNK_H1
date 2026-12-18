extends SceneTree
## Actual F5 camera, isolated save, required local asset; no changes to the user's progress.

const Fixture := preload("res://tests/support/save_fixture.gd")
var output := ""
var failures: Array[String] = []
var game: Node3D
var weapon: Weapon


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
    var save_dir := Fixture.new_dir("revolver_graphics")
    game = load("res://scenes/main.tscn").instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    root.add_child(game)
    # Inspect the grip without the arena turret covering it with damage/glitch effects.
    game.player.health.invulnerable = true
    game.help_label.visible = false
    await _frames(5)
    game.player.input_enabled = false
    # Preview the actual equipped model without granting or saving a purchased weapon.
    game.player.weapon_slots.assign(1, &"revolver")
    weapon = game.player.weapon
    if weapon.rigged_viewmodel == null:
        push_error("Required EoTech rig is absent or invalid")
        game.free()
        Fixture.cleanup(save_dir)
        quit(1)
        return
    var animator := weapon.animation_player
    animator.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
    weapon.interrupt()
    animator.advance(0.0)
    await _capture("idle.png")
    var skeleton := weapon.model.find_child("Skeleton3D", true, false) as Skeleton3D
    var bone_count := skeleton.get_bone_count()
    var support := weapon.model.find_child("PSXSupportArm", true, false) as MeshInstance3D
    _check(support != null, "separate support arm exists")
    if support != null:
        _check(not support.visible, "idle holds revolver with right hand only")
    _check(bone_count == 44, "44 source bones")
    var clips: PackedStringArray = weapon.rigged_viewmodel.source.get_animation_list()
    _check(clips.size() == 19, "19 source clips including separate packages")
    var sampled := {}
    for name in clips:
        animator.play("source/" + name)
        var animation := animator.get_animation("source/" + name)
        var poses := []
        for fraction in [0.0, 0.25, 0.5, 0.75, 1.0]:
            animator.seek(animation.length * fraction, true)
            if support != null:
                _check(support.visible == String(name).ends_with("reload"), "support visibility: %s %s" % [name, fraction])
            skeleton.force_update_all_bone_transforms()
            poses.append(str(skeleton.get_bone_global_pose(skeleton.find_bone("body"))))
        sampled[name] = {"length": animation.length, "tracks": animation.get_track_count(), "body_poses": poses}
        if name in ["draw1", "draw2", "reload", "shoot1"]:
            animator.seek(animation.length * 0.4, true)
            await _capture(name + ".png")
    weapon.interrupt()
    var hits := []
    weapon.fired.connect(func(result: Dictionary): hits.append(result))
    for shot in range(6):
        _check(weapon.trigger(), "shot %d accepted" % shot)
        animator.advance(weapon.data.hit_time_s)
        if support != null:
            _check(not support.visible, "one hand during shot %d" % shot)
        if shot == 0:
            await _capture("gameplay_shoot.png")
        await _advance(weapon.data.attack_anim_s + weapon.data.recovery_anim_s + 0.03)
        _check(hits.size() == shot + 1, "one hit event per shot")
        _check(weapon.attack_machine.state == (AttackStateMachine.State.RELOAD if shot == 5 else AttackStateMachine.State.READY),
                "recovery completes; last round auto reloads")
    _check(weapon.attack_machine.ammo == 0, "six-round magazine")
    _check(not weapon.trigger(), "empty starts auto reload")
    _check(not weapon.trigger(), "no firing during reload")
    await _advance(weapon.data.reload_anim_s * 0.5)
    _check(weapon.attack_machine.ammo == 0, "reload waits for animation completion")
    await _capture("gameplay_reload.png")
    if support != null:
        _check(support.visible, "left hand operates reload")
    weapon.interrupt()
    animator.advance(0.0)
    # The player immediately restarts an empty reload on READY. This is still a reload,
    # so the support hand must stay available; test a cancelled partial reload below.
    _check(weapon.attack_machine.state == AttackStateMachine.State.RELOAD, "empty reload restarts automatically")
    if support != null:
        _check(support.visible, "support hand follows restarted empty reload")
    _check(weapon.attack_machine.ammo == 0, "interrupted reload adds no ammo")
    weapon.request_reload()
    await _advance(weapon.data.reload_anim_s + 0.03)
    _check(weapon.attack_machine.ammo == 6, "reload refills")
    _check(weapon.trigger(), "partial reload setup shot")
    await _advance(weapon.data.attack_anim_s + weapon.data.recovery_anim_s + 0.03)
    _check(weapon.request_reload(), "partial reload accepted")
    await _advance(weapon.data.reload_anim_s * 0.5)
    if support != null:
        _check(support.visible, "left hand operates partial reload")
    weapon.interrupt()
    animator.advance(0.0)
    _check(weapon.attack_machine.state == AttackStateMachine.State.READY, "partial reload cancelled")
    _check(weapon.attack_machine.ammo == 5, "cancelled partial reload adds no ammo")
    if support != null:
        _check(not support.visible, "interrupted partial reload returns to one hand")
    await _capture("interrupted_reload.png")
    for attempt in range(4):
        weapon.draw()
        await _advance(weapon.data.draw_anim_s + 0.03)
        _check(weapon.attack_machine.state == AttackStateMachine.State.READY, "draw completes")
    weapon.set_overdrive(true, 1.5, 1.5)
    weapon.trigger()
    await _advance((weapon.data.attack_anim_s + weapon.data.recovery_anim_s) / 1.5 + 0.03)
    _check(weapon.attack_machine.state == AttackStateMachine.State.READY, "Overdrive completes")
    weapon.set_overdrive(false, 1.0, 1.0)
    await _capture("final_idle.png")
    var record := {"godot": Engine.get_version_info().string, "gpu": RenderingServer.get_video_adapter_name(),
        "display": DisplayServer.get_name(), "bones": bone_count, "clips": sampled, "failures": failures,
        "asset": weapon.model.get_meta("local_asset"), "status": "PASS" if failures.is_empty() else "FAIL"}
    FileAccess.open(output.path_join("probe.json"), FileAccess.WRITE).store_string(JSON.stringify(record, "  "))
    game.free()
    await process_frame
    Fixture.cleanup(save_dir)
    print("REVOLVER_PROBE ", record.status, " bones=", bone_count, " clips=", clips.size(), " failures=", failures)
    quit(0 if failures.is_empty() else 1)


func _check(condition: bool, label: String) -> void:
    if not condition:
        failures.append(label)


func _frames(count: int) -> void:
    for i in range(count):
        await process_frame


func _advance(seconds: float) -> void:
    for frame in range(ceili(seconds * 120)):
        weapon.animation_player.advance(1.0 / 120.0)
        await process_frame


func _capture(name: String) -> void:
    if DisplayServer.get_name() == "headless":
        return
    await _frames(2)
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(output.path_join(name))

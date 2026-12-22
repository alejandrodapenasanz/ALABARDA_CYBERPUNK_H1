extends SceneTree
## D-087: real rendered F5 deaths, pause, contacts and greybox/boss evidence, isolated save.

const Fixture := preload("res://tests/support/save_fixture.gd")
var output := ""
var failures: Array[String] = []
var samples: Array = []
var game: Node3D
var camera: Camera3D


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
    var save_dir := Fixture.new_dir("ragdoll_graphics")
    game = load("res://scenes/main.tscn").instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    root.add_child(game)
    game.player.health.invulnerable = true
    game.player.input_enabled = false
    game.player.set_physics_process(false)
    game.help_label.visible = false
    game.hud_root.visible = false
    camera = Camera3D.new()
    game.add_child(camera)
    camera.current = true
    camera.fov = 48.0
    for case in ["front_guard", "rear_run", "side_attack"]:
        game.ninja_range.reset_enemy()
        var ninja: NinjaEnemy = game.ninja_range.enemy
        ninja.auto_process = false
        var clip := "guard" if case == "front_guard" else "run" if case == "rear_run" else "attack_sweep"
        ninja.animator.play(clip, 0.0)
        ninja.animator.seek(0.0 if case == "front_guard" else 0.25 if case == "rear_run" else 0.55, true)
        ninja.skeleton.force_update_all_bone_transforms()
        var origin := ninja.global_position
        camera.global_position = origin + Vector3(3.2, 2.0, -3.2)
        camera.look_at(origin + Vector3(0, 0.65, 0))
        await _capture(case + "_before.png")
        var incoming := Vector3.BACK if case == "front_guard" else Vector3.FORWARD if case == "rear_run" else Vector3.RIGHT
        # A real body hitbox contact, with the player as the kill source.
        var target := origin + Vector3(0, 1.1, 0)
        var excluded: Array[RID] = [game.player.hitbox.get_rid()]
        var hit := Hitscan.fire(game.get_world_3d().direct_space_state, target - incoming * 3, target + incoming,
            DamageInfo.create(1000, DamageInfo.HITSCAN, game.player), excluded)
        _check(hit.get("applied", 0.0) > 0.0 and ninja.is_dead(), case + ": lethal hitscan")
        await _frames(3)
        _check(ninja.ragdoll != null, case + ": ragdoll created")
        if ninja.ragdoll == null:
            continue
        var rag := ninja.ragdoll
        var start := rag.pelvis.global_position
        if case == "front_guard":
            paused = true
            await _frames(2)
            var before := rag.pelvis.global_transform
            await _frames(20)
            _check(before.is_equal_approx(rag.pelvis.global_transform), "pause freezes physical corpse")
            paused = false
        var valid := true
        for frame in range(420):
            await physics_frame
            for body in rag.bodies:
                valid = valid and body.global_position.is_finite() and body.global_position.y > -0.05 \
                    and body.global_position.distance_to(origin) < 4.0
            if frame in [18, 45, 120, 419]:
                await _capture(case + "_%03d.png" % frame)
        _check(valid, case + ": bounded body above floor throughout fall")
        _check(rag.pelvis.global_position.y < start.y - 0.3, case + ": body fell")
        var end := rag.pelvis.global_position
        await _frames(60)
        _check(end.distance_to(rag.pelvis.global_position) < 0.08, case + ": resting stability")
        camera.global_position = end + Vector3(1.7, 2.0, -1.5)
        camera.look_at(end + Vector3(0, 0.12, 0))
        await _capture(case + "_close.png")
        samples.append({"case": case, "start": str(start), "end": str(end), "bodies": rag.bodies.size()})
    # Show the existing provisional silhouettes using the same physical death system.
    game.ninja_range.enemy.hide()
    var actors: Array = []
    var base := Vector3(-12, 0.05, -12)
    for archetype in ["squishy", "ranged", "tank"]:
        var enemy := Enemy.new()
        enemy.archetype = load("res://resources/enemies/" + archetype + ".tres")
        enemy.auto_process = false
        enemy.position = base + Vector3((actors.size() - 1) * 2.4, 0, 0)
        game.add_child(enemy)
        actors.append(enemy)
    var boss := YakuzaBoss.new()
    boss.auto_process = false
    boss.position = base + Vector3(4.8, 0, 0)
    game.add_child(boss)
    actors.append(boss)
    camera.fov = 70.0
    camera.global_position = base + Vector3(1, 4, -6)
    camera.look_at(base + Vector3(1, 0.5, 0))
    await _capture("greybox_before.png")
    for actor in actors:
        var info := DamageInfo.create(1000)
        info.direction = Vector3.BACK
        actor.health.apply_damage(info)
    await _frames(360)
    for actor in actors:
        _check(actor.ragdoll != null and actor.ragdoll.pelvis.global_position.y < 0.65,
            "greybox/boss resting corpse: " + actor.name)
    await _capture("greybox_after.png")
    var report := {"status": "PASS" if failures.is_empty() else "FAIL", "failures": failures,
        "samples": samples, "renderer": RenderingServer.get_video_adapter_name()}
    FileAccess.open(output.path_join("probe.json"), FileAccess.WRITE).store_string(JSON.stringify(report, "  "))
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

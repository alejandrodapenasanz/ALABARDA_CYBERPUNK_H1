extends SceneTree
## D-062 to D-064. At 1280x720, --fixed-fps 60 -s res://tools/art/pistol_view_probe.gd -- <dir> [--motion] [--fov=60]
## Use the real three slots and isolated save/settings. Inspect the PSX pictures separately.

const Fixture := preload("res://tests/support/save_fixture.gd")
var output: String
var failures: Array[String] = []
var results := {}
var motion := false


func _initialize() -> void:
    if OS.get_cmdline_user_args().is_empty():
        quit(2)
        return
    output = OS.get_cmdline_user_args()[0]
    motion = OS.get_cmdline_user_args().has("--motion")
    DirAccess.make_dir_recursive_absolute(output)
    _run.call_deferred()


func _frames(count: int) -> void:
    for frame in count:
        await process_frame


func _run() -> void:
    var save_dir := Fixture.new_dir("pistol_view")
    var game: Node3D = load("res://scenes/main.tscn").instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    root.add_child(game)
    await _frames(18)
    var player: PlayerController = game.player
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("--fov="):
            game.settings.set_fov(arg.trim_prefix("--fov=").to_float())
            player.apply_settings(game.settings)
    player.set_process_unhandled_input(false)
    player.set_process_input(false)
    player.global_position = Vector3(0, .91, 0)
    player.rotation = Vector3.ZERO
    player.camera.rotation = Vector3.ZERO
    player.pitch = 0
    game.help_label.visible = false
    game.psx_look.set_enabled(true)
    var extras := WeaponSlots.extra_range_pistols()
    var ids := [extras[0], &"pistol_suppressed", extras[1]]
    for slot in [0, 2]:
        if not player.select_slot(slot):
            failures.append("Could not select slot %d" % slot)
        await _frames(40)
        for pickup in game.get_children():
            if pickup is WeaponPickup and pickup.weapon_id == ids[slot]:
                pickup.interact(player)
                break
        await _frames(32)
    for slot in [1, 0, 2]:
        if player.weapon_slots.loadout[slot] != ids[slot] or not player.select_slot(slot):
            failures.append("Missing pickup or failed switch at slot %d" % slot)
            continue
        await _frames(40)
        await _measure(player)
    if results.size() != 3:
        failures.append("Expected three different pistols")
    elif results.HEAVY_PISTOL.width_px <= results.HUDSON.width_px:
        failures.append("Heavy silhouette is too small")
    var report := {"engine": Engine.get_version_info().string, "renderer": RenderingServer.get_video_adapter_name(),
            "size": str(root.size), "fov": player.camera.fov, "slide": results, "failures": failures}
    var file := FileAccess.open(output.path_join("report.json"), FileAccess.WRITE)
    file.store_string(JSON.stringify(report, "  ") + "\n")
    file.close()
    game.queue_free()
    await _frames(4)
    Fixture.cleanup(save_dir)
    print("D064 ", JSON.stringify(report))
    quit(0 if failures.is_empty() else 1)


func _measure(player: PlayerController) -> void:
    var weapon := player.weapon as Weapon
    var model := weapon.data.pistol_model
    var kick := weapon.model.find_child("Kick", true, false) as Node3D
    if kick == null or not kick.has_node("FirstPersonArms"):
        failures.append(model + " missing rig")
        return
    var arms := kick.get_node("FirstPersonArms") as Node3D
    var animator := arms.find_child("AnimationPlayer", true, false) as AnimationPlayer
    for hand in arms.find_children("*", "MeshInstance3D", true, false):
        var skin := hand.get_active_material(0) as ShaderMaterial
        if skin == null or skin.get_shader_parameter("albedo_tex") != PsxLook.BARE_HANDS:
            failures.append(model + " missing bare hands on default settings")
    if animator == null or animator.assigned_animation != model.to_lower():
        failures.append(model + " missing grip action")
    if not arms.global_basis.get_scale().is_equal_approx(Vector3.ONE):
        failures.append(model + " inherited model scale on glove")
    var slide := kick.get_node("Slide") as MeshInstance3D
    var camera := player.camera
    var initial_camera := camera.global_transform
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(output.path_join(model + ".png"))
    var idle := _project(slide, camera)
    var sweep := idle
    var peak := 0.0
    var casing_frames := 0
    var casing_ids := {}
    if not weapon.trigger():
        failures.append(model + " could not play shoot")
        return
    for i in range(24):
        await RenderingServer.frame_post_draw
        sweep = sweep.merge(_project(slide, camera))
        peak = maxf(peak, slide.position.z)
        for node in weapon.get_children():
            if node is MeshInstance3D and node.get_meta("viewmodel_effect", false):
                casing_ids[node.get_instance_id()] = true
                if camera.is_position_in_frustum(node.global_position):
                    casing_frames += 1
        if motion:
            var crop := root.get_texture().get_image().get_region(Rect2i(560, 270, 720, 450))
            crop.save_png(output.path_join("%s_%02d.png" % [model, i]))
        if i == 5:
            root.get_texture().get_image().save_png(output.path_join(model + "_recoil.png"))
        if not camera.global_transform.is_equal_approx(initial_camera):
            failures.append(model + " moved camera")
            break
    if not Rect2(Vector2.ZERO, root.size).encloses(sweep):
        failures.append(model + " slide outside viewport")
    if peak < .07 or absf(slide.position.z) > .001:
        failures.append(model + " slide did not travel and settle")
    if casing_ids.size() != 1 or casing_frames < 6:
        failures.append(model + " expected one visible casing")
    results[model] = {"width_px": idle.size.x, "height_px": idle.size.y,
            "casings": casing_ids.size(), "casing_frames_in_view": casing_frames,
            "sweep_px": str(sweep), "max_local_z": peak}


func _project(mesh: MeshInstance3D, camera: Camera3D) -> Rect2:
    var rect := Rect2(camera.unproject_position(mesh.to_global(mesh.get_aabb().get_center())), Vector2.ZERO)
    for surface in mesh.mesh.get_surface_count():
        var buffer: PackedVector3Array = mesh.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
        for vertex in buffer:
            rect = rect.expand(camera.unproject_position(mesh.to_global(vertex)))
    return rect

extends SceneTree
## D-088 · Line-up of the OFFICE pack models copied for the contract, seen from +Z with yaw 0, to read
## each model's front and its real size. Labels carry the name and the footprint.
## godot --path . --resolution 1600x900 -s res://tools/art/office_props_probe.gd -- <absolute dir>

var output := ""


func _initialize() -> void:
    if OS.get_cmdline_user_args().is_empty():
        quit(2)
        return
    output = OS.get_cmdline_user_args()[0]
    DirAccess.make_dir_recursive_absolute(output)
    _run.call_deferred()


func _run() -> void:
    var world := Node3D.new()
    root.add_child(world)
    var env := WorldEnvironment.new()
    env.environment = Environment.new()
    env.environment.background_mode = Environment.BG_COLOR
    env.environment.background_color = Color("30343a")
    env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.environment.ambient_light_color = Color(0.55, 0.55, 0.55)
    world.add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation = Vector3(-0.8, 0.5, 0)
    world.add_child(sun)
    var models := []
    for file in DirAccess.get_files_at(OfficeProps.DIR):
        if file.ends_with(".glb"):
            models.append(file.get_basename())
    models.sort()
    var report := {}
    var columns := 6
    for i in models.size():
        var at := Vector3((i % columns) * 3.6 - 9.0, 0, -int(i / columns) * 4.0)
        var pivot := OfficeProps.spawn(world, models[i], at)
        var size := OfficeProps.footprint(pivot)
        report[models[i]] = [snappedf(size.x, 0.01), snappedf(size.y, 0.01), snappedf(size.z, 0.01)]
        var label := Label3D.new()
        label.text = "%s\n%.2f x %.2f x %.2f" % [models[i], size.x, size.y, size.z]
        label.font_size = 40
        label.pixel_size = 0.004
        label.position = at + Vector3(0, -0.3, 1.2)
        world.add_child(label)
        # +Z marker: a small red cube in front of every model
        var marker := MeshInstance3D.new()
        marker.mesh = BoxMesh.new()
        marker.mesh.size = Vector3.ONE * 0.12
        var red := StandardMaterial3D.new()
        red.albedo_color = Color.RED
        marker.material_override = red
        marker.position = at + Vector3(0, 0.06, 1.6)
        world.add_child(marker)
    var camera := Camera3D.new()
    world.add_child(camera)
    camera.position = Vector3(0, 9, 12)
    camera.look_at(Vector3(0, 0, -9))
    camera.fov = 70
    camera.make_current()
    for i in 10:
        await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(output.path_join("lineup.png"))
    var file := FileAccess.open(output.path_join("footprints.json"), FileAccess.WRITE)
    file.store_string(JSON.stringify(report, "  "))
    file.close()
    print("OFFICE_PROPS_PROBE: %d models" % models.size())
    quit(0)

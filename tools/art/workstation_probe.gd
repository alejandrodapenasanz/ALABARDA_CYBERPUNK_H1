extends SceneTree
## Real-window captures of the actual F5 safehouse, with an isolated save and no persistent purchases.
## godot --path . -s res://tools/art/workstation_probe.gd -- --output=C:/absolute/new/evidence

const Fixture := preload("res://tests/support/save_fixture.gd")
var output := ""
var save_dir := ""
var game: Node3D
var require_local_assets := false


func _initialize() -> void:
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("--output="):
            output = arg.trim_prefix("--output=")
    require_local_assets = "--require-local-assets" in OS.get_cmdline_user_args()
    if output.is_empty() or DisplayServer.get_name() == "headless":
        push_error("A real rendering window and --output=<absolute directory> are required")
        quit(2)
        return
    DirAccess.make_dir_recursive_absolute(output)
    _run.call_deferred()


func _run() -> void:
    save_dir = Fixture.new_dir("workstation_graphics")
    game = load("res://scenes/main.tscn").instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    root.add_child(game)
    await _frames(10)
    var pistol_source: String = game.player.weapon.model.get_meta("local_asset", "primitive_fallback")
    var central_source: String = game.hideout.workstation.get_node("Central").get_meta("local_asset", "crt_fallback")
    await _capture("pistol_fps.png")
    game.player.global_position = Hideout.ORIGIN + Vector3(0, 1, -6.0)
    game.player.input_enabled = false
    game.player.hide()  # inspection camera: do not leave the FPS weapon floating in front of the desk
    for layer in game.find_children("*", "CanvasLayer", true, false):
        layer.hide()
    var camera := Camera3D.new()
    game.add_child(camera)
    camera.fov = 52
    camera.global_position = Hideout.ORIGIN + Vector3(0, 1.92, -4.7)
    camera.look_at(Hideout.ORIGIN + Vector3(0, 1.28, -8.0))
    camera.make_current()
    await _frames(30)
    await _capture("front.png")
    var workstation: HideoutWorkstation = game.hideout.workstation
    workstation.animations_enabled = false
    var changed := {}
    for i in range(workstation.displays.size()):
        workstation.displays[i].advance(0.0)
        workstation.viewports[i].render_target_update_mode = SubViewport.UPDATE_ONCE
    workstation.set_process(false)
    await _frames(4)
    var before: Array[Image] = []
    for viewport in workstation.viewports:
        before.append(viewport.get_texture().get_image())
    for display in workstation.displays:
        display.advance(3.0)
    for viewport in workstation.viewports:
        viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
    await _frames(4)
    for i in range(workstation.viewports.size()):
        var after := workstation.viewports[i].get_texture().get_image()
        after.save_png(output.path_join("feed_%d.png" % i))
        changed[str(i)] = before[i].get_data() != after.get_data()
    await _capture("front_phase_3.png")
    camera.global_position = Hideout.ORIGIN + Vector3(2.6, 2.25, -5.3)
    camera.look_at(Hideout.ORIGIN + Vector3(0, 1.28, -8.0))
    await _frames(5)
    await _capture("oblique.png")
    camera.global_position = Hideout.ORIGIN + Vector3(0, 1.92, -4.7)
    camera.look_at(Hideout.ORIGIN + Vector3(0, 1.28, -8.0))
    for layer in game.find_children("*", "CanvasLayer", true, false):
        layer.show()
    game.hideout.pc.action.call(game.player)
    await _frames(5)
    await _capture("shop_panel.png")
    game.terminal.close()
    var record := {"godot": Engine.get_version_info().string, "renderer": RenderingServer.get_current_rendering_method(),
        "gpu": RenderingServer.get_video_adapter_name(), "viewport": root.size,
        "pistol_source": pistol_source, "central_source": central_source, "feed_pixels_changed_0_to_3_seconds": changed,
        "note": "Real F5 scene, isolated save, inspection camera, HUD hidden. No human approval or performance certification."}
    var file := FileAccess.open(output.path_join("graphics.json"), FileAccess.WRITE)
    file.store_string(JSON.stringify(record, "  "))
    file.close()
    var passed := not require_local_assets or (pistol_source == Weapon.LOCAL_PISTOL and central_source == HideoutWorkstation.LOCAL_PC)
    for value in changed.values():
        passed = passed and value
    game.free()
    await process_frame
    Fixture.cleanup(save_dir)
    print("WORKSTATION_GRAPHICS: ", "PASS" if passed else "FAIL", " ", JSON.stringify(record))
    quit(0 if passed else 1)


func _frames(count: int) -> void:
    for i in range(count):
        await process_frame
        await RenderingServer.frame_post_draw


func _capture(filename: String) -> void:
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(output.path_join(filename))

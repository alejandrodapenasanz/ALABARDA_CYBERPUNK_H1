extends SceneTree
## D-084/D-085 · Real captures of the two desk candles in the F5 safehouse, isolated save, HUD hidden. At 1280x720:
## godot --path . --resolution 1280x720 -s res://tools/art/candle_probe.gd -- <absolute dir>
## Prints CANDLE_PROBE: PASS when the candle exists and rests on the desk top.
const Fixture := preload("res://tests/support/save_fixture.gd")
var output := ""
func _initialize() -> void:
    output = OS.get_cmdline_user_args()[0]
    DirAccess.make_dir_recursive_absolute(output)
    _run.call_deferred()
func _frames(n: int) -> void:
    for i in n:
        await process_frame
        await RenderingServer.frame_post_draw
func _shot(cam: Camera3D, from: Vector3, at: Vector3, file: String) -> void:
    cam.global_position = Hideout.ORIGIN + from
    cam.look_at(Hideout.ORIGIN + at)
    await _frames(8)
    root.get_texture().get_image().save_png(output.path_join(file))
func _run() -> void:
    var save_dir := Fixture.new_dir("candle_probe")
    var game: Node3D = load("res://scenes/main.tscn").instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    root.add_child(game)
    await _frames(10)
    game.psx_look.set_enabled(true)
    game.player.global_position = Hideout.ORIGIN + Vector3(0, 1, -6.0)
    game.player.input_enabled = false
    game.player.hide()
    for layer in game.find_children("*", "CanvasLayer", true, false):
        layer.hide()
    var cam := Camera3D.new()
    game.add_child(cam)
    cam.fov = 70
    cam.make_current()
    await _shot(cam, Vector3(0, 1.7, -6.3), Vector3(0, 1.1, -8.1), "a_player_view.png")
    await _shot(cam, Vector3(0.9, 1.35, -7.0), Vector3(1.42, 0.98, -7.77), "b_close.png")
    await _shot(cam, Vector3(1.75, 1.15, -7.45), Vector3(1.42, 0.98, -7.77), "c_very_close.png")
    await _shot(cam, Vector3(1.18, 1.05, -7.55), Vector3(1.31, 0.9, -7.70), "e_wax_puddle.png")  # D-086
    game.psx_look.set_enabled(false)
    await _shot(cam, Vector3(1.75, 1.15, -7.45), Vector3(1.42, 0.98, -7.77), "d_very_close_no_psx.png")
    var workstation: HideoutWorkstation = game.hideout.workstation
    var passed := workstation.candle_node != null
    var report := {"engine": Engine.get_version_info().string, "renderer": RenderingServer.get_video_adapter_name(),
            "size": str(root.size)}
    if passed:
        var bounds := workstation.skinned_bounds(workstation.candle_node)
        report["candle_bounds"] = str(bounds)
        passed = absf(bounds.position.y - HideoutWorkstation.DESK_TOP) < 0.005
        passed = passed and workstation.small_candle_node != null  # D-085
        if workstation.small_candle_node != null:
            var small := workstation.skinned_bounds(workstation.small_candle_node)
            report["small_candle_bounds"] = str(small)
            passed = passed and absf(small.position.y - HideoutWorkstation.DESK_TOP) < 0.005 and not small.intersects(bounds)
    var file := FileAccess.open(output.path_join("report.json"), FileAccess.WRITE)
    file.store_string(JSON.stringify(report, "  "))
    file.close()
    print("CANDLE_PROBE: ", "PASS" if passed else "FAIL", " ", JSON.stringify(report))
    game.free()
    Fixture.cleanup(save_dir)
    quit(0 if passed else 1)

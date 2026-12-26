extends SceneTree
## D-087 · Real captures of the contract intro (fixed-camera briefing) in the F5 game, isolated save.
## godot --path . --resolution 1280x720 -s res://tools/art/briefing_probe.gd -- <absolute dir>
## Captures: the opening, a line being typed, a full line, PSX off, and floor 1 after the intro.
## Prints BRIEFING_PROBE: PASS when the intro hands over to floor 1.

const Fixture := preload("res://tests/support/save_fixture.gd")
const Main := preload("res://scripts/main.gd")
var output := ""


func _initialize() -> void:
    if OS.get_cmdline_user_args().is_empty():
        quit(2)
        return
    output = OS.get_cmdline_user_args()[0]
    DirAccess.make_dir_recursive_absolute(output)
    _run.call_deferred()


func _frames(count: int) -> void:
    for i in count:
        await process_frame


func _shot(file: String) -> void:
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(output.path_join(file + ".png"))


func _run() -> void:
    var save_dir := Fixture.new_dir("briefing_probe")
    Main.contract_session = {"active": true}
    Main.briefing_enabled = true
    var game: Node3D = load("res://scenes/main.tscn").instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    game.reload_hook = func(): pass
    root.add_child(game)
    game.help_label.visible = false
    game.psx_look.set_enabled(true)
    var briefing: ContractBriefing = game.briefing
    await _frames(60)
    await _shot("a_opening")
    var dialog := briefing.dialog
    dialog.advance()
    dialog.advance()  # line 2, typing
    await _frames(40)
    await _shot("b_typing")
    dialog.advance()
    await _frames(4)
    await _shot("c_full_line")
    game.psx_look.set_enabled(false)
    await _frames(4)
    await _shot("d_full_line_no_psx")
    game.psx_look.set_enabled(true)
    dialog.skip()
    for i in 240:
        if game.briefing == null:
            break
        await process_frame
    await _frames(20)
    await _shot("e_floor_1")
    var passed: bool = game.briefing == null and game.player.input_enabled
    var report := {"engine": Engine.get_version_info().string, "renderer": RenderingServer.get_video_adapter_name(),
            "size": str(root.size), "handed_over_to_floor_1": passed}
    var file := FileAccess.open(output.path_join("report.json"), FileAccess.WRITE)
    file.store_string(JSON.stringify(report, "  "))
    file.close()
    print("BRIEFING_PROBE: ", "PASS" if passed else "FAIL", " ", JSON.stringify(report))
    game.free()
    Main.contract_session = {}
    Fixture.cleanup(save_dir)
    quit(0 if passed else 1)

extends SceneTree
## D-083 · Real captures of the Aimbot HUD. At 1280x720:
## --fixed-fps 60 -s res://tools/art/aimbot_hud_probe.gd -- <dir>
## Boot, lock on a training target, last seconds and after the end; isolated save folder.
## The player is invulnerable here only, so turret hits cannot cut the ultimate short.

const Fixture := preload("res://tests/support/save_fixture.gd")
var output: String
var failures: Array[String] = []


func _initialize() -> void:
    if OS.get_cmdline_user_args().is_empty():
        quit(2)
        return
    output = OS.get_cmdline_user_args()[0]
    DirAccess.make_dir_recursive_absolute(output)
    _run.call_deferred()


func _frames(count: int) -> void:
    for frame in count:
        await process_frame


func _shot(file: String) -> void:
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(output.path_join(file + ".png"))


func _run() -> void:
    var save_dir := Fixture.new_dir("aimbot_probe")
    var game: Node3D = load("res://scenes/main.tscn").instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    root.add_child(game)
    await _frames(18)
    var player: PlayerController = game.player
    player.set_process_unhandled_input(false)
    player.set_process_input(false)
    player.health.invulnerable = true  # the arena turret would kill the player and end the ultimate
    game.help_label.visible = false
    game.psx_look.set_enabled(true)
    player.global_position = Vector3(0, .91, 0)
    player.rotation = Vector3(0, deg_to_rad(8), 0)
    player.camera.rotation = Vector3.ZERO
    player.pitch = 0
    await _frames(10)
    player.ultimate.set_equipped(UltimateController.AIMBOT)
    player.energy.set_energy(150.0)
    if not player.activate_ultimate():
        failures.append("Aimbot did not activate")
    await _frames(6)
    await _shot("a_boot")
    await _frames(40)
    await _shot("b_locked")
    var hud: AimbotHud = game.aimbot_hud
    var report := {"engine": Engine.get_version_info().string, "renderer": RenderingServer.get_video_adapter_name(),
            "size": str(root.size), "ring_radius_px": hud.ring_radius, "markers": hud.markers.size(),
            "locked": hud.markers.any(func(m: Dictionary) -> bool: return m.locked)}
    if not hud.visible or not report.locked:
        failures.append("HUD hidden or no lock while active")
    player.ultimate.time_left = 1.6
    await _frames(5)
    await _shot("c_low_time")
    player.ultimate.end()
    await _frames(3)
    await _shot("d_ended")
    if hud.visible:
        failures.append("HUD still visible after the end")
    report.failures = failures
    var file := FileAccess.open(output.path_join("report.json"), FileAccess.WRITE)
    file.store_string(JSON.stringify(report, "  ") + "\n")
    file.close()
    game.queue_free()
    await _frames(4)
    Fixture.cleanup(save_dir)
    print("D083 ", JSON.stringify(report))
    quit(0 if failures.is_empty() else 1)

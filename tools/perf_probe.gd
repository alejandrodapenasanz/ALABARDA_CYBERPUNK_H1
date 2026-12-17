extends SceneTree
## B7 · H22 · Performance report on the test machine, in a real window, with an isolated save.
## Measures frame time in five places of the F5 game: arena, safehouse, contract floors 1/2/3 (boss fight
## active on floor 3). For each: frames, average/p95/max frame time, average FPS, draw calls and objects.
## godot --path . --resolution 1280x720 -s res://tools/perf_probe.gd -- --output=C:/absolute/new/dir [--frames=300]
## The frame cap is lifted (vsync off, max_fps 0) so the numbers show the machine's headroom.

const Fixture := preload("res://tests/support/save_fixture.gd")
const Main := preload("res://scripts/main.gd")

var output := ""
var frames := 300
var save_dir := ""
var report := {"scenes": []}


func _initialize() -> void:
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("--output="):
            output = arg.trim_prefix("--output=")
        elif arg.begins_with("--frames="):
            frames = maxi(30, int(arg.trim_prefix("--frames=")))
    if output.is_empty() or DisplayServer.get_name() == "headless":
        push_error("A real rendering window and --output=<absolute directory> are required")
        quit(2)
        return
    DirAccess.make_dir_recursive_absolute(output)
    _run.call_deferred()


func _game(in_contract: bool) -> Node:
    Main.contract_session = {"active": true} if in_contract else {}
    Main.briefing_enabled = false  # D-087: measure the contract floors, not the intro
    var game: Node = load("res://scenes/main.tscn").instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    game.reload_hook = func(): pass
    root.add_child(game)
    for i in range(20):
        await process_frame
    game.player.health.invulnerable = true  # measuring, not playing: nothing may end the attempt
    return game


func _measure(label: String) -> void:
    for i in range(30):  # warm-up: shader compilation, first frames
        await process_frame
    var times: Array[float] = []
    var draw_calls := 0.0
    var objects := 0.0
    var last := Time.get_ticks_usec()
    for i in range(frames):
        await process_frame
        var now := Time.get_ticks_usec()
        times.append((now - last) / 1000.0)
        last = now
        draw_calls += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
        objects += Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
    var sorted := times.duplicate()
    sorted.sort()
    var total := 0.0
    for value in times:
        total += value
    var average := total / times.size()
    report.scenes.append({
        "scene": label, "frames": times.size(), "avg_ms": snappedf(average, 0.01),
        "p95_ms": snappedf(sorted[int(sorted.size() * 0.95) - 1], 0.01), "max_ms": snappedf(sorted[-1], 0.01),
        "avg_fps": snappedf(1000.0 / average, 0.1), "avg_draw_calls": roundi(draw_calls / frames),
        "avg_objects": roundi(objects / frames),
    })
    print("%-28s avg %6.2f ms  p95 %6.2f ms  max %6.2f ms  %6.1f fps" % [label, average,
            report.scenes[-1].p95_ms, report.scenes[-1].max_ms, 1000.0 / average])


func _run() -> void:
    DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
    Engine.max_fps = 0
    save_dir = Fixture.new_dir("perf_probe")
    report.date = Time.get_datetime_string_from_system()
    report.godot = Engine.get_version_info().string
    report.renderer = RenderingServer.get_current_rendering_driver_name()
    report.adapter = RenderingServer.get_video_adapter_name()
    report.os = OS.get_name()
    report.cpu = OS.get_processor_name()
    report.window = DisplayServer.window_get_size()
    report.psx_enabled = PsxLook.enabled
    var game := await _game(false)
    await _measure("arena (F5 start)")
    game.player.global_position = Hideout.ENTRY_SPAWN
    game.player.rotation.y = Hideout.ENTRY_YAW
    await _measure("safehouse")
    game.queue_free()
    await process_frame
    game = await _game(true)
    await _measure("contract floor 1 (bathhouse)")
    for floor_index in range(1, ContractRun.BOSS_FLOOR):
        game.contract.use_elevator(floor_index)
        if floor_index + 1 < ContractRun.BOSS_FLOOR:
            await _measure("contract floor %d" % (floor_index + 1))
    var boss_floor: ContractFloor = game.contract.floor_node(ContractRun.BOSS_FLOOR)
    game.player.global_position = boss_floor.to_world(Vector3(0, 1.0, 3.0))
    await _measure("contract floor %d (boss fight)" % ContractRun.BOSS_FLOOR)
    game.queue_free()
    await process_frame
    Main.contract_session = {}
    var file := FileAccess.open(output.path_join("perf_report.json"), FileAccess.WRITE)
    file.store_string(JSON.stringify(report, "  "))
    file.close()
    Fixture.cleanup(save_dir)
    quit(0)

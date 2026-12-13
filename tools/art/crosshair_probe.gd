extends SceneTree
## D-065/D-066. Run at 1280x720 with --fixed-fps 60 -s res://tools/art/crosshair_probe.gd -- <dir>.
## Save and settings are temporary. Captures use the real F5 HUD and pause menu.

const Fixture := preload("res://tests/support/save_fixture.gd")
var output: String
var failures: Array[String] = []
var centers := {}


func _initialize() -> void:
    if OS.get_cmdline_user_args().is_empty():
        quit(2)
        return
    output = OS.get_cmdline_user_args()[0]
    DirAccess.make_dir_recursive_absolute(output)
    _run.call_deferred()


func _capture(name: String, game: Node) -> void:
    for frame in 4:
        await process_frame
    # Windows can deliver a prior resize event several frames after a menu change.
    var image: Image
    for frame in 45:
        await RenderingServer.frame_post_draw
        image = root.get_texture().get_image()
        if image.get_size() == game.settings.resolution:
            break
    if image.get_size() != game.settings.resolution:
        failures.append(name + " wrong capture resolution")
    var center := Vector2(image.get_size()) * 0.5
    var reticle: GameCrosshair = game.crosshair
    if not reticle.get_global_transform_with_canvas().origin.is_equal_approx(root.get_visible_rect().get_center()):
        failures.append(name + " wrong logical center")
    if game.pause_menu.visible == reticle.is_visible_in_tree():
        failures.append(name + " wrong visibility")
    if not game.pause_menu.visible:
        var pixel := image.get_pixelv(Vector2i(center))
        var tint := reticle.crosshairColor
        if reticle.crosshairDot and Vector3(pixel.r, pixel.g, pixel.b).distance_to(Vector3(tint.r, tint.g, tint.b)) > 0.08:
            failures.append(name + " wrong pixel at screen center")
        centers[name] = {"size": str(image.get_size()), "center": str(center), "pixel": pixel.to_html(false)}
    if image.save_png(output.path_join(name + ".png")) != OK:
        failures.append(name + " cannot save PNG")


func _run() -> void:
    var save_dir := Fixture.new_dir("crosshair")
    var game: Node3D = load("res://scenes/main.tscn").instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    root.add_child(game)
    for frame in 16:
        await process_frame
    game.help_label.visible = false
    await _capture("hud", game)
    var menu: PauseMenu = game.pause_menu
    menu.open()
    menu.select_tab(PauseMenu.TABS.find("MIRA"))
    await _capture("menu", game)
    menu.adjust(1)
    await _capture("barras_xl", game)
    menu.close()
    game.help_label.visible = false
    await _capture("barras_xl_hud", game)
    menu.open()
    menu.select_tab(PauseMenu.TABS.find("MIRA"))
    menu.adjust(1)
    await _capture("barras", game)
    menu.adjust(-1)
    menu.adjust(-1)
    for key in ["color", "lineStyle", "size", "thickness", "gap", "tStyle"]:
        menu.cursor = menu.rows.find_custom(func(row): return row.get("id") == key)
        menu.adjust(1)
    menu.cursor = menu.rows.find_custom(func(row): return row.get("id") == "color")
    menu.adjust(1)
    await _capture("preview", game)
    menu.close()
    game.help_label.visible = false
    game.psx_look.set_enabled(false)
    await _capture("custom", game)
    for size in GameSettings.RESOLUTIONS.slice(1):
        game.settings.set_resolution(size)
        game.settings.apply_window()
        await _capture(str(size.x), game)
    var report := {"engine": Engine.get_version_info().string, "renderer": RenderingServer.get_video_adapter_name(),
            "centers": centers, "failures": failures}
    var file := FileAccess.open(output.path_join("report.json"), FileAccess.WRITE)
    file.store_string(JSON.stringify(report, "  ") + "\n")
    file.close()
    game.queue_free()
    for frame in 4:
        await process_frame
    Fixture.cleanup(save_dir)
    print("D066 ", JSON.stringify(report))
    quit(0 if failures.is_empty() else 1)

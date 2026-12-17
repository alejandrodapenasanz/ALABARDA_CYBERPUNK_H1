extends SceneTree
## D-088/D-090 · Real captures of the Yakuza contract floors (the bathhouse and the office tower, with the
## OFFICE pack furniture, A-006), in the F5 game with an isolated save and the intro off. A free camera per view; the player stays frozen.
## godot --path . --resolution 1280x720 -s res://tools/art/contract_floors_probe.gd -- <absolute dir>
## Prints CONTRACT_FLOORS_PROBE: PASS when every floor carries its pack furniture.

const Fixture := preload("res://tests/support/save_fixture.gd")
const Main := preload("res://scripts/main.gd")
## [file, floor, camera (local), look at (local)]
const VIEWS := [
    ["b1_entrance", 1, Vector3(0, 1.7, 14.6), Vector3(0, 1.2, 9.0)],
    ["b1_reception", 1, Vector3(-3.5, 1.9, 13.0), Vector3(0.6, 1.3, 9.3)],
    ["b1_lounge", 1, Vector3(-7.5, 2.0, 13.5), Vector3(-17.0, 0.8, 11.0)],
    ["b1_men_lockers", 1, Vector3(-6.5, 1.7, 7.0), Vector3(-15.0, 1.0, 0.0)],
    ["b1_staff_room", 1, Vector3(0, 1.7, 7.4), Vector3(0, 0.9, -2.5)],
    ["b1_men_bath", 1, Vector3(-6.5, 1.8, -3.6), Vector3(-13.0, 0.6, -12.0)],
    ["b1_women_bath", 1, Vector3(6.5, 1.8, -3.6), Vector3(13.0, 0.8, -11.0)],
    ["b1_mural", 1, Vector3(-11.0, 1.7, -4.0), Vector3(-11.0, 2.6, -16.0)],
    ["b1_elevator", 1, Vector3(-4.0, 1.7, -6.0), Vector3(0.0, 1.2, -14.5)],
    ["f2_reception", 2, Vector3(0, 1.7, 11.5), Vector3(0, 0.8, 4.0)],
    ["f2_open_office", 2, Vector3(-1.0, 2.2, 0.0), Vector3(-7.0, 0.6, -4.5)],
    ["f4_anteroom", 4, Vector3(0, 1.7, 16.0), Vector3(0, 0.9, 8.0)],
    ["f4_boss_office", 4, Vector3(0, 2.2, -8.0), Vector3(0, 0.8, -22.0)],
]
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


func _run() -> void:
    var save_dir := Fixture.new_dir("contract_floors_probe")
    Main.contract_session = {"active": true}
    Main.briefing_enabled = false
    var game: Node3D = load("res://scenes/main.tscn").instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    game.reload_hook = func(): pass
    root.add_child(game)
    game.help_label.visible = false
    game.psx_look.set_enabled(true)
    await _frames(30)
    var contract: YakuzaContract = game.contract
    game.player.process_mode = Node.PROCESS_MODE_DISABLED
    var furnished := {}
    for floor_node in contract.floors:
        var count := 0
        for child in floor_node.get_children():
            if child.has_meta("model"):
                count += 1
        furnished[floor_node.index] = count
    var camera := Camera3D.new()
    camera.fov = 75.0
    game.add_child(camera)
    for view in VIEWS:
        contract._activate(view[1])
        var floor_node: ContractFloor = contract.floor_node(view[1])
        camera.global_position = floor_node.to_world(view[2])
        camera.look_at(floor_node.to_world(view[3]))
        camera.make_current()
        await _frames(8)
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png(output.path_join(view[0] + ".png"))
    # D-089 · boss health bar: the player walks into the arena, the boss takes a hit, HUD capture
    contract.run.floor = ContractRun.BOSS_FLOOR
    contract._activate(ContractRun.BOSS_FLOOR)
    game.player.process_mode = Node.PROCESS_MODE_INHERIT
    game.player.global_position = contract.floor_node(ContractRun.BOSS_FLOOR).to_world(Vector3(0, 1.0, 3.0))
    game.player.rotation = Vector3.ZERO
    game.player.camera.make_current()
    await _frames(4)
    contract.boss.health.apply_damage(DamageInfo.create(contract.boss.health.max_health * 0.3, DamageInfo.HITSCAN,
            game.player))
    await _frames(6)
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(output.path_join("f4_boss_bar.png"))
    var bar_shown: bool = game.boss_bar.visible
    var passed: bool = bar_shown and furnished[1] >= 20 and furnished[2] >= 20 and furnished[4] >= 10
    var report := {"engine": Engine.get_version_info().string, "renderer": RenderingServer.get_video_adapter_name(),
            "size": str(root.size), "pack_furniture_per_floor": furnished, "boss_bar_shown": bar_shown}
    var file := FileAccess.open(output.path_join("report.json"), FileAccess.WRITE)
    file.store_string(JSON.stringify(report, "  "))
    file.close()
    print("CONTRACT_FLOORS_PROBE: ", "PASS" if passed else "FAIL", " ", JSON.stringify(report))
    game.free()
    Main.contract_session = {}
    Main.briefing_enabled = true
    Fixture.cleanup(save_dir)
    quit(0 if passed else 1)

extends SceneTree
## D-051/D-052 · Rendered FPS captures of the Beretta and Uzi rigs (idle, shot, reload; Beretta also
## last shot with the slide locked and the empty reload) plus a JSON dump
## of the imported hierarchy and retargeted tracks. Isolated save. Usage:
## Godot --path . --resolution 1280x720 -s res://tools/art/rig_weapons_probe.gd -- --output=<dir>

const Fixture := preload("res://tests/support/save_fixture.gd")
var output := ""
var game: Node3D
var report := {}


func _initialize() -> void:
    for argument in OS.get_cmdline_user_args():
        if argument.begins_with("--output="):
            output = argument.trim_prefix("--output=")
    if output.is_empty():
        quit(2)
        return
    DirAccess.make_dir_recursive_absolute(output)
    _run.call_deferred()


func _run() -> void:
    var save_dir := Fixture.new_dir("rig_probe")
    game = load("res://scenes/main.tscn").instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    root.add_child(game)
    await _frames(15)
    var player: PlayerController = game.player
    player.set_process_unhandled_input(false)
    player.set_process_input(false)
    for id in [&"pistol_suppressed", &"uzi"]:
        await _equip(player, id)
        var weapon := player.weapon
        report[id] = _describe(weapon)
        report[id]["left_arm_folded"] = not weapon.model.find_children("*", "Skeleton3D", true, false).filter(
                func(s): return s.get_meta("left_arm_folded", false)).is_empty()
        player.global_position = Vector3(0, 0.91, 0)
        player.rotation = Vector3.ZERO
        player.camera.rotation = Vector3.ZERO
        player.pitch = 0
        await _frames(10)
        await _capture("%s_idle.png" % id)
        report[id]["idle_transform"] = str(weapon.transform)
        await _side_view(player, "%s_side.png" % id, Vector3(2.0, -0.3, -0.5), Vector3(0, PI * 0.5, 0))
        await _side_view(player, "%s_top.png" % id, Vector3(0.3, 2.0, -0.5), Vector3(-PI * 0.5, 0, 0))
        weapon.trigger()
        await _frames(2)
        await _capture("%s_shot.png" % id)
        await _frames(30)
        if id == &"pistol_suppressed":
            # D-052: last round -> slide locked back while idle -> empty reload releases it.
            weapon.attack_machine.ammo = 1
            weapon.trigger()
            await _frames(3)
            await _capture("%s_lastshot.png" % id)
            await _wait(0.6)
            report[id]["slide_locked_idle"] = weapon.rigged_viewmodel.slide_locked
            report[id]["idle_clip"] = str(weapon.animation_player.get_animation(&"idle").get_meta("source_clip", &""))
            await _capture("%s_locked_idle.png" % id)
            await _side_view(player, "%s_locked_side.png" % id, Vector3(2.0, -0.3, -0.5), Vector3(0, PI * 0.5, 0))
            weapon.request_reload()
            report[id]["reload_clip"] = str(weapon.animation_player.get_animation(&"reload").get_meta("source_clip", &""))
            for t in [0.3, 0.85]:
                await _wait((0.3 if t == 0.3 else 0.55) * weapon.data.reload_anim_s)
                await _capture("%s_reload_empty_%d.png" % [id, int(t * 100)])
            await _frames(40)
            report[id]["after_empty_reload"] = {"locked": weapon.rigged_viewmodel.slide_locked,
                "idle": str(weapon.animation_player.get_animation(&"idle").get_meta("source_clip", &"")),
                "reload": str(weapon.animation_player.get_animation(&"reload").get_meta("source_clip", &"")),
                "ammo": weapon.attack_machine.ammo}
        weapon.attack_machine.ammo = 1
        weapon.request_reload()
        for t in [0.25, 0.5, 0.8]:
            await _wait(t * weapon.data.reload_anim_s - (0.0 if t == 0.25 else 0.0))
            await _capture("%s_reload_%d.png" % [id, int(t * 100)])
        await _frames(30)
        # Look at the floor and back: the wall guard must tuck the gun and then restore the mount.
        var sensitivity: float = player.config.mouse_sensitivity
        for step in range(20):
            player.look(Vector2(0, 1.4 / 20.0 / sensitivity))
            await _frames(1)
        report[id]["looking_down"] = str(weapon.transform)
        for step in range(20):
            player.look(Vector2(0, -1.4 / 20.0 / sensitivity))
            await _frames(1)
        await _frames(10)
        report[id]["after_look"] = str(weapon.transform)
        report[id]["mount_restored"] = weapon.transform.is_equal_approx(WeaponSlots.MOUNT)
        await _capture("%s_after_look.png" % id)
    var file := FileAccess.open(output.path_join("report.json"), FileAccess.WRITE)
    file.store_string(JSON.stringify(report, "  "))
    file.close()
    Fixture.cleanup(save_dir)
    quit(0)


func _equip(player: PlayerController, id: StringName) -> void:
    var slots := player.weapon_slots
    var index := slots.loadout.find(id)
    if index < 0:
        for pickup in game.get_children():
            if pickup is WeaponPickup and pickup.weapon_id == id:
                player.global_position = pickup.global_position + Vector3(0, 0.91, 1.4)
                player.rotation = Vector3.ZERO
                player.camera.rotation = Vector3.ZERO
                player.pitch = 0
                var direction: Vector3 = pickup.global_position + Vector3(0, 0.18, 0) - player.camera.global_position
                player.look(Vector2(0, -atan2(direction.y, Vector2(direction.x, direction.z).length()) / player.config.mouse_sensitivity))
                await _frames(4)
                player.try_interact()
        index = slots.loadout.find(id)
    elif index != slots.equipped_slot:
        player.select_slot(index)
    for i in range(120):
        await process_frame
        if player.weapon != null and player.weapon.data.id == id and not player.weapon.attack_machine.is_busy():
            break


func _describe(weapon: Weapon) -> Dictionary:
    var nodes := []
    for node in weapon.model.find_children("*", "", true, false):
        var n3 := node as Node3D
        nodes.append({"path": str(weapon.get_path_to(node)), "class": node.get_class(),
            "pos": str(n3.position) if n3 else "", "rot": str(n3.rotation_degrees) if n3 else "", "scale": str(n3.scale) if n3 else ""})
    var tracks := {}
    for animation_name in weapon.animation_player.get_animation_list():
        var animation := weapon.animation_player.get_animation(animation_name)
        var paths := []
        for track in range(min(animation.get_track_count(), 12)):
            paths.append(str(animation.track_get_path(track)))
        tracks[animation_name] = {"length": animation.length, "tracks": animation.get_track_count(), "first": paths}
    var skeletons := []
    for skeleton in weapon.model.find_children("*", "Skeleton3D", true, false):
        skeletons.append({"path": str(weapon.get_path_to(skeleton)), "bones": skeleton.get_bone_count()})
    return {"local_asset": weapon.model.get_meta("local_asset", "fallback"), "rigged": weapon.rigged_viewmodel != null,
        "weapon_transform": str(weapon.transform), "nodes": nodes, "skeletons": skeletons, "animations": tracks}


## Orthographic side/top view of the viewmodel, HUD hidden: shows how the hands sit on the grip.
func _side_view(player: PlayerController, name: String, at: Vector3, turn: Vector3) -> void:
    var side := Camera3D.new()
    side.projection = Camera3D.PROJECTION_ORTHOGONAL
    side.size = 1.1
    side.near = 0.01
    player.camera.add_child(side)
    side.position = at
    side.rotation = turn
    side.current = true
    var hidden := []
    for layer in game.find_children("*", "CanvasLayer", true, false):
        if layer.visible:
            hidden.append(layer)
            layer.visible = false
    await _frames(3)
    await _capture(name)
    for layer in hidden:
        layer.visible = true
    player.camera.current = true
    side.queue_free()
    await _frames(2)


func _capture(name: String) -> void:
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(output.path_join(name))


func _wait(seconds: float) -> void:
    await create_timer(maxf(seconds, 0.0)).timeout


func _frames(count: int) -> void:
    for i in range(count):
        await process_frame

extends SceneTree
## Actual F5 pickup path and rendered visibility, with an isolated save. Diagnostic masks use
## the same camera and skinned geometry; normal captures preserve the game's materials.

const Fixture := preload("res://tests/support/save_fixture.gd")
var output := ""
var game: Node3D
var failures: Array[String] = []
var records: Array[Dictionary] = []


func _initialize() -> void:
    for argument in OS.get_cmdline_user_args():
        if argument.begins_with("--output="):
            output = argument.trim_prefix("--output=")
    if output.is_empty() or DisplayServer.get_name() == "headless":
        quit(2)
        return
    DirAccess.make_dir_recursive_absolute(output)
    _run.call_deferred()


func _run() -> void:
    var save_dir := Fixture.new_dir("weapon_hands_graphics")
    game = load("res://scenes/main.tscn").instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    root.add_child(game)
    await _frames(15)
    var player: PlayerController = game.player
    # Keep can_act/interaction enabled, while ignoring live keyboard/mouse events in the probe.
    player.set_process_unhandled_input(false)
    player.set_process_input(false)
    var pickups: Array[WeaponPickup] = []
    var revolver_only := OS.get_cmdline_user_args().has("--revolver-only")
    if revolver_only:
        game.help_label.visible = false
    for child in game.get_children():
        if child is WeaponPickup and (not revolver_only or child.weapon_id == &"revolver"):
            pickups.append(child)
    for pickup in pickups:
        var id := pickup.weapon_id
        var existing := player.weapon_slots.loadout.find(id)
        if existing >= 0 and existing != player.weapon_slots.equipped_slot:
            player.select_slot(existing)
        await _settle()
        player.global_position = pickup.global_position + Vector3(0, 0.91, 1.4)
        player.velocity = Vector3.ZERO
        player.rotation = Vector3.ZERO
        player.camera.rotation = Vector3.ZERO
        player.pitch = 0
        var direction := pickup.global_position + Vector3(0, 0.18, 0) - player.camera.global_position
        var pitch := atan2(direction.y, Vector2(direction.x, direction.z).length())
        player.look(Vector2(0, -pitch / player.config.mouse_sensitivity))
        await _frames(4)
        var picked := player.try_interact()
        if not picked or player.weapon == null or player.weapon.data.id != id:
            failures.append("pickup failed: " + String(id))
            continue
        await _settle()
        var pickup_visibility := {}
        if id == &"revolver":
            await _capture("revolver_pickup_down.png")
            pickup_visibility = await _visibility(player.weapon, "revolver_pickup_down")
            if pickup_visibility.arms_pixels < 100 or pickup_visibility.weapon_pixels < 100:
                failures.append("revolver disappeared while looking down after pickup")
        player.look(Vector2(0, player.pitch / player.config.mouse_sensitivity))
        await _frames(8)
        var record := {"weapon": id, "pickup": picked,
            "pickup_visibility": pickup_visibility,
            "after_pickup_pose": str(player.weapon.transform),
            "mount_restored": player.weapon.transform.is_equal_approx(WeaponSlots.MOUNT)}
        if not record.mount_restored:
            failures.append("normal mount not restored: " + String(id))
        await _capture(String(id) + "_idle.png")
        record["rendered"] = await _visibility(player.weapon, String(id))
        if record.rendered.arms_pixels < 100:
            failures.append("hands not visible: " + String(id))
        if record.rendered.weapon_pixels < 100:
            failures.append("weapon not visible: " + String(id))
        # Exercise a complete holster/draw cycle, including local revolver draw variations.
        var slot := player.weapon_slots.equipped_slot
        player.select_slot(slot)
        await _settle()
        player.select_slot(slot)
        await _settle()
        record["redrawn"] = player.weapon != null and player.weapon.data.id == id and player.weapon.visible
        if not record.redrawn:
            failures.append("holster/draw failed: " + String(id))
        records.append(record)
    var expected := 1 if revolver_only else 6
    var result := {"status": "PASS" if failures.is_empty() and records.size() == expected else "FAIL",
        "godot": Engine.get_version_info().string, "gpu": RenderingServer.get_video_adapter_name(),
        "display": DisplayServer.get_name(), "weapons": records, "failures": failures}
    FileAccess.open(output.path_join("probe.json"), FileAccess.WRITE).store_string(JSON.stringify(result, "  "))
    game.free()
    await process_frame
    Fixture.cleanup(save_dir)
    print("WEAPON_HANDS_PROBE ", result.status, " ", failures)
    quit(0 if result.status == "PASS" else 1)


func _visibility(weapon: Weapon, name: String) -> Dictionary:
    var camera: Camera3D = game.player.camera
    var mask := camera.cull_mask
    var environment := camera.environment
    var previous := []
    var animator := weapon.animation_player
    var process_mode := animator.callback_mode_process
    animator.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
    for child in weapon.model.find_children("*", "MeshInstance3D", true, false):
        var mesh := child as MeshInstance3D
        previous.append([mesh, mesh.layers, mesh.material_override])
        mesh.layers = 1 << 19
        var material := StandardMaterial3D.new()
        material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        material.cull_mode = BaseMaterial3D.CULL_DISABLED
        material.albedo_color = Color.BLUE if mesh.get_meta("viewmodel_arms", false) else Color.RED
        mesh.material_override = material
    camera.cull_mask = 1 << 19
    camera.environment = Environment.new()
    camera.environment.background_mode = Environment.BG_COLOR
    camera.environment.background_color = Color.BLACK
    await _frames(2)
    await RenderingServer.frame_post_draw
    var picture := root.get_texture().get_image()
    picture.save_png(output.path_join(name + "_visibility_mask.png"))
    var arms_pixels := 0
    var weapon_pixels := 0
    # HUD colours are excluded: all weapon viewmodels occupy the lower half of the viewport.
    for y in range(picture.get_height() / 2, picture.get_height()):
        for x in range(picture.get_width()):
            var color := picture.get_pixel(x, y)
            if color.b > 0.8 and color.r < 0.1 and color.g < 0.1:
                arms_pixels += 1
            if color.r > 0.8 and color.g < 0.1 and color.b < 0.1:
                weapon_pixels += 1
    for entry in previous:
        entry[0].layers = entry[1]
        entry[0].material_override = entry[2]
    camera.cull_mask = mask
    camera.environment = environment
    animator.callback_mode_process = process_mode
    return {"arms_pixels": arms_pixels, "weapon_pixels": weapon_pixels}


func _settle() -> void:
    for attempt in range(90):
        await physics_frame
        if game.player.weapon == null or game.player.weapon.attack_machine.state == AttackStateMachine.State.READY:
            break
    await _frames(2)


func _frames(count: int) -> void:
    for frame in range(count):
        await physics_frame


func _capture(name: String) -> void:
    await _frames(2)
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(output.path_join(name))

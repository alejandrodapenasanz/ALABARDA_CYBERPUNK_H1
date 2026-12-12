extends SceneTree
## D-056: actual Godot captures at the gameplay camera and close up, PSX on/off.
## Uses an isolated save/settings fixture. Run with --fixed-fps 60 and -- --output=<dir>.

const Fixture := preload("res://tests/support/save_fixture.gd")
var output := ""
var game: Node3D
var failures: Array[String] = []
var motion := {}
var capture_motion := false


func _initialize() -> void:
    for argument in OS.get_cmdline_user_args():
        if argument == "--capture-motion":
            capture_motion = true
        if argument.begins_with("--output="):
            output = argument.trim_prefix("--output=")
    if output.is_empty():
        quit(2)
        return
    DirAccess.make_dir_recursive_absolute(output)
    _run.call_deferred()


func _run() -> void:
    var save_dir := Fixture.new_dir("beretta_texture")
    game = load("res://scenes/main.tscn").instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    root.add_child(game)
    await _frames(20)
    var player: PlayerController = game.player
    player.set_process_unhandled_input(false)
    player.set_process_input(false)
    if player.weapon == null or player.weapon.data.id != &"pistol_suppressed":
        player.select_slot(1)
    await _frames(40)
    var weapon: Weapon = player.weapon
    if weapon == null or weapon.rigged_viewmodel == null:
        failures.append("Beretta rig missing")
        Fixture.cleanup(save_dir)
        quit(1)
        return
    player.global_position = Vector3(0, .91, 0)
    player.rotation = Vector3.ZERO
    player.camera.rotation = Vector3.ZERO
    player.pitch = 0
    weapon.animation_player.pause()
    weapon.animation_player.seek(0, true)
    var textures := {}
    for mesh in weapon.model.find_children("*", "MeshInstance3D", true, false):
        for surface in range(mesh.mesh.get_surface_count()):
            var material := mesh.mesh.surface_get_material(surface) as BaseMaterial3D
            if material != null and material.albedo_texture != null:
                textures[material.resource_name] = str(material.albedo_texture.get_size())
    for enabled in [false, true]:
        game.psx_look.set_enabled(enabled)
        await _capture("fps_psx_%s.png" % enabled)
    var camera := Camera3D.new()
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.size = .48
    camera.near = .01
    player.camera.add_child(camera)
    camera.position = Vector3(1.2, -.24, -.82)
    camera.rotation = Vector3(0, PI * .5, 0)
    camera.current = true
    var hidden := []
    for layer in game.find_children("*", "CanvasLayer", true, false):
        if layer.visible and layer.name != "PsxScreen":
            hidden.append(layer)
            layer.visible = false
    for enabled in [false, true]:
        game.psx_look.set_enabled(enabled)
        await _capture("detail_psx_%s.png" % enabled)
    for layer in hidden:
        layer.visible = true
    player.camera.current = true
    camera.queue_free()
    game.help_label.visible = false
    weapon.animation_player.play(&"idle")
    await _frames(3)
    await _measure_shot(weapon, player.camera)
    weapon.attack_machine.ammo = 1
    if not weapon.trigger():
        failures.append("Last-round trigger rejected")
    await _frames(3)
    var locked: bool = weapon.rigged_viewmodel.slide_locked
    if not locked:
        failures.append("Slide did not lock after last shot")
    await _capture("last_round.png")
    var slide := weapon.model.find_child("Slide", true, false) as Node3D
    if absf(slide.position.z - motion.peak_slide) > .001:
        failures.append("Last shot does not reach the normal rear pose")
    # PlayerController automatically starts the empty reload after attack recovery.
    await _frames(20)
    var empty_clip: StringName = weapon.animation_player.get_animation(&"reload").get_meta("source_clip", &"")
    if empty_clip != &"reload_empty":
        failures.append("Automatic reload did not use the empty clip")
    await _capture("reload_empty.png")
    if absf(slide.position.z - motion.peak_slide) > .001:
        failures.append("Slide jumped forward before release")
    await _frames(65)
    var reload_ok: bool = not weapon.rigged_viewmodel.slide_locked and weapon.attack_machine.ammo == weapon.data.magazine_size
    if not reload_ok or absf(slide.position.z) > .001:
        failures.append("Empty reload did not restore magazine/release slide")
    var file := FileAccess.open(output.path_join("report.json"), FileAccess.WRITE)
    file.store_string(JSON.stringify({"engine": Engine.get_version_info(), "textures": textures,
        "last_round_slide_locked": locked, "empty_reload_clip": str(empty_clip), "empty_reload_ok": reload_ok,
        "renderer": RenderingServer.get_video_adapter_name(), "motion": motion, "failures": failures}, "  "))
    file.close()
    Fixture.cleanup(save_dir)
    quit(0 if failures.is_empty() else 1)


## Measure rendered poses across the attack/recovery boundary in the actual PSX view.
func _measure_shot(weapon: Weapon, camera: Camera3D) -> void:
    var kick := weapon.model.find_child("Kick", true, false) as Node3D
    var slide := kick.get_node("Slide") as MeshInstance3D
    var muzzle := kick.get_node("Muzzle") as Node3D
    var rear := slide.get_aabb().get_center()
    rear.z = slide.get_aabb().end.z
    var origin := camera.unproject_position(muzzle.global_position)
    var initial_camera := camera.global_basis
    var initial_ammo := weapon.attack_machine.ammo
    var frames := []
    var held := 0
    var longest_hold := 0
    var peak := 0.0
    var lift := 0.0
    var travel_px := 0.0
    var pitch := 0.0
    if not weapon.trigger():
        failures.append("Normal shot rejected")
    for i in range(24):
        await RenderingServer.frame_post_draw
        var rise := origin.y - camera.unproject_position(muzzle.global_position).y
        var displacement := camera.unproject_position(slide.to_global(rear)).distance_to(
                camera.unproject_position(kick.to_global(rear)))
        var angle := rad_to_deg(kick.rotation.x)
        if slide.position.z > .088:
            held += 1
            longest_hold = maxi(longest_hold, held)
        else:
            held = 0
        peak = maxf(peak, slide.position.z)
        pitch = maxf(pitch, angle)
        lift = maxf(lift, rise)
        travel_px = maxf(travel_px, displacement)
        frames.append([i, slide.position.z, angle, rise, displacement])
        if not camera.global_basis.is_equal_approx(initial_camera):
            failures.append("Visual kick changed aim")
        if capture_motion:
            var crop := root.get_texture().get_image().get_region(Rect2i(640, 320, 544, 400))
            crop.save_png(output.path_join("motion_%02d.png" % i))
        if i == 5:
            root.get_texture().get_image().save_png(output.path_join("recoil.png"))
    motion = {"peak_slide": peak, "consecutive_rear_frames": longest_hold, "lift_px": lift, "peak_pitch": pitch,
        "slide_px": travel_px, "columns": ["frame", "slide", "pitch", "lift_px", "slide_px"], "frames": frames}
    if longest_hold < 4 or pitch < 13.0 or lift < 45.0 or travel_px < 20.0:
        failures.append("Slide or recoil not readable at 1280x720, 60 fps")
    if absf(slide.position.z) > .001 or absf(kick.rotation.x) > .01 or weapon.attack_machine.ammo != initial_ammo - 1:
        failures.append("Normal shot did not settle or consumed unexpected ammo")


func _frames(count: int) -> void:
    for i in range(count):
        await process_frame


func _capture(filename: String) -> void:
    await _frames(3)
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(output.path_join(filename))

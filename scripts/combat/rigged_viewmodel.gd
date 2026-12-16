extends RefCounted
## Imported viewmodels for the pistol variants, Uzi and D-059 rifles.
## One AnimationPlayer drives bones/nodes and gameplay events, exactly like the revolver adapter (D-047).
## The asset's own clips replace the procedural Model recoil:
## - shots play at NATIVE speed: attack + recovery are the first slice of the shoot clip, and the
##   remainder ("settle") plays while READY, so a new shot can cut it like in classic FPS games.
##   Cadence therefore still comes only from WeaponData (D-005);
## - reload/draw are retimed to WeaponData, so balance values are unchanged;
## - sound events from the manifest are keyed on the retimed clips (mechanical sounds);
## - D-052 slide lock: after the last round the pistol idles with the slide back ("idle_empty")
##   and reloads with "reload_empty", which releases it. Drawing the gun clears the lock.
## Without the local GLB/manifest attach() returns false and Weapon keeps its previous fallback.

const MuzzleFlash := preload("res://scripts/combat/muzzle_flash.gd")
const PistolCasing := preload("res://scripts/combat/pistol_casing.gd")
const LaserSight := preload("res://scripts/combat/laser_sight.gd")
## D-082 · Pistol models that carry a laser sight in first person.
const LASER_MODELS := [&"hudson"]
## Visual anchors in the animated Kick node, before the FPS framing transform.
const CASING_ORIGINS := {
    &"beretta_m9": Vector3(0.022, 0.11, -0.105),
    &"heavy_pistol": Vector3(0.0242, 0.1385, -0.115),
    &"hudson": Vector3(0.023, 0.098, -0.09),
}
const FirstPersonArms := preload("res://scripts/combat/first_person_arms.gd")
const MOUNT_ORIGIN := Vector3(0.32, -0.28, -0.55)  # WeaponSlots.MOUNT, kept here to avoid a cycle
const SETTLE := &"settle"
const RELOAD_STATE := 3  # AttackStateMachine.State.RELOAD, kept here to avoid a cycle

const SPECS := {
    # D-052: Beretta M9 of the PSX Pistol Pack replaces the A3000 (D-051) as suppressed pistol.
    &"pistol_suppressed": {
        "scene": "res://resources/local_experiments/beretta_m9/beretta_m9.glb",
        "world": "res://resources/local_experiments/beretta_m9/beretta_m9_world.glb",
        "manifest": "res://resources/local_experiments/beretta_m9/conversion.json",
        "sounds": "res://resources/local_experiments/a3000/sound/",
        "idle": &"idle", "shots": [&"shoot"], "last_shot": &"shootlast",
        "reload": &"reload", "draws": [&"draw"],
        "idle_empty": &"idle_empty", "reload_empty": &"reload_empty",
        "eye_origin": false, "arms_pose": &"beretta_m9", "arms_parent": &"Kick",
        "one_hand": true,
    },
    &"uzi": {
        "scene": "res://resources/local_experiments/uzi/uzi.glb",
        "world": "res://resources/local_experiments/uzi/uzi_world.glb",
        "manifest": "res://resources/local_experiments/uzi/conversion.json",
        "idle": &"idle", "shots": [&"shoot"], "last_shot": &"shoot",
        "reload": &"reload", "draws": [&"draw"],
        "eye_origin": false, "arms_pose": &"pistol_suppressed", "arms_parent": &"Kick",
        "arms_offset": Vector3(0.0, -0.05, -0.12),
        "muzzle": &"Muzzle", "flash_texture": "res://resources/local_experiments/uzi/muzzle.png",
    },
}

var spec: Dictionary
var record: Dictionary
var source := AnimationLibrary.new()
## Weapon-space envelope of the weapon meshes over every used clip (hands excluded).
var bounds := AABB()
## GoldSrc rigs bring their own framing; WeaponData.viewmodel_offset is not applied to them.
var native_framing := false
var shot_index := 0
var draw_index := 0
var flash: Node3D
## D-052: slide held back after the last round, until a reload or a draw.
var slide_locked := false
var _casing_anchor: Node3D
var laser: Node3D
var _pistol_view: Node3D
var _framing_shift := Vector3.ZERO
var _weapon: Node3D
var _data: Resource


static func has_spec(id: StringName) -> bool:
    return id == &"rifle_suppressed" or SPECS.has(id)


static func _spec_for(data: WeaponData) -> Dictionary:
    if data.id == &"pistol_suppressed" and data.pistol_model in ["HEAVY_PISTOL", "HUDSON"]:
        var skin := data.pistol_model.to_lower()
        var directory := "res://resources/local_experiments/pistols/%s/" % skin
        var pistol: Dictionary = SPECS[data.id].duplicate()
        pistol.scene = directory + skin + ".glb"
        pistol.world = directory + skin + "_world.glb"
        pistol.manifest = directory + "conversion.json"
        pistol.arms_pose = StringName(skin)
        return pistol
    if data.id != &"rifle_suppressed":
        return SPECS.get(data.id, {})
    var variant := data.rifle_model.to_lower()
    if variant not in ["as_val", "vihr_sr3", "vs_vin"]:
        variant = "as_val"
    var folder := "res://resources/local_experiments/rifles/%s/" % variant
    return {
        "scene": folder + variant + ".glb", "world": folder + variant + "_world.glb",
        "manifest": folder + "conversion.json", "eye_origin": false,
        "idle": &"idle", "shots": [&"shoot"], "last_shot": &"shoot",
        "reload": &"reload", "draws": [&"draw"], "holster": &"holster",
        "hands": [&"GloveR", &"GloveL"],
    }


static func world_scene(data: WeaponData) -> String:
    var path: String = _spec_for(data).get("world", "")
    return path if path != "" and ResourceLoader.exists(path) else ""


func attach(weapon: Node3D, model: Node3D, data: WeaponData) -> bool:
    spec = _spec_for(data)
    if spec.is_empty() or not ResourceLoader.exists(spec.scene) or not FileAccess.file_exists(spec.manifest):
        return false
    var parsed = JSON.parse_string(FileAccess.get_file_as_string(spec.manifest))
    if not parsed is Dictionary or not parsed.has("wall_bounds") or not parsed.has("animations"):
        return false
    record = parsed
    var scene := load(spec.scene) as PackedScene
    if scene == null:
        return false
    var imported := scene.instantiate() as Node3D
    if imported == null:
        return false
    imported.name = "Local_%s" % data.id
    native_framing = spec.eye_origin
    if native_framing:
        imported.position = -MOUNT_ORIGIN
    model.add_child(imported)
    var animator := imported.find_child("AnimationPlayer", true, false) as AnimationPlayer
    if animator == null:
        imported.free()
        return false
    var animation_root := animator.get_node(animator.root_node)
    for animation_name in animator.get_animation_list():
        if animation_name == &"RESET":
            continue
        var animation: Animation = animator.get_animation(animation_name).duplicate(true)
        for track in range(animation.get_track_count()):
            var path := animation.track_get_path(track)
            var target := animation_root.get_node_or_null(NodePath(path.get_concatenated_names()))
            if target == null:
                continue
            var suffix := ":" + path.get_concatenated_subnames() if path.get_subname_count() else ""
            animation.track_set_path(track, NodePath(str(weapon.get_path_to(target)) + suffix))
        source.add_animation(animation_name, animation)
    animator.free()
    for required in _required_clips():
        if not source.has_animation(required):
            imported.free()
            source = AnimationLibrary.new()
            return false
    _weapon = weapon
    var p: Array = record.wall_bounds.position
    var s: Array = record.wall_bounds.size
    bounds = AABB(Vector3(p[0], p[1], p[2]), Vector3(s[0], s[1], s[2]))
    if native_framing:
        bounds.position += imported.position
    for child in imported.find_children("*", "MeshInstance3D", true, false):
        var mesh := child as MeshInstance3D
        mesh.extra_cull_margin = 2.0  # rest bounds do not cover the animated viewmodel
        if mesh.name in spec.get("hands", []):
            mesh.set_meta("viewmodel_arms", true)
    if spec.has("arms_pose"):
        _attach_arms(model, imported)
    if spec.has("muzzle"):
        var muzzle := imported.find_child(String(spec.muzzle), true, false) as Node3D
        if muzzle != null:
            flash = MuzzleFlash.new()
            flash.name = "MuzzleFlash"
            flash.texture_path = spec.flash_texture
            muzzle.add_child(flash)
    model.set_meta("local_asset", spec.scene)
    model.set_meta("source_clips", source.get_animation_list())
    return true


func _required_clips() -> Array:
    var names: Array = [spec.idle, spec.reload, spec.last_shot]
    names.append_array(spec.shots)
    names.append_array(spec.draws)
    for key in ["idle_empty", "reload_empty", "holster"]:
        if spec.has(key):
            names.append(spec[key])
    return names


## A-008 hands on the grip pose of the pistol (D-048), parented to the gun's recoil node.
func _attach_arms(model: Node3D, imported: Node3D) -> void:
    FirstPersonArms.attach(model, spec.arms_pose, false)
    var arms := model.get_node_or_null("FirstPersonArms") as Node3D
    var parent := imported.find_child(String(spec.arms_parent), true, false) as Node3D
    if arms == null or parent == null:
        return
    # D-062. Frame only the FPS copy, rotating/scaling about the hand instead of the origin.
    # Apply the same transform to the entire precomputed motion envelope for wall contact.
    var rest := parent.transform
    if CASING_ORIGINS.has(spec.arms_pose):
        _casing_anchor = parent
        _pistol_view = imported
    var visual_scale := 1.0
    if spec.arms_pose == &"heavy_pistol":
        visual_scale = 1.1
        var basis := Basis(Vector3.UP, 0.12).scaled(Vector3.ONE * visual_scale)
        var offset := Vector3(-0.06, 0.079, 0.134)
        var framing := Transform3D(basis, rest.origin + offset - basis * rest.origin)
        imported.transform = framing * imported.transform
        bounds = framing * bounds
    elif spec.arms_pose == &"beretta_m9":
        var offset := Vector3(-0.05, 0.05, 0.115)
        imported.position += offset
        bounds.position += offset
    # Keep the glove at its authored size while it follows the animated parent.
    model.remove_child(arms)
    parent.add_child(arms)
    arms.transform = rest.affine_inverse().scaled(Vector3.ONE / visual_scale)
    if spec.get("one_hand", false):
        _fold_left_arm(arms)
    if spec.arms_pose in LASER_MODELS:
        laser = LaserSight.new()
        laser.weapon = _weapon
        parent.add_child(laser)


## D-064. Keep the slide in frame at narrower FOVs. Translate the
## whole pose and its wall envelope together, including on a live options change.
func set_view_fov(fov: float) -> bool:
    if _pistol_view == null:
        return false
    var shift := Vector3.ZERO
    if spec.arms_pose == &"heavy_pistol":
        shift = Vector3(-0.035, 0.045, -0.045) * (1.0 - smoothstep(GameSettings.FOV_RANGE.x, 75.0, fov))
    elif spec.arms_pose == &"beretta_m9":
        shift.y = 0.027 * (1.0 - smoothstep(GameSettings.FOV_RANGE.x, 65.0, fov))
    if shift.is_equal_approx(_framing_shift):
        return false
    _pistol_view.position += shift - _framing_shift
    bounds.position += shift - _framing_shift
    _framing_shift = shift
    return true


## D-052: a pistol is held with one hand. The A-008 grip poses are two-handed (authored in
## Blender), so the left arm is folded into its shoulder, which sits outside the view.
static func _fold_left_arm(arms: Node3D) -> void:
    for skeleton in arms.find_children("*", "Skeleton3D", true, false):
        var bone: int = skeleton.find_bone("shoulder.L")
        if bone < 0:
            continue
        skeleton.set_bone_pose_scale(bone, Vector3.ONE * 0.001)
        skeleton.set_meta("left_arm_folded", true)


func library(data: Resource) -> AnimationLibrary:
    _data = data
    var result := AnimationLibrary.new()
    var idle := clip(spec.idle, source.get_animation(spec.idle).length)
    idle.loop_mode = Animation.LOOP_LINEAR
    idle.set_meta("source_clip", spec.idle)
    result.add_animation(&"idle", idle)
    var reload := clip(spec.reload, data.reload_anim_s)
    _key_sounds(reload, spec.reload, data.reload_anim_s)
    reload.set_meta("source_clip", spec.reload)
    result.add_animation(&"reload", reload)
    result.add_animation(&"draw", _draw_clip(spec.draws[0], data))
    if spec.has("holster"):
        result.add_animation(&"holster", clip(spec.holster, data.holster_anim_s))
    else:
        var holster := clip(spec.idle, data.holster_anim_s, 0.0, 0.0)
        var track := holster.add_track(Animation.TYPE_VALUE)
        holster.track_set_path(track, NodePath("Model:position"))
        holster.track_insert_key(track, 0.0, Vector3.ZERO)
        holster.track_insert_key(track, data.holster_anim_s, data.draw_pose)
        result.add_animation(&"holster", holster)
    _attack(result, data, spec.shots[0])
    return result


func prepare_attack(animator: AnimationPlayer, data: Resource, last_round: bool) -> void:
    var shots: Array = spec.shots
    var name: StringName = spec.last_shot if last_round else shots[shot_index % shots.size()]
    shot_index += 1
    _attack(animator.get_animation_library(&""), data, name)
    _set_slide_locked(animator, last_round)


func prepare_draw(animator: AnimationPlayer, data: Resource) -> void:
    var draws: Array = spec.draws
    var library := animator.get_animation_library(&"")
    library.remove_animation(&"draw")
    library.add_animation(&"draw", _draw_clip(draws[draw_index % draws.size()], data))
    draw_index += 1
    _set_slide_locked(animator, false)


## D-052: called by Weapon on every state change, before the READY clip is chosen. The empty
## reload releases the slide; clips are only swapped while they are not the one playing.
## AttackStateMachine emits the new state before playing its clip: entering RELOAD the chosen
## reload (empty or not) is about to start, so only the following idle changes.
func on_state(animator: AnimationPlayer, state: int) -> void:
    if not spec.has("idle_empty") or _data == null:
        return
    if state == RELOAD_STATE:
        slide_locked = false
        _swap(animator, &"idle", spec.idle, 0.0)
        return
    _sync_slide(animator)


func _set_slide_locked(animator: AnimationPlayer, locked: bool) -> void:
    slide_locked = locked
    _sync_slide(animator)


func _sync_slide(animator: AnimationPlayer) -> void:
    if not spec.has("idle_empty") or _data == null:
        return
    _swap(animator, &"idle", spec.idle_empty if slide_locked else spec.idle, 0.0)
    _swap(animator, &"reload", spec.reload_empty if slide_locked else spec.reload, _data.reload_anim_s)


## Replaces a default-library clip unless it is the one playing. duration 0 = native looped idle.
func _swap(animator: AnimationPlayer, key: StringName, source_name: StringName, duration: float) -> void:
    if source_name == &"" or not source.has_animation(source_name):
        return
    var library := animator.get_animation_library(&"")
    if library == null or (animator.is_playing() and animator.current_animation == String(key)):
        return
    var current := library.get_animation(key) if library.has_animation(key) else null
    if current != null and current.get_meta("source_clip", &"") == source_name:
        return
    var animation: Animation
    if duration <= 0.0:
        animation = clip(source_name, source.get_animation(source_name).length)
        animation.loop_mode = Animation.LOOP_LINEAR
    else:
        animation = clip(source_name, duration)
        _key_sounds(animation, source_name, duration)
    animation.set_meta("source_clip", source_name)
    if library.has_animation(key):
        library.remove_animation(key)
    library.add_animation(key, animation)


## READY after a shot: finish the native shoot clip (Weapon switches to idle when it ends; no
## AnimationPlayer queue, which would replace the animation_finished the state machine needs).
func play_ready(animator: AnimationPlayer, after_recovery: bool) -> void:
    animator.play(SETTLE if after_recovery and animator.has_animation(SETTLE) else &"idle")


func on_fire() -> void:
    if flash != null:
        flash.fire()
    if _casing_anchor != null:
        var casing := PistolCasing.new()
        casing.launch(_weapon, _casing_anchor.to_global(CASING_ORIGINS[spec.arms_pose]), shot_index)


func _draw_clip(name: StringName, data: Resource) -> Animation:
    var draw := clip(name, data.draw_anim_s)
    _key_sounds(draw, name, data.draw_anim_s)
    return draw


func _attack(library: AnimationLibrary, data: Resource, name: StringName) -> void:
    var native := source.get_animation(name).length
    var total: float = data.attack_anim_s + data.recovery_anim_s
    for key in [&"attack", &"recovery", SETTLE]:
        if library.has_animation(key):
            library.remove_animation(key)
    var attack: Animation
    var recovery: Animation
    if native >= total:
        # The clip starts at the hit frame and runs at its own speed; cadence is unchanged.
        var a: float = (data.attack_anim_s - data.hit_time_s) / native
        var r: float = (total - data.hit_time_s) / native
        attack = clip(name, data.attack_anim_s, 0.0, a, data.hit_time_s)
        recovery = clip(name, data.recovery_anim_s, a, r)
        library.add_animation(SETTLE, clip(name, native * (1.0 - r), r, 1.0))
    else:
        var split: float = (data.attack_anim_s - data.hit_time_s) / (total - data.hit_time_s)
        attack = clip(name, data.attack_anim_s, 0.0, split, data.hit_time_s)
        recovery = clip(name, data.recovery_anim_s, split, 1.0)
    var hit := attack.add_track(Animation.TYPE_METHOD)
    attack.track_set_path(hit, NodePath("AttackStateMachine"))
    attack.track_insert_key(hit, data.hit_time_s, {"method": &"anim_hit_event", "args": []})
    library.add_animation(&"attack", attack)
    library.add_animation(&"recovery", recovery)


## Native MDL sound events (event 5004) keyed proportionally on a retimed clip.
func _key_sounds(animation: Animation, name: StringName, duration: float) -> void:
    if not spec.has("sounds"):
        return
    var info: Dictionary = record.animations.get(String(name), {})
    var native: float = info.get("duration", 0.0)
    var events: Array = info.get("events", [])
    if native <= 0.0 or events.is_empty():
        return
    var track := -1
    for event in events:
        var sound: String = event.get("sound", "")
        if sound == "" or not ResourceLoader.exists(spec.sounds + sound):
            continue
        if track < 0:
            track = animation.add_track(Animation.TYPE_METHOD)
            animation.track_set_path(track, NodePath("."))
        var time := clampf(float(event.time) / native * duration, 0.0, duration)
        animation.track_insert_key(track, time, {"method": &"play_viewmodel_sound", "args": [spec.sounds + sound]})


## Slice with interpolated boundaries so consecutive slices stay continuous, including Overdrive.
func clip(name: StringName, duration: float, first: float = 0.0, last: float = 1.0, delay: float = 0.0) -> Animation:
    var original := source.get_animation(name)
    var result := Animation.new()
    result.length = maxf(duration, 0.001)
    var start := first * original.length
    var end := last * original.length
    for index in range(original.get_track_count()):
        var kind := original.track_get_type(index)
        if kind not in [Animation.TYPE_POSITION_3D, Animation.TYPE_ROTATION_3D, Animation.TYPE_SCALE_3D]:
            continue
        var track := result.add_track(kind)
        result.track_set_path(track, original.track_get_path(index))
        result.track_insert_key(track, 0.0, _sample(original, index, start))
        if delay > 0.0:
            result.track_insert_key(track, delay, _sample(original, index, start))
        if end > start:
            for key in range(original.track_get_key_count(index)):
                var time := original.track_get_key_time(index, key)
                if time > start and time < end:
                    result.track_insert_key(track, delay + (time - start) / (end - start) * (result.length - delay),
                            original.track_get_key_value(index, key))
        result.track_insert_key(track, result.length, _sample(original, index, end))
    return result


func _sample(animation: Animation, track: int, time: float) -> Variant:
    match animation.track_get_type(track):
        Animation.TYPE_POSITION_3D:
            return animation.position_track_interpolate(track, time)
        Animation.TYPE_ROTATION_3D:
            return animation.rotation_track_interpolate(track, time)
        Animation.TYPE_SCALE_3D:
            return animation.scale_track_interpolate(track, time)
    return null

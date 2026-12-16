extends RefCounted
## Local Source rig adapter. One AnimationPlayer drives both bones and gameplay events.
## Native clips remain in source/*; gameplay copies are retimed to the existing WeaponData.

const SCENE := "res://resources/local_experiments/revolver_eotech/revolver_eotech.glb"
const WORLD_SCENE := "res://resources/local_experiments/revolver_eotech/revolver_eotech_world.glb"
const MANIFEST := "res://resources/local_experiments/revolver_eotech/conversion.json"
const SHOTS := [&"shoot1", &"shoot2", &"separate_draw1_shoot1", &"separate_draw2_shoot2"]
const DRAWS := [&"draw1", &"draw2", &"separate_draw1_draw1", &"separate_draw2_draw2"]

var source := AnimationLibrary.new()
var bounds := AABB()
## Local to the imported scene, before WeaponData.viewmodel_offset.
var holster_start_bounds := AABB()
var shot_index := 0
var draw_index := 0
var support_arm_path := NodePath()


func attach(weapon: Node3D, model: Node3D) -> bool:
    if not ResourceLoader.exists(SCENE) or not FileAccess.file_exists(MANIFEST):
        return false
    var record = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
    if not record is Dictionary or not record.has("wall_bounds"):
        return false
    var scene := load(SCENE) as PackedScene
    if scene == null:
        return false
    var imported := scene.instantiate()
    imported.name = "LocalRevolver"
    model.add_child(imported)
    var animator := imported.find_child("AnimationPlayer", true, false) as AnimationPlayer
    var skeleton := imported.find_child("Skeleton3D", true, false) as Skeleton3D
    if animator == null or skeleton == null or skeleton.get_bone_count() != 44:
        imported.free()
        return false
    var support := imported.find_child("PSXSupportArm", true, false) as MeshInstance3D
    if support != null:
        support.visible = false
        support_arm_path = NodePath(str(weapon.get_path_to(support)) + ":visible")
    var animation_root := animator.get_node(animator.root_node)
    for animation_name in animator.get_animation_list():
        if animation_name == &"RESET":
            continue
        var animation: Animation = animator.get_animation(animation_name).duplicate(true)
        for track in range(animation.get_track_count()):
            var path := animation.track_get_path(track)
            var target := animation_root.get_node(NodePath(path.get_concatenated_names()))
            var suffix := ":" + path.get_concatenated_subnames() if path.get_subname_count() else ""
            animation.track_set_path(track, NodePath(str(weapon.get_path_to(target)) + suffix))
        _support_visibility(animation, animation_name)
        source.add_animation(animation_name, animation)
    animator.free()
    for required in [&"idle1", &"reload", &"shoot_empty"] + SHOTS + DRAWS:
        if not source.has_animation(required):
            imported.free()
            return false
    var p: Array = record.wall_bounds.position
    var s: Array = record.wall_bounds.size
    bounds = AABB(Vector3(p[0], p[1], p[2]), Vector3(s[0], s[1], s[2]))
    if record.has("holster_start_bounds"):
        p = record.holster_start_bounds.position
        s = record.holster_start_bounds.size
        holster_start_bounds = AABB(Vector3(p[0], p[1], p[2]), Vector3(s[0], s[1], s[2]))
    model.set_meta("local_asset", SCENE)
    model.set_meta("source_clips", source.get_animation_list())
    for child in imported.find_children("*", "MeshInstance3D", true, false):
        var mesh := child as MeshInstance3D
        # Imported rest bounds do not cover the full movement of the skinned viewmodel.
        mesh.extra_cull_margin = 2.0
        if mesh.name in [&"PSXArmsGloves", &"PSXSupportArm"]:
            mesh.set_meta("viewmodel_arms", true)
    return true


func library(data: Resource) -> AnimationLibrary:
    var result := AnimationLibrary.new()
    var idle := clip(&"idle1", source.get_animation(&"idle1").length)
    idle.loop_mode = Animation.LOOP_LINEAR
    result.add_animation(&"idle", idle)
    result.add_animation(&"reload", clip(&"reload", data.reload_anim_s))
    result.add_animation(&"draw", clip(DRAWS[0], data.draw_anim_s))
    var holster := clip(&"idle1", data.holster_anim_s, 0.0, 0.0)
    var track := holster.add_track(Animation.TYPE_VALUE)
    holster.track_set_path(track, NodePath("Model:position"))
    holster.track_insert_key(track, 0.0, Vector3.ZERO)
    holster.track_insert_key(track, data.holster_anim_s, data.draw_pose)
    result.add_animation(&"holster", holster)
    _attack(result, data, SHOTS[0])
    return result


func prepare_attack(animator: AnimationPlayer, data: Resource, last_round: bool) -> void:
    var name: StringName = &"shoot_empty" if last_round else SHOTS[shot_index % SHOTS.size()]
    shot_index += 1
    _attack(animator.get_animation_library(&""), data, name)


func prepare_draw(animator: AnimationPlayer, data: Resource) -> void:
    var library := animator.get_animation_library(&"")
    library.remove_animation(&"draw")
    library.add_animation(&"draw", clip(DRAWS[draw_index % DRAWS.size()], data.draw_anim_s))
    draw_index += 1


func _attack(library: AnimationLibrary, data: Resource, name: StringName) -> void:
    var split: float = (data.attack_anim_s - data.hit_time_s) / (data.attack_anim_s + data.recovery_anim_s - data.hit_time_s)
    var attack := clip(name, data.attack_anim_s, 0.0, split, data.hit_time_s)
    var hit := attack.add_track(Animation.TYPE_METHOD)
    attack.track_set_path(hit, NodePath("AttackStateMachine"))
    attack.track_insert_key(hit, data.hit_time_s, {"method": &"anim_hit_event", "args": []})
    for key in [&"attack", &"recovery"]:
        if library.has_animation(key):
            library.remove_animation(key)
    library.add_animation(&"attack", attack)
    library.add_animation(&"recovery", clip(name, data.recovery_anim_s, split, 1.0))


## Slice with interpolated boundaries so attack → recovery is continuous, including Overdrive.
func clip(name: StringName, duration: float, first: float = 0.0, last: float = 1.0, delay: float = 0.0) -> Animation:
    var original := source.get_animation(name)
    var result := Animation.new()
    result.length = duration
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
                    result.track_insert_key(track, delay + (time - start) / (end - start) * (duration - delay),
                            original.track_get_key_value(index, key))
        result.track_insert_key(track, duration, _sample(original, index, end))
    _support_visibility(result, name)
    return result


## The right hand holds/fires the revolver. The left only operates the reload.
## Every clip sets visibility so interrupted reloads and slot changes restore one hand.
func _support_visibility(animation: Animation, name: StringName) -> void:
    if support_arm_path.is_empty():
        return
    var track := animation.add_track(Animation.TYPE_VALUE)
    animation.track_set_path(track, support_arm_path)
    animation.value_track_set_update_mode(track, Animation.UPDATE_DISCRETE)
    animation.track_insert_key(track, 0.0, String(name).ends_with("reload"))


func _sample(animation: Animation, track: int, time: float) -> Variant:
    match animation.track_get_type(track):
        Animation.TYPE_POSITION_3D:
            return animation.position_track_interpolate(track, time)
        Animation.TYPE_ROTATION_3D:
            return animation.rotation_track_interpolate(track, time)
        Animation.TYPE_SCALE_3D:
            return animation.scale_track_interpolate(track, time)
    return null

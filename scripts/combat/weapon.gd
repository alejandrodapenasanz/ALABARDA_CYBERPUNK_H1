class_name Weapon
extends Node3D
## H07 · Data-driven first-person weapon (firearm or melee) on the shared attack state machine.
## Without `data` it is identical to the approved B1 weapon (look, damage 35, magazine 12, timings).
## Primitive animations translate Model; the optional revolver adapter drives its imported rig.
## Firearms: hitscan pellets on the hit frame (deterministic spread), magazine + infinite reserve.
## Melee: a fan of short rays on the hit frame; each target is damaged once per swing.
## Overdrive (H09) scales attack/recovery playback and damage of firearms only.
## D-091 · Dead Eye burst: ultimate_shot() fires one shot at a given point outside the state machine.
## D-051/D-052: the suppressed pistol (Beretta M9) and the Uzi use their imported rigs and clips (RiggedViewmodel) instead
## of the procedural Model recoil; racks/pickups use their static world GLB.

signal fired(result: Dictionary)

const MELEE_RAYS := 7
const LOCAL_PISTOL := "res://resources/local_experiments/pistol_suppressed/pistol_suppressed.glb"
const RevolverViewmodel := preload("res://scripts/combat/revolver_viewmodel.gd")
const FirstPersonArms := preload("res://scripts/combat/first_person_arms.gd")
const RiggedViewmodel := preload("res://scripts/combat/rigged_viewmodel.gd")
const StaticGuns := preload("res://scripts/combat/static_gun_models.gd")

@export var data: WeaponData
## Racks and pickups use a static weapon without first-person hands.
var first_person := true
var rigged_viewmodel: RefCounted

var animation_player: AnimationPlayer
var attack_machine: AttackStateMachine
var model: Node3D
## Origin/direction of the shot (the player camera). Falls back to this node.
var aim_node: Node3D
var exclude: Array[RID] = []
var shooter: Node = null
var damage_scale := 1.0
var _pending_barrels := 1
var _rig_state := AttackStateMachine.State.READY
var _audio: AudioStreamPlayer
## D-106 · imported gun without clips (StaticGuns): placed bounds in Model space and its muzzle flash.
var static_bounds := AABB()
var _static_flash: Node3D
var _support_free := false

var damage: float:
    get:
        return data.damage if data != null else 0.0
var reload_anim_s: float:
    get:
        return data.reload_anim_s if data != null else 0.0
var magazine_size: int:
    get:
        return data.magazine_size if data != null else 0


func _ready() -> void:
    if data == null:
        data = WeaponData.default_data()
    _build_model()
    if first_person and rigged_viewmodel == null and static_bounds.has_volume():
        # D-106 · existing grip pose of the closest weapon; pistols keep one hand (left arm folded).
        FirstPersonArms.attach(model, StaticGuns.spec(data).get("pose", data.id), false)
        if StaticGuns.one_handed(data):
            RiggedViewmodel._fold_left_arm(model.get_node("FirstPersonArms"))
        static_bounds = StaticGuns.fit_to_hand(model, data, static_bounds)
        _static_flash = StaticGuns.add_effects(self, model, data, static_bounds)
    elif first_person and rigged_viewmodel == null:
        FirstPersonArms.attach(model, data.id, model.get_meta("local_asset", "") == LOCAL_PISTOL)
    var native_framing: bool = rigged_viewmodel != null and rigged_viewmodel.get("native_framing") == true
    if first_person and not data.viewmodel_offset.is_zero_approx() and not native_framing:
        for child in model.get_children():
            var visual := child as Node3D
            if visual != null:
                visual.position += data.viewmodel_offset
        if rigged_viewmodel != null:
            rigged_viewmodel.bounds.position += data.viewmodel_offset
    animation_player = AnimationPlayer.new()
    animation_player.name = "AnimationPlayer"
    animation_player.callback_mode_method = AnimationMixer.ANIMATION_CALLBACK_MODE_METHOD_IMMEDIATE
    add_child(animation_player)
    animation_player.add_animation_library(&"", rigged_viewmodel.library(data) if rigged_viewmodel != null else _build_library())
    if rigged_viewmodel != null:
        animation_player.add_animation_library(&"source", rigged_viewmodel.source)
    attack_machine = AttackStateMachine.new()
    attack_machine.name = "AttackStateMachine"
    attack_machine.uses_ammo = data.uses_ammo()
    attack_machine.magazine_size = data.magazine_size if data.uses_ammo() else 0
    attack_machine.animation_player = animation_player
    add_child(attack_machine)
    attack_machine.hit_frame.connect(_on_hit_frame)
    if rigged_viewmodel != null:
        attack_machine.state_changed.connect(_on_rig_state)
        animation_player.animation_finished.connect(_on_rig_animation_finished)
        animation_player.play(&"idle")
        animation_player.advance(0.0)


func is_firearm() -> bool:
    return data.is_firearm()


## D-106 · Held and fired with the right hand only (the left is free for the heal syringe).
func is_one_handed() -> bool:
    if data == null:
        return false
    return data.id in [&"pistol_suppressed", &"revolver"] or StaticGuns.one_handed(data)


## D-106 · While the left hand holds the heal syringe, a two-handed weapon loses its support hand
## (A-008 left arm folded, rifle left glove hidden). One-handed weapons already have it free.
func set_support_hand_free(free: bool) -> void:
    if free == _support_free or not first_person:
        return
    _support_free = free
    if is_one_handed():
        return
    for skeleton: Skeleton3D in find_children("*", "Skeleton3D", true, false):
        var bone := skeleton.find_bone("shoulder.L")
        if bone >= 0 and not skeleton.get_meta("left_arm_folded", false):
            skeleton.set_bone_pose_scale(bone, Vector3.ONE * (0.001 if free else 1.0))
    for mesh: MeshInstance3D in find_children("GloveL", "MeshInstance3D", true, false):
        mesh.visible = not free


func is_support_hand_free() -> bool:
    return _support_free


## Primary attack. Firearms with an empty magazine start reloading instead (auto reload).
func trigger() -> bool:
    _pending_barrels = 1
    if data.uses_ammo() and attack_machine.ammo <= 0:
        attack_machine.request_reload()
        return false
    if rigged_viewmodel != null and attack_machine.state == AttackStateMachine.State.READY:
        rigged_viewmodel.prepare_attack(animation_player, data, attack_machine.ammo == 1)
    return attack_machine.request_attack(1)


## Shotgun right click (D-033): both barrels when 2 shells are loaded, one barrel with 1 shell.
func secondary_fire() -> bool:
    if data.secondary != WeaponData.Secondary.DOUBLE_BARREL:
        return false
    if attack_machine.ammo <= 0:
        attack_machine.request_reload()
        return false
    _pending_barrels = mini(2, attack_machine.ammo)
    return attack_machine.request_attack(_pending_barrels)


func request_reload() -> bool:
    return attack_machine.request_reload()


func reload_if_empty() -> void:
    if data.uses_ammo() and attack_machine.ammo <= 0:
        attack_machine.request_reload()


func interrupt() -> void:
    attack_machine.interrupt()
    model.position = Vector3.ZERO
    if rigged_viewmodel != null and attack_machine.state == AttackStateMachine.State.READY:
        animation_player.play(&"idle")
        animation_player.advance(0.0)


func draw() -> bool:
    if rigged_viewmodel != null:
        rigged_viewmodel.prepare_draw(animation_player, data)
    return attack_machine.request_draw()


func _on_rig_state(state: int) -> void:
    var previous := _rig_state
    _rig_state = state
    if rigged_viewmodel.has_method("on_state"):
        rigged_viewmodel.on_state(animation_player, state)
    if state == AttackStateMachine.State.READY:
        model.position = Vector3.ZERO
        if rigged_viewmodel.has_method("play_ready"):
            rigged_viewmodel.play_ready(animation_player, previous == AttackStateMachine.State.RECOVERY)
        else:
            animation_player.play(&"idle")


## D-051: the native remainder of a shot ("settle") hands over to the idle loop when it ends.
func _on_rig_animation_finished(anim_name: StringName) -> void:
    if anim_name == RiggedViewmodel.SETTLE and attack_machine.state == AttackStateMachine.State.READY:
        animation_player.play(&"idle")


## D-051: mechanical sounds keyed on the rig clips (A3000 pack WAVs, reused by the Beretta). Own weapon, non-positional.
func play_viewmodel_sound(path: String) -> void:
    if not first_person or not ResourceLoader.exists(path):
        return
    if _audio == null:
        _audio = AudioStreamPlayer.new()
        _audio.name = "ViewmodelAudio"
        _audio.volume_db = -6.0
        add_child(_audio)
    _audio.stream = load(path)
    _audio.play()


func holster() -> bool:
    return attack_machine.request_holster()


## Overdrive hook (H09): only firearms are affected; melee keeps 1.0.
func set_overdrive(active: bool, rate_scale: float, power_scale: float) -> void:
    var enabled := active and is_firearm()
    attack_machine.attack_speed = rate_scale if enabled else 1.0
    damage_scale = power_scale if enabled else 1.0


## D-091 · One Dead Eye execution shot straight at `point`: same pellets, damage and `fired` signal as
## a normal shot, but outside the attack state machine (no magazine round, no cadence wait). Only the
## look of a shot is played (attack clip sped up to fit `playback_s`, muzzle flash, casing, sounds).
func ultimate_shot(point: Vector3, playback_s: float = 0.12) -> Dictionary:
    if not is_firearm():
        return {}
    interrupt()
    if rigged_viewmodel != null:
        rigged_viewmodel.prepare_attack(animation_player, data, false)
    if animation_player.has_animation(AttackStateMachine.ANIM_ATTACK):
        var length := animation_player.get_animation(AttackStateMachine.ANIM_ATTACK).length
        animation_player.play(AttackStateMachine.ANIM_ATTACK, -1, maxf(1.0, length / maxf(playback_s, 0.01)))
    if rigged_viewmodel != null and rigged_viewmodel.has_method("on_fire"):
        rigged_viewmodel.on_fire()
    if _static_flash != null:
        _static_flash.fire()
    var result := _fire_pellets(1, point)
    fired.emit(result)
    return result


func _on_hit_frame() -> void:
    if rigged_viewmodel != null and rigged_viewmodel.has_method("on_fire"):
        rigged_viewmodel.on_fire()
    if _static_flash != null:
        _static_flash.fire()
    var result := _fire_pellets(_pending_barrels) if is_firearm() else _melee_sweep()
    _pending_barrels = 1
    fired.emit(result)


func _origin() -> Node3D:
    return aim_node if aim_node != null else self


## Deterministic spread: pellet 0 on the crosshair, the rest on a sunflower pattern.
static func pellet_offsets(count: int, spread_deg: float) -> Array[Vector2]:
    var offsets: Array[Vector2] = []
    var golden := PI * (3.0 - sqrt(5.0))
    for i in range(count):
        if i == 0 or spread_deg <= 0.0:
            offsets.append(Vector2.ZERO)
            continue
        var radius := deg_to_rad(spread_deg) * sqrt(float(i) / float(count - 1))
        offsets.append(Vector2(cos(i * golden), sin(i * golden)) * radius)
    return offsets


## `toward` (D-091): aim pellet 0 at that world point instead of the view axis. ZERO = view axis.
func _fire_pellets(barrels: int, toward: Vector3 = Vector3.ZERO) -> Dictionary:
    var origin := _origin()
    var basis := origin.global_transform.basis
    var from := origin.global_position
    if toward != Vector3.ZERO and from.distance_to(toward) > 0.001:
        var forward := (toward - from).normalized()
        if absf(forward.dot(Vector3.UP)) < 0.999:
            basis = Basis.looking_at(forward, Vector3.UP)
    var count := data.pellets_per_shot * maxi(1, barrels)
    var result := _empty_result(count)
    for offset in pellet_offsets(count, data.spread_deg):
        var direction := (-basis.z).rotated(basis.y, -offset.x).rotated(basis.x, offset.y).normalized()
        var info := DamageInfo.create(data.damage * damage_scale, DamageInfo.HITSCAN, shooter)
        info.armor_multiplier = data.armor_damage_scale
        _merge(result, Hitscan.fire(get_world_3d().direct_space_state, from, from + direction * data.range_m, info, exclude))
    return result


func _melee_sweep() -> Dictionary:
    var origin := _origin()
    var basis := origin.global_transform.basis
    var from := origin.global_position
    var result := _empty_result(MELEE_RAYS)
    var struck := {}
    var half_arc := deg_to_rad(data.melee_arc_deg) * 0.5
    var space := get_world_3d().direct_space_state
    for i in range(MELEE_RAYS):
        var angle := lerpf(-half_arc, half_arc, float(i) / float(MELEE_RAYS - 1))
        var direction := (-basis.z).rotated(basis.y, angle).normalized()
        var query := PhysicsRayQueryParameters3D.create(from, from + direction * data.melee_reach_m, Hitscan.MASK, exclude)
        query.collide_with_areas = true
        var hit := space.intersect_ray(query)
        if hit.is_empty() or not (hit.collider is Hitbox):
            continue
        var box: Hitbox = hit.collider
        if box.health == null or struck.has(box.health.get_instance_id()):
            continue
        struck[box.health.get_instance_id()] = true
        var info := DamageInfo.create(data.damage * damage_scale, DamageInfo.MELEE, shooter)
        info.direction = direction
        info.armor_multiplier = data.armor_damage_scale
        _merge(result, {"hit": true, "collider": box, "position": hit.position, "zone": box.zone,
                "applied": box.receive_hit(info, hit.position)})
    return result


func _empty_result(count: int) -> Dictionary:
    return {"hit": false, "collider": null, "position": Vector3.ZERO, "zone": &"", "applied": 0.0,
            "pellets": count, "hits": 0, "weapon": data.id}


func _merge(total: Dictionary, single: Dictionary) -> void:
    if not single.hit:
        return
    if not total.hit:
        total.collider = single.collider
        total.position = single.position
    total.hit = true
    total.applied += single.applied
    if single.applied > 0.0:
        total.hits += 1
    if single.zone == DamageInfo.ZONE_HEAD or total.zone == &"":
        total.zone = single.zone


func _build_model() -> void:
    model = Node3D.new()
    model.name = "Model"
    add_child(model)
    if data.id == &"revolver":
        if first_person:
            var rig := RevolverViewmodel.new()
            if rig.attach(self, model):
                rigged_viewmodel = rig
                return
        elif ResourceLoader.exists(RevolverViewmodel.WORLD_SCENE):
            var scene := load(RevolverViewmodel.WORLD_SCENE) as PackedScene
            if scene != null:
                var imported := scene.instantiate()
                var count := _add_visual_meshes(imported, Transform3D.IDENTITY)
                imported.free()
                if count > 0:
                    model.set_meta("local_asset", RevolverViewmodel.WORLD_SCENE)
                    return
    # First-person clips and the matching static GLB share a single visual selection.
    if RiggedViewmodel.has_spec(data.id):
        if first_person:
            var adapter := RiggedViewmodel.new()
            if adapter.attach(self, model, data):
                rigged_viewmodel = adapter
                return
        elif _add_scene_meshes(RiggedViewmodel.world_scene(data)):
            return
    # D-106: imported gun placed on the procedural Model (first person) or centred (racks, pickups).
    if StaticGuns.has_spec(data):
        static_bounds = StaticGuns.build(model, data, first_person)
        if static_bounds.has_volume():
            return
    # D-046: optional creator-supplied local visual; existing poses/timings and fallback remain.
    if data.id == &"pistol_suppressed" and ResourceLoader.exists(LOCAL_PISTOL):
        var scene := load(LOCAL_PISTOL) as PackedScene
        if scene != null:
            var imported := scene.instantiate()
            var count := _add_visual_meshes(imported, Transform3D.IDENTITY)
            imported.free()
            if count > 0:
                model.set_meta("local_asset", LOCAL_PISTOL)
                return
    for part in data.parts():
        var mesh_instance := MeshInstance3D.new()
        var box := BoxMesh.new()
        box.size = part.size
        mesh_instance.mesh = box
        var mat := StandardMaterial3D.new()
        mat.albedo_color = part.get("color", Color("202932"))
        mat.metallic = 0.35
        mesh_instance.material_override = mat
        mesh_instance.position = part.pos
        model.add_child(mesh_instance)


func _add_scene_meshes(path: String) -> bool:
    if path == "":
        return false
    var scene := load(path) as PackedScene
    if scene == null:
        return false
    var imported := scene.instantiate()
    var count := _add_visual_meshes(imported, Transform3D.IDENTITY)
    imported.free()
    if count > 0:
        model.set_meta("local_asset", path)
    return count > 0


## Flatten only static visual meshes into Model so the existing wall envelope sees every part.
## Source arms, skeleton and animations are excluded by the local conversion tool.
func _add_visual_meshes(source: Node, parent_transform: Transform3D) -> int:
    var pose := parent_transform
    if source is Node3D:
        pose *= source.transform
    var count := 0
    if source is MeshInstance3D and source.mesh != null:
        var instance := MeshInstance3D.new()
        instance.name = source.name
        instance.mesh = source.mesh
        instance.transform = pose
        instance.material_override = source.material_override
        for i in range(source.mesh.get_surface_count()):
            instance.set_surface_override_material(i, source.get_surface_override_material(i))
        model.add_child(instance)
        count += 1
    for child in source.get_children():
        count += _add_visual_meshes(child, pose)
    return count


func _build_library() -> AnimationLibrary:
    var library := AnimationLibrary.new()
    var hit_pose := data.attack_pose
    var attack_keys := [[0.0, Vector3.ZERO], [data.attack_anim_s, hit_pose]]
    if not data.is_firearm():
        attack_keys = [[0.0, Vector3.ZERO], [data.hit_time_s, hit_pose], [data.attack_anim_s, hit_pose]]
    var attack := _pose_animation(data.attack_anim_s, attack_keys)
    var hit_track := attack.add_track(Animation.TYPE_METHOD)
    attack.track_set_path(hit_track, NodePath("AttackStateMachine"))
    attack.track_insert_key(hit_track, data.hit_time_s, {"method": &"anim_hit_event", "args": []})
    library.add_animation(AttackStateMachine.ANIM_ATTACK, attack)
    library.add_animation(AttackStateMachine.ANIM_RECOVERY,
            _pose_animation(data.recovery_anim_s, [[0.0, hit_pose], [data.recovery_anim_s, Vector3.ZERO]]))
    if data.uses_ammo():
        library.add_animation(AttackStateMachine.ANIM_RELOAD,
                _pose_animation(data.reload_anim_s, [[0.0, Vector3.ZERO], [data.reload_anim_s * 0.5, data.reload_pose],
                        [data.reload_anim_s, Vector3.ZERO]]))
    library.add_animation(AttackStateMachine.ANIM_DRAW,
            _pose_animation(data.draw_anim_s, [[0.0, data.draw_pose], [data.draw_anim_s, Vector3.ZERO]]))
    library.add_animation(AttackStateMachine.ANIM_HOLSTER,
            _pose_animation(data.holster_anim_s, [[0.0, Vector3.ZERO], [data.holster_anim_s, data.draw_pose]]))
    return library


func _pose_animation(length: float, keys: Array) -> Animation:
    var animation := Animation.new()
    animation.length = length
    animation.loop_mode = Animation.LOOP_NONE
    var track := animation.add_track(Animation.TYPE_VALUE)
    animation.track_set_path(track, NodePath("Model:position"))
    for key in keys:
        animation.track_insert_key(track, key[0], key[1])
    return animation

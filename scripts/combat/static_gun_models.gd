extends RefCounted
## D-106 · Imported guns without their own first-person clips (no Blender on the integrating PC).
## The supplied GLB is flattened into Weapon's Model (static meshes, so the wall envelope sees them) and
## driven by the existing procedural Model animations (recoil, reload dip, draw/holster), exactly like
## the box fallback. A-008 hands use an existing grip pose; pistols fold the left arm (one hand).
##
## Each spec places the model: `rot` turns it so the barrel points to -Z and the top is +Y, `length` is the
## size along Z after the turn (metres), `grip` is a 0..1 point of the turned bounds (x, y, z) that lands on
## `at` in Model space (the hand of the pose). World previews (racks, pickups) are centred instead.
## Optional: `exclude` / `only` mesh names, `laser` (D-082 module under the barrel, 0..1 height), `muzzle_y`
## (0..1 height of the muzzle flash at the front; absent = suppressed, no flash). Two-handed guns with
## `fore` (0..1 point of the support hand) turn about the grip so it reaches the left palm, unless
## `keep_aim` (then they only move there and keep pointing straight ahead).

const MuzzleFlash := preload("res://scripts/combat/muzzle_flash.gd")
const LaserSight := preload("res://scripts/combat/laser_sight.gd")
const DIR := "res://resources/art_samples/guns/"
const FLASH := "res://resources/local_experiments/uzi/muzzle.png"
## B1 grip box of the pistol fallback: where the pistol pose closes its right hand.
const PISTOL_GRIP := Vector3(-0.01, -0.2, 0.08)
## The pistol pose closes its fist a little left of and in front of the palm bone.
const PISTOL_HAND := Vector3(-0.035, -0.01, 0.0)
## psx_shader texture_filter: these packs ship tiny PSX textures meant to be seen with crisp texels
## (their samplers ask for nearest); the N64 Desert Eagle uses the N64 3-point filter.
const FILTER_NEAREST := 0
const FILTER_N64 := 1

const SPECS := {
    &"smg_suppressed": {"scene": "mp5sd.glb", "rot": Vector3(0, PI, 0), "length": 0.85,
            "grip": Vector3(0.5, 0.15, 0.72), "at": Vector3(-0.01, -0.19, 0.12), "pose": &"rifle_suppressed",
            "fore": Vector3(0.5, 0.3, 0.4), "keep_aim": true},
    &"tec9": {"scene": "tec9.glb", "rot": Vector3(0, PI, 0), "length": 0.27, "grip": Vector3(0.5, 0.25, 0.92),
            "at": PISTOL_GRIP, "pose": &"pistol_suppressed", "one_hand": true, "muzzle_y": 0.85,
            "hand_offset": PISTOL_HAND},
    &"deagle": {"scene": "deagle_n64.glb", "rot": Vector3(0, -PI * 0.5, 0), "length": 0.27, "grip": Vector3(0.5, 0.2, 0.82),
            "at": PISTOL_GRIP, "pose": &"pistol_suppressed", "one_hand": true, "muzzle_y": 0.85, "laser": 0.55,
            "hand_offset": PISTOL_HAND},
    &"mac10": {"scene": "mac10.glb", "rot": Vector3(0, PI, 0), "length": 0.30, "grip": Vector3(0.5, 0.42, 0.55),
            "at": PISTOL_GRIP, "pose": &"pistol_suppressed", "muzzle_y": 0.85, "hand_offset": PISTOL_HAND},
    &"shotgun_double": {"scene": "spas12.glb", "rot": Vector3(0, PI, 0), "length": 1.0, "exclude": [&"Arm"],
            "grip": Vector3(0.5, 0.25, 0.7), "at": Vector3(-0.01, -0.19, 0.14), "pose": &"shotgun_double",
            "muzzle_y": 0.8, "fore": Vector3(0.5, 0.3, 0.35)},
}
## D-106 · second Desert Eagle offered in the range so the creator can choose (WeaponData.deagle_model).
const DEAGLE_SCENES := {"N64": "deagle_n64.glb", "PS1": "deagle_ps1.glb"}
const DEAGLE_ROT := {"N64": Vector3(0, -PI * 0.5, 0), "PS1": Vector3(-0.524, PI, 0)}
## The PS1 file is a display sheet (assembled gun tilted 60° plus loose parts): keep the assembled gun.
const PS1_ASSEMBLED := [&"Cylinder_Material_0", &"Cube_001_Material_0", &"Cube_002_Material_0",
        &"Cube_003_Material_0", &"Cube_004_Material_0", &"Cube_005_Material_0"]


static func has_spec(data: WeaponData) -> bool:
    return data != null and SPECS.has(data.id)


static func spec(data: WeaponData) -> Dictionary:
    var result: Dictionary = SPECS.get(data.id, {}).duplicate()
    if data.id == &"deagle":
        result.scene = DEAGLE_SCENES.get(data.deagle_model, DEAGLE_SCENES.N64)
        result.rot = DEAGLE_ROT.get(data.deagle_model, DEAGLE_ROT.N64)
        result.filter = FILTER_NEAREST if data.deagle_model == "PS1" else FILTER_N64
        if data.deagle_model == "PS1":
            result.only = PS1_ASSEMBLED
    return result


static func scene_path(data: WeaponData) -> String:
    return DIR + spec(data).get("scene", "")


static func one_handed(data: WeaponData) -> bool:
    return spec(data).get("one_hand", false)


## Builds the gun's meshes under `model`. Returns the placed bounds in Model space (size 0 = failed).
static func build(model: Node3D, data: WeaponData, first_person: bool) -> AABB:
    var info := spec(data)
    var path := scene_path(data)
    if info.is_empty() or not ResourceLoader.exists(path):
        return AABB()
    var scene := load(path) as PackedScene
    if scene == null:
        return AABB()
    var imported := scene.instantiate() as Node3D
    var turn := Basis.from_euler(info.get("rot", Vector3.ZERO))
    var meshes: Array = []
    _collect(imported, Transform3D.IDENTITY, info.get("exclude", []), meshes, imported)
    if info.has("only"):
        meshes = meshes.filter(func(entry): return info.only.has(entry.mesh.name))
    var raw := AABB()
    for index in meshes.size():
        var part: AABB = (Transform3D(turn) * meshes[index].pose) * meshes[index].shape.get_aabb()
        raw = part if index == 0 else raw.merge(part)
    if meshes.is_empty() or raw.size.z <= 0.0:
        imported.free()
        return AABB()
    var scale: float = info.length / maxf(raw.size.z, maxf(raw.size.x, raw.size.y))
    var anchor := raw.position + raw.size * (info.grip as Vector3) if first_person else raw.get_center()
    var target: Vector3 = info.at if first_person else Vector3.ZERO
    var placement := Transform3D(turn.scaled(Vector3.ONE * scale), target - anchor * scale)
    for entry in meshes:
        var source: MeshInstance3D = entry.mesh
        var instance := MeshInstance3D.new()
        instance.name = source.name
        instance.mesh = entry.shape
        instance.transform = placement * entry.pose
        # Materials stay on the mesh (no overrides) so PsxLook converts them like every other gun.
        instance.material_override = source.material_override
        for i in range(mini(source.mesh.get_surface_count(), entry.shape.get_surface_count())):
            var own := source.get_surface_override_material(i)
            if own != null:
                instance.set_surface_override_material(i, own)
        instance.set_meta("static_gun", true)
        instance.set_meta("psx_texture_filter", info.get("filter", FILTER_NEAREST))
        model.add_child(instance)
    imported.free()
    model.set_meta("local_asset", path)
    var placed := AABB(target - anchor * scale + raw.position * scale, raw.size * scale)
    model.set_meta("static_gun_bounds", placed)
    return placed


## Moves the gun so its grip point sits in the closed right hand of the pose (palm bone of A-008), plus
## the spec's `hand_offset`. Returns the moved bounds. Without a skeleton the placement is kept.
static func fit_to_hand(model: Node3D, data: WeaponData, placed: AABB) -> AABB:
    var arms := model.get_node_or_null("FirstPersonArms") as Node3D
    var skeleton: Skeleton3D = null
    if arms != null:
        for node in arms.find_children("*", "Skeleton3D", true, false):
            skeleton = node
            break
    if skeleton == null:
        return placed
    var bone := skeleton.find_bone("palm.02.R")
    if bone < 0:
        return placed
    skeleton.force_update_all_bone_transforms()
    var to_model := model.global_transform.affine_inverse() * skeleton.global_transform
    var palm := to_model * skeleton.get_bone_global_pose(bone).origin
    var info := spec(data)
    var grip: Vector3 = info.at
    var target: Vector3 = palm + info.get("hand_offset", Vector3.ZERO)
    var turn := Basis.IDENTITY
    var left := skeleton.find_bone("palm.02.L")
    if info.has("fore") and left >= 0 and not one_handed(data):
        # Two hands: also turn the gun about its grip so the fore point reaches the left palm.
        var fore := placed.position + placed.size * (info.fore as Vector3)
        var support := to_model * skeleton.get_bone_global_pose(left).origin
        var from := (fore - grip).normalized()
        var to: Vector3 = (support - target).normalized()
        var axis := from.cross(to)
        if axis.length() > 0.0001 and not info.get("keep_aim", false):
            turn = Basis(axis.normalized(), from.signed_angle_to(to, axis.normalized()))
        # The visible hand is the left one: the fore point lands in it, the grip stays on the line to the right.
        target = support - turn * (fore - grip)
    var fit := Transform3D(turn, target) * Transform3D(Basis.IDENTITY, -grip)
    var moved := AABB()
    var first := true
    for child in model.get_children():
        if child.has_meta("static_gun"):
            var mesh := child as MeshInstance3D
            mesh.transform = fit * mesh.transform
            var box := mesh.transform * mesh.get_aabb()
            moved = box if first else moved.merge(box)
            first = false
    placed = moved
    model.set_meta("static_gun_bounds", placed)
    return placed


## Muzzle flash and laser in first person, both children of Model so they follow the recoil.
static func add_effects(weapon: Node3D, model: Node3D, data: WeaponData, placed: AABB) -> Node3D:
    var info := spec(data)
    var front := Vector3(placed.get_center().x, 0.0, placed.position.z)
    var flash: Node3D = null
    if info.has("muzzle_y") and not data.suppressed:
        flash = MuzzleFlash.new()
        flash.name = "MuzzleFlash"
        flash.texture_path = FLASH
        flash.position = front + Vector3(0, placed.position.y + placed.size.y * float(info.muzzle_y), 0)
        model.add_child(flash)
    if info.has("laser"):
        var laser := LaserSight.new()
        laser.weapon = weapon
        var module := front + Vector3(0, placed.position.y + placed.size.y * float(info.laser), 0.06)
        laser.position = module - LaserSight.MODULE_CENTER
        model.add_child(laser)
    return flash


static func _collect(node: Node, parent: Transform3D, exclude: Array, out: Array, root: Node3D) -> void:
    var pose := parent
    if node is Node3D:
        pose = parent * (node as Node3D).transform
    if node is MeshInstance3D and node.mesh != null and not exclude.has(node.name):
        var source := node as MeshInstance3D
        out.append({"mesh": source, "shape": _skinned_shape(source, root), "pose": pose})
    for child in node.get_children():
        _collect(child, pose, exclude, out, root)


## Skinned parts only take their real shape with the skeleton applied. Skinning by hand (weights x bone
## pose x bind pose) works outside the scene tree, unlike MeshInstance3D.bake_mesh_from_current_skeleton_pose.
static func _skinned_shape(source: MeshInstance3D, root: Node3D) -> Mesh:
    var skeleton := source.get_node_or_null(source.skeleton) as Skeleton3D
    if source.skin == null or skeleton == null:
        return source.mesh
    var skin := source.skin
    var to_mesh := _to_root(source, root).affine_inverse() * _to_root(skeleton, root)
    var joints: Array[Transform3D] = []
    for bind in skin.get_bind_count():
        var bone := skin.get_bind_bone(bind)
        if bone < 0:
            bone = skeleton.find_bone(skin.get_bind_name(bind))
        var global := skeleton.get_bone_global_rest(bone) if bone >= 0 else Transform3D.IDENTITY
        joints.append(to_mesh * global * skin.get_bind_pose(bind))
    var baked := ArrayMesh.new()
    for surface in source.mesh.get_surface_count():
        var arrays := source.mesh.surface_get_arrays(surface)
        var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
        var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL] if arrays[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
        var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES] if arrays[Mesh.ARRAY_BONES] != null else PackedInt32Array()
        var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS] if arrays[Mesh.ARRAY_WEIGHTS] != null else PackedFloat32Array()
        if vertices.is_empty() or bones.is_empty() or weights.size() != bones.size():
            baked.add_surface_from_arrays(source.mesh.surface_get_primitive_type(surface), arrays)
            continue
        var per_vertex := bones.size() / vertices.size()
        for v in vertices.size():
            var position := Vector3.ZERO
            var normal := Vector3.ZERO
            for k in per_vertex:
                var weight := weights[v * per_vertex + k]
                if weight <= 0.0:
                    continue
                var joint := joints[clampi(bones[v * per_vertex + k], 0, joints.size() - 1)]
                position += joint * vertices[v] * weight
                if not normals.is_empty():
                    normal += joint.basis * normals[v] * weight
            vertices[v] = position
            if not normals.is_empty():
                normals[v] = normal.normalized()
        arrays[Mesh.ARRAY_VERTEX] = vertices
        if not normals.is_empty():
            arrays[Mesh.ARRAY_NORMAL] = normals
        arrays[Mesh.ARRAY_TANGENT] = null
        arrays[Mesh.ARRAY_BONES] = null
        arrays[Mesh.ARRAY_WEIGHTS] = null
        baked.add_surface_from_arrays(source.mesh.surface_get_primitive_type(surface), arrays)
        baked.surface_set_material(surface, source.get_active_material(surface))
    return baked


static func _to_root(node: Node, root: Node3D) -> Transform3D:
    var result := Transform3D.IDENTITY
    while node != null and node != root:
        if node is Node3D:
            result = (node as Node3D).transform * result
        node = node.get_parent()
    return result

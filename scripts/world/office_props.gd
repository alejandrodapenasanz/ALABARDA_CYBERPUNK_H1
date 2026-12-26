class_name OfficeProps
extends RefCounted
## D-088 · Furniture of the OFFICE pack (A-006, valsekamerplant, CC0) for the contract spaces: the intro
## office, the Yakuza office tower and, from part 3, the bathhouse. The selected GLBs are byte copies in
## resources/art_samples/office/ (the pack itself sits under assets/, which Godot does not import).
##
## spawn() wraps the model in a pivot so callers place furniture by its footprint: `at` is the centre of
## the base (x/z centre, y bottom), whatever the model's own origin. The models are in metres. Materials
## are duplicated and toned like the safehouse props (rough, barely metallic, linear filtering).

const DIR := "res://resources/art_samples/office/"


static func path(model: String) -> String:
    # D-106 · a full res:// path places any other curated copy (attrezzo) with the same footprint rules.
    return model if model.begins_with("res://") else DIR + model + ".glb"


static func exists(model: String) -> bool:
    return ResourceLoader.exists(path(model))


## Instances `model` under `parent`, base centred on `at`, turned by `yaw` and scaled uniformly. Returns
## the pivot (meta "footprint" = scaled size of the model, "model" = its name), or null when missing.
static func spawn(parent: Node, model: String, at: Vector3, yaw: float = 0.0, size: float = 1.0,
        tint: Color = Color.WHITE) -> Node3D:
    if not exists(model):
        return null
    var scene := load(path(model)) as PackedScene
    if scene == null:
        return null
    var instance := scene.instantiate() as Node3D
    var box := bounds(instance)
    var pivot := Node3D.new()
    pivot.name = model.to_pascal_case()
    pivot.position = at
    pivot.rotation.y = yaw
    pivot.scale = Vector3.ONE * size
    pivot.set_meta("model", model)
    pivot.set_meta("footprint", box.size * size)
    instance.position = -Vector3(box.get_center().x, box.position.y, box.get_center().z)
    pivot.add_child(instance)
    harmonize(instance, tint)
    parent.add_child(pivot)
    return pivot


## Footprint (scaled size) of a spawned pivot.
static func footprint(pivot: Node3D) -> Vector3:
    return pivot.get_meta("footprint", Vector3.ZERO)


## Bounds of every mesh under `root`, in `root`'s own space, whether or not it is in the tree.
static func bounds(root: Node3D) -> AABB:
    var box := AABB()
    var first := true
    for mesh: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
        if mesh.mesh == null:
            continue
        var to_root := Transform3D.IDENTITY
        var node: Node = mesh
        while node != null and node != root:
            if node is Node3D:
                to_root = (node as Node3D).transform * to_root
            node = node.get_parent()
        var part := to_root * mesh.get_aabb()
        box = part if first else box.merge(part)
        first = false
    return box


static func harmonize(root: Node3D, tint: Color) -> void:
    for mesh: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
        if mesh.mesh == null:
            continue
        for i in range(mesh.mesh.get_surface_count()):
            var original := mesh.mesh.surface_get_material(i) as BaseMaterial3D
            if original == null:
                continue
            var material := original.duplicate() as BaseMaterial3D
            material.albedo_color *= tint
            material.roughness = maxf(material.roughness, 0.78)
            material.metallic = minf(material.metallic, 0.3)
            material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
            mesh.set_surface_override_material(i, material)

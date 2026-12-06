extends RefCounted
## CPU skinning for collision assertions, independent of the exported wall envelope.
## The headless dummy renderer cannot bake MeshInstance3D skeleton poses.


static func local_bounds(mesh: MeshInstance3D) -> AABB:
    if mesh.skin == null:
        return mesh.get_aabb()
    var skeleton := mesh.get_node(mesh.skeleton) as Skeleton3D
    skeleton.force_update_all_bone_transforms()
    var transforms: Array[Transform3D] = []
    var to_mesh := mesh.global_transform.affine_inverse() * skeleton.global_transform
    for bind in range(mesh.skin.get_bind_count()):
        var bone := mesh.skin.get_bind_bone(bind)
        if bone < 0:
            bone = skeleton.find_bone(mesh.skin.get_bind_name(bind))
        transforms.append(to_mesh * skeleton.get_bone_global_pose(bone) * mesh.skin.get_bind_pose(bind))
    if not mesh.has_meta("skin_test_surfaces"):
        var surfaces := []
        for surface in range(mesh.mesh.get_surface_count()):
            surfaces.append(mesh.mesh.surface_get_arrays(surface))
        mesh.set_meta("skin_test_surfaces", surfaces)
    var bounds := AABB()
    var first := true
    for arrays in mesh.get_meta("skin_test_surfaces"):
        var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
        var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
        var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
        var influences := bones.size() / vertices.size()
        for vertex in range(vertices.size()):
            var point := Vector3.ZERO
            for influence in range(influences):
                var index: int = vertex * influences + influence
                if weights[index] > 0.0:
                    point += (transforms[bones[index]] * vertices[vertex]) * weights[index]
            bounds = AABB(point, Vector3.ZERO) if first else bounds.expand(point)
            first = false
    return bounds

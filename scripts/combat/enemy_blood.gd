class_name EnemyBlood
extends Node3D
## D-095: original procedural blood. Visual only, no CollisionObject3D or damage.
## Shared by siblings; bounded bursts/marks, WorldClock, and automatic scene cleanup.

const MAX_BURSTS := 12
const MAX_MARKS := 96
const MARK_LIFE_S := 60.0
const DROP_LIFE_S := 0.8

var bursts: Array[Dictionary] = []
var marks: Array[Dictionary] = []
var pools: Array[Dictionary] = []
var total_hits := 0
var _rng := RandomNumberGenerator.new()
var _drop_mesh: SphereMesh
var _material: StandardMaterial3D


static func for_victim(victim: Node3D) -> EnemyBlood:
    var parent := victim.get_parent()
    var effect := parent.get_node_or_null("EnemyBlood") as EnemyBlood
    if effect == null:
        effect = EnemyBlood.new()
        effect.name = "EnemyBlood"
        parent.add_child(effect)
    return effect


static func hit(victim: Node3D, info: DamageInfo, applied: float) -> void:
    if applied <= 0.0 or info == null or not victim.is_inside_tree():
        return
    for_victim(victim).emit_hit(victim, info, applied)


static func died(victim: Node3D) -> void:
    for_victim(victim).pools.append({"victim": weakref(victim), "left": 2.0})


func _ready() -> void:
    top_level = true
    global_transform = Transform3D.IDENTITY
    _rng.randomize()
    _drop_mesh = SphereMesh.new()
    _drop_mesh.radius = 0.5
    _drop_mesh.height = 1.0
    _drop_mesh.radial_segments = 4
    _drop_mesh.rings = 1
    _material = StandardMaterial3D.new()
    _material.albedo_color = Color("8b101b")
    _material.roughness = 1.0
    _material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    _material.cull_mode = BaseMaterial3D.CULL_DISABLED


func emit_hit(victim: Node3D, info: DamageInfo, applied: float) -> void:
    var origin := info.position
    if not origin.is_finite() or origin.distance_to(victim.global_position) > 3.0 or origin == Vector3.ZERO:
        origin = victim.global_position + Vector3.UP * 1.1
    var direction := info.direction
    if not direction.is_finite() or direction.length_squared() < 0.001:
        direction = -victim.global_basis.z
        if is_instance_valid(info.source) and info.source is Node3D:
            direction = origin - (info.source as Node3D).global_position
    direction = direction.normalized()
    total_hits += 1
    var count := clampi(7 + int(applied * 0.12), 8, 18)
    if info.hit_zone == DamageInfo.ZONE_HEAD:
        count = mini(20, count + 3)
    var batch := MultiMesh.new()
    batch.transform_format = MultiMesh.TRANSFORM_3D
    batch.mesh = _drop_mesh
    batch.instance_count = count
    var node := MultiMeshInstance3D.new()
    node.multimesh = batch
    node.material_override = _material
    node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(node)
    var positions := PackedVector3Array()
    var velocities := PackedVector3Array()
    var sizes := PackedFloat32Array()
    var active := PackedByteArray()
    for i in range(count):
        var scatter := Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-0.2, 1), _rng.randf_range(-1, 1))
        positions.append(origin)
        velocities.append(direction * _rng.randf_range(1.0, 3.5) + scatter * 1.4)
        sizes.append(_rng.randf_range(0.025, 0.06))
        active.append(1)
        batch.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * sizes[i]), origin))
    bursts.append({"node": node, "positions": positions, "velocities": velocities, "sizes": sizes,
        "active": active, "age": 0.0})
    while bursts.size() > MAX_BURSTS:
        bursts.pop_front().node.queue_free()
    # Nearby surfaces receive a directional spray immediately; rays cannot cross walls.
    _cast_mark(origin, origin + direction * 2.5, 0.13)
    _cast_mark(origin, origin + Vector3.DOWN * 3.0, 0.10)


func _physics_process(delta: float) -> void:
    step(delta)


func step(delta: float) -> void:
    if not is_finite(delta) or delta <= 0.0:
        return
    var dt := WorldClock.world_delta(delta)
    for i in range(bursts.size() - 1, -1, -1):
        var burst := bursts[i]
        burst.age += dt
        if burst.age >= DROP_LIFE_S:
            burst.node.queue_free()
            bursts.remove_at(i)
            continue
        var batch: MultiMesh = burst.node.multimesh
        for drop in range(burst.positions.size()):
            if burst.active[drop] == 0:
                continue
            var before: Vector3 = burst.positions[drop]
            burst.velocities[drop] += Vector3.DOWN * 9.8 * dt
            var after: Vector3 = before + burst.velocities[drop] * dt
            var contact := _ray(before, after)
            if not contact.is_empty():
                _mark(contact.position, contact.normal, burst.sizes[drop] * 1.5)
                burst.active[drop] = 0
                batch.set_instance_transform(drop, Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO), before))
            else:
                burst.positions[drop] = after
                batch.set_instance_transform(drop,
                    Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * burst.sizes[drop]), after))
    for i in range(marks.size() - 1, -1, -1):
        marks[i].age += dt
        if marks[i].age >= MARK_LIFE_S:
            marks[i].node.queue_free()
            marks.remove_at(i)
    for i in range(pools.size() - 1, -1, -1):
        pools[i].left -= dt
        if pools[i].left > 0.0:
            continue
        var victim := pools[i].victim.get_ref() as Node3D
        if is_instance_valid(victim) and victim.is_inside_tree():
            var at := victim.global_position + Vector3.UP * 0.4
            if victim is Enemy:
                at = victim.corpse_position()
            elif victim is YakuzaBoss and victim.ragdoll != null:
                at = victim.ragdoll.corpse_position()
            _cast_mark(at + Vector3.UP * 0.25, at + Vector3.DOWN * 2.0, 0.36)
        pools.remove_at(i)


func clear() -> void:
    for burst in bursts:
        burst.node.queue_free()
    for mark in marks:
        mark.node.queue_free()
    bursts.clear()
    marks.clear()
    pools.clear()


func _ray(from: Vector3, to: Vector3) -> Dictionary:
    var query := PhysicsRayQueryParameters3D.create(from, to, PhysicsLayers.WORLD)
    return get_world_3d().direct_space_state.intersect_ray(query)


func _cast_mark(from: Vector3, to: Vector3, radius: float) -> void:
    var contact := _ray(from, to)
    if not contact.is_empty():
        _mark(contact.position, contact.normal, radius)


func _mark(at: Vector3, normal: Vector3, radius: float) -> void:
    var tangent := normal.cross(Vector3.UP)
    if tangent.length_squared() < 0.001:
        tangent = normal.cross(Vector3.RIGHT)
    tangent = tangent.normalized()
    var bitangent := normal.cross(tangent)
    var ring: Array[Variant] = []
    var angle := _rng.randf() * TAU
    for i in range(10):
        var theta := angle + TAU * float(i) / 10.0
        var point := at + (tangent * cos(theta) + bitangent * sin(theta)) * radius * _rng.randf_range(0.65, 1.2)
        var contact := _ray(point + normal * 0.08, point - normal * 0.08)
        ring.append(contact.position + normal * 0.008 if not contact.is_empty() \
            and contact.normal.dot(normal) > 0.95 else null)
    var vertices := PackedVector3Array()
    var normals := PackedVector3Array()
    for i in range(10):
        var next := (i + 1) % 10
        if ring[i] == null or ring[next] == null:
            continue
        vertices.append_array(PackedVector3Array([at + normal * 0.008, ring[i], ring[next]]))
        normals.append_array(PackedVector3Array([normal, normal, normal]))
    if vertices.is_empty():
        return
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_NORMAL] = normals
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    var mark := MeshInstance3D.new()
    mark.mesh = mesh
    mark.material_override = _material
    mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(mark)
    marks.append({"node": mark, "age": 0.0, "at": at, "normal": normal})
    while marks.size() > MAX_MARKS:
        marks.pop_front().node.queue_free()

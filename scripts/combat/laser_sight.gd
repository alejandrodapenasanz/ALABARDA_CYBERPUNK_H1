extends Node3D
## D-082 · Laser sight of the Hudson H9 (first person only). A rail module under the dust cover,
## parented to the animated Kick node so it follows recoil, plus a thin red beam and a dot.
## The dot sits where the shot would land: the same camera ray and mask as Hitscan, so it never
## disagrees with the crosshair. Visual only: no damage, noise, gameplay signals or input.

## Kick space of hudson.glb (Frame AABB z -0.233..0.058, slide underside y 0.037).
const MODULE_CENTER := Vector3(0.0, 0.019, -0.19)
const MODULE_SIZE := Vector3(0.03, 0.024, 0.075)
const EMITTER := Vector3(0.0, 0.019, -0.2285)
const RANGE_M := 60.0
## The beam fades out over this length so it reads as a laser, not a solid line to the target.
const BEAM_VISIBLE_M := 9.0
const BEAM_WIDTH_M := 0.004
const DOT_SIZE := 0.03  # fixed_size quad: fraction of the view, glow wider than the crosshair dot
const RED := Color(1.0, 0.07, 0.05)

## Weapon (aim_node/exclude are read every frame: WeaponSlots assigns them after attach).
var weapon: Node3D
var beam: MeshInstance3D
var dot: MeshInstance3D
var _emitter: Node3D


func _ready() -> void:
    name = "LaserSight"
    var housing := MeshInstance3D.new()
    housing.name = "LaserModule"
    var box := BoxMesh.new()
    box.size = MODULE_SIZE
    var polymer := StandardMaterial3D.new()  # surface material: PsxLook converts it like the gun
    polymer.albedo_color = Color("3a3f47")
    polymer.roughness = 0.75
    box.material = polymer
    housing.mesh = box
    housing.position = MODULE_CENTER
    add_child(housing)
    var lens := MeshInstance3D.new()
    lens.name = "LaserLens"
    var disc := CylinderMesh.new()
    disc.top_radius = 0.0045
    disc.bottom_radius = 0.0045
    disc.height = 0.002
    disc.radial_segments = 10
    lens.mesh = disc
    lens.material_override = _glow_material(Color(1.0, 0.25, 0.2), false)
    lens.rotation.x = PI * 0.5
    lens.position = EMITTER
    add_child(lens)
    _emitter = Node3D.new()
    _emitter.name = "Emitter"
    _emitter.position = EMITTER + Vector3(0, 0, -0.0015)
    add_child(_emitter)
    beam = MeshInstance3D.new()
    beam.name = "LaserBeam"
    beam.mesh = _beam_mesh()
    beam.material_override = _glow_material(RED, true)
    _effect(beam)
    dot = MeshInstance3D.new()
    dot.name = "LaserDot"
    var quad := QuadMesh.new()
    quad.size = Vector2.ONE * DOT_SIZE
    dot.mesh = quad
    dot.material_override = _dot_material()
    _effect(dot)


func _effect(mesh: MeshInstance3D) -> void:
    mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    mesh.set_meta("viewmodel_effect", true)
    mesh.top_level = true
    mesh.visible = false
    add_child(mesh)


func _process(_delta: float) -> void:
    update_aim()


## Public for probes/tests: places the beam and the dot for the current camera and gun pose.
func update_aim() -> void:
    if weapon == null or not is_visible_in_tree() or not is_inside_tree():
        return
    var aim: Node3D = weapon.get("aim_node")
    if aim == null:
        aim = weapon
    var from := aim.global_position
    var forward := -aim.global_basis.z.normalized()
    var end := from + forward * RANGE_M
    var exclude: Array[RID] = []
    exclude.assign(weapon.get("exclude"))
    var query := PhysicsRayQueryParameters3D.create(from, end, Hitscan.MASK, exclude)
    query.collide_with_areas = true
    query.collide_with_bodies = true
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    dot.visible = not hit.is_empty()
    if dot.visible:
        end = hit.position
        var normal: Vector3 = hit.get("normal", Vector3.ZERO)
        # Lift the dot off the surface towards the camera to avoid z-fighting.
        dot.global_position = end + (normal if normal.length_squared() > 0.5 else -forward) * 0.01
    var start := _emitter.global_position
    var span := end - start
    var length := minf(span.length(), BEAM_VISIBLE_M)
    beam.visible = length > 0.05
    if beam.visible:
        var direction := span.normalized()
        var up := Vector3.UP if absf(direction.y) < 0.99 else Vector3.FORWARD
        # Scale the beam's own axes (Basis.scaled() would scale world axes and skew it sideways).
        var aim_basis := Basis.looking_at(direction, up)
        var basis := Basis(aim_basis.x * BEAM_WIDTH_M, aim_basis.y * BEAM_WIDTH_M, aim_basis.z * length)
        beam.global_transform = Transform3D(basis, start)


## Two crossed quads from z=0 to z=-1, alpha fading towards the far end (vertex colour).
static func _beam_mesh() -> ArrayMesh:
    var tool := SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    var near := Color(1, 1, 1, 0.7)
    var far := Color(1, 1, 1, 0.0)
    for side in [Vector3(0.5, 0, 0), Vector3(0, 0.5, 0)]:
        var corners := [[-side, near], [side, near], [side + Vector3(0, 0, -1), far],
                [-side + Vector3(0, 0, -1), far]]
        for index in [0, 1, 2, 0, 2, 3]:
            tool.set_color(corners[index][1])
            tool.add_vertex(corners[index][0])
    return tool.commit()


static func _glow_material(color: Color, fading: bool) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    material.albedo_color = color
    material.cull_mode = BaseMaterial3D.CULL_DISABLED
    if fading:
        material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
        material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        material.vertex_color_use_as_albedo = true
    return material


static func _dot_material() -> StandardMaterial3D:
    var glow := Gradient.new()
    glow.set_color(0, Color(1.0, 0.95, 0.9, 1.0))
    glow.set_color(1, Color(1.0, 0.0, 0.0, 0.0))
    glow.add_point(0.3, Color(1.0, 0.15, 0.1, 1.0))
    var texture := GradientTexture2D.new()
    texture.gradient = glow
    texture.fill = GradientTexture2D.FILL_RADIAL
    texture.fill_from = Vector2(0.5, 0.5)
    texture.fill_to = Vector2(1.0, 0.5)
    texture.width = 32
    texture.height = 32
    var material := StandardMaterial3D.new()
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
    material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    material.albedo_texture = texture
    material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
    material.fixed_size = true
    material.cull_mode = BaseMaterial3D.CULL_DISABLED
    return material

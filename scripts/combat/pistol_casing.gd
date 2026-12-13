extends MeshInstance3D
## D-063 · Short-lived FPS effect. A shot releases one mesh into world space.
## No collision body, sounds, gameplay signals or draws from the gameplay RNG.

const LIFE := 0.62
const SIDES := 10
const COLORS := [Color("c58527"), Color("ffcd5b"), Color("fff0a7"), Color("d99134"),
        Color("9b581c"), Color("e6ad40"), Color("ffe082"), Color("c08228"),
        Color("955012"), Color("c78629")]
static var _shared_mesh: ArrayMesh

var _velocity: Vector3
var _spin: Vector3
var _speed: float
var _age := 0.0


func launch(parent: Node3D, origin: Vector3, shot: int) -> void:
    if _shared_mesh == null:
        _shared_mesh = _make_mesh()
    name = "PistolCasing"
    mesh = _shared_mesh
    material_override = mesh.surface_get_material(0)
    cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    set_meta("viewmodel_effect", true)
    top_level = true
    parent.add_child(self)
    var axes := parent.global_basis.orthonormalized()
    var phase := shot * 2.4
    global_transform = Transform3D(axes.rotated(axes.z, 1.05 + sin(phase) * 0.3), origin)
    _velocity = axes * Vector3(1.74 + 0.18 * cos(phase), 2.0 + 0.16 * sin(phase), 0.16)
    _spin = (axes * Vector3(0.7, 0.35, 1.0)).normalized()
    _speed = 22.0 + 4.0 * cos(phase)


func _process(delta: float) -> void:
    var dt := WorldClock.world_delta(delta)
    _age += dt
    if _age >= LIFE:
        queue_free()
        return
    var gravity := Vector3.DOWN * 9.8
    global_position += _velocity * dt + gravity * (0.5 * dt * dt)
    _velocity += gravity * dt
    global_rotate(_spin, _speed * dt)


## Profile of a stylised brass tube. A bright rim, dark opening and alternating facets
## keep the tumbling silhouette legible through the game's pixel filter.
static func _make_mesh() -> ArrayMesh:
    var tool := SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    var brass := StandardMaterial3D.new()
    brass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    brass.vertex_color_use_as_albedo = true
    brass.cull_mode = BaseMaterial3D.CULL_DISABLED
    tool.set_material(brass)
    var profile := [Vector2(0, -17), Vector2(9, -17), Vector2(9, -14), Vector2(7.5, -14),
            Vector2(7.5, -12), Vector2(8, -11), Vector2(8, 16), Vector2(6.5, 16), Vector2(0, 14)]
    var tones := [0.65, 1.15, 0.5, 0.32, 0.8, 1.0, 1.3, 0.07]
    for side in SIDES:
        var a := TAU * side / SIDES
        var b := TAU * (side + 1) / SIDES
        var left := Vector3(cos(a), 0, sin(a))
        var right := Vector3(cos(b), 0, sin(b))
        for band in tones.size():
            var p: Vector2 = profile[band]
            var q: Vector2 = profile[band + 1]
            var base: Color = COLORS[side].srgb_to_linear()
            tool.set_color(Color(base.r * tones[band], base.g * tones[band], base.b * tones[band]))
            var v0 := left * p.x + Vector3.UP * p.y
            var v1 := right * p.x + Vector3.UP * p.y
            var v2 := left * q.x + Vector3.UP * q.y
            var v3 := right * q.x + Vector3.UP * q.y
            if p.x > 0:
                for v in [v0, v2, v1]:
                    tool.add_vertex(v * 0.001)
            if q.x > 0:
                for v in [v1, v2, v3]:
                    tool.add_vertex(v * 0.001)
    return tool.commit()

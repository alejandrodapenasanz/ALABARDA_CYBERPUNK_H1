extends Node3D
## D-051 · Muzzle flash of the Uzi pack (muzzle.png), shown for a few frames on each shot.
## Two crossed additive quads along the barrel (-Z) plus a short light. Randomised roll/length so
## automatic fire does not repeat one image. Visual only: no gameplay or noise side effects.

const VISIBLE_S := 0.05
const LENGTH_M := 0.30
const HALF_WIDTH_M := 0.09

var texture_path := ""
var _left := 0.0
var _quads: MeshInstance3D
var _light: OmniLight3D
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
    _rng.seed = 51
    var material := StandardMaterial3D.new()
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
    material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    material.cull_mode = BaseMaterial3D.CULL_DISABLED
    material.no_depth_test = false
    material.albedo_color = Color(1.0, 0.86, 0.7)
    if texture_path != "" and ResourceLoader.exists(texture_path):
        material.albedo_texture = load(texture_path)
    _quads = MeshInstance3D.new()
    _quads.name = "FlashQuads"
    _quads.mesh = _crossed_quads()
    _quads.material_override = material
    _quads.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    _quads.set_meta("viewmodel_effect", true)
    add_child(_quads)
    _light = OmniLight3D.new()
    _light.light_color = Color("ffb86b")
    _light.light_energy = 2.2
    _light.omni_range = 3.5
    _light.position = Vector3(0, 0, -0.08)
    add_child(_light)
    _hide()


func fire() -> void:
    _left = VISIBLE_S
    _quads.rotation.z = _rng.randf_range(0.0, TAU)
    var stretch := _rng.randf_range(0.8, 1.25)
    _quads.scale = Vector3(stretch * 0.9, stretch * 0.9, stretch)
    _quads.visible = true
    _light.visible = true
    set_process(true)


func _process(delta: float) -> void:
    _left -= delta
    if _left <= 0.0:
        _hide()


func _hide() -> void:
    _quads.visible = false
    _light.visible = false
    set_process(false)


## Horizontal and vertical quads from the muzzle (u = 0) to the flame tip (u = 1, -Z).
func _crossed_quads() -> ArrayMesh:
    var vertices := PackedVector3Array()
    var uvs := PackedVector2Array()
    for side in [Vector3.RIGHT, Vector3.UP]:
        var w: Vector3 = side * HALF_WIDTH_M
        var tip := Vector3(0, 0, -LENGTH_M)
        for corner in [[-w, Vector2(0, 0)], [w, Vector2(0, 1)], [tip + w, Vector2(1, 1)],
                [-w, Vector2(0, 0)], [tip + w, Vector2(1, 1)], [tip - w, Vector2(1, 0)]]:
            vertices.append(corner[0])
            uvs.append(corner[1])
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_TEX_UV] = uvs
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    return mesh

class_name SteamZone
extends Node3D
## D-090 · Bath steam (D-087 answer 6, "si, probemos"). A box of steam in world space: while the guard's
## eye or the player is inside one, the guard's vision range is multiplied by `vision_factor`. The
## steam makes it harder for guards to see the player, never for the player to see the guards: the
## particles are light and sparse (ART_BIBLE), they hide no threat.

const GROUP := &"steam_zone"
## Provisional value, to tune in playtest: 18 m of base vision → 7.2 m in the steam.
const DEFAULT_FACTOR := 0.4

@export var size := Vector3(10, 4, 10)
@export var vision_factor := DEFAULT_FACTOR


func _ready() -> void:
    add_to_group(GROUP)


func contains(world_point: Vector3) -> bool:
    var local := world_point - global_position
    return absf(local.x) <= size.x * 0.5 and absf(local.z) <= size.z * 0.5 and local.y >= -0.5 \
            and local.y <= size.y


## Vision multiplier between a guard's eye and a target: the strongest steam either of them stands in
## (1.0 when neither is in steam). Inactive (hidden) floors do not count.
static func vision_factor_between(tree: SceneTree, eye: Vector3, target: Vector3) -> float:
    var factor := 1.0
    if tree == null:
        return factor
    for node in tree.get_nodes_in_group(GROUP):
        var zone := node as SteamZone
        if zone == null or not zone.is_visible_in_tree():
            continue
        if zone.contains(eye) or zone.contains(target):
            factor = minf(factor, zone.vision_factor)
    return factor


## Rising steam over a pool surface: soft white billboards, slow and sparse.
static func emitter(at: Vector3, area: Vector2, amount: int = 24) -> CPUParticles3D:
    var particles := CPUParticles3D.new()
    particles.name = "Steam"
    particles.position = at
    particles.amount = amount
    particles.lifetime = 5.0
    particles.preprocess = 5.0
    particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
    particles.emission_box_extents = Vector3(area.x * 0.5, 0.05, area.y * 0.5)
    particles.direction = Vector3.UP
    particles.spread = 12.0
    particles.gravity = Vector3(0, 0.05, 0)
    particles.initial_velocity_min = 0.25
    particles.initial_velocity_max = 0.45
    particles.scale_amount_min = 1.2
    particles.scale_amount_max = 2.4
    var fade := Gradient.new()
    fade.set_color(0, Color(1, 1, 1, 0.0))
    fade.set_color(1, Color(1, 1, 1, 0.0))
    fade.add_point(0.25, Color(1, 1, 1, 0.16))
    fade.add_point(0.7, Color(1, 1, 1, 0.08))
    particles.color_ramp = fade
    var quad := QuadMesh.new()
    quad.size = Vector2(1.0, 1.0)
    var material := StandardMaterial3D.new()
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
    material.vertex_color_use_as_albedo = true
    material.albedo_texture = _puff_texture()
    material.disable_receive_shadows = true
    quad.material = material
    particles.mesh = quad
    particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return particles


static var _puff: Texture2D


## Round soft puff (radial falloff), generated once.
static func _puff_texture() -> Texture2D:
    if _puff != null:
        return _puff
    var image := Image.create(32, 32, false, Image.FORMAT_RGBA8)
    for y in 32:
        for x in 32:
            var d := Vector2(x - 15.5, y - 15.5).length() / 15.5
            image.set_pixel(x, y, Color(1, 1, 1, clampf(1.0 - d, 0.0, 1.0) ** 2))
    _puff = ImageTexture.create_from_image(image)
    return _puff

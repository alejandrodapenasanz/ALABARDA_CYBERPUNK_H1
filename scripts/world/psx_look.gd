class_name PsxLook
extends Node
## D-053 · PlayStation-style look for the game (creator request), on top of D-045.
## - Screen effect (D-068 psx_screen_depth.gdshader) on the 3D image: pixel size by distance, drawn
##   on a full-screen quad before transparent objects; the HUD and 3D text stay crisp.
## - PSX material (psx_shader: per-vertex light, bilinear textures, light vertex snap) on the
##   materials that come INSIDE imported models (weapons, arms, props). Materials created or assigned by
##   scripts (greybox level, animated screens, highlights, muzzle flash, material_override) are
##   never touched: gameplay code keeps and compares those objects.
## F10 toggles the whole look at runtime.
## Shaders: res://resources/shaders/psx/ (same parameter names as the CC0 "PSX - Godot Shader"
## pack, so its original files can replace them).

const SHADERS := "res://resources/shaders/psx/"
const TOGGLE_KEY := KEY_F10
const BARE_HANDS := preload("res://resources/art_samples/arms/arms_rig_arms_01.png")

## D-054 · psx_shader: the only look, between PS1 and PS2. Gouraud shading (render_mode
## vertex_lighting), perspective-correct bilinear textures, slight vertex wobble, 24-bit material
## color. D-067 replaces the screen part: clean whole pixels, 7-bit color, vignette, no grain/dither.
const MATERIAL_PARAMS := {
    "pixel_size": 2.0, "snap_strength": 0.25, "affine": 0.0, "affine_limit": 2.0,
    "texture_filter": 2, "color_bits": 8.0, "dither_amount": 0.0, "lit": 1.0,
}
## D-067 · clean pixels: no grain, no dither, 7-bit color, whole pixels.
## D-068 · pixel size by distance: near_pixel up to near_dist metres, far_pixel from far_dist.
## D-071 · near_pixel only for the weapon and hands (< 0.7 m); a room at 2 m already gets ~2 px.
## Pixel sizes are given at 720 lines; _fit_pixel_size scales them with the real window height.
const SCREEN_PARAMS := {
    "near_pixel": 3.0, "far_pixel": 1.0, "near_dist": 0.7, "far_dist": 6.0,
    "color_bits": 7.0, "vignette": 0.2,
}
const REFERENCE_HEIGHT := 720.0

static var enabled := true
## D-072 · The live instance, for systems that need to adjust the look (laptop close-up).
static var current: PsxLook

var screen: MeshInstance3D
var gloves_enabled := false
var _close_up := false
var _shaders := {}
var _converted := {}  # source material -> ShaderMaterial (shared like the source)
var _bare_materials := {}  # A-008 uses the same UVs for both textures.
var _touched: Array[MeshInstance3D] = []
var _pending: Array[Node] = []


func _ready() -> void:
    name = "PsxLook"
    current = self
    for variant in ["psx_shader", "psx_double_sided", "psx_transparent", "psx_additive"]:
        _shaders[variant] = load(SHADERS + variant + ".gdshader")
    # The vertex shader covers the screen from any camera; the cull margin keeps it always drawn.
    var material := ShaderMaterial.new()
    material.shader = load(SHADERS + "psx_screen_depth.gdshader")
    material.render_priority = Material.RENDER_PRIORITY_MIN  # before 3D text, flashes and glass
    for key in SCREEN_PARAMS:
        material.set_shader_parameter(key, SCREEN_PARAMS[key])
    screen = MeshInstance3D.new()
    screen.name = "PsxScreenEffect"
    screen.mesh = QuadMesh.new()
    screen.material_override = material
    screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    screen.extra_cull_margin = 16384.0
    add_child(screen)
    get_window().size_changed.connect(_fit_pixel_size)
    _fit_pixel_size()
    get_tree().node_added.connect(_on_node_added)
    _queue(get_tree().current_scene if get_tree().current_scene != null else get_parent())
    _apply_enabled()


func _exit_tree() -> void:
    if current == self:
        current = null


func _unhandled_key_input(event: InputEvent) -> void:
    var key := event as InputEventKey
    if key != null and key.pressed and not key.echo and key.keycode == TOGGLE_KEY:
        set_enabled(not enabled)
        if GameSettings.current != null:  # H22 · F10 and the options menu share the saved value
            GameSettings.current.psx_enabled = enabled
            GameSettings.current.save()
        get_viewport().set_input_as_handled()


func set_enabled(value: bool) -> void:
    enabled = value
    _apply_enabled()


## Whole pixels only: a fractional size makes cells alternate widths and shimmer.
func _fit_pixel_size() -> void:
    var scale := float(get_window().size.y) / REFERENCE_HEIGHT
    var material := screen.material_override as ShaderMaterial
    for key in ["near_pixel", "far_pixel"]:
        material.set_shader_parameter(key, maxf(1.0, roundf(SCREEN_PARAMS[key] * scale)))
    if _close_up:  # D-072: readable text on the laptop close-up, scanlines keep the retro feel
        material.set_shader_parameter("near_pixel", material.get_shader_parameter("far_pixel"))


## D-072 · Laptop close-up: everything uses the fine (far) pixel size until it ends.
func set_close_up(on: bool) -> void:
    _close_up = on
    _fit_pixel_size()


func set_gloves(value: bool) -> void:
    if gloves_enabled == value:
        return
    gloves_enabled = value
    for mesh in _touched:
        if is_instance_valid(mesh) and mesh.get_meta("viewmodel_arms", false):
            _set_mesh(mesh, enabled)


func _apply_enabled() -> void:
    screen.visible = enabled
    for mesh in _touched:
        if is_instance_valid(mesh):
            _set_mesh(mesh, enabled)


func _on_node_added(node: Node) -> void:
    if node is MeshInstance3D:
        _queue(node)


## Meshes often get their mesh/material right after add_child: convert at the end of the frame.
func _queue(node: Node) -> void:
    if node == null:
        return
    if _pending.is_empty():
        _flush.call_deferred()
    _pending.append(node)


func _flush() -> void:
    var nodes := _pending
    _pending = []
    for node in nodes:
        if not is_instance_valid(node):
            continue
        if node is MeshInstance3D:
            _convert(node)
        for child in node.find_children("*", "MeshInstance3D", true, false):
            _convert(child)


func _convert(mesh: MeshInstance3D) -> void:
    if mesh.mesh == null or mesh.material_override != null or mesh.has_meta("psx_sources"):
        return
    var sources := []
    var any := false
    for surface in range(mesh.mesh.get_surface_count()):
        var converted: Material = null
        if mesh.get_surface_override_material(surface) == null:
            converted = _psx_material(mesh.mesh.surface_get_material(surface))
            # D-106 · per-asset texture filter (imported PSX guns with tiny textures)
            if converted != null and mesh.has_meta("psx_texture_filter"):
                (converted as ShaderMaterial).set_shader_parameter("texture_filter", mesh.get_meta("psx_texture_filter"))
        sources.append(converted)
        any = any or converted != null
    if not any:
        return
    mesh.set_meta("psx_sources", sources)
    _touched.append(mesh)
    if enabled or mesh.get_meta("viewmodel_arms", false):
        _set_mesh(mesh, enabled)


func _set_mesh(mesh: MeshInstance3D, on: bool) -> void:
    var sources: Array = mesh.get_meta("psx_sources", [])
    var bare: bool = not gloves_enabled and mesh.get_meta("viewmodel_arms", false)
    for surface in range(mini(sources.size(), mesh.get_surface_override_material_count())):
        if sources[surface] != null:
            var material: Material = sources[surface] if on else null
            if bare:
                # Preserve the imported material for the gloved option, even with F10 off.
                var original := mesh.mesh.surface_get_material(surface) as BaseMaterial3D
                if not _bare_materials.has(original):
                    var skin := original.duplicate() as BaseMaterial3D
                    skin.albedo_texture = BARE_HANDS
                    _bare_materials[original] = skin
                material = _psx_material(_bare_materials[original]) if on else _bare_materials[original]
            mesh.set_surface_override_material(surface, material)


func _psx_material(source: Material) -> ShaderMaterial:
    var base := source as BaseMaterial3D
    if base == null:
        return null
    if _converted.has(base):
        return _converted[base]
    if base.no_depth_test or base.billboard_mode == BaseMaterial3D.BILLBOARD_PARTICLES:
        return null
    var variant := "psx_shader"
    if base.blend_mode == BaseMaterial3D.BLEND_MODE_ADD:
        variant = "psx_additive"
    elif base.transparency in [BaseMaterial3D.TRANSPARENCY_ALPHA, BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS]:
        variant = "psx_transparent"
    elif base.cull_mode == BaseMaterial3D.CULL_DISABLED:
        variant = "psx_double_sided"
    var result := ShaderMaterial.new()
    result.shader = _shaders[variant]
    for key in MATERIAL_PARAMS:
        result.set_shader_parameter(key, MATERIAL_PARAMS[key])
    if base.albedo_texture != null:
        result.set_shader_parameter("albedo_tex", base.albedo_texture)
        result.set_shader_parameter("albedo_tex_smooth", base.albedo_texture)
    result.set_shader_parameter("albedo_color", base.albedo_color)
    result.set_shader_parameter("vertex_color_mix", 1.0 if base.vertex_color_use_as_albedo else 0.0)
    result.set_shader_parameter("uv_scale", Vector2(base.uv1_scale.x, base.uv1_scale.y))
    result.set_shader_parameter("uv_offset", Vector2(base.uv1_offset.x, base.uv1_offset.y))
    if base.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
        result.set_shader_parameter("lit", 0.0)
    if base.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
        result.set_shader_parameter("cutout", base.alpha_scissor_threshold)
    if base.emission_enabled:
        if base.emission_texture != null:
            result.set_shader_parameter("emission_tex", base.emission_texture)
            result.set_shader_parameter("emission_strength", base.emission_energy_multiplier)
        else:
            result.set_shader_parameter("glow", clampf(base.emission.v * base.emission_energy_multiplier, 0.0, 1.0))
    result.render_priority = base.render_priority
    _converted[base] = result
    return result

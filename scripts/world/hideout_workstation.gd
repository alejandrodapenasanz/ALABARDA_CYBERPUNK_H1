class_name HideoutWorkstation
extends Node3D
## A-015: five physical CRTs around a single interactive central computer.
## Reuses A-001/A-006/A-003 without changing source assets or the shop's input/transactions.

const CRT := preload("res://resources/art_samples/crt/CRTTV.gltf")
const DESK := preload("res://resources/art_samples/office/desk1_weathered.glb")
const LOCAL_PC := "res://resources/local_experiments/retro_pc/retro_pc.glb"
const SCREEN_SIZE := Vector2i(400, 400)
const UPDATE_INTERVAL := 1.0 / 15.0

@export var animations_enabled := true
var displays: Array[DiagnosticDisplay] = []
var viewports: Array[SubViewport] = []
var _elapsed := 0.0
var _until_update := 0.0


func _ready() -> void:
    var desk := DESK.instantiate() as Node3D
    desk.scale = Vector3(1.48, 1.0, 1.0)
    add_child(desk)
    _harmonize(desk, Color("b2b3a6"))
    var metal := _material(Color("293435"), 0.25)
    var dark := _material(Color("111b1c"), 0.1)
    var keys := _material(Color("757c6c"), 0.0)
    # Dark service backing keeps the workstation readable against the safehouse's lighter walls.
    _box(Vector3(0, 1.66, -0.75), Vector3(3.24, 1.52, 0.06), metal)
    for x in [-1.52, 0.0, 1.52]:
        for y in [0.98, 2.34]:
            _box(Vector3(x, y, -0.711), Vector3(0.025, 0.025, 0.014), keys)
    for i in range(3):
        _cable([Vector3(-1.45 + i * 0.04, 1.05, -0.70), Vector3(-1.45 + i * 0.04, 2.25 + i * 0.04, -0.70),
            Vector3(1.40, 2.25 + i * 0.04, -0.70), Vector3(1.40, 1.12, -0.70)], dark)
    var status := _material(Color("b5a56d"), 0.1)
    for y in [1.86, 2.08]:
        _box(Vector3(0, y, -0.52), Vector3(0.54, 0.18, 0.28), dark)
        for i in range(6):
            _box(Vector3(-0.19 + i * 0.055, y, -0.375), Vector3(0.028, 0.007, 0.008), keys)
        _box(Vector3(0.20, y, -0.37), Vector3(0.025, 0.04, 0.012), status)
    # A shelf supports the two upper monitors. The middle stays open around the main terminal.
    for x in [-1.0, 1.0]:
        _box(Vector3(x, 1.60, -0.16), Vector3(0.86, 0.055, 0.69), metal)
        for offset in [-0.37, 0.37]:
            _box(Vector3(x + offset, 1.25, -0.43), Vector3(0.035, 0.70, 0.035), dark)
    var has_retro_pc := _retro_pc()
    if not has_retro_pc:
        _monitor("Central", DiagnosticDisplay.Feed.DESKTOP, Vector3(0, 0.95, 0.10), Vector3(1.43, 1.25, 0.64), 0.0, Color("c4c6b5"))
    _monitor("Cranial", DiagnosticDisplay.Feed.CRANIUM, Vector3(-1.04, 0.94, 0), Vector3(1.12, 1.08, 0.63), 0.12, Color("a0aaa3"))
    _monitor("Radar", DiagnosticDisplay.Feed.RADAR, Vector3(1.04, 0.94, 0), Vector3(1.12, 1.08, 0.63), -0.12, Color("a9a38e"))
    _monitor("Arm", DiagnosticDisplay.Feed.HAND, Vector3(-0.99, 1.63, -0.16), Vector3(1.10, 1.06, 0.60), 0.10, Color("abb1a0"))
    _monitor("Network", DiagnosticDisplay.Feed.NETWORK, Vector3(0.99, 1.63, -0.16), Vector3(1.10, 1.06, 0.60), -0.10, Color("8b9691"))
    # Keyboard, data deck, cable looms. Geometry is own work; no external logos or imagery.
    if not has_retro_pc:
        _box(Vector3(0, 0.925, 0.41), Vector3(0.70, 0.055, 0.24), dark)
        for row in range(4):
            for column in range(12):
                _box(Vector3(-0.30 + column * 0.051, 0.961, 0.33 + row * 0.047), Vector3(0.04, 0.014, 0.032), keys)
        _box(Vector3(0.52, 0.93, 0.38), Vector3(0.12, 0.06, 0.18), metal)
    _box(Vector3(-0.47, 0.16, -0.12), Vector3(0.33, 0.30, 0.52), metal)
    for i in range(4):
        _box(Vector3(-0.47, 0.09 + i * 0.043, 0.145), Vector3(0.26, 0.012, 0.008), dark)
    for x in [-1.28, -1.20, 1.24]:
        _cable([Vector3(x, 1.75, -0.5), Vector3(x, 0.99, -0.52),
            Vector3(x, 0.70, -0.55), Vector3(x * 0.7, 0.16, -0.45),Vector3(-0.46, 0.08, -0.35)], dark)
    var glow := OmniLight3D.new()
    glow.position = Vector3(0, 1.65, 0.65)
    glow.light_color = Color("69c8f5")
    glow.light_energy = 0.45
    glow.omni_range = 2.8
    add_child(glow)


func _process(delta: float) -> void:
    if animations_enabled:
        _elapsed = fposmod(_elapsed + delta, DiagnosticDisplay.PERIOD)
    _until_update -= delta
    if _until_update > 0.0:
        return
    _until_update = UPDATE_INTERVAL
    var camera := get_viewport().get_camera_3d()
    if camera != null:
        var center := global_position + Vector3(0, 1.5, 0)
        if camera.global_position.distance_squared_to(center) > 324.0 or not camera.is_position_in_frustum(center):
            return
    for i in range(displays.size()):
        displays[i].advance(_elapsed)
        viewports[i].render_target_update_mode = SubViewport.UPDATE_ONCE


func set_session_active(active: bool) -> void:
    if not displays.is_empty():
        displays[0].session_active = active
        displays[0].queue_redraw()
        viewports[0].render_target_update_mode = SubViewport.UPDATE_ONCE


func _monitor(label: String, feed: DiagnosticDisplay.Feed, at: Vector3, dimensions: Vector3, yaw: float, tint: Color) -> void:
    var monitor := CRT.instantiate() as Node3D
    monitor.name = label
    monitor.position = at
    monitor.scale = dimensions
    monitor.rotation.y = yaw
    add_child(monitor)
    _harmonize(monitor, tint)
    _attach_feed(monitor, label, feed, "Screen")


func _retro_pc() -> bool:
    if not ResourceLoader.exists(LOCAL_PC):
        return false
    var scene := load(LOCAL_PC) as PackedScene
    if scene == null:
        return false
    var computer := scene.instantiate() as Node3D
    computer.name = "Central"
    computer.set_meta("local_asset", LOCAL_PC)
    computer.position = Vector3(0, 0.91, 0.05)
    add_child(computer)
    _harmonize(computer, Color.WHITE, BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS)
    _attach_feed(computer, "Central", DiagnosticDisplay.Feed.DESKTOP, "RetroPCScreen")
    return true


func _attach_feed(monitor: Node3D, label: String, feed: DiagnosticDisplay.Feed, screen_material: String) -> void:
    var viewport := SubViewport.new()
    viewport.name = label + "Feed"
    viewport.size = SCREEN_SIZE
    viewport.disable_3d = true
    viewport.gui_disable_input = true
    viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
    add_child(viewport)
    var display := DiagnosticDisplay.new()
    display.feed = feed
    viewport.add_child(display)
    displays.append(display)
    viewports.append(viewport)
    var surface := StandardMaterial3D.new()
    surface.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    surface.albedo_texture = viewport.get_texture()
    surface.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
    # The imported curved glass already has full-frame UVs. Replace only its material, never the case.
    for mesh in monitor.find_children("*", "MeshInstance3D", true, false):
        for i in range(mesh.mesh.get_surface_count()):
            var original: Material = mesh.mesh.surface_get_material(i)
            if original != null and original.resource_name == screen_material:
                mesh.set_surface_override_material(i, surface)


func _harmonize(root: Node3D, tint: Color, filtering: BaseMaterial3D.TextureFilter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS) -> void:
    for mesh in root.find_children("*", "MeshInstance3D", true, false):
        for i in range(mesh.mesh.get_surface_count()):
            var original := mesh.get_active_material(i) as BaseMaterial3D
            if original == null:
                continue
            var material := original.duplicate() as BaseMaterial3D
            material.albedo_color *= tint
            material.roughness = maxf(material.roughness, 0.78)
            material.metallic = minf(material.metallic, 0.3)
            material.texture_filter = filtering
            mesh.set_surface_override_material(i, material)


func _material(tint: Color, metallic: float) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = tint
    material.roughness = 0.86
    material.metallic = metallic
    return material


func _box(at: Vector3, dimensions: Vector3, material: Material) -> void:
    var instance := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = dimensions
    instance.mesh = box
    instance.material_override = material
    instance.position = at
    add_child(instance)


func _cable(points: Array[Vector3], material: Material) -> void:
    for i in range(points.size() - 1):
        var start := points[i]
        var end := points[i + 1]
        var instance := MeshInstance3D.new()
        var tube := CylinderMesh.new()
        tube.top_radius = 0.012
        tube.bottom_radius = 0.012
        tube.height = start.distance_to(end)
        tube.radial_segments = 6
        instance.mesh = tube
        instance.material_override = material
        instance.position = (start + end) * 0.5
        var direction := (end - start).normalized()
        var axis := Vector3.UP.cross(direction)
        if axis.length_squared() > 0.0001:
            instance.basis = Basis(axis.normalized(), Vector3.UP.angle_to(direction))
        add_child(instance)

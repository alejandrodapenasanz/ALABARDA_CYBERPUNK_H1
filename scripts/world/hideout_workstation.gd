class_name HideoutWorkstation
extends Node3D
## A-015: physical screens around a single interactive central computer.
## D-051: the central computer is the vintage laptop (F, large shop panel unchanged); around it a
## mismatched garage collection (Retro PC, two CRT TVs, office TV, flat monitor, brick terminal)
## loops the creator's screen_display GIFs. Without a GIF sheet a screen keeps its A-015 feed.
## Source assets are never modified; only instances, materials and screen overlays change.

const CRT := preload("res://resources/art_samples/crt/CRTTV.gltf")
const DESK := preload("res://resources/art_samples/office/desk1_weathered.glb")
const LOCAL_PC := "res://resources/local_experiments/retro_pc/retro_pc.glb"
const LAPTOP := "res://resources/art_samples/attrezzo/vintage_laptop_ps1_style.glb"
const CRT_VHS := "res://resources/art_samples/crt/CRTTVHS.gltf"
const OFFICE_TV := "res://resources/art_samples/office/TV.glb"
const OFFICE_MONITOR := "res://resources/art_samples/office/computer_monitor.glb"
const OFFICE_BRICK := "res://resources/art_samples/office/desktop_brick.glb"
const OFFICE_TOWER := "res://resources/art_samples/office/computer_tower_alt.glb"
const OFFICE_DESKTOP := "res://resources/art_samples/office/horizontal_desktop.glb"
## Laptop: 2.54 model units wide -> ~0.71 m; screen rectangle measured on the source mesh.
const LAPTOP_SCALE := 0.28
## D-074 · Measured on the mesh: the dark screen faces span x -1.0016..0.9857 and 0.7876..2.0378 along the
## tilted lid (the hand-measured 1.62 wide rect of D-051 left uncovered strips on both sides).
const LAPTOP_SCREEN := {"center": Vector3(-0.0079, 1.139, -1.041), "size": Vector2(1.987, 1.250), "tilt_deg": -18.73}
## Flat screen rectangles of single-material office models (model units, facing +Z).
const MONITOR_SCREEN := {"center": Vector3(0.0, 0.3025, 0.256), "size": Vector2(0.478, 0.379), "tilt_deg": 0.0}
const TV_SCREEN := {"center": Vector3(0.0435, 0.3545, 0.248), "size": Vector2(0.491, 0.409), "tilt_deg": 0.0}
const BRICK_SCREEN := {"center": Vector3(-0.137, 0.264, 0.112), "size": Vector2(0.404, 0.296), "tilt_deg": -5.9}
## D-069/D-070 · Stack of three different old TVs left of the desk, set apart from it, bottom to top.
## Each one is centred on the stack axis by its real bounds and rests on top of the previous one.
const STACK_BASE := Vector3(-2.6, 0.0, 0.25)
## D-071 · the creator asks for bigger TVs.
const STACK_SCALE := 1.4
## The office TV has rabbit-ear antennas, so it goes on top: nothing can rest on them.
const TV_STACK := [
    {"model": CRT_VHS, "size": Vector3(1.0, 0.95, 0.6), "yaw": 0.50, "offset": Vector2.ZERO, "sheet": "screen_display_2"},
    {"model": "res://resources/art_samples/crt/CRTTV.gltf", "size": Vector3(0.9, 0.85, 0.55), "yaw": 0.15,
        "offset": Vector2(0.03, -0.02), "sheet": "screen_display_4"},
    {"model": OFFICE_TV, "size": Vector3.ONE * 0.6, "yaw": 0.75, "offset": Vector2(-0.03, 0.03), "sheet": "screen_display_1"},
]
var stack_height := 0.0
const SCREEN_SIZE := Vector2i(400, 400)
const LAPTOP_FEED_SIZE := Vector2i(636, 400)  # D-074: same 1.59 aspect as the screen
const UPDATE_INTERVAL := 1.0 / 15.0

@export var animations_enabled := true
var displays: Array[DiagnosticDisplay] = []
var viewports: Array[SubViewport] = []
var loops: Array[ScreenLoop] = []
var _elapsed := 0.0
var _loop_time := 0.0
var _until_update := 0.0
## D-072 · Laptop screen, used by PcAccessSequence.
const LOGIN_FEED_SIZE := Vector2i(1272, 800)  # D-074: 2x LAPTOP_FEED_SIZE
## D-084 · Candle (creator's declared licence, local trial) on the front-right corner of the desk top
## (desk top y 0.891, x ±1.63, z ±0.55, front +Z; the Radar CRT ends at z 0.18). Height in metres.
const LOCAL_CANDLE := "res://resources/local_experiments/candle/candle.glb"
const DESK_TOP := 0.891
const CANDLE_SPOT := Vector2(1.42, 0.38)
const CANDLE_HEIGHT := 0.20
const CANDLE_LIGHT_ENERGY := 0.55
## D-085 · Smaller candle beside it, a little closer to the player and to the laptop.
const SMALL_CANDLE_SPOT := Vector2(1.31, 0.45)
const SMALL_CANDLE_HEIGHT := 0.13
var candle_node: Node3D
var small_candle_node: Node3D
## D-086 · Melted wax puddle under the small candle: an irregular low dome (radius in metres, measured
## from the candle's axis) textured with the candle's own atlas. The light hexagon at the top middle
## of the 128 px atlas, u 0.51-0.80 v 0.18-0.48, is the top face of the wax; the puddle maps onto it.
const WAX_PUDDLE_RADIUS := 0.042
const WAX_PUDDLE_HEIGHT := 0.004
const WAX_PUDDLE_SHIFT := Vector2(0.006, 0.01)
const WAX_UV_CENTER := Vector2(0.655, 0.33)
const WAX_UV_RADIUS := 0.1
var wax_puddle: MeshInstance3D
var candle_light: OmniLight3D
var laptop_node: Node3D
var laptop_material: StandardMaterial3D
var _login_viewport: SubViewport
var _laptop_feed: Texture2D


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
    for x in [-0.42, 0.42]:  # D-051: service units moved aside for the wall monitor
        _box(Vector3(x, 2.2, -0.6), Vector3(0.3, 0.14, 0.24), dark)
        for i in range(4):
            _box(Vector3(x - 0.09 + i * 0.05, 2.2, -0.475), Vector3(0.028, 0.007, 0.008), keys)
        _box(Vector3(x + 0.11, 2.2, -0.47), Vector3(0.025, 0.04, 0.012), status)
    # A shelf supports the two upper monitors. The middle stays open around the main terminal.
    for x in [-1.0, 1.0]:
        _box(Vector3(x, 1.60, -0.16), Vector3(0.86, 0.055, 0.69), metal)
        for offset in [-0.37, 0.37]:
            _box(Vector3(x + offset, 1.25, -0.43), Vector3(0.035, 0.70, 0.035), dark)
    var has_laptop := _laptop()
    if not has_laptop and not _retro_pc(Vector3(0, 0.91, 0.05), 0.0, 1.0, "Central", ""):
        _monitor("Central", DiagnosticDisplay.Feed.DESKTOP, Vector3(0, 0.95, 0.10), Vector3(1.43, 1.25, 0.64), 0.0, Color("c4c6b5"))
    # Garage collection: each surrounding screen is a different model and loops one GIF.
    if not has_laptop or not _retro_pc(Vector3(-1.08, 0.91, 0.02), 0.22, 0.8, "Arm", "screen_display_1"):
        _monitor("Cranial", DiagnosticDisplay.Feed.CRANIUM, Vector3(-1.04, 0.94, 0), Vector3(1.12, 1.08, 0.63), 0.12, Color("a0aaa3"))
    _monitor("Radar", DiagnosticDisplay.Feed.RADAR, Vector3(1.04, 0.94, 0), Vector3(1.12, 1.08, 0.63), -0.15, Color("a9a38e"),
            "screen_display_2")
    if not _gltf_screen("Network", CRT_VHS, "Screen", Vector3(-0.99, 1.63, -0.16), Vector3(1.02, 0.98, 0.6), 0.16,
            Color("9aa39a"), "screen_display_4"):
        _monitor("Arm", DiagnosticDisplay.Feed.HAND, Vector3(-0.99, 1.63, -0.16), Vector3(1.10, 1.06, 0.60), 0.10, Color("abb1a0"))
    if not _overlay_screen("OfficeTV", OFFICE_TV, TV_SCREEN, Vector3(0.92, 1.63, -0.2), 0.95, -0.22, "screen_display_3"):
        _monitor("Network", DiagnosticDisplay.Feed.NETWORK, Vector3(0.99, 1.63, -0.16), Vector3(1.10, 1.06, 0.60), -0.10, Color("8b9691"))
    # Flat monitor bolted above the laptop, slightly crooked; brick terminal on the floor.
    _box(Vector3(0, 1.82, -0.66), Vector3(0.12, 0.08, 0.16), metal)
    _overlay_screen("WallMonitor", OFFICE_MONITOR, MONITOR_SCREEN, Vector3(0, 1.56, -0.45), 1.0, 0.0,
            "screen_display_5", Vector3(deg_to_rad(-8.0), 0.0, deg_to_rad(1.5)))
    _tv_stack()
    _prop(OFFICE_TOWER, Vector3(1.25, 0.0, -0.15), 0.9, -0.1)
    _prop(OFFICE_DESKTOP, Vector3(1.95, 0.0, 0.1), 0.9, -0.4)
    _prop(OFFICE_DESKTOP, Vector3(1.92, 0.205 * 0.9, 0.12), 0.85, -0.25)
    # Keyboard, data deck, cable looms. Geometry is own work; no external logos or imagery.
    if not has_laptop:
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
    _candle()


func _process(delta: float) -> void:
    if animations_enabled:
        _elapsed = fposmod(_elapsed + delta, DiagnosticDisplay.PERIOD)
        _loop_time = fposmod(_loop_time + delta, 3600.0)
        if candle_light != null:
            # Two slow sines and a fast one: an irregular flame flicker, never dark.
            var t := _loop_time
            candle_light.light_energy = CANDLE_LIGHT_ENERGY * (0.86 + 0.08 * sin(t * 7.3) + 0.04 * sin(t * 13.1 + 1.7)
                    + 0.02 * sin(t * 31.0))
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
    for loop in loops:
        loop.advance(_loop_time)


func set_session_active(active: bool) -> void:
    if not displays.is_empty():
        displays[0].session_active = active
        displays[0].queue_redraw()
        viewports[0].render_target_update_mode = SubViewport.UPDATE_ONCE


func _monitor(label: String, feed: DiagnosticDisplay.Feed, at: Vector3, dimensions: Vector3, yaw: float, tint: Color,
        sheet := "") -> void:
    var monitor := CRT.instantiate() as Node3D
    monitor.name = label
    monitor.position = at
    monitor.scale = dimensions
    monitor.rotation.y = yaw
    add_child(monitor)
    _harmonize(monitor, tint)
    if not _attach_loop(monitor, sheet, "Screen"):
        _attach_feed(monitor, label, feed, "Screen")


## D-070 · Three different TVs (A-006 office TV, A-001 CRT with VHS, A-001 CRT), each turned differently.
func _tv_stack() -> void:
    var floor_y := 0.0
    for i in TV_STACK.size():
        var level: Dictionary = TV_STACK[i]
        var label := "StackTV%d" % (i + 1)
        var built := false
        if level.model == OFFICE_TV:
            built = _overlay_screen(label, OFFICE_TV, TV_SCREEN, Vector3.ZERO, level.size.x * STACK_SCALE, level.yaw, level.sheet, Vector3.ZERO, 1.1 * i)
        else:
            built = _gltf_screen(label, level.model, "Screen", Vector3.ZERO, level.size * STACK_SCALE, level.yaw, Color("b4b0a2"), level.sheet)
        if not built:
            continue
        var tv := get_node(label) as Node3D
        var bounds := _local_bounds(tv)
        var axis := STACK_BASE + Vector3(level.offset.x, 0.0, level.offset.y)
        tv.position = Vector3(axis.x - bounds.get_center().x, floor_y - bounds.position.y, axis.z - bounds.get_center().z)
        floor_y += bounds.size.y
    stack_height = floor_y


## Bounds of a freshly placed model in this node's space (screen overlays excluded).
func _local_bounds(node: Node3D) -> AABB:
    var box := AABB()
    var first := true
    var to_local := global_transform.affine_inverse() if is_inside_tree() else Transform3D.IDENTITY
    for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
        if mesh.name == "ScreenOverlay" or mesh.mesh == null:
            continue
        var part := (to_local * mesh.global_transform) * mesh.get_aabb()
        box = part if first else box.merge(part)
        first = false
    return box


## D-084 · Bounds in this node's space of the vertices as the skeleton actually deforms them (bone
## poses × bind poses × weights). The rest AABB of the candle's skinned mesh is about twice its real
## height and 0.89 units too high, so _local_bounds cannot place it. Unskinned meshes use their AABB.
func skinned_bounds(node: Node3D) -> AABB:
    var to_local := global_transform.affine_inverse() if is_inside_tree() else Transform3D.IDENTITY
    var points := PackedVector3Array()
    for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
        if mesh.mesh == null:
            continue
        var skeleton := mesh.get_node_or_null(mesh.skeleton) as Skeleton3D
        if mesh.skin == null or skeleton == null:
            var box := (to_local * mesh.global_transform) * mesh.get_aabb()
            for corner in 8:
                points.append(box.get_endpoint(corner))
            continue
        var joints: Array[Transform3D] = []
        for bind in mesh.skin.get_bind_count():
            var bone := mesh.skin.get_bind_bone(bind)
            if bone < 0:
                bone = skeleton.find_bone(mesh.skin.get_bind_name(bind))
            joints.append(skeleton.get_bone_global_pose(bone) * mesh.skin.get_bind_pose(bind))
        var to_space := to_local * skeleton.global_transform
        for surface in mesh.mesh.get_surface_count():
            var arrays := mesh.mesh.surface_get_arrays(surface)
            var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
            var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
            var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
            var per := bones.size() / maxi(vertices.size(), 1)
            for v in vertices.size():
                var skinned := Vector3.ZERO
                for k in per:
                    var weight := weights[v * per + k]
                    if weight > 0.0:
                        skinned += (joints[bones[v * per + k]] * vertices[v]) * weight
                points.append(to_space * skinned)
    if points.is_empty():
        return AABB()
    var result := AABB(points[0], Vector3.ZERO)
    for point in points:
        result = result.expand(point)
    return result


func _instance(path: String, label: String) -> Node3D:
    if not ResourceLoader.exists(path):
        return null
    var scene := load(path) as PackedScene
    if scene == null:
        return null
    var node := scene.instantiate() as Node3D
    node.name = label
    node.set_meta("local_asset", path)
    add_child(node)
    return node


## D-051 · Central vintage laptop (Claudjr96, CC BY 4.0). Its screen is one face of a single
## textured mesh, so the shop feed goes on an overlay quad just in front of it.
func _laptop() -> bool:
    var laptop := _instance(LAPTOP, "Central")
    if laptop == null:
        return false
    laptop.position = Vector3(0, 0.89, 0.12)
    laptop.scale = Vector3.ONE * LAPTOP_SCALE
    _harmonize(laptop, Color("ece6d4"), BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS)
    var viewport := _feed_viewport("Central", DiagnosticDisplay.Feed.DESKTOP, LAPTOP_FEED_SIZE)
    laptop_node = laptop
    _laptop_feed = viewport.get_texture()
    laptop_material = _screen_material(_laptop_feed)
    _overlay(laptop, LAPTOP_SCREEN, laptop_material)
    return true


## D-072 · Global centre, outward normal and height (m) of the laptop screen, for the access close-up.
func laptop_screen_frame() -> Dictionary:
    var tilt := deg_to_rad(float(LAPTOP_SCREEN.tilt_deg))
    var local_normal := Vector3(0, -sin(tilt), cos(tilt))
    var basis := laptop_node.global_transform.basis
    return {
        "center": laptop_node.global_transform * (LAPTOP_SCREEN.center as Vector3),
        "normal": (basis * local_normal).normalized(),
        "height": LAPTOP_SCREEN.size.y * basis.get_scale().y,
    }


## D-072 · Global corners of the laptop screen rectangle.
func laptop_screen_corners() -> Array[Vector3]:
    var tilt := deg_to_rad(float(LAPTOP_SCREEN.tilt_deg))
    var half: Vector2 = LAPTOP_SCREEN.size * 0.5
    var right := Vector3.RIGHT
    var up := Vector3(0, cos(tilt), sin(tilt))
    var corners: Array[Vector3] = []
    for sign in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
        var local: Vector3 = LAPTOP_SCREEN.center + right * half.x * sign.x + up * half.y * sign.y
        corners.append(laptop_node.global_transform * local)
    return corners


func has_laptop_screen() -> bool:
    return laptop_node != null


## D-072 · Shows the login animation on the laptop screen (its own sharper viewport) until end_login().
func begin_login(screen: Control) -> void:
    if _login_viewport == null:
        _login_viewport = SubViewport.new()
        _login_viewport.name = "LoginFeed"
        _login_viewport.size = LOGIN_FEED_SIZE
        _login_viewport.disable_3d = true
        _login_viewport.gui_disable_input = true
        add_child(_login_viewport)
    if screen.get_parent() != _login_viewport:
        _login_viewport.add_child(screen)
    screen.size = Vector2(LOGIN_FEED_SIZE)
    _login_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    laptop_material.albedo_texture = _login_viewport.get_texture()


func end_login() -> void:
    if _login_viewport != null:
        _login_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
    laptop_material.albedo_texture = _laptop_feed


## D-084 · Candle with its own looping "idle" flame animation and a small warm flickering light.
## The model is scaled to CANDLE_HEIGHT and its real base rests on the desk top. Without the
## local file the desk simply has no candle.
## D-085 · A second, smaller candle stands just in front of it and to its left, its flame out of
## phase with the first. The single light serves both.
func _candle() -> void:
    candle_node = _place_candle("Candle", CANDLE_SPOT, CANDLE_HEIGHT, 0.6, 0.0)
    if candle_node == null:
        return
    small_candle_node = _place_candle("SmallCandle", SMALL_CANDLE_SPOT, SMALL_CANDLE_HEIGHT, -0.9, 0.45)
    if small_candle_node != null:
        wax_puddle = _wax_puddle(small_candle_node)
    var light := OmniLight3D.new()
    light.name = "CandleLight"
    light.position = Vector3(CANDLE_SPOT.x, DESK_TOP + CANDLE_HEIGHT * 1.05, CANDLE_SPOT.y)
    light.light_color = Color("ffb35c")
    light.light_energy = CANDLE_LIGHT_ENERGY
    light.omni_range = 1.3
    light.omni_attenuation = 1.6
    add_child(light)
    candle_light = light


## D-086 · Flat irregular blob of melted wax around the base of `candle`, slightly off-centre, a low
## dome that thins to the desk at its lobed rim. Uses the candle's own albedo texture, opaque.
func _wax_puddle(candle: Node3D) -> MeshInstance3D:
    var base := skinned_bounds(candle)
    var center := Vector3(base.get_center().x + WAX_PUDDLE_SHIFT.x, DESK_TOP, base.get_center().z + WAX_PUDDLE_SHIFT.y)
    var segments := 28
    var rings := [0.0, 0.45, 0.8, 1.0]  # fraction of the radius
    var heights := [1.0, 0.92, 0.6, 0.0]  # fraction of the height
    var tool := SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    var grid: Array = []
    for ring in rings.size():
        var row: Array[Vector3] = []
        for i in segments:
            var angle := TAU * i / segments
            var lobes := 1.0 + 0.16 * sin(3.0 * angle + 0.7) + 0.09 * sin(5.0 * angle + 2.1) + 0.05 * sin(8.0 * angle)
            var radius: float = WAX_PUDDLE_RADIUS * float(rings[ring]) * lobes
            row.append(Vector3(cos(angle) * radius, WAX_PUDDLE_HEIGHT * float(heights[ring]) + 0.0008, sin(angle) * radius))
        grid.append(row)
    var reach := WAX_PUDDLE_RADIUS * 1.3
    for ring in rings.size() - 1:
        for i in segments:
            var j := (i + 1) % segments
            var quad: Array[Vector3] = [grid[ring][i], grid[ring + 1][i], grid[ring + 1][j], grid[ring][j]]
            for corner in [0, 1, 2, 0, 2, 3]:  # Godot front faces wind clockwise: these face up
                var point: Vector3 = quad[corner]
                tool.set_uv(WAX_UV_CENTER + Vector2(point.x, point.z) / reach * WAX_UV_RADIUS)
                tool.add_vertex(point)
    tool.generate_normals()
    var puddle := MeshInstance3D.new()
    puddle.name = "WaxPuddle"
    puddle.mesh = tool.commit()
    puddle.position = center
    var material := StandardMaterial3D.new()
    for mesh: MeshInstance3D in candle.find_children("*", "MeshInstance3D", true, false):
        # The imported material, not the active one: PsxLook may already have swapped that for a shader.
        var source := mesh.mesh.surface_get_material(0) as BaseMaterial3D
        if source != null:
            material.albedo_texture = source.albedo_texture
    material.albedo_color = Color(0.85, 0.85, 0.85)  # the candle light sits close above: keep it from blowing out
    material.roughness = 0.55
    material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    puddle.material_override = material
    puddle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(puddle)
    return puddle


## One candle `height` m tall (flame included), its real base centred on `spot` (x, z) of the desk top.
func _place_candle(label: String, spot: Vector2, height: float, yaw: float, phase: float) -> Node3D:
    var candle := _instance(LOCAL_CANDLE, label)
    if candle == null:
        return null
    var native := skinned_bounds(candle)
    candle.scale = Vector3.ONE * (height / maxf(native.size.y, 0.001))
    candle.rotation.y = yaw
    var bounds := skinned_bounds(candle)
    candle.position = Vector3(spot.x - bounds.get_center().x, DESK_TOP - bounds.position.y, spot.y - bounds.get_center().z)
    for player: AnimationPlayer in candle.find_children("*", "AnimationPlayer", true, false):
        if player.has_animation("idle"):
            player.get_animation("idle").loop_mode = Animation.LOOP_LINEAR
            player.play("idle")
            player.seek(phase * player.get_animation("idle").length, true)
    return candle


func _retro_pc(at: Vector3, yaw: float, size: float, label: String, sheet: String) -> bool:
    var computer := _instance(LOCAL_PC, label)
    if computer == null:
        return false
    computer.position = at
    computer.rotation.y = yaw
    computer.scale = Vector3.ONE * size
    _harmonize(computer, Color.WHITE, BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS)
    if not _attach_loop(computer, sheet, "RetroPCScreen"):
        _attach_feed(computer, label, DiagnosticDisplay.Feed.DESKTOP if label == "Central" else DiagnosticDisplay.Feed.CRANIUM,
                "RetroPCScreen")
    return true


## Model with its own screen material (A-001 CRTs): the GIF replaces that material only.
func _gltf_screen(label: String, path: String, screen_material: String, at: Vector3, dimensions: Vector3, yaw: float,
        tint: Color, sheet: String) -> bool:
    if ScreenLoop.create(sheet) == null:
        return false
    var monitor := _instance(path, label)
    if monitor == null:
        return false
    monitor.position = at
    monitor.scale = dimensions
    monitor.rotation.y = yaw
    _harmonize(monitor, tint)
    return _attach_loop(monitor, sheet, screen_material)


## Single-material office model: the GIF goes on a quad over its measured screen rectangle.
func _overlay_screen(label: String, path: String, screen: Dictionary, at: Vector3, size: float, yaw: float, sheet: String,
        tilt := Vector3.ZERO, phase := 0.0) -> bool:
    var loop := ScreenLoop.create(sheet, phase)
    if loop == null:
        return false
    var node := _instance(path, label)
    if node == null:
        return false
    node.position = at
    node.scale = Vector3.ONE * size
    node.rotation = Vector3(tilt.x, yaw, tilt.z)
    _harmonize(node, Color("d8d4c4"), BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS)
    _overlay(node, screen, loop.material)
    loops.append(loop)
    return true


func _prop(path: String, at: Vector3, size: float, yaw: float) -> void:
    var node := _instance(path, "Prop")
    if node == null:
        return
    node.position = at
    node.scale = Vector3.ONE * size
    node.rotation.y = yaw
    _harmonize(node, Color("c9c4b2"), BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS)


func _overlay(parent: Node3D, screen: Dictionary, material: Material) -> void:
    var quad := MeshInstance3D.new()
    quad.name = "ScreenOverlay"
    var mesh := QuadMesh.new()
    mesh.size = screen.size
    quad.mesh = mesh
    quad.material_override = material
    var tilt := deg_to_rad(float(screen.tilt_deg))
    var normal := Vector3(0, -sin(tilt), cos(tilt))
    quad.position = screen.center + normal * 0.006 / maxf(parent.scale.x, 0.001)
    quad.rotation.x = tilt
    quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(quad)


func _attach_loop(monitor: Node3D, sheet: String, screen_material: String) -> bool:
    if sheet == "":
        return false
    var loop := ScreenLoop.create(sheet, loops.size() * 0.37)
    if loop == null:
        return false
    _replace_screen(monitor, screen_material, loop.material)
    loops.append(loop)
    return true


func _screen_material(texture: Texture2D) -> StandardMaterial3D:
    var surface := StandardMaterial3D.new()
    surface.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    surface.albedo_texture = texture
    surface.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
    return surface


func _feed_viewport(label: String, feed: DiagnosticDisplay.Feed, size: Vector2i = SCREEN_SIZE) -> SubViewport:
    var viewport := SubViewport.new()
    viewport.name = label + "Feed"
    viewport.size = size
    viewport.disable_3d = true
    viewport.gui_disable_input = true
    viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
    add_child(viewport)
    if size.x > SCREEN_SIZE.x:
        var back := ColorRect.new()
        back.color = Color("070812")
        back.size = Vector2(size)
        back.mouse_filter = Control.MOUSE_FILTER_IGNORE
        viewport.add_child(back)
    var display := DiagnosticDisplay.new()
    display.feed = feed
    display.position = Vector2((size.x - SCREEN_SIZE.x) * 0.5, 0)
    viewport.add_child(display)
    displays.append(display)
    viewports.append(viewport)
    return viewport


func _replace_screen(monitor: Node3D, screen_material: String, surface: Material) -> void:
    # The imported curved glass already has full-frame UVs. Replace only its material, never the case.
    for mesh in monitor.find_children("*", "MeshInstance3D", true, false):
        for i in range(mesh.mesh.get_surface_count()):
            var original: Material = mesh.mesh.surface_get_material(i)
            if original != null and original.resource_name == screen_material:
                mesh.set_surface_override_material(i, surface)


func _attach_feed(monitor: Node3D, label: String, feed: DiagnosticDisplay.Feed, screen_material: String) -> void:
    var viewport := _feed_viewport(label, feed)
    _replace_screen(monitor, screen_material, _screen_material(viewport.get_texture()))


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

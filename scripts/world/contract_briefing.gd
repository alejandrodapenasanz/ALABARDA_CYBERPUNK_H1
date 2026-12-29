class_name ContractBriefing
extends Node3D
## D-087 · Part 2 · Intro of the Yakuza contract: a fixed-camera scene in a dark office. A closed room
## underground, far from every other space, lit by a single pendant lamp over the desk (one SpotLight3D,
## no ambient fill: the camera carries its own black environment). The client sits behind the desk; the
## narrow cone lights the hands and the lower torso while the head stays above it, in the dark: the body
## is seen, the face never is. The figure is own work from primitives (the NPC pack is UNVERIFIED).
## D-088 · Furniture from the OFFICE pack (A-006, CC0) through OfficeProps: worn desk, leather chair,
## phone, papers and glass on the desk, carpet, bookcase, filing cabinet, armchair and wall clock in the
## half-dark around it. Primitives remain only where the pack has nothing (room shell, lamp, ashtray).
##
## Text goes in a BriefingDialog at the bottom, beside the client's codec portrait (D-100): letter by letter, F/click/Enter completes or advances,
## SPACE skips the whole intro. It plays on every attempt (also after a death) and can always be skipped
## (creator, D-087). Esc still opens the pause menu, which freezes this scene like everything else.
## `finished(skipped)` fires once, after the closing fade to black.

signal finished(skipped: bool)

## Far below and away from the arena, safehouse and contract floors.
const ORIGIN := Vector3(0, -80, 420)
const ROOM_HALF_WIDTH := 3.5
const ROOM_FRONT := 3.4
const ROOM_BACK := -4.0
const ROOM_HEIGHT := 3.4
## desk2_weathered scaled to 0.86 (0.89 m → 0.765 m high, 1.90 × 0.94 m top).
const DESK_MODEL := "desk2_weathered"
const DESK_SCALE := 0.86
const DESK_TOP := 0.765
## The single light: lamp position (local) and cone half-angle. The figure's head sits outside the cone.
const LAMP := Vector3(0, 1.95, -0.05)
const LAMP_ANGLE_DEG := 40.0
## Yaw that turns office_chair_fancy's seat towards the desk (+Z): the model faces -Z.
const CHAIR_YAW := PI
const CAMERA_AT := Vector3(0, 1.38, 2.55)
const CAMERA_LOOK := Vector3(0, 1.02, -0.45)
const HEAD := Vector3(0, 1.5, -0.66)
## Player-visible text (D-078: English). D-100 · YUBITSUME story approved by the creator: four
## lieutenants are the fingers of Kuroda's hand; each level cuts one, the tower is the hand itself.
const LINES: Array[String] = [
    "Sit. You were recommended, and I do not like recommendations.",
    "Kuroda took the clan last month. He hides behind his men like a fist hides a coin.",
    "Four lieutenants. Four fingers. Cut them, one by one.",
    "Start at the bathhouse in the harbour district. His shadows train there.",
    "When the hand is open, go to the tower and take what is inside.",
]
const SPEAKER := "THE CLIENT"
## D-107 · Lines of this call (the client calls before every level); empty = the level-1 intro (LINES).
var lines: Array[String] = []

var camera: Camera3D
var lamp: SpotLight3D
var dialog: BriefingDialog
var figure: Node3D
var desk: Node3D
var chair: Node3D
var head: MeshInstance3D
var active := false
var _torso: Node3D
var _tapping_hand: Node3D
var _time := 0.0
var _done := false


func _ready() -> void:
    name = "ContractBriefing"
    position = ORIGIN
    _build_room()
    _build_desk()
    _build_furniture()
    _build_lamp()
    _build_figure()
    camera = Camera3D.new()
    camera.name = "BriefingCamera"
    camera.fov = 58.0
    camera.near = 0.05
    camera.environment = _environment()
    camera.position = CAMERA_AT
    add_child(camera)
    camera.look_at(to_global(CAMERA_LOOK))  # look_at takes a global point; the room is far from the origin
    var layer := CanvasLayer.new()
    layer.name = "BriefingLayer"
    add_child(layer)
    dialog = BriefingDialog.new()
    dialog.speaker = SPEAKER
    dialog.lines = lines if not lines.is_empty() else LINES
    layer.add_child(dialog)
    dialog.completed.connect(func(): _end(false))
    dialog.skip_requested.connect(func(): _end(true))


## Shows the scene: its camera becomes current and the text starts after the opening fade.
func begin() -> void:
    active = true
    _done = false
    camera.make_current()
    dialog.open()


func _process(delta: float) -> void:
    _time += delta
    if _torso != null:
        # Slow breathing and a hand that taps the desk now and then: the only movement in the room.
        _torso.position.y = 1.02 + 0.006 * sin(_time * 1.6)
        _torso.scale = Vector3(1.0 + 0.012 * sin(_time * 1.6), 1.0, 1.0 + 0.012 * sin(_time * 1.6))
    if _tapping_hand != null:
        var tap := maxf(0.0, sin(_time * 5.0)) if fmod(_time, 6.0) < 1.3 else 0.0
        _tapping_hand.position.y = DESK_TOP + 0.03 + 0.025 * tap


func _end(skipped: bool) -> void:
    if _done:
        return
    _done = true
    await dialog.fade_out()
    active = false
    finished.emit(skipped)


## True when `point` (local) is inside the lamp cone: used to keep the face out of the light.
func lit_by_lamp(point: Vector3) -> bool:
    var to := point - LAMP
    return to.length() <= lamp.spot_range and rad_to_deg(Vector3.DOWN.angle_to(to)) < lamp.spot_angle


func _environment() -> Environment:
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color.BLACK
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.085, 0.09, 0.1)  # barely enough to read the room's edges and the silhouette
    env.ambient_light_energy = 1.0
    env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    return env


# --- Room ----------------------------------------------------------------------------------------

func _build_room() -> void:
    var plaster := _material(Color("6f6a5c"), 0.95)
    var lower := _material(Color("3b3a33"), 0.9)
    var ceiling := _material(Color("2a2a27"), 0.95)
    var tile_a := _material(Color("5a4a36"), 0.7)
    var tile_b := _material(Color("2e2620"), 0.7)
    var steel := _material(Color("8d918f"), 0.45, 0.6)
    var width := ROOM_HALF_WIDTH * 2.0
    var depth := ROOM_FRONT - ROOM_BACK
    var tile := 0.7
    var columns := int(ceil(width / tile))
    var rows := int(ceil(depth / tile))
    for column in columns:
        for row in rows:
            var center := Vector3(-ROOM_HALF_WIDTH + (column + 0.5) * tile, -0.05, ROOM_BACK + (row + 0.5) * tile)
            _box(center, Vector3(tile, 0.1, tile), tile_a if (column + row) % 2 == 0 else tile_b)
    var mid_z := (ROOM_FRONT + ROOM_BACK) * 0.5
    _box(Vector3(0, ROOM_HEIGHT + 0.05, mid_z), Vector3(width, 0.1, depth), ceiling)
    # Walls: plaster above a darker dado band, like an old municipal building.
    for side in [-1.0, 1.0]:
        _box(Vector3(side * (ROOM_HALF_WIDTH + 0.05), ROOM_HEIGHT * 0.5, mid_z), Vector3(0.1, ROOM_HEIGHT, depth), plaster)
        _box(Vector3(side * (ROOM_HALF_WIDTH - 0.01), 0.55, mid_z), Vector3(0.04, 1.1, depth), lower)
    _box(Vector3(0, ROOM_HEIGHT * 0.5, ROOM_BACK - 0.05), Vector3(width, ROOM_HEIGHT, 0.1), plaster)
    _box(Vector3(0, 0.55, ROOM_BACK + 0.01), Vector3(width, 1.1, 0.04), lower)
    _box(Vector3(0, ROOM_HEIGHT * 0.5, ROOM_FRONT + 0.05), Vector3(width, ROOM_HEIGHT, 0.1), plaster)
    # Closed lift doors in the back wall, behind the client.
    _box(Vector3(0, 1.15, ROOM_BACK + 0.04), Vector3(1.5, 2.3, 0.06), _material(Color("23272a"), 0.6, 0.4))
    for x in [-0.36, 0.36]:
        _box(Vector3(x, 1.08, ROOM_BACK + 0.08), Vector3(0.7, 2.1, 0.04), steel)


## The client's desk (drawers on his side, facing away from the camera) and what lies on it.
func _build_desk() -> void:
    desk = OfficeProps.spawn(self, DESK_MODEL, Vector3.ZERO, PI, DESK_SCALE)
    if desk == null:  # pack missing: plain wooden top so the scene still reads
        _box(Vector3(0, DESK_TOP - 0.025, 0), Vector3(1.6, 0.05, 0.85), _material(Color("4b3a2c"), 0.75))
    OfficeProps.spawn(self, "paper_stack", Vector3(0.45, DESK_TOP, 0.12), 0.25)
    OfficeProps.spawn(self, "pen", Vector3(0.66, DESK_TOP, 0.18), 1.2)
    OfficeProps.spawn(self, "desk_phone_with_cable", Vector3(-0.68, DESK_TOP, -0.05), 0.35)
    OfficeProps.spawn(self, "glass", Vector3(-0.36, DESK_TOP, 0.2))
    var ashtray := _cylinder(Vector3(-0.5, DESK_TOP + 0.015, 0.24), 0.06, 0.03, _material(Color("3a3d3f"), 0.4, 0.5))
    ashtray.name = "Ashtray"


## Furniture in the half-dark: only the ambient fill reaches it, enough to read shapes, never detail.
func _build_furniture() -> void:
    OfficeProps.spawn(self, "floor_3x3", Vector3(0, 0.004, -0.5), 0.0, 1.25)
    OfficeProps.spawn(self, "book_case_with_back", Vector3(-2.3, 0, ROOM_BACK + 0.27))
    OfficeProps.spawn(self, "file_cabinet_largest", Vector3(2.4, 0, ROOM_BACK + 0.37))
    OfficeProps.spawn(self, "books", Vector3(2.55, 1.41, ROOM_BACK + 0.37), 0.1)
    OfficeProps.spawn(self, "file_cabinet_small", Vector3(3.2, 0, -1.6), -PI * 0.5)
    OfficeProps.spawn(self, "armchair_red", Vector3(-2.65, 0, 0.9), PI * 0.5 + 0.25)
    var clock := OfficeProps.spawn(self, "wall_clock", Vector3(1.15, 2.4, ROOM_BACK + 0.02))
    if clock != null:
        clock.name = "WallClock"


func _build_lamp() -> void:
    var cord := _cylinder(Vector3(LAMP.x, (ROOM_HEIGHT + LAMP.y + 0.1) * 0.5, LAMP.z), 0.006, ROOM_HEIGHT - LAMP.y - 0.1,
            _material(Color("111111"), 0.8))
    cord.name = "LampCord"
    var shade := MeshInstance3D.new()
    shade.name = "LampShade"
    var cone := CylinderMesh.new()
    cone.top_radius = 0.05
    cone.bottom_radius = 0.24
    cone.height = 0.2
    cone.radial_segments = 16
    shade.mesh = cone
    var shade_material := _material(Color("1d2b24"), 0.5, 0.4)
    shade_material.cull_mode = BaseMaterial3D.CULL_DISABLED
    shade.material_override = shade_material
    shade.position = LAMP + Vector3(0, 0.1, 0)
    add_child(shade)
    var bulb := MeshInstance3D.new()
    bulb.name = "Bulb"
    var sphere := SphereMesh.new()
    sphere.radius = 0.045
    sphere.height = 0.09
    bulb.mesh = sphere
    var glow := StandardMaterial3D.new()
    glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    glow.albedo_color = Color("fff1d2")
    bulb.material_override = glow
    bulb.position = LAMP + Vector3(0, 0.02, 0)
    bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(bulb)
    lamp = SpotLight3D.new()
    lamp.name = "Lamp"
    lamp.position = LAMP
    lamp.rotation = Vector3(-PI * 0.5, 0, 0)  # straight down
    lamp.light_color = Color("ffd7a1")
    lamp.light_energy = 6.0
    lamp.spot_range = 3.2
    lamp.spot_angle = LAMP_ANGLE_DEG
    lamp.spot_angle_attenuation = 0.6
    lamp.spot_attenuation = 0.9
    lamp.shadow_enabled = true
    add_child(lamp)


## The client, seated behind the desk and leaning slightly forward on the forearms.
func _build_figure() -> void:
    var suit := _material(Color("15161a"), 0.8)
    var shirt := _material(Color("b9b5aa"), 0.8)
    var skin := _material(Color("8c6a55"), 0.7)
    figure = Node3D.new()
    figure.name = "Client"
    add_child(figure)
    chair = OfficeProps.spawn(figure, "office_chair_fancy", Vector3(0, 0, -0.9), CHAIR_YAW)
    if chair == null:
        var leather := _material(Color("1f1a17"), 0.8)
        _box(Vector3(0, 0.46, -0.78), Vector3(0.5, 0.06, 0.48), leather, figure)
        _box(Vector3(0, 0.98, -1.0), Vector3(0.52, 1.0, 0.07), leather, figure)
    _torso = Node3D.new()
    _torso.name = "Torso"
    _torso.position = Vector3(0, 1.02, -0.72)
    _torso.rotation.x = deg_to_rad(-12.0)  # leaning towards the desk
    figure.add_child(_torso)
    _box(Vector3(0, 0, 0), Vector3(0.46, 0.62, 0.25), suit, _torso)
    _box(Vector3(0, 0.12, 0.128), Vector3(0.12, 0.36, 0.01), shirt, _torso)  # shirt opening
    _box(Vector3(0, 0.08, 0.134), Vector3(0.035, 0.3, 0.006), _material(Color("2b0d10"), 0.7), _torso)  # tie
    _box(Vector3(0, 0.36, 0.0), Vector3(0.12, 0.1, 0.12), skin, _torso)  # neck
    head = MeshInstance3D.new()
    head.name = "Head"
    var skull := SphereMesh.new()
    skull.radius = 0.11
    skull.height = 0.25
    head.mesh = skull
    head.material_override = skin
    figure.add_child(head)
    head.position = HEAD
    _box(Vector3(0, 0.07, -0.01), Vector3(0.21, 0.08, 0.2), _material(Color("0d0d0e"), 0.9), head)  # hair
    for side in [-1.0, 1.0]:
        # Upper arm down from the shoulder, forearm resting on the desk towards the player.
        _box(Vector3(side * 0.29, 1.06, -0.66), Vector3(0.13, 0.42, 0.14), suit, figure)
        _box(Vector3(side * 0.24, DESK_TOP + 0.06, -0.42), Vector3(0.12, 0.11, 0.42), suit, figure)
        var hand := Node3D.new()
        hand.name = "HandLeft" if side < 0 else "HandRight"
        hand.position = Vector3(side * 0.2, DESK_TOP + 0.03, -0.17)
        figure.add_child(hand)
        _box(Vector3.ZERO, Vector3(0.09, 0.05, 0.12), skin, hand)
        _box(Vector3(0, 0.0, -0.075), Vector3(0.1, 0.07, 0.04), shirt, hand)  # cuff
        if side > 0:
            _tapping_hand = hand


# --- Helpers -------------------------------------------------------------------------------------

func _material(color: Color, roughness: float, metallic := 0.0) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    material.metallic = metallic
    return material


func _box(at: Vector3, size: Vector3, material: Material, parent: Node = self) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    instance.mesh = box
    instance.material_override = material
    instance.position = at
    parent.add_child(instance)
    return instance


func _cylinder(at: Vector3, radius: float, height: float, material: Material) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    var tube := CylinderMesh.new()
    tube.top_radius = radius
    tube.bottom_radius = radius
    tube.height = height
    tube.radial_segments = 12
    instance.mesh = tube
    instance.material_override = material
    instance.position = at
    add_child(instance)
    return instance

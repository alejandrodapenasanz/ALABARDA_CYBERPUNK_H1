class_name Hideout
extends Node3D
## B5 · H16 · Explorable safehouse of the mercenary, west of the training arena and reached through a
## door in the arena's west wall (world x = -20, z -10..-6). Same scene, same PlayerController and HUD as
## the arena (no parallel runtime): F5 starts in the arena; walk west through the door marked GUARIDA.
## Room: world x -36..-20.5, z -17..1 (local x -8..7.5, z -9..9 around ORIGIN), 3.6 m ceiling, out of the
## range of the arena turret (no line-of-sight check there, so the safehouse is > 22 m away from it).
## Interactable points (F, D-027; E stays healing):
##   PC on the north desk (terminal: firmware, weapons, upgrades, contracts) · arsenal wall (south) ·
##   showcase (north-west) · workbench (west) · delivery area by the door.
## H17 · DeliveryBay (child) runs the physical deliveries: doorbell, packages at the door, carrying,
## workbench assembly and USB install. The H16 provisional USB station on the bench is gone.
## Composition: lived-in industrial apartment (ART_BIBLE): H04 kit props (A-013), CRT and desk samples
## (A-001/A-006), one barrel and one vent of A-004, HomeVideo signs (A-003, D-020 reference). Greybox
## walls/primitives are original. Experimental samples, not final art. Not part of the AI navigation.

signal notice(text: String, seconds: float)

const ORIGIN := Vector3(-28, 0, -8)
## Arena west wall door (world z range) and where a restart issued from the safehouse respawns the player.
const DOOR_MIN_Z := -10.0
const DOOR_MAX_Z := -6.0
const ENTRY_SPAWN := Vector3(-22.5, 1.0, -8.0)
const ENTRY_YAW := PI * 0.5  # facing west, into the room
const CEILING_Y := 3.6
const PROFILE_PATH := "res://resources/art_kit/lookdev.tres"
const INDUSTRIAL_PATH := "res://resources/art_samples/industrial/Models/IndustrialHorror_PS_like.fbx"
const PANEL_PATH := "res://resources/art_kit/wall_panel.glb"
const CABINET_PATH := "res://resources/art_kit/service_cabinet.glb"
const CASE_PATH := "res://resources/art_kit/transit_case.glb"
const HOME_VIDEO := preload("res://resources/art_samples/font/HomeVideo-Regular.ttf")
## Arsenal wall layout: two rows of four hooks (catalog order), local positions. D-051 adds the Uzi
## as seventh weapon; the eighth hook stays free.
## D-106 · three rows of four (eleven weapons since the creator's new guns; one hook left free).
const WALL_SLOTS: Array[Vector3] = [Vector3(-6.0, 2.2, 8.55), Vector3(-4.4, 2.2, 8.55), Vector3(-2.8, 2.2, 8.55),
        Vector3(-1.2, 2.2, 8.55), Vector3(-6.0, 1.5, 8.55), Vector3(-4.4, 1.5, 8.55), Vector3(-2.8, 1.5, 8.55),
        Vector3(-1.2, 1.5, 8.55), Vector3(-6.0, 0.8, 8.55), Vector3(-4.4, 0.8, 8.55), Vector3(-2.8, 0.8, 8.55),
        Vector3(-1.2, 0.8, 8.55)]
const WALL_STATUS := {"owned": "OWNED", "pending_delivery": "PENDING ASSEMBLY", "": "NOT BOUGHT"}
## H18 · Showcase data (read-only: trophies/flags are written by future rewards, never here).
const TROPHIES_PATH := "res://resources/progress/trophies.tres"

var game_state: GameState
## Shared HUD terminal of the game (set by main after the HUD exists).
var terminal: ShopTerminal
## D-072 · F on the laptop, only from the front, plays the camera close-up and login animation before
## the shop panel. Tests that only exercise the shop turn it off: the panel then opens at once, as before.
var pc_intro_enabled := true
var pc_access: PcAccessSequence
## D-072 · True while the camera is on the laptop close-up (main hides the HUD except the shop panel).
signal pc_view_changed(active: bool)
const PC_PROMPT := "F  ·  PC: shop, firmware and contracts"
const PC_FRONT_DEG := 40.0
## H18 · Arsenal panel of the HUD (set by main): loadout, ultimate, installed firmware.
var arsenal: ArsenalPanel
var trophy_catalog: TrophyCatalog
var showcase_labels: Dictionary = {}
var trophy_lamps: Dictionary = {}
## Player of this attempt (set by main before adding the safehouse to the tree).
var player: PlayerController
var bay: DeliveryBay
var pc: HideoutStation
var workstation: HideoutWorkstation
var arsenal_wall: HideoutStation
var showcase: HideoutStation
var bench: HideoutStation
var exit_sign: Label3D
var wall_labels: Dictionary = {}
var profile: Resource
var _materials: Dictionary = {}


func _ready() -> void:
    position = ORIGIN
    profile = load(PROFILE_PATH)
    trophy_catalog = load(TROPHIES_PATH)
    _build_room()
    _build_pc()
    _build_arsenal_wall()
    _build_showcase()
    _build_bench()
    _build_decor()
    _build_lights()
    bay = DeliveryBay.new()
    bay.name = "DeliveryBay"
    bay.game_state = game_state
    bay.player = player
    add_child(bay)
    bay.notice.connect(func(text: String, seconds: float): notice.emit(text, seconds))
    bay.item_ready.connect(func(_key: String, _kind: String, _item: String): refresh_wall())
    bench.action = bay.use_bench
    bench.accepts = bay.bench_accepts
    bench.prompt_provider = bay.bench_prompt
    refresh_wall()
    refresh_showcase()


## World position of a local point of the room.
func to_world(local: Vector3) -> Vector3:
    return ORIGIN + local


func contains(world_pos: Vector3) -> bool:
    var local := world_pos - ORIGIN
    return local.x > -8.0 and local.x < 7.6 and local.z > -9.0 and local.z < 9.0 and local.y < CEILING_Y


# --- Interactions ---------------------------------------------------------------------------------

## D-072 · The laptop is used only from the front: within PC_FRONT_DEG of the desk's forward axis.
func pc_from_front(at: Vector3) -> bool:
    var local := workstation.to_local(at)
    return local.z > 0.3 and rad_to_deg(atan2(absf(local.x), local.z)) <= PC_FRONT_DEG


func _pc_prompt() -> String:
    if pc_access != null and pc_access.busy():
        return PC_PROMPT
    var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
    if camera != null and not pc_from_front(camera.global_position):
        return "PC  ·  stand in front of the laptop to use it"
    return PC_PROMPT


func _open_pc(actor: Node) -> bool:
    if terminal == null:
        return false
    if pc_intro_enabled and workstation.has_laptop_screen():
        var body := actor as Node3D
        if body == null or not pc_from_front(body.global_position):
            notice.emit("PC: stand in front of the laptop", 2.0)
            return false
        return pc_access.start(actor)
    if not terminal.closed.is_connected(_pc_closed):
        terminal.closed.connect(_pc_closed)
    var success := terminal.open(ShopTerminal.SHOP)
    workstation.set_session_active(terminal.is_open())
    return success


func _pc_closed(_effects_changed: bool) -> void:
    workstation.set_session_active(false)


func _use_arsenal(_actor: Node) -> bool:
    if arsenal == null:
        notice.emit("ARSENAL: %s" % _wall_summary(), 3.0)
        return false
    return arsenal.open(ArsenalPanel.ARSENAL)


func _use_showcase(_actor: Node) -> bool:
    refresh_showcase()
    notice.emit("DISPLAY CASE · " + " · ".join(showcase_lines()), 4.0)
    return true


## One line per plate: trophy (persistent, SaveData.trophies) and the future reward lock it carries.
func showcase_lines() -> PackedStringArray:
    var lines := PackedStringArray()
    if trophy_catalog == null:
        return lines
    for item in trophy_catalog.trophies:
        var owned := game_state != null and game_state.has_trophy(item.id)
        lines.append("%s: %s" % [item.display_name, "OBTAINED" if owned else "LOCKED · " + item.locked_hint])
        if item.unlock_flag != "":
            var unlocked := game_state != null and bool(game_state.data.flags.get(item.unlock_flag, false))
            lines.append("%s: %s" % [item.unlock_name, "UNLOCK RECORDED" if unlocked
                    else "LOCKED (requires %s)" % item.display_name])
    return lines


## Lights the trophies that are saved and updates every plate.
func refresh_showcase() -> void:
    if trophy_catalog == null:
        return
    for item in trophy_catalog.trophies:
        var owned := game_state != null and game_state.has_trophy(item.id)
        if showcase_labels.has(item.id):
            showcase_labels[item.id].text = "%s\n%s" % [item.display_name, "OBTAINED" if owned else "LOCKED"]
            showcase_labels[item.id].modulate = Color("ffc23d") if owned else Color("8a96a3")
        if trophy_lamps.has(item.id):
            trophy_lamps[item.id].visible = owned


func _wall_summary() -> String:
    var parts := PackedStringArray()
    for id in WeaponSlots.CATALOG_ORDER:
        parts.append("%s %s" % [WeaponSlots.data_for(id).display_name, WALL_STATUS.get(_weapon_state(id), "")])
    return " · ".join(parts)


func _weapon_state(id: StringName) -> String:
    return game_state.weapon_state(String(id)) if game_state != null else ""


## Updates the status plates of the arsenal wall (after purchases/deliveries).
func refresh_wall() -> void:
    for id in wall_labels:
        var label: Label3D = wall_labels[id]
        var state := _weapon_state(id)
        label.text = "%s\n%s" % [WeaponSlots.data_for(id).display_name, WALL_STATUS.get(state, state)]
        label.modulate = Color("9fe8b0") if state == SaveData.OWNED else (Color("efde99") if state != "" else Color("8a96a3"))


# --- Construction ---------------------------------------------------------------------------------

func _build_room() -> void:
    var floor_mat := _mat("floor", profile.floor_color, 0.0, 0.95)
    var wall_mat := _mat("wall", profile.wall_color, 0.2, 0.85)
    var dark := _mat("dark", profile.dark_color, 0.2, 0.9)
    var metal := _mat("metal", profile.metal_color, 0.3, 0.8)
    solid(Vector3(0, -0.5, 0), Vector3(16, 1, 18), floor_mat)  # reaches the arena floor under the door
    solid(Vector3(-0.25, CEILING_Y + 0.1, 0), Vector3(15.5, 0.2, 18), dark)
    solid(Vector3(-8.5, CEILING_Y * 0.5, 0), Vector3(1, CEILING_Y, 18), wall_mat)  # west
    solid(Vector3(-0.25, CEILING_Y * 0.5, -9.5), Vector3(16.5, CEILING_Y, 1), wall_mat)  # north
    solid(Vector3(-0.25, CEILING_Y * 0.5, 9.5), Vector3(16.5, CEILING_Y, 1), wall_mat)  # south
    # The east side is the arena west wall, split by the door (main.gd builds the wall and its lintel).
    # floor seams and skirting: detail on the edges, clear walking path in the middle
    for x in [-6.0, -3.0, 0.0, 3.0, 6.0]:
        visual(Vector3(x, 0.004, 0), Vector3(0.025, 0.008, 17.6), dark)
    for z in [-6.0, -3.0, 0.0, 3.0, 6.0]:
        visual(Vector3(-0.25, 0.004, z), Vector3(15.2, 0.008, 0.025), dark)
    for spec in [[Vector3(-7.95, 0.08, 0), Vector3(0.1, 0.16, 17.6)], [Vector3(-0.25, 0.08, -8.95), Vector3(15.2, 0.16, 0.1)],
            [Vector3(-0.25, 0.08, 8.95), Vector3(15.2, 0.16, 0.1)]]:
        visual(spec[0], spec[1], metal)
    _sign("ExitSign", "EXIT →\nTRAINING", Vector3(7.45, 2.3, 2.9), Vector2(1.5, 0.6), -PI * 0.5)
    _sign("DeliverySign", "DELIVERIES\nDOOR", Vector3(7.45, 2.3, -2.9), Vector2(1.5, 0.6), -PI * 0.5)


func _build_pc() -> void:
    workstation = HideoutWorkstation.new()
    workstation.name = "Workstation"
    workstation.position = Vector3(0, 0, -8.15)
    add_child(workstation)
    solid_invisible(Vector3(0, 0.45, -8.15), Vector3(3.26, 0.9, 1.1))
    # D-069/D-070 · stack of three TVs beside the desk (height measured when the workstation was built).
    if workstation.stack_height > 0.0:
        var stack := Vector3(0, 0, -8.15) + HideoutWorkstation.STACK_BASE
        solid_invisible(stack + Vector3(0, workstation.stack_height * 0.5, 0), Vector3(0.8, workstation.stack_height, 0.8))
    # The central CRT is the only interaction target. Secondary screens are solid decoration.
    for x in [-1.04, 1.04]:
        solid_invisible(Vector3(x, 1.55, -8.28), Vector3(0.82, 1.3, 0.75))
    pc = add_station(Vector3(0, 1.30, -8.0), Vector3(0.94, 0.72, 0.65), PC_PROMPT)
    pc.name = "PC"
    pc.action = _open_pc
    pc.prompt_provider = _pc_prompt
    pc_access = PcAccessSequence.new()
    pc_access.name = "PcAccess"
    pc_access.setup(self)
    add_child(pc_access)
    _sign("PcSign", "PC\nF · USE", Vector3(0, 2.62, -8.93), Vector2(0.95, 0.38), 0.0)


func _build_arsenal_wall() -> void:
    for x in [-5.6, -3.6, -1.6]:
        var panel := _instance(PANEL_PATH, Vector3(x, 0, 8.86))
        if panel != null:
            panel.rotation.y = PI
            _kit(panel)
    var rack := _mat("metal", profile.metal_color, 0.3, 0.8)
    for y in [1.85, 1.15, 0.45]:
        visual(Vector3(-3.6, y, 8.7), Vector3(6.2, 0.06, 0.3), rack)
    for index in range(WeaponSlots.CATALOG_ORDER.size()):
        var id: StringName = WeaponSlots.CATALOG_ORDER[index]
        var data := WeaponSlots.data_for(id)
        var holder := Node3D.new()
        holder.name = "Rack_%s" % id
        holder.position = WALL_SLOTS[index]
        holder.rotation.y = -PI * 0.5
        add_child(holder)
        var preview := Weapon.new()
        preview.data = data
        preview.first_person = false
        holder.add_child(preview)
        preview.process_mode = Node.PROCESS_MODE_DISABLED
        var label := Label3D.new()
        label.font = HOME_VIDEO
        label.font_size = 28
        label.pixel_size = 0.004
        label.position = WALL_SLOTS[index] + Vector3(0, -0.3, -0.12)
        label.rotation.y = PI
        add_child(label)
        wall_labels[id] = label
    arsenal_wall = add_station(Vector3(-3.6, 1.35, 8.35), Vector3(6.4, 2.0, 0.5), "F  ·  ARSENAL: 3 weapons, ultimate and installed firmware")
    arsenal_wall.name = "ArsenalWall"
    arsenal_wall.action = _use_arsenal
    _sign("ArsenalSign", "ARSENAL", Vector3(-3.6, 2.85, 8.9), Vector2(1.6, 0.5), PI)


func _build_showcase() -> void:
    var dark := _mat("dark", profile.dark_color, 0.2, 0.9)
    solid(Vector3(-7.4, 0.45, -5.6), Vector3(0.9, 0.9, 2.6), dark)
    var glass := StandardMaterial3D.new()
    glass.albedo_color = Color(0.6, 0.85, 0.85, 0.18)
    glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    glass.roughness = 0.1
    visual(Vector3(-7.4, 1.5, -5.6), Vector3(0.9, 1.2, 2.6), glass)
    # one pedestal per trophy of the data; a dim silhouette while locked, a lit trophy when saved
    var count: int = trophy_catalog.trophies.size() if trophy_catalog != null else 0
    for index in range(count):
        var item: TrophyItem = trophy_catalog.trophies[index]
        var z := -5.6 + (index - (count - 1) * 0.5) * 1.1
        visual(Vector3(-7.4, 0.98, z), Vector3(0.36, 0.16, 0.36), _mat("metal", profile.metal_color, 0.3, 0.8))
        visual(Vector3(-7.4, 1.25, z), Vector3(0.12, 0.38, 0.12), dark)
        var lamp := visual(Vector3(-7.4, 1.3, z), Vector3(0.16, 0.42, 0.16), _emissive(Color("ffc23d")))
        trophy_lamps[item.id] = lamp
        var label := Label3D.new()
        label.font = HOME_VIDEO
        label.font_size = 24
        label.pixel_size = 0.004
        label.position = Vector3(-6.93, 1.75, z)
        label.rotation.y = PI * 0.5
        add_child(label)
        showcase_labels[item.id] = label
    showcase = add_station(Vector3(-7.0, 1.2, -5.6), Vector3(0.6, 1.6, 2.6), "F  ·  TROPHY DISPLAY CASE")
    showcase.name = "Showcase"
    showcase.action = _use_showcase
    _sign("ShowcaseSign", "TROPHIES", Vector3(-7.94, 2.55, -5.6), Vector2(1.4, 0.45), PI * 0.5)


func _build_bench() -> void:
    var metal := _mat("metal", profile.metal_color, 0.3, 0.8)
    var dark := _mat("dark", profile.dark_color, 0.2, 0.9)
    var warm := _mat("warm", profile.warm_color, 0.1, 0.85)
    solid(Vector3(-7.1, 0.9, 1.0), Vector3(1.3, 0.1, 2.8), metal)
    for z in [-0.3, 2.3]:
        solid(Vector3(-7.1, 0.42, z), Vector3(1.1, 0.84, 0.12), dark)
    visual(Vector3(-7.6, 1.08, 2.15), Vector3(0.22, 0.12, 0.3), dark)  # USB reader
    visual(Vector3(-7.48, 1.13, 2.15), Vector3(0.02, 0.03, 0.12), _emissive(Color("3fd0a0")))
    # D-106 · a USB stick plugged into the reader, the medium of every firmware update.
    var stick := OfficeProps.spawn(self, DeliveryPackage.USB_STICK, Vector3(-7.58, 1.14, 2.15), PI * 0.5,
            DeliveryPackage.USB_STICK_SCALE)
    if stick != null:
        stick.name = "ReaderUsbStick"
    visual(Vector3(-7.55, 1.0, -0.1), Vector3(0.35, 0.1, 0.5), warm)  # tool tray
    visual(Vector3(-7.9, 1.6, 1.0), Vector3(0.05, 1.2, 2.6), metal)  # pegboard
    for z in [0.2, 0.7, 1.3, 1.8]:
        visual(Vector3(-7.85, 1.7, z), Vector3(0.06, 0.32, 0.06), dark)
    bench = add_station(Vector3(-7.0, 1.15, 1.0), Vector3(1.0, 0.4, 2.6), "WORKBENCH")
    bench.name = "Bench"
    _sign("BenchSign", "ASSEMBLY\nBENCH", Vector3(-7.94, 2.55, 1.0), Vector2(1.4, 0.56), PI * 0.5)


func _build_decor() -> void:
    var cabinet := _instance(CABINET_PATH, Vector3(6.6, 0, 8.2))
    if cabinet != null:
        cabinet.rotation.y = PI
        _kit(cabinet)
        solid_invisible(Vector3(6.6, 1.0, 8.2), Vector3(1.1, 2.0, 0.65))
    for index in range(3):
        var case := _instance(CASE_PATH, Vector3(3.4 + index * 0.78, 0, 8.4))
        if case != null:
            _kit(case)
    var top_case := _instance(CASE_PATH, Vector3(3.8, 0.49, 8.4))
    if top_case != null:
        _kit(top_case)
    solid_invisible(Vector3(4.2, 0.5, 8.4), Vector3(2.4, 1.0, 0.6))
    # mattress, crates and a stool: somebody lives here
    var dark := _mat("dark", profile.dark_color, 0.2, 0.9)
    var cloth := _mat("cloth", Color("4a4f45"), 0.0, 1.0)
    solid(Vector3(5.2, 0.18, -7.6), Vector3(2.0, 0.36, 1.1), cloth)
    visual(Vector3(4.5, 0.42, -7.6), Vector3(0.5, 0.12, 0.8), _mat("warm", profile.warm_color, 0.1, 0.85))
    solid(Vector3(2.4, 0.25, -7.9), Vector3(0.5, 0.5, 0.5), dark)
    solid(Vector3(1.0, 0.25, -6.9), Vector3(0.4, 0.5, 0.4), dark)  # stool by the PC
    # one barrel and one vent of the industrial sample (A-004), never the full catalog
    var industrial_scene: PackedScene = load(INDUSTRIAL_PATH)
    if industrial_scene != null:
        var industrial := industrial_scene.instantiate()
        for spec in [["Barrel_1", Vector3(0.9, 0.04, 8.3), false], ["Ventilation_1", Vector3(-2.0, CEILING_Y - 0.5, -8.6), true]]:
            var source := industrial.find_child(spec[0], true, false) as Node3D
            if source != null:
                var sample := source.duplicate() as Node3D
                sample.transform = Transform3D.IDENTITY
                sample.position = spec[1]
                add_child(sample)
                _soften(sample, Color("a6aa94"))
        industrial.free()
    solid_invisible(Vector3(0.9, 0.5, 8.3), Vector3(0.7, 1.0, 0.7))
    # cable runs along the ceiling edge
    for spec in [[Vector3(-0.25, CEILING_Y - 0.15, -8.85), Vector3(15.0, 0.05, 0.05)],
            [Vector3(-7.85, CEILING_Y - 0.2, 0), Vector3(0.05, 0.05, 17.0)]]:
        visual(spec[0], spec[1], dark)


func _build_lights() -> void:
    for spec in [[Vector3(0, 2.6, -6.8), Color("76b8ac"), 1.4], [Vector3(-6.0, 2.7, 1.0), Color("dba979"), 1.6],
            [Vector3(-3.6, 2.9, 6.8), Color("c9b48a"), 1.2], [Vector3(-6.2, 2.6, -5.6), Color("d87660"), 0.9],
            [Vector3(5.5, 2.8, -1.0), Color("9eb3b9"), 1.0]]:
        var light := OmniLight3D.new()
        light.position = spec[0]
        light.light_color = spec[1]
        light.light_energy = spec[2]
        light.omni_range = profile.local_range
        add_child(light)


## Solid block with collision (WORLD). Not in the navigation group: enemies never path in here.
func solid(local: Vector3, size: Vector3, material: Material) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.collision_layer = PhysicsLayers.WORLD
    body.collision_mask = 0
    body.position = local
    var shape := BoxShape3D.new()
    shape.size = size
    var collider := CollisionShape3D.new()
    collider.shape = shape
    body.add_child(collider)
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    mesh.material_override = material
    body.add_child(mesh)
    add_child(body)
    return body


func solid_invisible(local: Vector3, size: Vector3) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.collision_layer = PhysicsLayers.WORLD
    body.collision_mask = 0
    body.position = local
    var shape := BoxShape3D.new()
    shape.size = size
    var collider := CollisionShape3D.new()
    collider.shape = shape
    body.add_child(collider)
    add_child(body)
    return body


func visual(local: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    mesh.material_override = material
    mesh.position = local
    add_child(mesh)
    return mesh


func add_station(local: Vector3, size: Vector3, prompt: String) -> HideoutStation:
    var station := HideoutStation.new()
    station.size = size
    station.prompt_text = prompt
    station.position = local
    add_child(station)
    return station


func _instance(path: String, local: Vector3) -> Node3D:
    var scene: PackedScene = load(path)
    if scene == null:
        return null
    var node := scene.instantiate() as Node3D
    node.position = local
    add_child(node)
    return node


func _mat(key: String, tint: Color, metallic: float, roughness: float) -> StandardMaterial3D:
    if _materials.has(key):
        return _materials[key]
    var result := StandardMaterial3D.new()
    result.albedo_color = tint
    result.metallic = metallic
    result.roughness = roughness
    result.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
    _materials[key] = result
    return result


func _emissive(tint: Color) -> StandardMaterial3D:
    var result := StandardMaterial3D.new()
    result.albedo_color = tint
    result.emission_enabled = true
    result.emission = tint
    result.emission_energy_multiplier = 1.5
    return result


## Instance-level harmonisation of the external samples (same limits as H04): roughness >= 0.78,
## metallic <= 0.3, optional tint. Source files are never modified.
func _soften(root: Node, tint: Color) -> void:
    if root == null:
        return
    var meshes: Array = root.find_children("*", "MeshInstance3D", true, false)
    if root is MeshInstance3D:
        meshes.append(root)
    for mesh in meshes:
        for index in range(mesh.mesh.get_surface_count()):
            var surface := mesh.get_active_material(index) as BaseMaterial3D
            if surface == null:
                continue
            var copy := surface.duplicate() as BaseMaterial3D
            copy.roughness = maxf(copy.roughness, 0.78)
            copy.metallic = minf(copy.metallic, 0.3)
            copy.albedo_color = copy.albedo_color * tint
            copy.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
            mesh.set_surface_override_material(index, copy)


func _kit(root: Node) -> void:
    _soften(root, Color.WHITE)


## Readable sign: HomeVideo 40 px in a 320×128 viewport on a quad (same recipe as the H04 reference).
func _sign(label: String, text: String, local: Vector3, dimensions: Vector2, yaw: float) -> void:
    var viewport := SubViewport.new()
    viewport.name = label + "Viewport"
    viewport.size = Vector2i(320, 128)
    viewport.transparent_bg = false
    viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
    add_child(viewport)
    var background := ColorRect.new()
    background.color = Color("10201e")
    background.size = Vector2(viewport.size)
    viewport.add_child(background)
    var title := Label.new()
    title.text = text
    title.position = Vector2(12, 12)
    title.add_theme_font_override("font", HOME_VIDEO)
    title.add_theme_font_size_override("font_size", 40)
    title.add_theme_color_override("font_color", Color("9fffd8"))
    viewport.add_child(title)
    var surface := StandardMaterial3D.new()
    surface.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    surface.albedo_texture = viewport.get_texture()
    surface.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
    var mesh := MeshInstance3D.new()
    mesh.name = label
    var quad := QuadMesh.new()
    quad.size = dimensions
    mesh.mesh = quad
    mesh.material_override = surface
    mesh.position = local
    mesh.rotation.y = yaw
    add_child(mesh)

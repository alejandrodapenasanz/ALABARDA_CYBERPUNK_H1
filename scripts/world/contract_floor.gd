class_name ContractFloor
extends Node3D
## B6 · H19 · One floor of the Yakuza tower, built from primitives in its own LOCAL space (greybox, D-045
## palette: worn corporate offices, server rooms, the boss antechamber). Every floor is a closed room with
## a spawn (arrival elevator cabin) and, except the last, an elevator up. Floors stand side by side in the
## world (far from the arena and from each other) and are "stacked" only logically: the elevator moves
## the player to the next floor's spawn.
##
## It owns its security: one SecurityNetwork node per floor (reset with the scene, never saved) with the
## floor's enemies, cameras and alarm panels, all built from the attempt's ProgressEffects (difficulty +
## installed firmware) exactly like the B3 sector. Walkable blocks join InfiltrationSector.NAV_GROUP so the
## level's single NavigationRegion3D bakes them; ceilings and decoration do not.
## An inactive floor is hidden and PROCESS_MODE_DISABLED: its guards, cameras and panels do not think until
## the player arrives (no AI cost, nothing happens on a floor you have not reached).

signal elevator_requested(floor_index: int)
## D-107 · Short message for the HUD (key taken, door locked, intel read...).
signal notice(text: String)
## D-107 · F on the level exit of the level's last floor.
signal level_exit_requested(floor_index: int)

const SQUISHY := preload("res://resources/enemies/squishy.tres")
const RANGED := preload("res://resources/enemies/ranged.tres")
const TANK := preload("res://resources/enemies/tank.tres")
const HOME_VIDEO := preload("res://resources/art_samples/font/HomeVideo-Regular.ttf")
const CEILING_Y := 4.2

var index := 1
var title := ""
var spawn_local := Vector3.ZERO
## Yaw of the player when arriving (facing into the floor).
var spawn_yaw := 0.0
var effects: RefCounted
var security_config: SecurityConfig
var network: SecurityNetwork
var enemies: Array[Enemy] = []
var cameras: Array[SecurityCamera] = []
var panels: Array[AlarmPanel] = []
var elevator: HideoutStation
## D-107 · Attempt state (keys, intel, target) shared by every floor of the level; set before building.
var run: ContractRun
## D-107 · Every light of the floor (blackouts dim them) and the doors/shutters/hacks built here.
var lights: Array[OmniLight3D] = []
var doors: Dictionary = {}
var hacks: Array[HackTerminal] = []
var shutters: Array[StaticBody3D] = []
var level_exit: HideoutStation
var _materials: Dictionary = {}


func setup(floor_index: int, floor_title: String, origin: Vector3, attempt_effects: RefCounted) -> void:
    index = floor_index
    title = floor_title
    name = "Floor%d" % floor_index
    position = origin
    effects = attempt_effects
    security_config = SecurityNetwork.DEFAULT_CONFIG
    if effects != null:
        security_config = effects.security(security_config)
    network = SecurityNetwork.new()
    network.name = "SecurityNetwork"
    network.config = security_config
    network.ghost_charges = effects.ghost_charges() if effects != null else 0
    add_child(network)


func spawn_position() -> Vector3:
    return to_world(spawn_local)


func to_world(local: Vector3) -> Vector3:
    return position + local


func contains(world_pos: Vector3, half_extent: Vector2 = Vector2(30, 30)) -> bool:
    var local := world_pos - position
    return absf(local.x) <= half_extent.x and absf(local.z) <= half_extent.y and local.y > -5.0 and local.y < 12.0


func alive_enemies() -> int:
    var count := 0
    for enemy in enemies:
        if is_instance_valid(enemy) and not enemy.is_dead():
            count += 1
    return count


## Shows and runs the floor (true) or hides and freezes it (false).
func set_active(active: bool) -> void:
    visible = active
    process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED


# --- Building blocks (local space) ------------------------------------------------------------------

## Walkable/blocking geometry: collision on WORLD and part of the navigation bake.
func block(local: Vector3, size: Vector3, color: Color, navigable: bool = true) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.collision_layer = PhysicsLayers.WORLD
    body.collision_mask = 0
    body.position = local
    if navigable:
        body.add_to_group(InfiltrationSector.NAV_GROUP)
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.material_override = material(color)
    body.add_child(mesh_instance)
    var shape := BoxShape3D.new()
    shape.size = size
    var collider := CollisionShape3D.new()
    collider.shape = shape
    body.add_child(collider)
    add_child(body)
    return body


func decor(local: Vector3, size: Vector3, color: Color, glow: bool = false) -> MeshInstance3D:
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.material_override = material(color, glow)
    mesh_instance.position = local
    add_child(mesh_instance)
    return mesh_instance


func material(color: Color, glow: bool = false) -> StandardMaterial3D:
    var key := "%s_%s" % [color.to_html(), glow]
    if _materials.has(key):
        return _materials[key]
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.85
    if glow:
        mat.emission_enabled = true
        mat.emission = color
        mat.emission_energy_multiplier = 1.4
    _materials[key] = mat
    return mat


## Closed room of `size` (x, z) centred on the local origin: floor, four walls and a ceiling.
func room(size: Vector2, floor_color: Color, wall_color: Color, ceiling_color: Color) -> void:
    block(Vector3(0, -0.5, 0), Vector3(size.x, 1, size.y), floor_color)
    block(Vector3(-size.x * 0.5 - 0.5, CEILING_Y * 0.5, 0), Vector3(1, CEILING_Y, size.y + 2), wall_color)
    block(Vector3(size.x * 0.5 + 0.5, CEILING_Y * 0.5, 0), Vector3(1, CEILING_Y, size.y + 2), wall_color)
    block(Vector3(0, CEILING_Y * 0.5, -size.y * 0.5 - 0.5), Vector3(size.x, CEILING_Y, 1), wall_color)
    block(Vector3(0, CEILING_Y * 0.5, size.y * 0.5 + 0.5), Vector3(size.x, CEILING_Y, 1), wall_color)
    block(Vector3(0, CEILING_Y + 0.15, 0), Vector3(size.x + 2, 0.3, size.y + 2), ceiling_color, false)
    # skirting along the walls: detail on the edges, the walking path stays clean
    var trim := Color("3a4448")
    decor(Vector3(0, 0.08, -size.y * 0.5 + 0.03), Vector3(size.x, 0.16, 0.06), trim)
    decor(Vector3(0, 0.08, size.y * 0.5 - 0.03), Vector3(size.x, 0.16, 0.06), trim)


## Fluorescent ceiling strip with its light (early-2000s office/technical lighting, no fog).
func fluorescent(local: Vector3, color: Color = Color("d8e6dc"), energy: float = 1.2, light_range: float = 9.0) -> void:
    decor(Vector3(local.x, CEILING_Y - 0.05, local.z), Vector3(1.6, 0.06, 0.25), color, true)
    var light := OmniLight3D.new()
    light.position = Vector3(local.x, CEILING_Y - 0.4, local.z)
    light.light_color = color
    light.light_energy = energy
    light.omni_range = light_range
    add_child(light)
    lights.append(light)


func add_sign(text: String, local: Vector3, yaw: float = 0.0, size: int = 44, color: Color = Color("9fffd8")) -> Label3D:
    var label := Label3D.new()
    label.text = text
    label.font = HOME_VIDEO
    label.font_size = size
    label.outline_size = 8
    label.modulate = color
    label.position = local
    label.rotation.y = yaw
    add_child(label)
    return label


## D-088 · Furniture of the OFFICE pack (OfficeProps) with its base centred on `local`. `solid` adds a
## box collider of its footprint (cover, blocks bodies and joins the navigation bake like any block);
## chairs and small things stay non-solid so they never close a route.
func furniture(model: String, local: Vector3, yaw: float = 0.0, size: float = 1.0, solid: bool = true) -> Node3D:
    var pivot := OfficeProps.spawn(self, model, local, yaw, size)
    if pivot == null or not solid:
        return pivot
    var footprint := OfficeProps.footprint(pivot)
    var body := StaticBody3D.new()
    body.name = pivot.name + "Body"
    body.collision_layer = PhysicsLayers.WORLD
    body.collision_mask = 0
    body.position = local + Vector3(0, footprint.y * 0.5, 0)
    body.rotation.y = yaw
    body.add_to_group(InfiltrationSector.NAV_GROUP)
    var shape := BoxShape3D.new()
    shape.size = footprint
    var collider := CollisionShape3D.new()
    collider.shape = shape
    body.add_child(collider)
    add_child(body)
    return pivot


## D-106 · Drug pack bricks (A-032, streetpharmacy, CC BY 4.0) lying flat on a surface at `local`
## (y = top of the surface), side by side across their short side and stacked two high. Decoration only: no collider.
const DRUG_PACK := "res://resources/art_samples/attrezzo/drug_pack.glb"


func drug_packs(local: Vector3, count: int, yaw: float = 0.0) -> Array[Node3D]:
    var packs: Array[Node3D] = []
    for i in count:
        var column := i / 2
        var level := i % 2
        var columns := (count + 1) / 2
        var at := local + Vector3(sin(yaw), 0, cos(yaw)) * ((column - (columns - 1) * 0.5) * 0.19)
        var pivot := OfficeProps.spawn(self, DRUG_PACK, at, yaw + (0.08 if level else 0.0), 1.0)
        if pivot == null:
            break
        # The imported brick already lies on its face (0.064 m high): stack the second level on the first.
        pivot.position.y += level * 0.064
        pivot.name = "DrugPack%d" % packs.size()
        packs.append(pivot)
    return packs


## Office desk (D-088: desk1_weathered at 0.85, 1.88 × 0.76 × 0.93) with a CRT, keyboard and chair on the
## +Z side for yaw 0 (the pack chairs face -Z at yaw 0). Solid, waist high: cover for a crouching read, not for a body.
func desk(local: Vector3, yaw: float = 0.0, model: String = "desk1_weathered") -> void:
    var top := 0.89 * 0.85
    furniture(model, local, yaw, 0.85)
    furniture("computer_monitor", local + Vector3(0.15, top, -0.12).rotated(Vector3.UP, yaw), yaw, 0.85, false)
    furniture("computer_keyboard", local + Vector3(0.15, top, 0.25).rotated(Vector3.UP, yaw), yaw, 1.0, false)
    furniture("office_chair_black", local + Vector3(0.1, 0, 0.95).rotated(Vector3.UP, yaw), yaw + 0.25, 0.9, false)


## Server rack: tall full cover (2.4 m), dark metal with status LEDs.
func rack(local: Vector3, size: Vector3 = Vector3(1.0, 2.4, 3.0)) -> void:
    block(local + Vector3(0, size.y * 0.5, 0), size, Color("1f2a30"))
    for i in range(3):
        decor(local + Vector3(size.x * 0.5 + 0.01, 0.7 + i * 0.6, 0), Vector3(0.02, 0.05, size.z * 0.8),
                Color("3fd0a0") if i != 1 else Color("ffb040"), true)
        decor(local + Vector3(-size.x * 0.5 - 0.01, 0.7 + i * 0.6, 0), Vector3(0.02, 0.05, size.z * 0.8),
                Color("3fd0a0") if i != 2 else Color("ff4a4a"), true)


## Elevator cabin opening on `facing` (direction from the cabin into the room). With `with_panel` the
## call panel (F) rides up to the next floor; arrival cabins have none. D-107 · `key_id` locks the panel
## until that key is picked up in the attempt.
func elevator_cabin(local: Vector3, facing: Vector3, with_panel: bool, next_floor: int = 0, key_id: String = "") -> HideoutStation:
    var side := Vector3(-facing.z, 0, facing.x)
    var back := local - facing * 1.6
    var steel := Color("5d6a6e")
    block(back + Vector3(0, CEILING_Y * 0.5, 0), Vector3(absf(side.x) * 3.2 + absf(facing.x) * 0.3,
            CEILING_Y, absf(side.z) * 3.2 + absf(facing.z) * 0.3), steel)
    for s in [-1.0, 1.0]:
        var wall_pos: Vector3 = local - facing * 0.1 + side * 1.6 * s
        block(wall_pos + Vector3(0, CEILING_Y * 0.5, 0), Vector3(absf(facing.x) * 3.0 + absf(side.x) * 0.3, CEILING_Y,
                absf(facing.z) * 3.0 + absf(side.z) * 0.3), steel)
    decor(local - facing * 0.1 + Vector3(0, 2.9, 0) + facing * 1.45, Vector3(absf(side.x) * 3.2 + 0.1, 0.25,
            absf(side.z) * 3.2 + 0.1), Color("ffb040"), true)
    if not with_panel:
        return null
    var panel_pos := back + facing * 0.25 + side * 0.9 + Vector3(0, 1.3, 0)
    decor(panel_pos, Vector3(0.4 + absf(facing.x) * 0.0, 0.6, 0.4), Color("2a3236"))
    decor(panel_pos + facing * 0.21, Vector3(0.18, 0.18, 0.18), Color("3fd0a0"), true)
    var station := HideoutStation.new()
    station.size = Vector3(0.7, 0.9, 0.7)
    station.position = panel_pos + facing * 0.1
    var ride_text := "F  ·  ELEVATOR → FLOOR %d  (energy to 150, health unchanged)" % next_floor
    station.prompt_text = ride_text
    if key_id != "":
        station.prompt_provider = func() -> String:
            return ride_text if has_key(key_id) else "ELEVATOR LOCKED  ·  needs the %s" % KEY_NAMES.get(key_id, key_id)
    station.action = func(_actor: Node) -> bool:
        if key_id != "" and not has_key(key_id):
            notice.emit("LOCKED · find the %s" % KEY_NAMES.get(key_id, key_id))
            return false
        elevator_requested.emit(index)
        return true
    add_child(station)
    elevator = station
    add_sign("ELEVATOR\n→ FLOOR %d" % next_floor, back + facing * 0.2 + Vector3(0, 2.45, 0) - side * 0.6,
            atan2(-facing.x, -facing.z) + PI, 32, Color("ffcf6a"))
    return station


# --- Security and enemies (local positions) ---------------------------------------------------------

func spawn_enemy(data: EnemyArchetype, local_points: Array) -> Enemy:
    # D-106 · the ninja archetype uses the skinned NinjaEnemy (katana, guard that deflects bullets).
    var enemy: Enemy = NinjaEnemy.new() if data.id in [&"ninja", &"kage"] else Enemy.new()
    enemy.archetype = effects.archetype(data) if effects != null else data
    enemy.security_config = security_config
    var typed: Array[Vector3] = []
    for point in local_points:
        typed.append(to_world(point))
    enemy.patrol_points = typed
    enemy.position = local_points[0]
    add_child(enemy)
    enemies.append(enemy)
    network.register_enemy(enemy)
    return enemy


func add_panel(local: Vector3, facing: Vector3) -> AlarmPanel:
    var panel := AlarmPanel.new()
    panel.config = security_config
    panel.facing = facing
    panel.position = local
    add_child(panel)
    panels.append(panel)
    network.register_panel(panel)
    return panel


func add_camera(local: Vector3, look: Vector3, panel: AlarmPanel) -> SecurityCamera:
    var camera := SecurityCamera.new()
    camera.config = security_config
    camera.base_yaw = atan2(-look.x, -look.z)
    camera.position = local
    add_child(camera)
    cameras.append(camera)
    network.register_camera(camera, panel)
    return camera


# --- D-107 · Level design kit (CONTRACT_LEVEL_DESIGN) -----------------------------------------------

## Visible names of the keys (HUD and prompts). Keys only live in the attempt (ContractRun.keys).
const KEY_NAMES := {
    "staff_card": "STAFF KEYCARD", "dojo_key": "DOJO KEY", "pit_card": "PIT BOSS KEYCARD",
    "vault_card": "VAULT KEYCARD", "backstage_pass": "BACKSTAGE PASS", "ren_code": "PENTHOUSE CODE",
    "doctor_card": "DOCTOR'S KEYCARD", "wing_card": "CLOSED WING KEYCARD", "tower_codes": "TOWER CODES",
}
const DOOR_COLOR := Color("2f3a40")
const KEY_COLOR := Color("ffd23a")
const INTEL_COLOR := Color("7fd8ff")


func has_key(id: String) -> bool:
    return run != null and run.has_key(id)


## Number of this floor inside its level (1 = arrival floor of the level), for signs and prompts.
func local_number() -> int:
    return index - ContractRun.level_first_floor(ContractRun.level_of(index)) + 1


func disable_cameras() -> void:
    for camera in cameras:
        if is_instance_valid(camera):
            camera.disable()


## Wall along X at `z` from `from_x` to `to_x`, leaving `gaps` ([[a, b], ...] in x) open as doorways.
func wall_x(z: float, from_x: float, to_x: float, color: Color, gaps: Array = [], height: float = CEILING_Y,
        thickness: float = 0.3) -> void:
    for span in _spans(from_x, to_x, gaps):
        block(Vector3((span.x + span.y) * 0.5, height * 0.5, z), Vector3(span.y - span.x, height, thickness), color)


## Wall along Z at `x` from `from_z` to `to_z`, leaving `gaps` ([[a, b], ...] in z) open as doorways.
func wall_z(x: float, from_z: float, to_z: float, color: Color, gaps: Array = [], height: float = CEILING_Y,
        thickness: float = 0.3) -> void:
    for span in _spans(from_z, to_z, gaps):
        block(Vector3(x, height * 0.5, (span.x + span.y) * 0.5), Vector3(thickness, height, span.y - span.x), color)


static func _spans(from: float, to: float, gaps: Array) -> Array[Vector2]:
    var result: Array[Vector2] = []
    var cursor := minf(from, to)
    var sorted := gaps.duplicate()
    sorted.sort_custom(func(a, b): return a[0] < b[0])
    for gap in sorted:
        if gap[0] > cursor + 0.01:
            result.append(Vector2(cursor, gap[0]))
        cursor = maxf(cursor, gap[1])
    if maxf(from, to) > cursor + 0.01:
        result.append(Vector2(cursor, maxf(from, to)))
    return result


## Solid box standing on the floor at `local` (x, z; y = 0 is the floor): cover, counters, machines.
func solid(local: Vector3, size: Vector3, color: Color, navigable: bool = true) -> StaticBody3D:
    return block(Vector3(local.x, local.y + size.y * 0.5, local.z), size, color, navigable)


## Floor finish patch (decoration, no collision): carpets, tatami, tiles of a zone.
func floor_patch(center: Vector3, size: Vector2, color: Color) -> MeshInstance3D:
    return decor(Vector3(center.x, 0.006, center.z), Vector3(size.x, 0.012, size.y), color)


## Coloured point light (landmarks, neon, emergency lights). Joins `lights` (blackouts).
func lamp(local: Vector3, color: Color, energy: float = 1.2, light_range: float = 8.0) -> OmniLight3D:
    var light := OmniLight3D.new()
    light.position = local
    light.light_color = color
    light.light_energy = energy
    light.omni_range = light_range
    add_child(light)
    lights.append(light)
    return light


## Civilian figure (decoration, never a target): customers, gamblers, patients. Primitives only.
func figure(local: Vector3, yaw: float, color: Color, seated: bool = false) -> Node3D:
    var root := Node3D.new()
    root.name = "Civilian"
    root.position = local
    root.rotation.y = yaw
    add_child(root)
    var skin := material(Color("b08a6e"))
    var cloth := material(color)
    var hip := 0.5 if seated else 0.95
    var parts := [[Vector3(0, hip + 0.32, 0), Vector3(0.42, 0.62, 0.24), cloth],
            [Vector3(0, hip + 0.78, 0), Vector3(0.22, 0.26, 0.22), skin]]
    if seated:
        parts.append([Vector3(0, 0.45, -0.22), Vector3(0.4, 0.14, 0.48), cloth])
        parts.append([Vector3(0, 0.22, -0.44), Vector3(0.36, 0.44, 0.14), cloth])
    else:
        parts.append([Vector3(0, 0.47, 0), Vector3(0.36, 0.94, 0.2), cloth])
    for part in parts:
        var mesh := MeshInstance3D.new()
        var box := BoxMesh.new()
        box.size = part[1]
        mesh.mesh = box
        mesh.material_override = part[2]
        mesh.position = part[0]
        root.add_child(mesh)
    return root


## Key lying on a surface (`local` = where it rests). F takes it: it opens doors/elevators needing `key_id`.
func key_pickup(local: Vector3, key_id: String) -> HideoutStation:
    var station := HideoutStation.new()
    station.name = "Key_" + key_id
    station.size = Vector3(0.5, 0.4, 0.5)
    station.position = local + Vector3(0, 0.12, 0)
    station.prompt_text = "F  ·  TAKE THE %s" % KEY_NAMES.get(key_id, key_id)
    var card := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(0.22, 0.03, 0.14)
    card.mesh = box
    card.material_override = material(KEY_COLOR, true)
    card.position = Vector3(0, -0.1, 0)
    station.add_child(card)
    station.action = func(_actor: Node) -> bool:
        if run != null:
            run.add_key(key_id)
        notice.emit("TAKEN: %s" % KEY_NAMES.get(key_id, key_id))
        station.queue_free()
        return true
    add_child(station)
    return station


## The key drops where `enemy` falls (a guard carries it).
func key_on(enemy: Enemy, key_id: String) -> void:
    enemy.set_meta("carries_key", key_id)
    enemy.defeated.connect(func(fallen: Enemy):
        var at := fallen.global_position - position
        key_pickup(Vector3(at.x, 0.05, at.z), key_id), CONNECT_ONE_SHOT)


## Locked door filling a doorway (`size` = the opening). F opens it with `key_id`; `open_door` opens it too
## (hacks, scripted events). It blocks bodies, sight and bullets while closed.
func locked_door(name_id: String, local: Vector3, size: Vector3, key_id: String = "", label: String = "DOOR") -> HideoutStation:
    var door := HideoutStation.new()
    door.name = "Door_" + name_id
    door.size = size
    door.position = Vector3(local.x, size.y * 0.5, local.z)
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    mesh.material_override = material(DOOR_COLOR)
    door.add_child(mesh)
    var light := MeshInstance3D.new()
    var lens := BoxMesh.new()
    lens.size = Vector3(0.12, 0.12, 0.12) + Vector3(size.x, 0, size.z) * 0.02
    light.mesh = lens
    light.material_override = material(Color("ff4a4a"), true)
    light.position = Vector3(0, 0.35, 0)
    door.add_child(light)
    door.prompt_provider = func() -> String:
        if key_id == "":
            return "%s  ·  LOCKED (opened from elsewhere)" % label
        return ("F  ·  OPEN %s" % label) if has_key(key_id) else "%s  ·  LOCKED, needs the %s" % [label, KEY_NAMES.get(key_id, key_id)]
    door.action = func(_actor: Node) -> bool:
        if key_id != "" and has_key(key_id):
            open_door(name_id)
            return true
        notice.emit("LOCKED · %s" % ("find the " + KEY_NAMES.get(key_id, key_id) if key_id != "" else "open it from elsewhere"))
        return false
    add_child(door)
    doors[name_id] = door
    if size.y < CEILING_Y - 0.05:
        # lintel over the doorway, up to the ceiling (the wall gap is full height)
        block(Vector3(local.x, (size.y + CEILING_Y) * 0.5, local.z), Vector3(size.x, CEILING_Y - size.y, size.z), DOOR_COLOR.darkened(0.3), false)
    return door


func open_door(name_id: String) -> bool:
    var door: HideoutStation = doors.get(name_id)
    if door == null or not is_instance_valid(door):
        return false
    doors.erase(name_id)
    door.queue_free()
    notice.emit("DOOR OPEN")
    return true


func is_door_open(name_id: String) -> bool:
    return not doors.has(name_id)


## Hack console (waist-high desk with a green screen). `on_done` runs once when the hack completes.
func hack(local: Vector3, yaw: float, label: String, seconds: float, on_done: Callable) -> HackTerminal:
    var forward := Vector3(sin(yaw), 0, cos(yaw))
    var along_x := absf(sin(yaw)) < 0.5
    solid(local, Vector3(1.0, 1.0, 0.6) if along_x else Vector3(0.6, 1.0, 1.0), Color("2a3236"))
    decor(local + Vector3(0, 1.25, 0) - forward * 0.1, Vector3(0.6, 0.45, 0.08) if along_x else Vector3(0.08, 0.45, 0.6),
            Color("3fd0a0"), true)
    var terminal := HackTerminal.new()
    terminal.name = "Hack_" + label.replace(" ", "_")
    terminal.label = label
    terminal.seconds = seconds
    terminal.size = Vector3(0.9, 0.9, 0.9)
    terminal.position = local + Vector3(0, 1.1, 0) + forward * 0.35
    terminal.started.connect(func(): notice.emit("HACK STARTED · stay close, it makes noise"))
    terminal.completed.connect(func():
        notice.emit("%s HACKED" % label)
        if on_done.is_valid():
            on_done.call())
    add_child(terminal)
    hacks.append(terminal)
    return terminal


## Optional intel file (exploration reward that tells the story). F reads it once.
func intel(local: Vector3, intel_id: String, title: String, text: String) -> HideoutStation:
    var station := HideoutStation.new()
    station.name = "Intel_" + intel_id
    station.size = Vector3(0.6, 0.4, 0.6)
    station.position = local + Vector3(0, 0.12, 0)
    station.prompt_text = "F  ·  READ: %s" % title
    var folder := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(0.3, 0.05, 0.22)
    folder.mesh = box
    folder.material_override = material(INTEL_COLOR, true)
    folder.position = Vector3(0, -0.1, 0)
    station.add_child(folder)
    station.action = func(_actor: Node) -> bool:
        if run != null and run.add_intel(intel_id):
            notice.emit("INTEL · %s · %s" % [title, text])
            station.queue_free()
            return true
        return false
    add_child(station)
    return station


## Exit of the level (last floor): F leaves once the level target is down.
func add_level_exit(local: Vector3, size: Vector3, label: String) -> HideoutStation:
    var station := HideoutStation.new()
    station.name = "LevelExit"
    station.size = size
    station.position = Vector3(local.x, size.y * 0.5, local.z)
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    mesh.material_override = material(Color("1d2a2e"))
    station.add_child(mesh)
    decor(Vector3(local.x, size.y + 0.25, local.z), Vector3(maxf(size.x, 0.5), 0.3, maxf(size.z, 0.5)), Color("3fff9a"), true)
    station.prompt_provider = func() -> String:
        if run != null and run.target_down:
            return "F  ·  %s  ·  LEAVE (level complete)" % label
        return "%s  ·  cut the finger first (the level target is alive)" % label
    station.action = func(_actor: Node) -> bool:
        if run == null or not run.target_down:
            notice.emit("NOT YET · the target is still alive")
            return false
        level_exit_requested.emit(index)
        return true
    add_child(station)
    level_exit = station
    return station


## Area that runs `on_enter` once when the player walks in (set pieces, ambushes, lockdowns).
func trigger(local: Vector3, size: Vector3, on_enter: Callable) -> Area3D:
    var area := Area3D.new()
    area.name = "Trigger"
    area.collision_layer = 0
    area.collision_mask = PhysicsLayers.PLAYER
    area.monitorable = false
    area.position = Vector3(local.x, size.y * 0.5, local.z)
    var shape := BoxShape3D.new()
    shape.size = size
    var collider := CollisionShape3D.new()
    collider.shape = shape
    area.add_child(collider)
    var fired := [false]
    area.body_entered.connect(func(body: Node3D):
        if fired[0] or not body is PlayerController:
            return
        fired[0] = true
        on_enter.call())
    add_child(area)
    return area


## Wave of a set piece: spawns the enemies already hunting the player (they know where the player is,
## without raising the floor's general alarm: scripted noise never costs the no-alarm objective).
func wave(entries: Array, target: Vector3) -> Array[Enemy]:
    var spawned: Array[Enemy] = []
    for entry in entries:
        var enemy := spawn_enemy(entry[0], entry[1])
        enemy.brain.set_general_alarm(target)
        spawned.append(enemy)
    return spawned


## Steel shutter for a lockdown: built open (no collision, hidden) and closed by `set_shutters(true)`.
func shutter(local: Vector3, size: Vector3) -> StaticBody3D:
    var body := block(Vector3(local.x, size.y * 0.5, local.z), size, Color("5a5f62"), false)
    body.name = "Shutter"
    shutters.append(body)
    _set_shutter(body, false)
    return body


func set_shutters(closed: bool) -> void:
    for body in shutters:
        if is_instance_valid(body):
            _set_shutter(body, closed)


static func _set_shutter(body: StaticBody3D, closed: bool) -> void:
    body.visible = closed
    body.collision_layer = PhysicsLayers.WORLD if closed else 0


## Lights out (true): every light of the floor drops to a glow and red emergency lights take over.
func set_blackout(on: bool, emergency: Array = []) -> void:
    for light in lights:
        if is_instance_valid(light):
            if not light.has_meta("energy"):
                light.set_meta("energy", light.light_energy)
            light.light_energy = float(light.get_meta("energy")) * (0.08 if on else 1.0)
    if not on:
        for child in get_children():
            if child.has_meta("emergency_light"):
                child.queue_free()
        return
    if on:
        for spot in emergency:
            var red := OmniLight3D.new()
            red.position = spot
            red.light_color = Color("ff2a2a")
            red.light_energy = 1.6
            red.omni_range = 10.0
            red.name = "EmergencyLight"
            red.set_meta("emergency_light", true)
            add_child(red)


func public_zone(center: Vector3, size: Vector3) -> PublicZone:
    var zone := PublicZone.new()
    zone.size = size
    zone.position = Vector3(center.x, 0, center.z)
    add_child(zone)
    return zone


func steam(center: Vector3, size: Vector3, factor: float = SteamZone.DEFAULT_FACTOR, particles: bool = true) -> SteamZone:
    var zone := SteamZone.new()
    zone.size = size
    zone.vision_factor = factor
    zone.position = Vector3(center.x, 0, center.z)
    add_child(zone)
    if particles:
        add_child(SteamZone.emitter(Vector3(center.x, 0.2, center.z), Vector2(size.x, size.z), 18))
    return zone

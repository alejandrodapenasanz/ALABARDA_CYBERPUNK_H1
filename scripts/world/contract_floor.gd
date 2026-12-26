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
## call panel (F) rides up to the next floor; arrival cabins have none.
func elevator_cabin(local: Vector3, facing: Vector3, with_panel: bool, next_floor: int = 0) -> HideoutStation:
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
    station.prompt_text = "F  ·  ELEVATOR → FLOOR %d  (energy to 150, health unchanged)" % next_floor
    station.action = func(_actor: Node) -> bool:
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
    var enemy: Enemy = NinjaEnemy.new() if data.id == &"ninja" else Enemy.new()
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

class_name InfiltrationSector
extends Node3D
## B3 · Greybox infiltration sector north of the training arena (x -20..20, z -20..-50), reached by a
## door in the arena's north wall (x 6..10). Test bench for H10-H12, NOT the Yakuza contract (H19):
## a vestibule, a cross wall with three gaps and three routes that converge on a goal area:
##   west corridor (x -20..-12.5) · central hall with pillars (x -12.5..12.5) · east route (x 12.5..20).
## Side walls have a middle gap so routes can be switched. Every block joins NAV_GROUP so the level's
## NavigationRegion3D bakes walkable space from them. Greybox primitives only, no asset.
## H12 · Security: a SecurityNetwork node (reset with the scene, never persisted) with two alarm panels
## (goal area north wall, east route) and three rotating cameras: west corridor and hall corner are
## linked to panel A, the east route camera to panel B. Every enemy is registered in the network.

const NAV_GROUP := &"navigation_geometry"
const SQUISHY := preload("res://resources/enemies/squishy.tres")
const RANGED := preload("res://resources/enemies/ranged.tres")
const TANK := preload("res://resources/enemies/tank.tres")
## D-106 · Contract ninjas (the D-104 skinned enemy) mixed with the guards; squishy numbers, own name.
const NINJA := preload("res://resources/enemies/ninja.tres")
const DOOR_MIN_X := 6.0
const DOOR_MAX_X := 10.0
const GOAL := Vector3(0, 0, -47)

var enemies: Array[Enemy] = []
var network: SecurityNetwork
var cameras: Array[SecurityCamera] = []
var panels: Array[AlarmPanel] = []
## B4 · Difficulty + installed progress of this attempt. Set before adding the sector to the tree:
## enemies, cameras, panels and the network then use scaled DUPLICATES of the base Resources.
## RefCounted (not ProgressEffects) to avoid a cross-script type cycle that leaks scripts at exit.
var effects: RefCounted
var security_config: SecurityConfig


func _ready() -> void:
    _build_geometry()
    security_config = SecurityNetwork.DEFAULT_CONFIG
    if effects != null:
        security_config = effects.security(security_config)
    network = SecurityNetwork.new()
    network.name = "SecurityNetwork"
    network.config = security_config
    network.ghost_charges = effects.ghost_charges() if effects != null else 0
    add_child(network)
    _spawn_enemies()
    _spawn_security()


func _spawn_security() -> void:
    var panel_a := add_panel(Vector3(0, 1.2, -49.3), Vector3.BACK)
    var panel_b := add_panel(Vector3(19.3, 1.2, -32), Vector3.LEFT)
    add_camera(Vector3(-19.4, 3.2, -34), Vector3.RIGHT, panel_a)
    add_camera(Vector3(11.9, 3.4, -24.6), Vector3(-1, 0, -1), panel_a)
    add_camera(Vector3(19.4, 3.2, -44), Vector3.LEFT, panel_b)


func add_panel(pos: Vector3, facing: Vector3) -> AlarmPanel:
    var panel := AlarmPanel.new()
    panel.config = security_config
    panel.facing = facing
    panel.position = pos
    add_child(panel)
    panels.append(panel)
    network.register_panel(panel)
    return panel


## `look` is the horizontal mount direction; the camera sweeps around it.
func add_camera(pos: Vector3, look: Vector3, panel: AlarmPanel) -> SecurityCamera:
    var camera := SecurityCamera.new()
    camera.config = security_config
    camera.base_yaw = atan2(-look.x, -look.z)
    camera.position = pos
    add_child(camera)
    cameras.append(camera)
    network.register_camera(camera, panel)
    return camera


func _build_geometry() -> void:
    var outer := Color("1d2530")
    var inner := Color("2c3846")
    var cover := Color("4a5a52")
    add_block(Vector3(0, -0.5, -35), Vector3(40, 1, 30), Color("232c37"))
    add_block(Vector3(-20, 3, -35), Vector3(1, 6, 30), outer)
    add_block(Vector3(20, 3, -35), Vector3(1, 6, 30), outer)
    add_block(Vector3(0, 3, -50), Vector3(40, 6, 1), outer)
    # cross wall z=-24 with three gaps: west x -19..-15, centre x -2..2, east x 15..19
    for span in [[-20.0, -19.0], [-15.0, -2.0], [2.0, 15.0], [19.0, 20.0]]:
        add_block(Vector3((span[0] + span[1]) * 0.5, 1.5, -24), Vector3(span[1] - span[0], 3, 0.6), inner)
    # route separators with a middle connection gap (z -35..-33)
    for x in [-12.5, 12.5]:
        add_block(Vector3(x, 1.5, -28.5), Vector3(0.6, 3, 9), inner)
        add_block(Vector3(x, 1.5, -39.5), Vector3(0.6, 3, 9), inner)
    # cover: west corridor crates, hall pillars and low crates, east route crates
    for spec in [[Vector3(-16, 0.6, -30), Vector3(1.2, 1.2, 1.2)], [Vector3(-18.2, 0.6, -38), Vector3(1.2, 1.2, 1.6)],
            [Vector3(-6, 1.5, -30), Vector3(1, 3, 1)], [Vector3(6, 1.5, -30), Vector3(1, 3, 1)],
            [Vector3(-6, 1.5, -38), Vector3(1, 3, 1)], [Vector3(6, 1.5, -38), Vector3(1, 3, 1)],
            [Vector3(0, 0.5, -34), Vector3(2, 1, 2)], [Vector3(16, 0.6, -29), Vector3(1.4, 1.2, 1.2)],
            [Vector3(18.2, 0.6, -40), Vector3(1.2, 1.2, 1.4)], [Vector3(-4, 0.5, -46.5), Vector3(1.6, 1, 1)]]:
        add_block(spec[0], spec[1], cover)
    for text in [["INFILTRATION // TEST BENCH B3", Vector3(8, 3.2, -20.6)],
            ["WEST ROUTE", Vector3(-17, 2.6, -24.4)], ["HALL", Vector3(0, 2.6, -24.4)],
            ["EAST ROUTE", Vector3(17, 2.6, -24.4)], ["ROUTE GOAL", Vector3(GOAL.x, 2.2, GOAL.z - 2)]]:
        var label := Label3D.new()
        label.text = text[0]
        label.font_size = 48
        label.outline_size = 10
        label.position = text[1]
        add_child(label)


func _spawn_enemies() -> void:
    spawn_enemy(SQUISHY, [Vector3(-16.5, 0, -26), Vector3(-16.5, 0, -42)])
    spawn_enemy(TANK, [Vector3(-8, 0, -27.5), Vector3(8, 0, -27.5), Vector3(8, 0, -41), Vector3(-8, 0, -41)])
    spawn_enemy(RANGED, [Vector3(16.5, 0, -26), Vector3(16.5, 0, -42)])
    spawn_enemy(SQUISHY, [Vector3(-10, 0, -47.5), Vector3(10, 0, -47.5)])


func spawn_enemy(data: EnemyArchetype, points: Array) -> Enemy:
    var enemy := Enemy.new()
    enemy.archetype = effects.archetype(data) if effects != null else data
    enemy.security_config = security_config
    var typed: Array[Vector3] = []
    for point in points:
        typed.append(point)
    enemy.patrol_points = typed
    enemy.position = typed[0] if not typed.is_empty() else Vector3.ZERO
    add_child(enemy)
    enemies.append(enemy)
    if network != null:
        network.register_enemy(enemy)
    return enemy


func add_block(pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.collision_layer = PhysicsLayers.WORLD
    body.position = pos
    body.add_to_group(NAV_GROUP)
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mesh_instance.material_override = mat
    body.add_child(mesh_instance)
    var shape := BoxShape3D.new()
    shape.size = size
    var collider := CollisionShape3D.new()
    collider.shape = shape
    body.add_child(collider)
    add_child(body)
    return body


## Walkable space of every NAV_GROUP block in the tree (arena + sector), baked synchronously so the
## first AI steps already have a map. Cell sizes match the default navigation map (0.25 m).
static func bake_navigation(parent: Node) -> NavigationRegion3D:
    var region := NavigationRegion3D.new()
    region.name = "Navigation"
    var navmesh := NavigationMesh.new()
    navmesh.cell_size = 0.25
    navmesh.cell_height = 0.25
    navmesh.agent_radius = 0.5
    navmesh.agent_height = 2.0
    navmesh.agent_max_climb = 0.25
    navmesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
    navmesh.geometry_collision_mask = PhysicsLayers.WORLD
    navmesh.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_GROUPS_WITH_CHILDREN
    navmesh.geometry_source_group_name = NAV_GROUP
    region.navigation_mesh = navmesh
    parent.add_child(region)
    region.bake_navigation_mesh(false)
    return region

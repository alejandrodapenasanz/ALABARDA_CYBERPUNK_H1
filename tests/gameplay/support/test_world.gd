extends Node3D
## Shared test support (not a suite): a floor, optional walls and helpers for deterministic integration tests.

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")


func add_block(pos: Vector3, size: Vector3) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.collision_layer = PhysicsLayers.WORLD
    body.position = pos
    body.add_to_group(InfiltrationSector.NAV_GROUP)
    var shape := BoxShape3D.new()
    shape.size = size
    var collider := CollisionShape3D.new()
    collider.shape = shape
    body.add_child(collider)
    add_child(body)
    return body


func add_floor() -> StaticBody3D:
    return add_block(Vector3(0, -0.5, 0), Vector3(60, 1, 60))


## B3 · Bakes a navigation mesh from the blocks of this world (same settings as the F5 level).
## Await a couple of physics frames afterwards so the navigation map synchronises.
func bake_navigation() -> NavigationRegion3D:
    return InfiltrationSector.bake_navigation(self)


## Waits until the (asynchronous, Godot 4.4+) navigation map has synchronised the baked region and
## serves polygons under `probe` (the first iteration can still answer empty paths).
func await_navigation_sync(probe: Vector3 = Vector3.ZERO, max_frames: int = 240) -> bool:
    var map := get_world_3d().navigation_map
    for frame in range(max_frames):
        if NavigationServer3D.map_get_iteration_id(map) > 0 \
                and NavigationServer3D.map_get_closest_point_owner(map, probe).is_valid():
            await get_tree().physics_frame
            return true
        await get_tree().physics_frame
    return false


func spawn_enemy(data: EnemyArchetype, pos: Vector3, points: Array = []) -> Enemy:
    var enemy := Enemy.new()
    enemy.archetype = data
    enemy.auto_process = false
    var typed: Array[Vector3] = []
    for point in points:
        typed.append(point)
    enemy.patrol_points = typed
    enemy.position = pos
    add_child(enemy)
    return enemy


## H12 · Security fixtures driven by step(delta) (auto_process off).
func spawn_network(config: SecurityConfig = null) -> SecurityNetwork:
    var network := SecurityNetwork.new()
    network.config = config
    add_child(network)
    return network


func spawn_camera(pos: Vector3, yaw: float, config: SecurityConfig = null) -> SecurityCamera:
    var camera := SecurityCamera.new()
    camera.config = config
    camera.base_yaw = yaw
    camera.auto_process = false
    camera.position = pos
    add_child(camera)
    return camera


func spawn_panel(pos: Vector3, facing: Vector3 = Vector3.BACK, config: SecurityConfig = null) -> AlarmPanel:
    var panel := AlarmPanel.new()
    panel.config = config
    panel.facing = facing
    panel.auto_process = false
    panel.position = pos
    add_child(panel)
    return panel


func spawn_player(pos: Vector3 = Vector3(0, 1.0, 0)) -> PlayerController:
    var player: PlayerController = PLAYER_SCENE.instantiate()
    player.capture_mouse_on_ready = false
    add_child(player)
    player.global_position = pos
    return player


static func key_event(code: Key, pressed: bool, echo: bool = false) -> InputEventKey:
    var event := InputEventKey.new()
    event.keycode = code
    event.pressed = pressed
    event.echo = echo
    return event


static func release_all() -> void:
    for action in InputMap.get_actions():
        if not String(action).begins_with("ui_"):
            Input.action_release(action)
    for code in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SHIFT, KEY_SPACE, KEY_E, KEY_F]:
        Input.parse_input_event(key_event(code, false))
    Input.flush_buffered_events()

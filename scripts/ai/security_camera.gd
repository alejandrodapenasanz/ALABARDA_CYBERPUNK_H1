class_name SecurityCamera
extends Node3D
## H12 · Rotating security camera. Sweeps an arc around its mount direction (`base_yaw`), sees the
## player with the shared EnemyPerception rules (range, cone, WORLD occlusion) and fills its own
## awareness; when full it reports `spotted` once per alert (the SecurityNetwork turns that into a
## local alert and arms the linked alarm panel). While it sees the player it turns toward it.
##
## It can be destroyed by any weapon (its Hitbox is on the HITBOX layer, never in the Aimbot head
## group) and its HealthComponent does not credit kills: destroying a camera grants no energy.
## A neutralized panel disables its linked cameras. Timers use WorldClock.
## D-051: the visual is the PS1 CCTV camera (ivanovartem826, CC BY 4.0) when present; the greybox
## stays as fallback. Gameplay (cone, range, hitbox, states) is unchanged; the lens shows the state.

signal spotted(camera: SecurityCamera, at: Vector3)
signal state_changed(camera: SecurityCamera, state: int)

enum State { ACTIVE, ALERT, DISABLED, DESTROYED }

const DEFAULT_CONFIG := preload("res://resources/ai/security_default.tres")
const NAMES := ["ACTIVE", "ALERT", "DISABLED", "DESTROYED"]
const CCTV_MODEL := "res://resources/art_samples/attrezzo/ps1_cctv_camera.glb"
## Model units -> metres; the lens of the source model looks to -X, so it is turned to -Z.
const CCTV_SCALE := 0.2
const LENS_Z := -0.335

@export var config: SecurityConfig
## Mount direction (yaw, radians, Godot convention: 0 looks to -Z).
@export var base_yaw := 0.0
@export var auto_process := true

var state: int = State.ACTIVE
var awareness := 0.0
var sees_player := false
## Current yaw relative to base_yaw and sweep direction.
var yaw_offset := 0.0
var sweep_dir := 1.0
var health: HealthComponent
var hitbox: Hitbox
var pivot: Node3D
var spot_count := 0

var _player: PlayerController
var _lens_material: StandardMaterial3D
var _cone_material: StandardMaterial3D
var _cone: MeshInstance3D


func _ready() -> void:
    if config == null:
        config = DEFAULT_CONFIG
    add_to_group(&"security_cameras")
    pivot = Node3D.new()
    pivot.name = "Pivot"
    add_child(pivot)
    var lens_z := LENS_Z
    var lens_y := -0.106
    if not _cctv_model():
        _greybox()
        lens_z = -0.49
        lens_y = 0.0
    _lens_material = _material(Color("39d6e8"), true)
    var lens := MeshInstance3D.new()
    var lens_mesh := BoxMesh.new()
    lens_mesh.size = Vector3(0.07, 0.07, 0.012) if lens_z == LENS_Z else Vector3(0.16, 0.16, 0.05)
    lens.mesh = lens_mesh
    lens.position = Vector3(0, lens_y, lens_z)
    lens.material_override = _lens_material
    pivot.add_child(lens)
    _cone = MeshInstance3D.new()
    var cone_mesh := CylinderMesh.new()
    var cone_length := 3.0
    cone_mesh.top_radius = cone_length * tan(deg_to_rad(config.camera_fov_deg) * 0.5)
    cone_mesh.bottom_radius = 0.02
    cone_mesh.height = cone_length
    _cone.mesh = cone_mesh
    _cone.rotation.x = -PI * 0.5
    _cone.position = Vector3(0, lens_y, lens_z - 0.01 - cone_length * 0.5)
    _cone_material = _material(Color(0.22, 0.84, 0.91, 0.12), true)
    _cone_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    _cone_material.cull_mode = BaseMaterial3D.CULL_DISABLED
    _cone.material_override = _cone_material
    _cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    pivot.add_child(_cone)
    health = HealthComponent.new()
    health.name = "HealthComponent"
    health.max_health = config.camera_health
    health.auto_regen_enabled = false
    health.auto_process = false
    health.credits_kills = false
    add_child(health)
    hitbox = Hitbox.new()
    hitbox.name = "Hitbox"
    hitbox.zone = DamageInfo.ZONE_BODY
    hitbox.health = health
    var shape := BoxShape3D.new()
    shape.size = Vector3(0.4, 0.36, 0.65)
    var collider := CollisionShape3D.new()
    collider.shape = shape
    collider.position = Vector3(0, 0, -0.2)
    hitbox.add_child(collider)
    pivot.add_child(hitbox)
    health.died.connect(destroy)
    _apply_rotation()
    _refresh_look()


## Whole CCTV model (mount, housing, cable) turns with the sweep, like a pan head.
func _cctv_model() -> bool:
    if not ResourceLoader.exists(CCTV_MODEL):
        return false
    var scene := load(CCTV_MODEL) as PackedScene
    if scene == null:
        return false
    var model := scene.instantiate() as Node3D
    model.name = "CCTV"
    model.scale = Vector3.ONE * CCTV_SCALE
    model.rotation.y = -PI * 0.5
    pivot.add_child(model)
    set_meta("local_asset", CCTV_MODEL)
    return true


func _greybox() -> void:
    var mount := MeshInstance3D.new()
    var mount_mesh := BoxMesh.new()
    mount_mesh.size = Vector3(0.12, 0.3, 0.12)
    mount.mesh = mount_mesh
    mount.position = Vector3(0, 0.18, 0)
    mount.material_override = _material(Color("26313d"))
    add_child(mount)
    var housing := MeshInstance3D.new()
    var housing_mesh := BoxMesh.new()
    housing_mesh.size = Vector3(0.3, 0.26, 0.55)
    housing.mesh = housing_mesh
    housing.position = Vector3(0, 0, -0.2)
    housing.material_override = _material(Color("8fa3b8"))
    pivot.add_child(housing)


func _physics_process(delta: float) -> void:
    if auto_process:
        step(delta)


func state_name(value: int = state) -> String:
    return NAMES[value] if value >= 0 and value < NAMES.size() else "?"


func is_operational() -> bool:
    return state == State.ACTIVE or state == State.ALERT


func lens_position() -> Vector3:
    return pivot.global_transform * Vector3(0, 0, -0.52)


func view_forward() -> Vector3:
    return -pivot.global_transform.basis.z.normalized()


## One step of real time (scaled by the world clock). Public for deterministic tests.
func step(delta: float) -> void:
    if not is_operational() or not is_finite(delta) or delta <= 0.0:
        return
    var dt := WorldClock.world_delta(delta)
    var player := _target_player()
    var point: Variant = EnemyPerception.visible_player_point(get_world_3d().direct_space_state, lens_position(),
            view_forward(), player, config.camera_fov_deg, config.camera_range_m)
    if point != null and PublicZone.blends_in(get_tree(), player):
        point = null  # D-107 · customers on the public floor are not suspects
    sees_player = point != null
    if sees_player:
        var distance := lens_position().distance_to(point)
        awareness = minf(1.0, awareness + dt / maxf(0.01, config.camera_detect_time_at(distance)))
        _track(player.global_position, dt)
        if awareness >= 1.0 and state == State.ACTIVE:
            _set_state(State.ALERT)
            spot_count += 1
            spotted.emit(self, player.global_position)
    else:
        awareness = maxf(0.0, awareness - dt * config.camera_decay_per_s)
        if state == State.ALERT and awareness <= 0.0:
            _set_state(State.ACTIVE)
        _sweep(dt)
    _apply_rotation()
    _refresh_look()


## Turned off by its neutralized panel (or a future hack): it stops seeing for the attempt.
func disable() -> void:
    if state == State.DESTROYED or state == State.DISABLED:
        return
    awareness = 0.0
    sees_player = false
    _set_state(State.DISABLED)
    _refresh_look()


func destroy() -> void:
    if state == State.DESTROYED:
        return
    awareness = 0.0
    sees_player = false
    hitbox.set_deferred(&"collision_layer", 0)
    pivot.rotation.x = deg_to_rad(-70.0)
    _set_state(State.DESTROYED)
    _refresh_look()


func _sweep(dt: float) -> void:
    var half := deg_to_rad(config.camera_sweep_deg) * 0.5
    var limit := half + deg_to_rad(config.camera_track_extra_deg)
    yaw_offset = clampf(yaw_offset, -limit, limit)
    if absf(yaw_offset) > half:
        # back inside the arc after tracking, then resume the sweep
        yaw_offset = move_toward(yaw_offset, signf(yaw_offset) * half, deg_to_rad(config.camera_sweep_speed_deg_s) * dt)
        sweep_dir = -signf(yaw_offset)
        return
    yaw_offset += sweep_dir * deg_to_rad(config.camera_sweep_speed_deg_s) * dt
    if absf(yaw_offset) >= half:
        yaw_offset = signf(yaw_offset) * half
        sweep_dir = -sweep_dir


func _track(point: Vector3, dt: float) -> void:
    var to := point - global_position
    if Vector2(to.x, to.z).length_squared() < 0.0001:
        return
    var wanted := wrapf(atan2(-to.x, -to.z) - base_yaw, -PI, PI)
    var limit := deg_to_rad(config.camera_sweep_deg) * 0.5 + deg_to_rad(config.camera_track_extra_deg)
    yaw_offset = move_toward(yaw_offset, clampf(wanted, -limit, limit), deg_to_rad(config.camera_track_speed_deg_s) * dt)


func _apply_rotation() -> void:
    if pivot == null or state == State.DESTROYED:
        return
    pivot.rotation = Vector3(deg_to_rad(config.camera_pitch_deg), base_yaw + yaw_offset, 0.0)


func _set_state(next: int) -> void:
    if next == state:
        return
    state = next
    state_changed.emit(self, next)


func _target_player() -> PlayerController:
    if _player == null or not is_instance_valid(_player):
        _player = get_tree().get_first_node_in_group(&"player") as PlayerController if is_inside_tree() else null
    return _player


func _refresh_look() -> void:
    if _lens_material == null:
        return
    var color := Color("39d6e8")
    match state:
        State.ALERT:
            color = Color("ff3b3b")
        State.DISABLED, State.DESTROYED:
            color = Color("2a2f36")
        _:
            if awareness > 0.0:
                color = Color("ffc23d")
    _lens_material.albedo_color = color
    _lens_material.emission = color
    _cone_material.albedo_color = Color(color.r, color.g, color.b, 0.12)
    _cone.visible = is_operational()


func _material(color: Color, glow: bool = false) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    if glow:
        mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        mat.emission_enabled = true
        mat.emission = color
    return mat

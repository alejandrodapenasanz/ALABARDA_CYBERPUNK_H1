class_name DamageProjectile
extends Node3D
## H06 · Travelling damage. Each step ray-casts the segment it moves through, so fast projectiles
## never tunnel through thin walls or hitboxes. Damages at most one target, then frees itself.

signal impacted(collider: Object, applied: float)

@export var speed_mps := 30.0
@export var lifetime_s := 3.0

var info: DamageInfo
var direction := Vector3.FORWARD
var exclude: Array[RID] = []
var age := 0.0
var finished := false
## Bullet-type projectiles can be turned back by the katana stance (D-033). Future explosive or
## energy projectiles set this to false.
var deflectable := true
var deflected := false


func launch(from: Vector3, toward: Vector3, damage: DamageInfo, excluded: Array[RID] = []) -> void:
    global_position = from
    direction = toward.normalized() if toward.length_squared() > 0.0001 else Vector3.FORWARD
    info = damage
    exclude = excluded


func _ready() -> void:
    var mesh_instance := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.08
    sphere.height = 0.16
    mesh_instance.mesh = sphere
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color("ff8a3d")
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    mesh_instance.material_override = mat
    add_child(mesh_instance)


func _physics_process(delta: float) -> void:
    step(delta)


## Moves one step of real time; the world clock scales it (Dead Eye, H09). Public for tests.
func step(delta: float) -> void:
    if finished or not is_finite(delta) or delta <= 0.0:
        return
    delta = WorldClock.world_delta(delta)
    age += delta
    var from := global_position
    var to := from + direction * speed_mps * delta
    var query := PhysicsRayQueryParameters3D.create(from, to, Hitscan.MASK, exclude)
    query.collide_with_areas = true
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if not hit.is_empty():
        global_position = hit.position
        var applied := 0.0
        if hit.collider is Hitbox and deflectable and (hit.collider as Hitbox).deflector != null                 and (hit.collider as Hitbox).deflector.try_deflect(self, hit.position):
            return  # redirected: keeps flying from the contact point with its new owner/direction
        if hit.collider is Hitbox and info != null:
            var contact := info.for_zone(info.hit_zone, 1.0, hit.position)
            contact.direction = direction
            applied = (hit.collider as Hitbox).receive_hit(contact, hit.position)
        _finish(hit.collider, applied)
        return
    global_position = to
    if age >= lifetime_s:
        _finish(null, 0.0)


## Katana deflection: new direction, new owner (kills are credited to it) and its exclusions.
## B3: the exclusions are REPLACED, so a shot deflected back can hit the enemy that fired it
## (its RIDs were excluded only while it was the owner).
func redirect(new_direction: Vector3, new_source: Node, extra_exclude: Array[RID]) -> void:
    if new_direction.length_squared() < 0.0001 or not new_direction.is_finite():
        return
    direction = new_direction.normalized()
    deflected = true
    exclude = extra_exclude.duplicate()
    if info != null:
        info.source = new_source


func _finish(collider: Object, applied: float) -> void:
    finished = true
    impacted.emit(collider, applied)
    queue_free()

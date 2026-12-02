class_name Hitbox
extends Area3D
## H06 · Damage zone (body, head...) forwarding hits to a HealthComponent with a zone multiplier.
## Lives on physics layer 4 (PhysicsLayers.HITBOX) and is only hit by hitscan/projectile queries.
## Head multiplier 2.0 is PROVISIONAL_VALUE / PENDING_PLAYTEST (same for every weapon in H07).
## Head hitboxes join the "head_hitboxes" group (Aimbot, H09). An optional `deflector` (the player)
## may turn back deflectable projectiles before damage (katana stance, D-033).

const HEAD_MULTIPLIER_PROVISIONAL := 2.0
const HEAD_GROUP := &"head_hitboxes"

@export var zone: StringName = DamageInfo.ZONE_BODY
@export var multiplier := 1.0
@export var health_path: NodePath

var health: HealthComponent
## Object with try_deflect(projectile, at: Vector3) -> bool, or null.
var deflector: Object = null


func _ready() -> void:
    collision_layer = PhysicsLayers.HITBOX
    collision_mask = 0
    monitoring = false
    monitorable = true
    if health == null and not health_path.is_empty():
        health = get_node_or_null(health_path) as HealthComponent
    if zone == DamageInfo.ZONE_HEAD:
        add_to_group(HEAD_GROUP)


## World-space centre of the zone (its first collision shape), e.g. the head the Aimbot aims at.
## The Area3D node itself may sit at the owner's origin with the shape offset below it.
func aim_point() -> Vector3:
    for child in get_children():
        if child is CollisionShape3D:
            return (child as CollisionShape3D).global_position
    return global_position


## Returns HP removed. Disabled or orphan hitboxes absorb nothing.
func receive_hit(info: DamageInfo, at: Vector3 = Vector3.ZERO) -> float:
    if health == null or info == null or not is_finite(multiplier) or multiplier < 0.0:
        return 0.0
    return health.apply_damage(info.for_zone(zone, multiplier, at))

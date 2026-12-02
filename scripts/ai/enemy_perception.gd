class_name EnemyPerception
extends RefCounted
## H10 · Shared perception helpers for enemies and security cameras. Pure math + one physics ray:
## a point is seen when it is inside range, inside the view cone and nothing of the WORLD layer
## (walls, cover, closed geometry) crosses the segment. Bodies of other enemies/the player and
## hitboxes never block sight, so partial cover is decided only by real geometry.

const SIGHT_MASK := PhysicsLayers.WORLD


static func in_view_cone(eye: Vector3, forward: Vector3, point: Vector3, fov_deg: float, range_m: float) -> bool:
    var to_point := point - eye
    var distance := to_point.length()
    if not is_finite(distance) or distance > range_m:
        return false
    if distance < 0.001:
        return true
    if forward.length_squared() < 0.000001 or fov_deg >= 360.0:
        return fov_deg >= 360.0
    return forward.angle_to(to_point) <= deg_to_rad(fov_deg) * 0.5


static func has_line_of_sight(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3,
        exclude: Array[RID] = []) -> bool:
    if space == null or not from.is_finite() or not to.is_finite():
        return false
    var query := PhysicsRayQueryParameters3D.create(from, to, SIGHT_MASK, exclude)
    query.collide_with_areas = false
    return space.intersect_ray(query).is_empty()


static func can_see(space: PhysicsDirectSpaceState3D, eye: Vector3, forward: Vector3, point: Vector3,
        fov_deg: float, range_m: float, exclude: Array[RID] = []) -> bool:
    return in_view_cone(eye, forward, point, fov_deg, range_m) and has_line_of_sight(space, eye, point, exclude)


## Points of the player an observer may see: head (camera) and chest. Any visible point counts,
## so a player half behind low cover is still visible while a wall hides both.
static func player_points(player: PlayerController) -> Array[Vector3]:
    var points: Array[Vector3] = []
    if player == null or not is_instance_valid(player):
        return points
    points.append(player.camera.global_position)
    points.append(player.global_position + Vector3(0, 0.1, 0))
    return points


## Returns the first visible player point, or null.
static func visible_player_point(space: PhysicsDirectSpaceState3D, eye: Vector3, forward: Vector3,
        player: PlayerController, fov_deg: float, range_m: float, exclude: Array[RID] = []) -> Variant:
    if player == null or not is_instance_valid(player) or player.is_dead():
        return null
    for point in player_points(player):
        if can_see(space, eye, forward, point, fov_deg, range_m, exclude):
            return point
    return null

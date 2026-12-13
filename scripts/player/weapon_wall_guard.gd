extends RefCounted
## D-030/D-036 · World-only envelope of the EQUIPPED weapon, separate from the body capsule.
## D-037: camera turns freely; contact temporarily folds the weapon toward the chest.
## Its normal mount, geometry/materials and attack animations are preserved and restored.
## Primitive weapons use mesh bounds plus Model translation keys. The local revolver uses the
## weapon-only skinned bounds sampled across all source clips, plus the holster translation.
## First-person hands are visual; the player capsule handles the body, not this weapon hull.
## Unarmed: the shape is disabled, the body capsule alone collides.

const ANGLE_STEP := 0.02
const TRANSLATION_CLEARANCE := 0.005
const POSE_ANGLE_STEP := 0.08

var body: CharacterBody3D
var weapon: Weapon
var camera: Camera3D
var collider: CollisionShape3D
var world_body: CharacterBody3D
var points := PackedVector3Array()
var sweep := ConvexPolygonShape3D.new()
var query := PhysicsShapeQueryParameters3D.new()
var pose_query := PhysicsShapeQueryParameters3D.new()
var resting_pose := Transform3D.IDENTITY
var folded_pose := Transform3D.IDENTITY


func _init(player: CharacterBody3D, equipped: Weapon, view: Camera3D) -> void:
    body = player
    camera = view
    world_body = CharacterBody3D.new()
    world_body.name = "WeaponWorldBody"
    world_body.collision_layer = 0
    world_body.collision_mask = PhysicsLayers.WORLD
    body.add_child(world_body)
    collider = CollisionShape3D.new()
    collider.name = "WeaponWallShape"
    world_body.add_child(collider)
    query.shape = sweep
    query.collision_mask = PhysicsLayers.WORLD
    query.exclude = [body.get_rid()]
    pose_query.collision_mask = PhysicsLayers.WORLD
    pose_query.exclude = [body.get_rid()]
    pose_query.margin = 0.00001
    set_weapon(equipped)


func set_weapon(equipped: Weapon) -> void:
    if is_instance_valid(weapon):
        weapon.transform = resting_pose
    weapon = equipped
    if weapon == null:
        points = PackedVector3Array()
        collider.shape = null
        collider.disabled = true
        return
    resting_pose = weapon.transform
    points = _animation_envelope(weapon)
    folded_pose = _folded_for(points)
    var shape := ConvexPolygonShape3D.new()
    shape.points = points
    collider.shape = shape
    pose_query.shape = shape
    collider.disabled = false
    if weapon.rigged_viewmodel != null:
        # A newly equipped rig has no previous visible pose to sweep from. Start safely tucked
        # when its complete animation envelope cannot fit the normal mount (e.g. looking down).
        pose_query.transform = weapon.global_transform
        if not body.get_world_3d().direct_space_state.intersect_shape(pose_query, 1).is_empty():
            var tucked := body.global_transform * folded_pose
            pose_query.transform = tucked
            if body.get_world_3d().direct_space_state.intersect_shape(pose_query, 1).is_empty():
                weapon.global_transform = tucked
    sync_shape()


func _folded_for(vertices: PackedVector3Array) -> Transform3D:
    var folded_basis := Basis(Vector3.RIGHT, PI * 0.5)
    var bounds := AABB(folded_basis * vertices[0], Vector3.ZERO)
    for point in vertices:
        bounds = bounds.expand(folded_basis * point)
    return Transform3D(folded_basis, Vector3(0.10, -0.05, -0.02) - bounds.get_center())


func _animation_envelope(source: Weapon) -> PackedVector3Array:
    if source.rigged_viewmodel != null:
        # Imported holster clips are already part of the offline envelope. Only a
        # procedural holster adds a separate translation to the entire Model node.
        var vertices := PackedVector3Array()
        var bounds: AABB = source.rigged_viewmodel.bounds
        var holster := source.animation_player.get_animation(&"holster")
        var translates_model := holster.find_track(NodePath("Model:position"), Animation.TYPE_VALUE) >= 0
        var holster_start := bounds
        # D-066. The revolver's holster translates only idle1 frame 0. Translating
        # the entire reload/draw envelope as well can trap the model against the floor.
        if source.rigged_viewmodel is Weapon.RevolverViewmodel:
            var idle: AABB = source.rigged_viewmodel.holster_start_bounds
            if idle.has_volume():
                holster_start = idle
                holster_start.position += source.data.viewmodel_offset
        for corner in range(8):
            vertices.append(bounds.get_endpoint(corner))
            if translates_model:
                vertices.append(holster_start.get_endpoint(corner) + source.data.draw_pose)
        return vertices
    # Weapon animations translate Model along linear segments. The convex hull of all mesh
    # corners at their key poses contains every in-between pose too.
    var poses: Array[Vector3] = [Vector3.ZERO]
    for animation_name in source.animation_player.get_animation_list():
        var animation := source.animation_player.get_animation(animation_name)
        for track in range(animation.get_track_count()):
            if animation.track_get_type(track) != Animation.TYPE_VALUE \
                    or animation.track_get_path(track) != NodePath("Model:position"):
                continue
            for key in range(animation.track_get_key_count(track)):
                var pose: Vector3 = animation.track_get_key_value(track, key)
                if not poses.has(pose):
                    poses.append(pose)
    var vertices := PackedVector3Array()
    for child in source.model.get_children():
        var mesh := child as MeshInstance3D
        if mesh == null:
            continue
        for pose in poses:
            for corner in range(8):
                vertices.append(pose + mesh.transform * mesh.get_aabb().get_endpoint(corner))
    return vertices


func sync_shape() -> void:
    if weapon == null:
        return
    _fit_pose(weapon.global_transform)
    collider.transform = body.global_transform.affine_inverse() * weapon.global_transform


## Keep native capsule movement/floor handling. If its path would put the weapon through
## the world, replay that displacement with both collision bodies, choosing the first hit.
## The capsule still blocks enemies; the weapon body and angular sweep only see WORLD.
func move_and_slide() -> void:
    var before := body.global_position
    body.move_and_slide()
    if weapon == null:
        return
    var motion := body.global_position - before
    var start := world_body.global_transform
    start.origin = before
    if not world_body.test_move(start, motion):
        return
    body.global_position = before
    for step in range(body.max_slides):
        var capsule_hit := body.move_and_collide(motion, true, body.safe_margin)
        var weapon_hit := world_body.move_and_collide(motion, true, body.safe_margin)
        var hit := capsule_hit
        if weapon_hit != null and (hit == null or
                weapon_hit.get_travel().length_squared() < hit.get_travel().length_squared()):
            hit = weapon_hit
        if hit == null:
            body.global_position += motion
            break
        body.global_position += hit.get_travel()
        var normal := hit.get_normal()
        if hit == weapon_hit:
            # Keep a clearance when the next segment is tangent to the wall; otherwise
            # the physics solver's contact tolerance can leave a mesh slightly inside.
            body.global_position += normal * TRANSLATION_CLEARANCE
        body.velocity = body.velocity.slide(normal)
        motion = hit.get_remainder().slide(normal)
        if motion.is_zero_approx():
            break


func turn(yaw_delta: float, pitch_delta: float) -> void:
    _turn_axis(clampf(yaw_delta, -TAU, TAU), true)
    _turn_axis(pitch_delta, false)
    sync_shape()


func _turn_axis(angle: float, yaw: bool) -> void:
    if is_zero_approx(angle):
        return
    var node: Node3D = body if yaw else camera
    if weapon == null:
        _rotate(node, angle, yaw)
        return
    var steps := maxi(1, ceili(absf(angle) / ANGLE_STEP))
    var step := angle / steps
    for part in range(steps):
        var start := weapon.global_transform
        _rotate(node, step, yaw)
        _fit_pose(start)


## Try the original mount first, then progressively tuck the same model into the player's
## free body space. The swept animation envelope must be clear throughout the transition.
## If geometry leaves no route, hold the last safe world pose; never lock the camera.
func _fit_pose(start: Transform3D) -> void:
    var normal := camera.global_transform * resting_pose
    if _pose_path_clear(start, normal):
        weapon.global_transform = normal
        return
    var tucked := body.global_transform * folded_pose
    for amount in range(1, 11):
        var candidate := normal.interpolate_with(tucked, amount / 10.0)
        if _pose_path_clear(start, candidate):
            weapon.global_transform = candidate
            return
    weapon.global_transform = start


func _pose_path_clear(start: Transform3D, finish: Transform3D) -> bool:
    # Reject occupied destinations with the cached hull before building any swept hulls.
    pose_query.transform = finish
    if not body.get_world_3d().direct_space_state.intersect_shape(pose_query, 1).is_empty():
        return false
    var angle := start.basis.get_rotation_quaternion().angle_to(finish.basis.get_rotation_quaternion())
    var steps := maxi(1, ceili(angle / POSE_ANGLE_STEP))
    var previous := start
    for part in range(1, steps + 1):
        var next := start.interpolate_with(finish, float(part) / steps)
        if _arc_blocked(previous, next, previous.origin, angle / steps):
            return false
        previous = next
    return true


func _rotate(node: Node3D, angle: float, yaw: bool) -> void:
    if yaw:
        node.rotate_y(angle)
    else:
        node.rotate_x(angle)


func _arc_blocked(start: Transform3D, finish: Transform3D, pivot: Vector3, angle: float) -> bool:
    var vertices := PackedVector3Array()
    var radius := 0.0
    for point in points:
        var from := start * point
        vertices.append(from - body.global_position)
        vertices.append(finish * point - body.global_position)
        radius = maxf(radius, from.distance_to(pivot))
    sweep.points = vertices
    query.transform = Transform3D(Basis.IDENTITY, body.global_position)
    # Arc-to-chord distance <= radius * angle^2 / 8. Inflate the swept hull by that
    # bound: checking just the endpoint would miss a fast rotation across a thin wall.
    query.margin = radius * angle * angle * 0.125 + 0.00001
    return not body.get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


## True if the envelope of `candidate` at its current pose would overlap world geometry.
func would_overlap(candidate: Weapon) -> bool:
    if candidate == null:
        return false
    var probe := PhysicsShapeQueryParameters3D.new()
    var shape := ConvexPolygonShape3D.new()
    shape.points = _animation_envelope(candidate)
    probe.shape = shape
    probe.transform = candidate.global_transform
    probe.collision_mask = PhysicsLayers.WORLD
    probe.exclude = [body.get_rid()]
    var space := body.get_world_3d().direct_space_state
    var blocked := not space.intersect_shape(probe, 1).is_empty()
    # D-049 allows drawing a rig tucked in when looking down at a pickup. A wall
    # still blocks a new assignment (D-034), even if the folded model would fit.
    if blocked and candidate.rigged_viewmodel != null and camera.global_basis.z.y > 0.0:
        var contact := space.get_rest_info(probe)
        if contact.is_empty() or contact.normal.dot(body.up_direction) < cos(body.floor_max_angle):
            return true
        probe.transform = body.global_transform * _folded_for(shape.points)
        blocked = not space.intersect_shape(probe, 1).is_empty()
    return blocked

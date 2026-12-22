class_name EnemyRagdoll
extends Node
## D-087: physical death shared by the supplied ninja and the provisional enemies/boss.
## Built only on death. World-only collision avoids blocking players and combat rays.
## Joint limits, masses and impact strengths are visual tuning, pending creator review.

var skeleton: Skeleton3D
var simulator: PhysicalBoneSimulator3D
var bodies: Array[RagdollBone] = []
var pelvis: RagdollBone
var head: RagdollBone
var started := false
var impact_direction := Vector3.ZERO
var _quiet_time := 0.0
var _support_hand: RagdollBone


func from_ninja(rig: Skeleton3D) -> void:
    skeleton = rig
    # D-086 locks the support hand to the hilt while alive. Restore anatomical parenting
    # at death and release the prop, preserving both global rest and current pose.
    _reparent_bone("Right hand_029", "Right elbow_028")
    _reparent_bone("prop_katana_025", "_rootJoint")
    _make_simulator()
    pelvis = _segment("Pelvis_01", "Spine_02", 0.14, 12.0)
    _segment("Spine_02", "Chest_03", 0.14, 12.0, 20.0)
    _segment("Chest_03", "Neck_04", 0.16, 16.0, 20.0)
    head = _segment("Head_05", "Head_end_053", 0.105, 5.0, 35.0)
    for side: String in ["Left", "Right"]:
        var left := side == "Left"
        var arm := side + (" arm_07" if left else " arm_027")
        var elbow := side + (" elbow_08" if left else " elbow_028")
        var hand := side + (" hand_09" if left else " hand_029")
        var leg := side + (" leg_045" if left else " leg_049")
        var knee := side + (" knee_046" if left else " knee_050")
        var foot := side + (" foot_047" if left else " foot_051")
        var toe := side + (" toe_048" if left else " toe_052")
        _segment(arm, elbow, 0.065, 2.5, 65.0)
        var forearm := _segment(elbow, hand, 0.055, 1.8)
        _hinge(forearm, arm, elbow, hand, 145.0)
        var palm := _local_capsule(hand, Vector3(0, 0.055, 0), 0.05, 0.14, 0.7, 30.0)
        if not left:
            _support_hand = palm
        _segment(leg, knee, 0.085, 7.0, 50.0)
        var shin := _segment(knee, foot, 0.065, 4.0)
        _hinge(shin, leg, knee, foot, 135.0)
        _segment(foot, toe, 0.055, 1.0, 25.0)
    # The supplied sword is skinned entirely to prop_katana_025; its local +Y is the blade.
    _local_capsule("prop_katana_025", Vector3(0, 0.39, 0), 0.025, 1.02, 1.0)
    simulator.modification_processed.connect(_sync_support_hand)


func from_greybox(visual: Node3D, height: float, radius: float) -> void:
    var parts: Array[MeshInstance3D] = []
    for child in visual.get_children():
        if child is MeshInstance3D and child.visible and child.mesh is BoxMesh:
            parts.append(child)
    skeleton = Skeleton3D.new()
    skeleton.name = "DeathSkeleton"
    visual.add_child(skeleton)
    _new_bone("Pelvis", -1, Vector3(0, height * 0.42, 0))
    _new_bone("Chest", 0, Vector3(0, height * 0.58, 0))
    _new_bone("Head", 1, Vector3(0, height - 0.35, 0))
    for side: float in [-1.0, 1.0]:
        var prefix := "Left" if side < 0 else "Right"
        var x := side * radius * 0.4
        var thigh := _new_bone(prefix + "Thigh", 0, Vector3(x, height * 0.42, 0))
        _new_bone(prefix + "Shin", thigh, Vector3(x, height * 0.21, 0))
    _make_simulator()
    pelvis = _simple_box("Pelvis", Vector3(radius * 1.25, height * 0.15, radius), Vector3.ZERO, 12.0)
    var chest := _simple_box("Chest", Vector3(radius * 1.5, height * 0.35, radius), Vector3(0, height * 0.05, 0), 28.0, 25.0)
    head = _simple_box("Head", Vector3(0.34, 0.34, 0.34), Vector3(0, 0.17, 0), 5.0, 35.0)
    var legs := {}
    for prefix: String in ["Left", "Right"]:
        legs[prefix + "Thigh"] = _simple_box(prefix + "Thigh", Vector3(radius * 0.5, height * 0.20, radius * 0.5),
            Vector3(0, -height * 0.105, 0), 7.0, 50.0)
        var shin := _simple_box(prefix + "Shin", Vector3(radius * 0.5, height * 0.20, radius * 0.5),
            Vector3(0, -height * 0.105, 0), 4.0)
        _set_hinge(shin, -skeleton.global_basis.x, 0.0, 135.0)
        legs[prefix + "Shin"] = shin
    for part in parts:
        var size: Vector3 = (part.mesh as BoxMesh).size
        if part.position.y < height * 0.3 and size.y > height * 0.3:
            _split_leg(part, legs)
        else:
            part.reparent(head if part.position.y > height * 0.84 else chest, true)


func start(info: DamageInfo, inherited_velocity: Vector3, facing: Vector3) -> void:
    if started:
        return
    started = true
    simulator.physical_bones_start_simulation()
    impact_direction = -facing
    if info != null:
        if info.direction.is_finite() and info.direction.length_squared() > 0.001:
            impact_direction = info.direction.normalized()
        elif is_instance_valid(info.source) and info.source is Node3D:
            var away := pelvis.global_position - (info.source as Node3D).global_position
            away.y = 0.0
            if away.length_squared() > 0.001:
                impact_direction = away.normalized()
    # A bounded reaction transfers momentum without launching bodies across the room.
    var strength := clampf(info.amount * 0.12, 3.0, 10.0) if info != null else 3.0
    for body in bodies:
        body.linear_velocity = inherited_velocity.limit_length(5.0)
        body.clock_scale = WorldClock.scale
    var struck := head if info != null and info.hit_zone == DamageInfo.ZONE_HEAD else bodies[1]
    struck.apply_central_impulse(impact_direction * strength * WorldClock.scale)


func _physics_process(delta: float) -> void:
    if not started:
        return
    for body in bodies:
        # Gravity integration leaves a small downward velocity at contacts. Require a
        # full second of low motion before sleeping the whole articulated body together.
        if body.linear_velocity.length() > 0.22 * WorldClock.scale \
                or body.angular_velocity.length() > 0.25 * WorldClock.scale:
            _quiet_time = 0.0
            return
    _quiet_time += WorldClock.world_delta(delta)
    if _quiet_time >= 1.0:
        for body in bodies:
            PhysicsServer3D.body_set_state(body.get_rid(), PhysicsServer3D.BODY_STATE_SLEEPING, true)
        _quiet_time = 0.0


func corpse_position() -> Vector3:
    return pelvis.global_position


func _sync_support_hand() -> void:
    # The imported hand index precedes its restored anatomical parent. Godot applies
    # physical poses by index, so apply this one again after the forearm, before skinning.
    var pose := skeleton.global_transform.affine_inverse() * _support_hand.global_transform \
        * _support_hand.body_offset.affine_inverse()
    skeleton.set_bone_global_pose(_support_hand.get_bone_id(), pose)


func _make_simulator() -> void:
    skeleton.force_update_all_bone_transforms()
    simulator = PhysicalBoneSimulator3D.new()
    simulator.name = "DeathPhysics"
    skeleton.add_child(simulator)


func _reparent_bone(bone_name: String, parent_name: String) -> void:
    var bone := skeleton.find_bone(bone_name)
    var parent := skeleton.find_bone(parent_name)
    var rest := skeleton.get_bone_global_rest(bone)
    var pose := skeleton.get_bone_global_pose(bone)
    skeleton.set_bone_parent(bone, parent)
    skeleton.set_bone_rest(bone, skeleton.get_bone_global_rest(parent).affine_inverse() * rest)
    var local := skeleton.get_bone_global_pose(parent).affine_inverse() * pose
    skeleton.set_bone_pose_position(bone, local.origin)
    skeleton.set_bone_pose_rotation(bone, local.basis.get_rotation_quaternion())
    skeleton.set_bone_pose_scale(bone, local.basis.get_scale())
    skeleton.force_update_all_bone_transforms()


func _segment(bone_name: String, end_name: String, radius: float, weight: float, cone := 0.0) -> RagdollBone:
    var rest := skeleton.get_bone_global_rest(skeleton.find_bone(bone_name))
    var end := skeleton.get_bone_global_rest(skeleton.find_bone(end_name)).origin
    var length := rest.origin.distance_to(end)
    var local_end := rest.affine_inverse() * end
    var offset := Transform3D(Basis(Quaternion(Vector3.UP, local_end.normalized())), local_end * 0.5)
    var shape := CapsuleShape3D.new()
    shape.radius = radius
    shape.height = maxf(radius * 2.0, length * 0.95)
    return _body(bone_name, offset, shape, weight, cone)


func _local_capsule(bone_name: String, center: Vector3, radius: float, length: float,
        weight: float, cone := 0.0) -> RagdollBone:
    var shape := CapsuleShape3D.new()
    shape.radius = radius
    shape.height = length
    return _body(bone_name, Transform3D(Basis.IDENTITY, center), shape, weight, cone)


func _simple_box(bone_name: String, size: Vector3, center: Vector3, weight: float, cone := 0.0) -> RagdollBone:
    var shape := BoxShape3D.new()
    shape.size = size
    return _body(bone_name, Transform3D(Basis.IDENTITY, center), shape, weight, cone)


func _body(bone_name: String, offset: Transform3D, shape: Shape3D, weight: float, cone: float) -> RagdollBone:
    var body := RagdollBone.new()
    body.name = bone_name.replace(" ", "_")
    body.set("bone_name", bone_name)
    body.mass = weight
    body.collision_layer = 0
    body.collision_mask = PhysicsLayers.WORLD
    body.body_offset = offset
    var collider := CollisionShape3D.new()
    collider.shape = shape
    body.add_child(collider)
    simulator.add_child(body)
    bodies.append(body)
    if cone > 0.0:
        # Limited 6DOF sockets avoid the cone solver's instability in deeply bent poses.
        body.joint_type = PhysicalBone3D.JOINT_TYPE_6DOF
        for axis: String in ["x", "y", "z"]:
            var limit := minf(cone, 25.0) if axis == "y" else cone
            var prefix := "joint_constraints/" + axis + "/"
            body.set(prefix + "linear_limit_enabled", true)
            body.set(prefix + "linear_limit_lower", 0.0)
            body.set(prefix + "linear_limit_upper", 0.0)
            body.set(prefix + "angular_limit_enabled", true)
            body.set(prefix + "angular_limit_lower", -limit)
            body.set(prefix + "angular_limit_upper", limit)
    return body


func _hinge(body: RagdollBone, upper: String, joint: String, end: String, maximum: float) -> void:
    var a := skeleton.get_bone_global_pose(skeleton.find_bone(upper)).origin
    var b := skeleton.get_bone_global_pose(skeleton.find_bone(joint)).origin
    var c := skeleton.get_bone_global_pose(skeleton.find_bone(end)).origin
    var u := (b - a).normalized()
    var v := (c - b).normalized()
    var axis := u.cross(v)
    if axis.length_squared() < 0.001:
        axis = Vector3.RIGHT
    var bend := rad_to_deg(u.angle_to(v))
    _set_hinge(body, skeleton.global_basis * axis.normalized(), -bend, maximum - bend)


func _set_hinge(body: RagdollBone, axis: Vector3, lower: float, upper: float) -> void:
    # Hinges rotate about local Z. Both joint frames are created in the current pose.
    var local_axis := body.global_basis.inverse() * axis
    var joint := body.joint_offset
    joint.basis = Basis(Quaternion(Vector3.BACK, local_axis.normalized()))
    body.joint_offset = joint
    body.joint_type = PhysicalBone3D.JOINT_TYPE_HINGE
    body.set("joint_constraints/angular_limit_enabled", true)
    body.set("joint_constraints/angular_limit_lower", lower)
    body.set("joint_constraints/angular_limit_upper", upper)


func _new_bone(bone_name: String, parent: int, position: Vector3) -> int:
    var index := skeleton.get_bone_count()
    skeleton.add_bone(bone_name)
    skeleton.set_bone_parent(index, parent)
    var rest := Transform3D(Basis.IDENTITY, position)
    if parent >= 0:
        rest = skeleton.get_bone_global_rest(parent).affine_inverse() * rest
    skeleton.set_bone_rest(index, rest)
    skeleton.set_bone_pose_position(index, rest.origin)
    return index


func _split_leg(part: MeshInstance3D, legs: Dictionary) -> void:
    var size: Vector3 = (part.mesh as BoxMesh).size
    var both := absf(part.position.x) < 0.01
    var sides := [-1.0, 1.0] if both else [signf(part.position.x)]
    for side in sides:
        for half in [-1.0, 1.0]:
            var piece := MeshInstance3D.new()
            var mesh := BoxMesh.new()
            mesh.size = Vector3(size.x * (0.5 if both else 1.0), size.y * 0.5, size.z)
            piece.mesh = mesh
            piece.material_override = part.material_override
            part.get_parent().add_child(piece)
            piece.transform = part.transform
            piece.position.y += half * size.y * 0.25
            if both:
                piece.position.x += side * size.x * 0.25
            var prefix := "Left" if side < 0 else "Right"
            piece.reparent(legs[prefix + ("Thigh" if half > 0 else "Shin")], true)
    part.hide()

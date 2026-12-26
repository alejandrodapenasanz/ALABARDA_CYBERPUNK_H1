class_name HealSyringe
extends Node3D
## D-106 · Manual heal (hold E) shown in first person: the left hand brings an adrenaline syringe
## (A-034, creator-declared licence) up to the chest and holds it there while HP is recovered, then
## lowers it out of view. Visual only: ManualHeal keeps every rule and number (H08).
## A-008 arms in the pistol pose with the right arm folded away; the syringe rides the left hand bone.

const FirstPersonArms := preload("res://scripts/combat/first_person_arms.gd")
const SYRINGE := "res://resources/art_samples/attrezzo/adrenaline_syringe.glb"
const MOUNT := Transform3D(Basis.IDENTITY, Vector3(0.32, -0.28, -0.55))  # WeaponSlots.MOUNT
const RAISE_S := 0.18
## Syringe length in metres and its turn in the hand (needle towards the chest).
const SYRINGE_LENGTH := 0.15
const SYRINGE_TURN := Vector3(-1.2, 0.0, 0.0)
const SYRINGE_OFFSET := Vector3(0.0, 0.03, -0.02)
## Where the left hand goes in camera space (metres: x right, y up, -z forward) and the arm's turn:
## lowered below the view, and at the chest (low, a little left of centre, syringe towards the body).
const LOWERED_TURN := Vector3(-0.6, 0.0, 0.0)
const LOWERED_HAND := Vector3(-0.14, -0.62, -0.3)
const CHEST_TURN := Vector3(0.35, 0.25, 0.0)
const CHEST_HAND := Vector3(-0.1, -0.23, -0.33)

## 0 lowered and hidden, 1 at the chest.
var amount := 0.0
var holder: Node3D
var skeleton: Skeleton3D
var syringe: Node3D
var _pulse := 0.0
## Left hand position in the arms' own space (the pose moves the arms so this lands on the target).
var _hand := Vector3.ZERO


func _ready() -> void:
    name = "HealSyringe"
    transform = MOUNT
    holder = Node3D.new()
    holder.name = "Model"
    add_child(holder)
    FirstPersonArms.attach(holder, &"pistol_suppressed", false)
    var arms := holder.get_node_or_null("FirstPersonArms") as Node3D
    if arms != null:
        for node in arms.find_children("*", "Skeleton3D", true, false):
            skeleton = node
            break
    if skeleton != null:
        var right := skeleton.find_bone("shoulder.R")
        if right >= 0:
            skeleton.set_bone_pose_scale(right, Vector3.ONE * 0.001)
        _attach_syringe()
        var bone := skeleton.find_bone("hand.L")
        if bone >= 0:
            var to_holder := _to(holder, skeleton)
            _hand = to_holder * skeleton.get_bone_global_pose(bone).origin
    holder.transform = arm_pose(0.0)
    visible = false


func _attach_syringe() -> void:
    if not ResourceLoader.exists(SYRINGE):
        return
    var attachment := BoneAttachment3D.new()
    attachment.name = "LeftHand"
    attachment.bone_name = "hand.L"
    skeleton.add_child(attachment)
    var model := (load(SYRINGE) as PackedScene).instantiate() as Node3D
    var box := OfficeProps.bounds(model)
    var longest := maxf(box.size.z, maxf(box.size.x, box.size.y))
    var pivot := Node3D.new()
    pivot.name = "Syringe"
    pivot.position = SYRINGE_OFFSET
    pivot.rotation = SYRINGE_TURN
    pivot.scale = Vector3.ONE * (SYRINGE_LENGTH / longest if longest > 0.0 else 1.0)
    model.position = -box.get_center()
    pivot.add_child(model)
    attachment.add_child(pivot)
    for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
        mesh.extra_cull_margin = 2.0
    syringe = pivot


## Called every physics frame by the player with ManualHeal's state (healing = HP recovered this tick).
func tick(delta: float, healing: bool) -> void:
    if not is_finite(delta) or delta < 0.0:
        return
    amount = move_toward(amount, 1.0 if healing else 0.0, delta / RAISE_S)
    _pulse = _pulse + delta * 9.0 if healing else 0.0
    visible = amount > 0.0
    if visible and holder != null:
        var current := arm_pose(amount)
        # a small press of the plunger while it injects
        current.origin.z += 0.01 * sin(_pulse) * amount
        holder.transform = current


## Arm transform (in this node's space, the weapon mount) for `t`: 0 lowered, 1 at the chest, eased.
func arm_pose(t: float) -> Transform3D:
    var k := ease(clampf(t, 0.0, 1.0), -2.0)
    var turn := Basis.from_euler(LOWERED_TURN).slerp(Basis.from_euler(CHEST_TURN), k)
    var hand_in_mount := MOUNT.affine_inverse() * LOWERED_HAND.lerp(CHEST_HAND, k)
    return Transform3D(turn, hand_in_mount - turn * _hand)


static func _to(ancestor: Node, node: Node) -> Transform3D:
    var result := Transform3D.IDENTITY
    while node != null and node != ancestor:
        if node is Node3D:
            result = (node as Node3D).transform * result
        node = node.get_parent()
    return result


func is_raised() -> bool:
    return amount >= 1.0

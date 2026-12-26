class_name WeaponPickup
extends StaticBody3D
## Training weapons on the ground, including the temporary pistol variants.

signal picked_up(weapon_id: StringName, success: bool)

var weapon_id: StringName
var prompt := ""


func _ready() -> void:
    add_to_group(&"interactable")
    add_to_group(&"weapon_pickup")
    collision_layer = PhysicsLayers.PICKUP
    collision_mask = 0
    var data := WeaponSlots.data_for(weapon_id)
    var title := data.display_name
    if data.id == &"pistol_suppressed":
        title = WeaponSlots.RANGE_PISTOLS.get(StringName(data.pistol_model.to_lower()), title)
    prompt = "F  ·  PICK UP %s INTO THE SELECTED SLOT" % title
    var preview := Weapon.new()
    preview.data = data
    preview.first_person = false
    add_child(preview)
    preview.process_mode = Node.PROCESS_MODE_DISABLED
    var bounds := AABB()
    var first := true
    for part in data.parts():
        var box := AABB(part.pos - part.size * 0.5, part.size)
        bounds = box if first else bounds.merge(box)
        first = false
    # Use the centred world mesh of the selected D-059/D-060 variant.
    var variant := data.id == &"rifle_suppressed" or preview.static_bounds.has_volume() or (
        data.id == &"pistol_suppressed" and data.pistol_model in ["HEAVY_PISTOL", "HUDSON"])
    if variant and preview.model.has_meta("local_asset"):
        var first_mesh := true
        for child in preview.model.get_children():
            if child is MeshInstance3D:
                var box: AABB = child.transform * child.get_aabb()
                bounds = box if first_mesh else bounds.merge(box)
                first_mesh = false
    preview.position = Vector3(-bounds.get_center().x, 0.04 - bounds.position.y, -bounds.get_center().z)
    var shape := BoxShape3D.new()
    shape.size = bounds.size + Vector3(0.12, 0.12, 0.12)
    var collider := CollisionShape3D.new()
    collider.shape = shape
    collider.position = bounds.get_center() + preview.position
    add_child(collider)
    var label := Label3D.new()
    label.text = "%s\nF · pick up" % title
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.position = Vector3(0, bounds.size.y + 0.45, 0)
    label.font_size = 30
    add_child(label)


func interact(actor: Node) -> void:
    var player := actor as PlayerController
    var success := player != null and player.pick_up_weapon(weapon_id)
    picked_up.emit(weapon_id, success)
    if success:
        collision_layer = 0
        queue_free()

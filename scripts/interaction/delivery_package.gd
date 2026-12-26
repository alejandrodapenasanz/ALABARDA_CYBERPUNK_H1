class_name DeliveryPackage
extends StaticBody3D
## B5 · H17 · Physical package of one delivery (SaveData.deliveries entry `key`): weapon crate, upgrade
## case or firmware USB mailer. F picks it up (hands), F again places it on the workbench or drops it.
## PICKUP layer: an F target that never blocks movement or weapon clearance. All rules (what can be
## picked, placed, assembled) live in DeliveryBay and GameState; this node is the visible object.
## Geometry: H04 transit case (A-013, original) for crates, primitives for the USB mailer; tints and
## scale per instance only.

const CASE_PATH := "res://resources/art_kit/transit_case.glb"
const HOME_VIDEO := preload("res://resources/art_samples/font/HomeVideo-Regular.ttf")
## D-106 · USB Stick (A-033, ZwiebelGames, CC BY 4.0): authored about 3.5 units long; 0.025 = ~9 cm.
const USB_STICK := "res://resources/art_samples/attrezzo/usb_stick.glb"
const USB_STICK_SCALE := 0.025

var key := ""
var kind := ""
var item_id := ""
var display_name := ""
## Owning DeliveryBay (untyped on purpose: avoids a script type cycle bay <-> package).
var bay: Node
var prompt: String:
    get:
        return "F  ·  PICK UP PACKAGE: %s" % display_name
var _lid: Node3D
var _preview: Node3D
var _label: Label3D


func _ready() -> void:
    add_to_group(&"interactable")
    add_to_group(&"delivery_package")
    collision_layer = PhysicsLayers.PICKUP
    collision_mask = 0
    var size := Vector3(0.4, 0.16, 0.3) if kind == SaveData.KIND_FIRMWARE else Vector3(0.75, 0.55, 0.5)
    if kind == SaveData.KIND_WEAPON:
        size = Vector3(1.05, 0.34, 0.5)
    var shape := BoxShape3D.new()
    shape.size = size + Vector3(0.08, 0.08, 0.08)
    var collider := CollisionShape3D.new()
    collider.shape = shape
    collider.position = Vector3(0, size.y * 0.5, 0)
    add_child(collider)
    if kind == SaveData.KIND_FIRMWARE:
        _build_usb_mailer(size)
    else:
        _build_crate(size)
    _label = Label3D.new()
    _label.font = HOME_VIDEO
    _label.font_size = 32
    _label.pixel_size = 0.004
    _label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    _label.text = display_name
    _label.position = Vector3(0, size.y + 0.25, 0)
    add_child(_label)


func _build_crate(size: Vector3) -> void:
    var scene: PackedScene = load(CASE_PATH)
    var crate: Node3D = scene.instantiate() if scene != null else Node3D.new()
    crate.scale = Vector3(size.x / 0.71, size.y / 0.49, size.z / 0.5325)  # case: 0.71 x 0.49 (h) x 0.5325 m
    add_child(crate)
    var tint := Color("c9a46a") if kind == SaveData.KIND_WEAPON else Color("8fb3a8")
    for mesh in crate.find_children("*", "MeshInstance3D", true, false):
        for index in range(mesh.mesh.get_surface_count()):
            var surface := mesh.get_active_material(index) as BaseMaterial3D
            if surface != null:
                var copy := surface.duplicate() as BaseMaterial3D
                copy.albedo_color = copy.albedo_color * tint
                copy.roughness = maxf(copy.roughness, 0.78)
                mesh.set_surface_override_material(index, copy)
    _lid = _box(Vector3(0, size.y + 0.02, 0), Vector3(size.x * 0.98, 0.04, size.z * 0.98), Color("3b4148"))


func _build_usb_mailer(size: Vector3) -> void:
    _box(Vector3(0, size.y * 0.5, 0), size, Color("2c4a4a"))
    _box(Vector3(0, size.y + 0.005, 0), Vector3(size.x * 0.7, 0.01, 0.05), Color("3fd0a0"), true)
    # D-106 · the firmware travels on a real USB stick lying on the mailer (box fallback if missing).
    _lid = OfficeProps.spawn(self, USB_STICK, Vector3(0.04, size.y + 0.01, 0.04), 0.35, USB_STICK_SCALE)
    if _lid == null:
        _lid = _box(Vector3(0, size.y + 0.03, 0), Vector3(0.12, 0.03, 0.05), Color("d8ffe9"), true)
    else:
        _lid.name = "UsbStick"


func _box(pos: Vector3, size: Vector3, tint: Color, glow: bool = false) -> MeshInstance3D:
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    var material := StandardMaterial3D.new()
    material.albedo_color = tint
    material.roughness = 0.85
    if glow:
        material.emission_enabled = true
        material.emission = tint
    mesh.material_override = material
    mesh.position = pos
    add_child(mesh)
    return mesh


## Visible assembly progress: the lid opens on the first step and the weapon shows from the second.
func show_progress(step: int, total: int) -> void:
    if _lid != null and kind != SaveData.KIND_FIRMWARE:
        _lid.visible = step == 0
    if kind == SaveData.KIND_WEAPON and step >= 2 and _preview == null:
        var preview := Weapon.new()
        preview.data = WeaponSlots.data_for(StringName(item_id))
        preview.rotation.y = -PI * 0.5
        preview.position = Vector3(0, 0.45, 0)
        add_child(preview)
        preview.process_mode = Node.PROCESS_MODE_DISABLED
        _preview = preview
    if _label != null:
        _label.text = display_name if total <= 1 else "%s\nassembly %d/%d" % [display_name, step, total]


func set_held(held: bool) -> void:
    collision_layer = 0 if held else PhysicsLayers.PICKUP
    if _label != null:
        _label.visible = not held


func interact(actor: Node) -> void:
    if bay != null:
        bay.pick_up(self, actor)


func drop(actor: Node) -> void:
    if bay != null:
        bay.drop(self, actor)

class_name HideoutStation
extends StaticBody3D
## B5 · H16 · Interactable point of the safehouse (PC, arsenal wall, showcase, workbench, door...).
## Same contract as every interactable (group "interactable", interact(actor), F per D-027; E is never
## used here). It has no mesh of its own: the visible prop is built next to it, this body only gives a
## readable collider for the interaction ray (walls still block it: first hit wins). The HUD reads
## `prompt` every frame, so a station can describe its current state (e.g. the next assembly step).

signal used(success: bool)

## Fixed prompt, used when no provider is set.
@export var prompt_text := ""
@export var size := Vector3(1.0, 1.0, 1.0)
## Optional `func() -> String` for a prompt that depends on state.
var prompt_provider: Callable
## `func(actor: Node) -> bool`.
var action: Callable
## B5 · H17 · Optional `func(item: Node) -> bool`: whether F with an object in the hands goes to this
## station (e.g. the workbench takes a package) instead of dropping the object.
var accepts: Callable
var interaction_count := 0
var last_success := false

var prompt: String:
    get:
        return String(prompt_provider.call()) if prompt_provider.is_valid() else prompt_text


func _ready() -> void:
    add_to_group(&"interactable")
    collision_layer = PhysicsLayers.WORLD
    collision_mask = 0
    var shape := BoxShape3D.new()
    shape.size = size
    var collider := CollisionShape3D.new()
    collider.shape = shape
    add_child(collider)


func accepts_carried(item: Node) -> bool:
    return accepts.is_valid() and bool(accepts.call(item))


func interact(actor: Node) -> void:
    interaction_count += 1
    last_success = bool(action.call(actor)) if action.is_valid() else false
    used.emit(last_success)

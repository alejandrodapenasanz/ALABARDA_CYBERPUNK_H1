class_name ActionConsole
extends InteractableSwitch
## Training-arena console that runs `action(actor) -> bool` on F (D-027). Used by the armory
## (H07, change the weapon of the equipped slot) and the ultimate selector (H09) until the real
## arsenal of H18 exists. Not a final prop: primitives only.

signal used(success: bool)

var action: Callable
var last_success := false


func interact(actor: Node) -> void:
    interaction_count += 1
    last_success = bool(action.call(actor)) if action.is_valid() else false
    is_on = last_success
    _refresh_look()
    used.emit(last_success)

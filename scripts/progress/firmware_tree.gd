class_name FirmwareTree
extends Resource
## H14 · Firmware perk tree: branches, prerequisites (must be a DAG), costs and effects.
## No limit on how many perks can be bought (D-006). Validation rejects unknown prerequisites, cycles,
## duplicated ids, non-positive costs and effects outside ProgressEffects (no HP/energy/dash stats exist
## there, so the tree cannot touch the approved limits of the two bars).

const BRANCHES: Array[String] = ["REFLEX", "ASSAULT", "SYSTEM"]

@export var nodes: Array = []


func node(id: String) -> FirmwareNode:
    for item in nodes:
        if item is FirmwareNode and item.id == id:
            return item
    return null


func ids() -> PackedStringArray:
    var result := PackedStringArray()
    for item in nodes:
        result.append(item.id)
    return result


func branch_nodes(branch: String) -> Array:
    return nodes.filter(func(item): return item.branch == branch)


func validation_errors() -> Array[String]:
    var errors: Array[String] = []
    var seen := {}
    for item in nodes:
        if not item is FirmwareNode:
            errors.append("every entry must be a FirmwareNode")
            continue
        if item.id == "" or seen.has(item.id):
            errors.append("duplicated or empty id '%s'" % item.id)
        seen[item.id] = true
        if not BRANCHES.has(item.branch):
            errors.append("%s: unknown branch %s" % [item.id, item.branch])
        if item.cost <= 0:
            errors.append("%s: cost must be > 0" % item.id)
        if item.effects.is_empty():
            errors.append("%s: needs at least one effect" % item.id)
        for effect in item.effects:
            var problem := ProgressEffects.effect_error(effect)
            if problem != "":
                errors.append("%s: %s" % [item.id, problem])
    for item in nodes:
        if not item is FirmwareNode:
            continue
        for requirement in item.requires:
            if not seen.has(requirement):
                errors.append("%s requires unknown %s" % [item.id, requirement])
    if errors.is_empty() and _has_cycle():
        errors.append("prerequisites contain a cycle")
    return errors


## Kahn's algorithm: true when some nodes can never be reached.
func _has_cycle() -> bool:
    var pending := {}
    for item in nodes:
        pending[item.id] = item.requires.size()
    var ready: Array = pending.keys().filter(func(id): return pending[id] == 0)
    var visited := 0
    while not ready.is_empty():
        var current: String = ready.pop_back()
        visited += 1
        for item in nodes:
            if item.requires.has(current):
                pending[item.id] -= 1
                if pending[item.id] == 0:
                    ready.append(item.id)
    return visited != nodes.size()

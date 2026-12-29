class_name PublicZone
extends Node3D
## D-107 · Public area of a level (casino floor, club floor): the player passes for a customer while the
## weapon is holstered (unarmed). Guards and cameras see the player there without reacting; with a weapon
## drawn, or once a guard is already in combat, they react as anywhere else. Like SteamZone, a box in
## world space; hidden (inactive) floors do not count.

const GROUP := &"public_zone"

@export var size := Vector3(10, 4, 10)


func _ready() -> void:
    add_to_group(GROUP)


func contains(world_point: Vector3) -> bool:
    var local := world_point - global_position
    return absf(local.x) <= size.x * 0.5 and absf(local.z) <= size.z * 0.5 and local.y >= -0.5 \
            and local.y <= size.y


## True when `player` stands in a public zone with no weapon drawn (customers are not suspects).
static func blends_in(tree: SceneTree, player: PlayerController) -> bool:
    if tree == null or player == null or player.weapon != null:
        return false
    for node in tree.get_nodes_in_group(GROUP):
        var zone := node as PublicZone
        if zone != null and zone.is_visible_in_tree() and zone.contains(player.global_position):
            return true
    return false

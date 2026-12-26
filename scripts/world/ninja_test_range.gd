class_name NinjaTestRange
extends Node3D
## D-104 · One repeatable training opponent, separate from the contract and its rewards.

const BASE := preload("res://resources/enemies/squishy.tres")
const SPAWN := Vector3(-14, 0.05, -15)

var enemy: NinjaEnemy
var reset_console: ActionConsole


func _ready() -> void:
    reset_console = ActionConsole.new()
    reset_console.position = Vector3(-14, 1.1, -8)
    reset_console.prompt = "F  ·  NINJA: reset opponent"
    reset_console.action = func(_actor: Node) -> bool: return reset_enemy()
    add_child(reset_console)
    var label := Label3D.new()
    label.text = "NINJA // TEST ENEMY\nF · reset"
    label.position = Vector3(0, 0.9, 0)
    label.font_size = 40
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    reset_console.add_child(label)
    reset_enemy()


func reset_enemy() -> bool:
    if is_instance_valid(enemy):
        # Detach immediately so reset never leaves two active opponents in the same frame.
        remove_child(enemy)
        enemy.queue_free()
    for child in get_children():
        if child is DamageProjectile:
            child.queue_free()
        elif child is EnemyBlood:
            child.clear()
    enemy = NinjaEnemy.new()
    enemy.name = "Ninja"
    enemy.archetype = BASE.duplicate()
    enemy.archetype.display_name = "NINJA"
    enemy.archetype.vision_range_m = 10.0
    enemy.archetype.can_raise_alarm = false
    enemy.position = SPAWN
    enemy.patrol_points = [SPAWN, Vector3(-17, 0.05, -15)]
    add_child(enemy)
    return true

class_name WorldClock
extends RefCounted
## H09 · World time scale, separate from the player's clock. Dead Eye sets it to 0.5 (D-009): world
## systems (projectiles, hazards, turret, target respawn and future AI) multiply their delta by it,
## while the player, camera and its weapon animations keep real time. Engine.time_scale is NOT used,
## because it would slow the player too. Always restore with reset() (the ultimate does it on end,
## on death and when it leaves the tree).

static var scale := 1.0


static func world_delta(delta: float) -> float:
    return delta * scale


static func set_scale(value: float) -> void:
    if is_finite(value) and value > 0.0 and value <= 1.0:
        scale = value


static func reset() -> void:
    scale = 1.0

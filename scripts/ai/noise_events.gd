class_name NoiseEvents
extends RefCounted
## H11 · Noise delivery without an autoload: every listener (enemies) is in LISTENER_GROUP and
## implements hear_noise(origin, radius_m, kind, source). The listener decides with can_hear():
## inside the radius scaled by its hearing, halved (wall_attenuation) when geometry is in between.

const LISTENER_GROUP := &"noise_listeners"
const WEAPON := &"weapon"
const STEP := &"step"
const DASH := &"dash"
const LAND := &"land"


static func broadcast(tree: SceneTree, origin: Vector3, radius_m: float, kind: StringName, source: Node = null) -> int:
    if tree == null or not origin.is_finite() or not is_finite(radius_m) or radius_m <= 0.0:
        return 0
    var count := 0
    for listener in tree.get_nodes_in_group(LISTENER_GROUP):
        if listener != source and listener.has_method(&"hear_noise"):
            listener.hear_noise(origin, radius_m, kind, source)
            count += 1
    return count


static func effective_radius(radius_m: float, hearing: float, occluded: bool, wall_attenuation: float) -> float:
    if not is_finite(radius_m) or not is_finite(hearing) or radius_m <= 0.0 or hearing <= 0.0:
        return 0.0
    return radius_m * hearing * (clampf(wall_attenuation, 0.0, 1.0) if occluded else 1.0)


static func can_hear(distance: float, radius_m: float, hearing: float, occluded: bool, wall_attenuation: float) -> bool:
    return is_finite(distance) and distance >= 0.0 \
            and distance <= effective_radius(radius_m, hearing, occluded, wall_attenuation)

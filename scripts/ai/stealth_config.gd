class_name StealthConfig
extends Resource
## H11 · Noise the player makes, in metres of audible radius for an enemy with hearing 1.0.
## All PROVISIONAL_VALUE / PENDING_PLAYTEST (P-003). Suppressed weapons and walking are quiet on
## purpose (Ninja), loud firearms and sprinting carry far (Tank). A wall between the source and the
## listener multiplies the radius by `wall_attenuation` (limited acoustic propagation).

@export var weapon_radius_m: Dictionary = {
    &"katana": 3.0, &"pistol_suppressed": 6.0, &"rifle_suppressed": 9.0,
    &"chainsword": 12.0, &"revolver": 35.0, &"shotgun_double": 40.0, &"uzi": 30.0,
}
@export var default_weapon_radius_m := 20.0
@export var walk_step_radius_m := 1.5
@export var sprint_step_radius_m := 8.0
@export var walk_step_interval_s := 0.5
@export var sprint_step_interval_s := 0.35
@export var dash_radius_m := 6.0
@export var land_radius_m := 5.0
## Minimum fall speed (m/s) for a landing to be heard.
@export var land_min_speed_mps := 7.0
@export_range(0.0, 1.0) var wall_attenuation := 0.5


func weapon_radius(id: StringName) -> float:
    var value: Variant = weapon_radius_m.get(id, default_weapon_radius_m)
    return float(value) if (value is float or value is int) and is_finite(float(value)) and float(value) >= 0.0 \
            else default_weapon_radius_m


func validation_errors() -> Array[String]:
    var errors: Array[String] = []
    for key in ["default_weapon_radius_m", "walk_step_radius_m", "sprint_step_radius_m", "dash_radius_m",
            "land_radius_m", "land_min_speed_mps"]:
        var value: float = get(key)
        if not is_finite(value) or value < 0.0:
            errors.append("%s must be finite and >= 0" % key)
    for key in ["walk_step_interval_s", "sprint_step_interval_s"]:
        var value: float = get(key)
        if not is_finite(value) or value <= 0.0:
            errors.append("%s must be finite and > 0" % key)
    if not is_finite(wall_attenuation) or wall_attenuation < 0.0 or wall_attenuation > 1.0:
        errors.append("wall_attenuation must be within 0..1")
    for id in weapon_radius_m:
        var value: Variant = weapon_radius_m[id]
        if not (value is float or value is int) or not is_finite(float(value)) or float(value) < 0.0:
            errors.append("weapon_radius_m[%s] must be a finite number >= 0" % id)
    return errors

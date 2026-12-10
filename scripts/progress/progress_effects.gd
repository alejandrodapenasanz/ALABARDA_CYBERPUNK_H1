class_name ProgressEffects
extends RefCounted
## H13/H14/H15 · Translates persistent progress into gameplay data for ONE attempt:
## difficulty profile + INSTALLED firmware (H14) + INSTALLED physical upgrades (H15).
## It is rebuilt from SaveData every time a scene starts, and only ever produces DUPLICATES of the base
## Resources (WeaponData, EnemyArchetype, SecurityConfig, StealthConfig). Nothing is applied
## incrementally, so purchases without installation, respec, save/load or a retry can never leave an
## orphan buff: removing an entry from SaveData removes its effect at the next build.
##
## Effect format (data in firmware/upgrade Resources): {stat, target, op, value}
##   op "mul" multiplies, op "set" replaces. Sets are applied first (sorted by source id), then muls,
##   so the result never depends on installation order.
##   Weapon stats (target = weapon id, "melee", "firearm" or "all"): see WEAPON_STATS.
##   Global stats (target "global"): see GLOBAL_STATS.

const WEAPON_STATS: Array[String] = ["damage", "reload_anim_s", "recovery_anim_s", "draw_anim_s",
        "spread_deg", "magazine_size", "deflect_cone_deg", "armor_damage_scale"]
const GLOBAL_STATS: Array[String] = ["footstep_noise", "enemy_detect_time", "camera_detect_time",
        "alarm_arm_time", "alert_radius", "network_ghost_charges", "tactical_reload_s"]
const GLOBAL_DEFAULTS := {"footstep_noise": 1.0, "enemy_detect_time": 1.0, "camera_detect_time": 1.0,
        "alarm_arm_time": 1.0, "alert_radius": 1.0, "network_ghost_charges": 0.0, "tactical_reload_s": 0.0}
const WEAPON_TARGET_GROUPS: Array[String] = ["melee", "firearm", "all"]

var difficulty: DifficultyProfile
## [{source, stat, target, op, value}]
var effects: Array = []
var sources: PackedStringArray = []


func _init(profile: DifficultyProfile = null) -> void:
    difficulty = profile if profile != null else DifficultyProfile.load_profile(SaveData.DEFAULT_DIFFICULTY)


## Validates one effect dictionary. Returns "" when valid.
static func effect_error(effect: Variant) -> String:
    if not effect is Dictionary:
        return "effect must be an object"
    var stat: Variant = effect.get("stat")
    var target: Variant = effect.get("target")
    var op: Variant = effect.get("op")
    var value: Variant = effect.get("value")
    if not (op == "mul" or op == "set"):
        return "op must be mul or set"
    if not (value is float or value is int) or not is_finite(float(value)) or float(value) < 0.0:
        return "value must be a finite number >= 0"
    if op == "mul" and float(value) <= 0.0:
        return "mul value must be > 0"
    if target == "global":
        return "" if GLOBAL_STATS.has(stat) else "unknown global stat %s" % stat
    if not WEAPON_STATS.has(stat):
        return "unknown weapon stat %s" % stat
    if not (WEAPON_TARGET_GROUPS.has(target) or WeaponSlots.CATALOG.has(StringName(str(target)))):
        return "unknown weapon target %s" % target
    return ""


func add_source(source_id: String, source_effects: Array) -> void:
    if sources.has(source_id):
        return  # one application per installed item, whatever the caller does
    sources.append(source_id)
    for effect in source_effects:
        if effect_error(effect) != "":
            push_warning("ProgressEffects: invalid effect ignored in %s: %s" % [source_id, effect_error(effect)])
            continue
        effects.append({"source": source_id, "stat": effect.stat, "target": String(effect.target),
                "op": effect.op, "value": float(effect.value)})
    effects.sort_custom(func(a, b): return a.source < b.source)


func global(stat: String) -> float:
    return _resolve(GLOBAL_DEFAULTS.get(stat, 1.0), func(e): return e.target == "global" and e.stat == stat)


func _resolve(base: float, matches: Callable) -> float:
    var value := base
    for effect in effects:
        if effect.op == "set" and matches.call(effect):
            value = effect.value
    for effect in effects:
        if effect.op == "mul" and matches.call(effect):
            value *= effect.value
    return value


func _weapon_match(data: WeaponData, stat: String) -> Callable:
    var id := String(data.id)
    var group := "firearm" if data.is_firearm() else "melee"
    return func(e): return e.stat == stat and (e.target == id or e.target == group or e.target == "all")


## Copy of `base` with every weapon effect applied. `base` is never modified.
func weapon_data(base: WeaponData) -> WeaponData:
    if base == null:
        return null
    var data: WeaponData = base.duplicate(true)
    for stat in WEAPON_STATS:
        var value := _resolve(float(base.get(stat)), _weapon_match(base, stat))
        if stat == "magazine_size":
            data.magazine_size = maxi(int(roundf(value)), base.magazine_size if base.magazine_size < 1 else 1)
        else:
            data.set(stat, value)
    data.holster_anim_s = base.holster_anim_s * data.draw_anim_s / base.draw_anim_s
    data.hit_time_s = minf(base.hit_time_s, data.attack_anim_s * 0.9)
    return data


func archetype(base: EnemyArchetype) -> EnemyArchetype:
    var data: EnemyArchetype = base.duplicate(true)
    data.max_health = base.max_health * difficulty.enemy_health_scale
    data.attack_damage = base.attack_damage * difficulty.enemy_damage_scale
    var detect := difficulty.enemy_detect_time_scale * global("enemy_detect_time")
    data.detect_time_near_s = base.detect_time_near_s * detect
    data.detect_time_far_s = base.detect_time_far_s * detect
    data.comm_radius_m = base.comm_radius_m * global("alert_radius")
    return data


## B6 · H20 · The boss follows the same difficulty scales as the guards (health, damage). Firmware has no
## boss-specific effect. Copy only: the base Resource is never modified.
func boss(base: Resource) -> Resource:
    var data: Resource = base.duplicate(true)
    data.set(&"max_health", float(base.get(&"max_health")) * difficulty.enemy_health_scale)
    data.set(&"shuriken_damage", float(base.get(&"shuriken_damage")) * difficulty.enemy_damage_scale)
    data.set(&"slash_damage", float(base.get(&"slash_damage")) * difficulty.enemy_damage_scale)
    return data


func security(base: SecurityConfig) -> SecurityConfig:
    var data: SecurityConfig = base.duplicate(true)
    var detect := difficulty.camera_detect_time_scale * global("camera_detect_time")
    data.camera_detect_time_near_s = base.camera_detect_time_near_s * detect
    data.camera_detect_time_far_s = base.camera_detect_time_far_s * detect
    data.alarm_arm_s = base.alarm_arm_s * global("alarm_arm_time")
    data.local_alert_radius_m = base.local_alert_radius_m * global("alert_radius")
    return data


func stealth(base: StealthConfig) -> StealthConfig:
    var data: StealthConfig = base.duplicate(true)
    var scale := global("footstep_noise")
    data.walk_step_radius_m = base.walk_step_radius_m * scale
    data.sprint_step_radius_m = base.sprint_step_radius_m * scale
    data.land_radius_m = base.land_radius_m * scale
    return data


func ghost_charges() -> int:
    return int(roundf(global("network_ghost_charges")))


func tactical_reload_s() -> float:
    return global("tactical_reload_s")

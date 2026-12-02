class_name EnemyArchetype
extends Resource
## H10 · Configurable data of one enemy archetype (squishy, ranged/tirador, tank). Every number here
## is PROVISIONAL_VALUE / PENDING_PLAYTEST (P-001/P-003): they make the greybox playable, they are
## not approved balance. HP/armor start from the BALANCE_PROVISIONAL hypotheses (60 / 80 / 150+100).
## Perception and brain timings live here too so every AI variable is editable per archetype (H11).

enum Attack { MELEE, PROJECTILE, SLAM }

@export var id: StringName = &"squishy"
@export var display_name := "SQUISHY"

@export_group("Health")
@export var max_health := 60.0
@export var armor := 0.0

@export_group("Movement")
@export var walk_speed_mps := 2.2
@export var run_speed_mps := 5.0
@export var turn_rad_per_s := 6.0
@export var patrol_wait_s := 1.0
@export var body_radius_m := 0.4
@export var body_height_m := 1.8

@export_group("Perception")
@export var vision_range_m := 18.0
@export var vision_fov_deg := 100.0
## Time to fill awareness when the player is right next to / at the edge of the vision range.
@export var detect_time_near_s := 0.35
@export var detect_time_far_s := 2.2
## Awareness lost per second when the stimulus is gone (no instant reset).
@export var awareness_decay_per_s := 0.35
@export var hearing_multiplier := 1.0
## Suspicious enemies that keep a partial stimulus walk to it after this time (H11).
@export var suspicious_investigate_after_s := 1.2

@export_group("Memory and search (H11)")
@export var memory_s := 4.0
@export var investigate_look_s := 3.0
@export var search_s := 10.0
@export var search_radius_m := 5.0
## While searching the enemy stays primed: awareness never decays below this, so seeing the player
## again during the search reacquires faster than a first contact.
@export_range(0.0, 1.0) var search_awareness_floor := 0.5
## Each search that ends without contact raises the alert level: faster detection on later patrols.
@export var alert_detect_bonus := 0.5
@export var max_alert_level := 3

@export_group("Attack")
@export var attack: Attack = Attack.MELEE
@export var attack_damage := 15.0
@export var attack_range_m := 1.8
## Telegraph (wind-up) before the hit/shot: the window that rewards dodging.
@export var windup_s := 0.55
@export var cooldown_s := 1.0
## Ranged: distance it tries to keep; the aim freezes this long before the shot (dodgeable).
@export var preferred_distance_m := 0.0
@export var aim_freeze_s := 0.3
@export var projectile_speed_mps := 16.0
## Melee/slam: hit only inside this frontal cone (degrees) and attack range at the strike frame.
@export var strike_cone_deg := 100.0

@export_group("Security (H12)")
@export var can_raise_alarm := true
@export var comm_radius_m := 12.0

@export_group("Look")
@export var body_color := Color("8fa3b8")
@export var accent_color := Color("26313d")


func validation_errors() -> Array[String]:
    var errors: Array[String] = []
    for key in ["max_health", "walk_speed_mps", "run_speed_mps", "turn_rad_per_s", "body_radius_m",
            "body_height_m", "vision_range_m", "vision_fov_deg", "detect_time_near_s", "detect_time_far_s",
            "awareness_decay_per_s", "hearing_multiplier", "memory_s", "investigate_look_s", "search_s",
            "attack_damage", "attack_range_m", "windup_s", "cooldown_s", "projectile_speed_mps",
            "strike_cone_deg", "comm_radius_m"]:
        var value: float = get(key)
        if not is_finite(value) or value <= 0.0:
            errors.append("%s must be finite and > 0" % key)
    for key in ["armor", "patrol_wait_s", "suspicious_investigate_after_s", "search_radius_m",
            "alert_detect_bonus", "preferred_distance_m", "aim_freeze_s"]:
        var value: float = get(key)
        if not is_finite(value) or value < 0.0:
            errors.append("%s must be finite and >= 0" % key)
    if vision_fov_deg > 360.0:
        errors.append("vision_fov_deg must be <= 360")
    if detect_time_near_s > detect_time_far_s:
        errors.append("detect_time_near_s must be <= detect_time_far_s")
    if run_speed_mps < walk_speed_mps:
        errors.append("run_speed_mps must be >= walk_speed_mps")
    if aim_freeze_s > windup_s:
        errors.append("aim_freeze_s must be <= windup_s")
    if not is_finite(search_awareness_floor) or search_awareness_floor < 0.0 or search_awareness_floor >= 1.0:
        errors.append("search_awareness_floor must be within 0..1 (1 excluded)")
    if max_alert_level < 0:
        errors.append("max_alert_level must be >= 0")
    return errors


## Seconds of continuous sight needed to fully detect at `distance` (linear near→far).
func detect_time_at(distance: float) -> float:
    var t := clampf(distance / vision_range_m, 0.0, 1.0)
    return lerpf(detect_time_near_s, detect_time_far_s, t)

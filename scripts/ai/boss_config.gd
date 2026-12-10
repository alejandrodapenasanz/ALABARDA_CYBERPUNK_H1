class_name BossConfig
extends Resource
## B6 · H20 · Data of the Yakuza boss (resources/enemies/yakuza_boss.tres). Two phases with deterministic
## pattern cycles; phase 2 starts once when health falls to `phase_2_threshold` of the maximum.
## Health and damage are NORMAL values; difficulty scales copies (ProgressEffects.boss) like the guards.
## Every number is PROVISIONAL_VALUE / PENDING_PLAYTEST (P-001/P-003: boss patterns were not decided by the
## creator; this is Claude's proposal to make the fight playable and testable).
##
## Patterns: "fan" = N shurikens at once in a spread aimed at the player; "burst" = N shurikens one after
## another, each re-aimed; "dash" = telegraphed jump to the arena anchor farthest from the player.
## A player within `slash_range_m` when the boss picks its next move gets a telegraphed slash instead
## (the cycle does not advance). Every attack is telegraphed (lines / ground disc / glowing visor).

const PATTERNS: Array[String] = ["fan", "burst", "dash"]

@export var display_name := "OYABUN KAGE"
@export var max_health := 900.0
@export_range(0.05, 0.95) var phase_2_threshold := 0.5
@export var intro_s := 1.2
@export var phase_transition_s := 1.5
@export var move_speed_mps := 4.0
@export var phase_2_move_speed_mps := 5.5
@export var shuriken_damage := 12.0
@export var shuriken_speed_mps := 18.0
@export var phase_2_shuriken_speed_mps := 22.0
@export var fan_count := 3
@export var phase_2_fan_count := 5
@export var fan_spread_deg := 30.0
@export var phase_2_fan_spread_deg := 50.0
@export var burst_count := 3
@export var phase_2_burst_count := 5
@export var burst_interval_s := 0.25
@export var phase_2_burst_interval_s := 0.18
## Telegraph before each throw; the aim freezes `aim_freeze_s` before release (dodgeable, like the ranged guard).
@export var windup_s := 0.8
@export var phase_2_windup_s := 0.6
@export var aim_freeze_s := 0.25
@export var recovery_s := 1.4
@export var phase_2_recovery_s := 0.9
@export var dash_windup_s := 0.6
@export var dash_speed_mps := 14.0
@export var slash_range_m := 2.6
@export var slash_damage := 25.0
@export var slash_windup_s := 0.55
@export var slash_cone_deg := 100.0
@export var phase_1_patterns: Array[String] = ["fan", "burst"]
@export var phase_2_patterns: Array[String] = ["fan", "dash", "burst", "fan"]


func validation_errors() -> Array[String]:
    var errors: Array[String] = []
    for key in ["max_health", "intro_s", "phase_transition_s", "move_speed_mps", "phase_2_move_speed_mps",
            "shuriken_damage", "shuriken_speed_mps", "phase_2_shuriken_speed_mps", "fan_spread_deg",
            "phase_2_fan_spread_deg", "burst_interval_s", "phase_2_burst_interval_s", "windup_s", "phase_2_windup_s",
            "recovery_s", "phase_2_recovery_s", "dash_windup_s", "dash_speed_mps", "slash_range_m", "slash_damage",
            "slash_windup_s", "slash_cone_deg"]:
        var value: float = get(key)
        if not is_finite(value) or value <= 0.0:
            errors.append("%s must be finite and > 0" % key)
    for key in ["fan_count", "phase_2_fan_count", "burst_count", "phase_2_burst_count"]:
        if int(get(key)) < 1:
            errors.append("%s must be >= 1" % key)
    if not is_finite(phase_2_threshold) or phase_2_threshold <= 0.0 or phase_2_threshold >= 1.0:
        errors.append("phase_2_threshold must be between 0 and 1")
    if not is_finite(aim_freeze_s) or aim_freeze_s < 0.0 or aim_freeze_s >= minf(windup_s, phase_2_windup_s):
        errors.append("aim_freeze_s must be >= 0 and shorter than both windups")
    for list in [phase_1_patterns, phase_2_patterns]:
        if list.is_empty():
            errors.append("each phase needs at least one pattern")
        for pattern in list:
            if not PATTERNS.has(pattern):
                errors.append("unknown pattern %s" % pattern)
    if phase_1_patterns == phase_2_patterns:
        errors.append("phase 2 must change the pattern cycle")
    return errors

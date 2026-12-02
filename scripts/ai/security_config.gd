class_name SecurityConfig
extends Resource
## H12 · Tunables of the security layer (cameras, alarm panels, corpses, alert scope). Every number is
## PROVISIONAL_VALUE / PENDING_PLAYTEST (P-001/P-003): it makes the greybox playable, not approved balance.
##
## Scope rules (documented in GAME_DESIGN/BALANCE_PROVISIONAL):
## - LOCAL alert: a camera that fully detects the player notifies the enemies within
##   `local_alert_radius_m` of the camera; an enemy entering combat or finding a corpse notifies the
##   allies within its archetype `comm_radius_m`. Local alerts are reversible (search → return).
## - GENERAL alarm: an alarm panel that finishes arming (`alarm_arm_s`) alerts every enemy of the
##   network and stealth cannot be recovered for the rest of the attempt (D-003). It never persists
##   across a retry (the network is a scene node, not a static/autoload).

@export_group("Cameras")
@export var camera_range_m := 16.0
@export var camera_fov_deg := 60.0
## Total sweep arc around the mount direction and its speed.
@export var camera_sweep_deg := 90.0
@export var camera_sweep_speed_deg_s := 20.0
## While it sees the player the camera turns toward it at this speed (up to `camera_track_extra_deg`
## past the sweep arc).
@export var camera_track_speed_deg_s := 45.0
@export var camera_track_extra_deg := 30.0
@export var camera_pitch_deg := -25.0
@export var camera_detect_time_near_s := 0.8
@export var camera_detect_time_far_s := 2.0
@export var camera_decay_per_s := 0.5
@export var camera_health := 30.0

@export_group("Alarm")
## Time between a panel being triggered (camera link or a guard reaching it) and the general alarm.
## Interacting with the panel (F) during this window neutralizes it.
@export var alarm_arm_s := 3.0
@export var local_alert_radius_m := 14.0
## A guard only runs to a panel closer than this.
@export var runner_max_distance_m := 40.0

@export_group("Corpses")
@export var corpse_detect_range_m := 12.0
@export var corpse_check_interval_s := 0.2


func validation_errors() -> Array[String]:
    var errors: Array[String] = []
    for key in ["camera_range_m", "camera_fov_deg", "camera_sweep_speed_deg_s", "camera_track_speed_deg_s",
            "camera_detect_time_near_s", "camera_detect_time_far_s", "camera_decay_per_s", "camera_health",
            "alarm_arm_s", "local_alert_radius_m", "runner_max_distance_m", "corpse_detect_range_m",
            "corpse_check_interval_s"]:
        var value: float = get(key)
        if not is_finite(value) or value <= 0.0:
            errors.append("%s must be finite and > 0" % key)
    for key in ["camera_sweep_deg", "camera_track_extra_deg"]:
        var value: float = get(key)
        if not is_finite(value) or value < 0.0:
            errors.append("%s must be finite and >= 0" % key)
    if camera_fov_deg >= 180.0:
        errors.append("camera_fov_deg must be < 180")
    if camera_sweep_deg > 360.0:
        errors.append("camera_sweep_deg must be <= 360")
    if not is_finite(camera_pitch_deg) or absf(camera_pitch_deg) >= 90.0:
        errors.append("camera_pitch_deg must be within -90..90")
    if camera_detect_time_near_s > camera_detect_time_far_s:
        errors.append("camera_detect_time_near_s must be <= camera_detect_time_far_s")
    return errors


func camera_detect_time_at(distance: float) -> float:
    return lerpf(camera_detect_time_near_s, camera_detect_time_far_s, clampf(distance / camera_range_m, 0.0, 1.0))

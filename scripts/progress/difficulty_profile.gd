class_name DifficultyProfile
extends Resource
## H13 · One difficulty (easy / normal / hard). A configuration, not progress: changing it never touches
## credits, inventory or firmware (P-012). It scales enemies and security of each NEW attempt through
## ProgressEffects on duplicated Resources; the base archetypes/configs are never modified.
## Every multiplier is PROVISIONAL_VALUE / PENDING_PLAYTEST (P-001). Normal = 1.0 = the approved B3 data.

const PATHS := {
    "easy": "res://resources/difficulty/easy.tres",
    "normal": "res://resources/difficulty/normal.tres",
    "hard": "res://resources/difficulty/hard.tres",
}

@export var id: StringName = &"normal"
@export var display_name := "NORMAL"
@export var enemy_health_scale := 1.0
@export var enemy_damage_scale := 1.0
## Larger = enemies need longer to detect the player.
@export var enemy_detect_time_scale := 1.0
@export var camera_detect_time_scale := 1.0


static func load_profile(profile_id: String) -> DifficultyProfile:
    var resource_path: String = PATHS.get(profile_id, PATHS[SaveData.DEFAULT_DIFFICULTY])
    return load(resource_path) as DifficultyProfile


func validation_errors() -> Array[String]:
    var errors: Array[String] = []
    for key in ["enemy_health_scale", "enemy_damage_scale", "enemy_detect_time_scale", "camera_detect_time_scale"]:
        var value: float = get(key)
        if not is_finite(value) or value <= 0.0:
            errors.append("%s must be finite and > 0" % key)
    if not PATHS.has(String(id)):
        errors.append("id must be easy, normal or hard")
    return errors

class_name EnergyConfig
extends Resource
## H08/H09 · Energy, manual heal and ultimate data. energy_max 150 and ultimate threshold 100 are
## APPROVED_RULE (D-009/D-023). There is NO passive energy (D-027). Every rate, reward and duration
## below is PROVISIONAL_VALUE / PENDING_PLAYTEST (docs/BALANCE_PROVISIONAL.md).

const APPROVED_ENERGY_MAX := 150.0
const APPROVED_ULTIMATE_MIN := 100.0

@export var energy_max := 150.0
@export var energy_per_kill := 15.0
@export var manual_heal_hp_per_s := 25.0
@export var manual_heal_energy_per_s := 25.0
@export var ultimate_activation_min := 100.0
@export var ultimate_duration_at_100_s := 6.0
@export var ultimate_duration_at_150_s := 10.0


func validation_errors() -> PackedStringArray:
    var errors := PackedStringArray()
    if energy_max != APPROVED_ENERGY_MAX:
        errors.append("energy_max: APPROVED_RULE is 150")
    if ultimate_activation_min != APPROVED_ULTIMATE_MIN:
        errors.append("ultimate_activation_min: APPROVED_RULE is 100")
    for key in ["energy_per_kill", "manual_heal_hp_per_s", "manual_heal_energy_per_s",
            "ultimate_duration_at_100_s", "ultimate_duration_at_150_s"]:
        var value: float = get(key)
        if not is_finite(value) or value <= 0.0:
            errors.append("%s: expected finite positive value" % key)
    if errors.is_empty() and ultimate_duration_at_150_s < ultimate_duration_at_100_s:
        errors.append("ultimate duration must not decrease with energy")
    return errors


## Duration from the energy captured BEFORE consuming it (100..150 → 6..10 s, linear, provisional).
func ultimate_duration(energy_before: float) -> float:
    var t := clampf((energy_before - ultimate_activation_min) / (energy_max - ultimate_activation_min), 0.0, 1.0)
    return lerpf(ultimate_duration_at_100_s, ultimate_duration_at_150_s, t)

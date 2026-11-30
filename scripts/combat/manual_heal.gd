class_name ManualHeal
extends RefCounted
## H08 · Hold E to heal: 25 HP/s costing 25 energy/s (provisional, 1:1). Coordinates the two
## independent components without either knowing the other:
## - heals min(missing HP, rate*dt, energy-limited HP) and charges ONLY the HP actually recovered;
## - full health or zero energy: no heal and no cost (no passive energy, so energy 0 = no heal);
## - "active" means it recovered HP this tick; only then auto regen is paused (contract H06,
##   manual_heal_pauses_auto_regen = true, provisional); releasing resumes it with no new delay;
## - damage does not cancel it while alive; death ends it.

const PAUSE_SOURCE := &"manual_heal"

var health: HealthComponent
var energy: EnergyComponent
var hp_per_s := 25.0
var energy_per_s := 25.0
var active := false


func _init(target_health: HealthComponent, target_energy: EnergyComponent, config: EnergyConfig = null) -> void:
    health = target_health
    energy = target_energy
    if config != null and config.validation_errors().is_empty():
        hp_per_s = config.manual_heal_hp_per_s
        energy_per_s = config.manual_heal_energy_per_s


## One step while E is (or is not) held. Returns HP added this step.
func tick(delta: float, holding: bool) -> float:
    var added := 0.0
    if holding and is_finite(delta) and delta > 0.0 and not health.is_dead() \
            and health.health < health.max_health and energy.energy > 0.0:
        var by_rate := hp_per_s * delta
        var by_energy := energy.energy * hp_per_s / energy_per_s
        added = health.heal(minf(by_rate, by_energy))
        if added > 0.0:
            energy.consume(added * energy_per_s / hp_per_s)
    _set_active(added > 0.0)
    return added


func stop() -> void:
    _set_active(false)


func _set_active(value: bool) -> void:
    active = value
    health.set_regen_paused(PAUSE_SOURCE, value)

class_name EnergyComponent
extends Node
## H08 · Energy 0..150, independent of HealthComponent (docs/HEALTH_ENERGY_CONTRACT.md).
## NO passive regeneration (D-027): time never adds energy. Sources: one reward per confirmed kill
## attributed to the player (+15 provisional, up to 150) and the elevator interface (sets 150 without
## touching HP; the real elevator is H19). Sinks: manual heal (E) and the ultimate (H09).
## A dead owner gains nothing (`blocked`).

signal energy_changed(current: float, maximum: float)
signal kill_rewarded(amount: float)

const EPSILON := 0.000001

@export var config: EnergyConfig

var max_energy := 150.0
var energy_per_kill := 15.0
var energy := 0.0
var blocked := false
var _rewarded: Dictionary = {}


func _ready() -> void:
    if config != null:
        if config.validation_errors().is_empty():
            max_energy = config.energy_max
            energy_per_kill = config.energy_per_kill
        else:
            push_warning("EnergyComponent: invalid config ignored: %s" % ", ".join(config.validation_errors()))
    energy_changed.emit(energy, max_energy)


## Adds energy up to the cap. Returns what was actually added.
func add(amount: float) -> float:
    if blocked or not is_finite(amount) or amount <= 0.0:
        return 0.0
    var gained := minf(max_energy - energy, amount)
    if gained <= 0.0:
        return 0.0
    energy += gained
    energy_changed.emit(energy, max_energy)
    return gained


## One reward per victim life: a repeated death signal for the same life never pays twice.
func reward_kill(victim: HealthComponent) -> float:
    if blocked or victim == null:
        return 0.0
    var key := "%d:%d" % [victim.get_instance_id(), victim.life_id]
    if _rewarded.has(key):
        return 0.0
    _rewarded[key] = true
    var gained := add(energy_per_kill)
    kill_rewarded.emit(gained)
    return gained


## Spends up to `amount`. Returns what was actually spent (never negative, never below 0).
func consume(amount: float) -> float:
    if not is_finite(amount) or amount <= 0.0 or energy <= 0.0:
        return 0.0
    var spent := minf(energy, amount)
    energy -= spent
    if energy < EPSILON:
        energy = 0.0
    energy_changed.emit(energy, max_energy)
    return spent


## Ultimate activation (H09): returns the energy BEFORE consuming it and leaves 0.
func consume_all() -> float:
    var before := energy
    if before > 0.0:
        energy = 0.0
        energy_changed.emit(energy, max_energy)
    return before


## Elevator interface for H19: energy to 150. Health is not touched here or anywhere else.
func refill_from_elevator() -> float:
    if blocked:
        return 0.0
    return add(max_energy - energy)


func has_at_least(amount: float) -> bool:
    return energy + EPSILON >= amount


## Test/debug helper (training arena): clamps to 0..max, ignores invalid values.
func set_energy(value: float) -> void:
    if not is_finite(value):
        return
    energy = clampf(value, 0.0, max_energy)
    energy_changed.emit(energy, max_energy)

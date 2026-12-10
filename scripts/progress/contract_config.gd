class_name ContractConfig
extends Resource
## B6 · H21 · Economy of one contract (resources/progress/contract_yakuza.tres): base pay per difficulty,
## secondary objectives with their bonus and the bonus scale per difficulty. Pure data + pure maths, so
## the payout is the same in the game, the terminal and the tests. All amounts PROVISIONAL_VALUE /
## PENDING_PLAYTEST (D-055: Claude's proposal accepted as starting data, not as final balance).
##
## Payout rule: only a victory pays (defeat/abandon = 0). total = base[difficulty] + Σ round(bonus × scale)
## of the objectives completed in THAT victory. Unknown or repeated objective ids pay nothing.

@export var id := "yakuza"
@export var display_name := "CONTRATO YAKUZA"
@export var base_pay := {"easy": 800, "normal": 1200, "hard": 1700}
@export var bonus_scale := {"easy": 0.75, "normal": 1.0, "hard": 1.4}
@export var objectives: Array = []


func objective(objective_id: String) -> ContractObjective:
    for entry in objectives:
        if entry is ContractObjective and entry.id == objective_id:
            return entry
    return null


func base_for(difficulty: String) -> int:
    return int(base_pay.get(difficulty, 0))


func bonus_for(objective_id: String, difficulty: String) -> int:
    var entry := objective(objective_id)
    if entry == null:
        return 0
    return int(roundf(entry.bonus * float(bonus_scale.get(difficulty, 0.0))))


## Breakdown of a victory: {base, bonuses: [{id, name, amount}], total}. Deterministic and side-effect free.
func payout(difficulty: String, completed: Array) -> Dictionary:
    var base := base_for(difficulty)
    var bonuses: Array = []
    var seen := {}
    var total := base
    for raw in completed:
        var objective_id := String(raw)
        var entry := objective(objective_id)
        if entry == null or seen.has(objective_id):
            continue
        seen[objective_id] = true
        var amount := bonus_for(objective_id, difficulty)
        bonuses.append({"id": objective_id, "name": entry.display_name, "amount": amount})
        total += amount
    return {"base": base, "bonuses": bonuses, "total": total}


## Best possible payout of a difficulty (every objective): shown on the contract board.
func max_payout(difficulty: String) -> int:
    var ids: Array = []
    for entry in objectives:
        if entry is ContractObjective:
            ids.append(entry.id)
    return int(payout(difficulty, ids).total)


func validation_errors() -> Array[String]:
    var errors: Array[String] = []
    if id == "" or display_name == "":
        errors.append("id and display_name are required")
    for difficulty in SaveData.DIFFICULTIES:
        var base: Variant = base_pay.get(difficulty)
        if not (base is int or base is float) or int(base) <= 0 or not is_equal_approx(float(base), roundf(float(base))):
            errors.append("base_pay.%s must be a whole number > 0" % difficulty)
        var scale: Variant = bonus_scale.get(difficulty)
        if not (scale is int or scale is float) or not is_finite(float(scale)) or float(scale) <= 0.0:
            errors.append("bonus_scale.%s must be finite and > 0" % difficulty)
    var seen := {}
    for entry in objectives:
        if not entry is ContractObjective:
            errors.append("every objective must be a ContractObjective")
            continue
        if not ContractRun.OBJECTIVE_IDS.has(entry.id):
            errors.append("objective %s is not measured by ContractRun" % entry.id)
        if seen.has(entry.id):
            errors.append("duplicated objective %s" % entry.id)
        seen[entry.id] = true
        if entry.bonus <= 0 or entry.display_name == "":
            errors.append("objective %s needs a name and a bonus > 0" % entry.id)
    return errors

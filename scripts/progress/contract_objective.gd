class_name ContractObjective
extends Resource
## B6 · H21 · One secondary objective of a contract (resources/progress/contract_yakuza.tres). `id` must
## be one of the objectives ContractRun can measure; `bonus` is the NORMAL amount in credits, scaled by
## the difficulty's bonus scale. PROVISIONAL_VALUE / PENDING_PLAYTEST (D-055).

enum Kind { STEALTH, COMBAT }

@export var id := ""
@export var display_name := ""
@export var description := ""
@export var kind: Kind = Kind.STEALTH
@export var bonus := 0

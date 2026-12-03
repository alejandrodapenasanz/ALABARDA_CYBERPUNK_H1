class_name FirmwareNode
extends Resource
## H14 · One firmware perk of the tree (P-002, list approved by the creator in D-042). Buying it costs
## credits and does NOTHING by itself; its effects start when its USB is installed and last until a
## respec (D-006). Effects use the ProgressEffects format {stat, target, op, value}.
## Costs and effect values are PROVISIONAL_VALUE / PENDING_PLAYTEST.

@export var id := ""
@export var branch := ""
@export var display_name := ""
@export_multiline var description := ""
@export var cost := 0
## Ids that must be bought before buying this node and installed before installing it.
@export var requires := PackedStringArray()
@export var effects: Array = []

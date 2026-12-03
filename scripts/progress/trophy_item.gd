class_name TrophyItem
extends Resource
## B5 · H18 · One plate of the safehouse showcase. `id` is matched against SaveData.trophies (persistent;
## awarded by future contracts/boss, never by the showcase). An optional `unlock_flag` names the
## SaveData.flags entry that a future reward sets (e.g. the shuriken lock, AGENTS §3): the showcase only
## displays it. Nothing here grants rewards or creates weapons.

@export var id := ""
@export var display_name := ""
## Shown while the trophy is missing (how it will be earned).
@export var locked_hint := ""
## Optional flag that the reward of this trophy will set (shown as a locked/unlocked line).
@export var unlock_flag := ""
@export var unlock_name := ""

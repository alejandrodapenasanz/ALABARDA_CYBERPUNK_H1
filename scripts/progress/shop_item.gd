class_name ShopItem
extends Resource
## H15 · One product of the commercial catalog (P-002, list approved by the creator in D-042):
## a non-initial WEAPON or a physical UPGRADE of one weapon. Separate from firmware (H14).
## Buying never hands the product over: it stays PENDING_DELIVERY until the physical delivery/mounting
## of H17. Only INSTALLED upgrades contribute effects (format {stat, target, op, value} of
## ProgressEffects, always targeting `weapon_id`). Prices and values: PROVISIONAL_VALUE / PENDING_PLAYTEST.

const WEAPON := "weapon"
const UPGRADE := "upgrade"

@export var id := ""
@export_enum("weapon", "upgrade") var kind := UPGRADE
## Weapon id of WeaponSlots.CATALOG: the weapon sold, or the weapon the upgrade is mounted on.
@export var weapon_id := ""
@export var display_name := ""
@export_multiline var description := ""
@export var cost := 0
## Upgrades only (weapons sell no stat change).
@export var effects: Array = []

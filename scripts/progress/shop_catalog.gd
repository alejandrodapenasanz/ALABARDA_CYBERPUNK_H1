class_name ShopCatalog
extends Resource
## H15 · Data-driven commercial catalog: the three non-initial weapons and the physical upgrades of
## each weapon. Editable in resources/progress/shop_catalog.tres. Validation rejects initial weapons on
## sale (they are always owned: no economic lock, D-042), unknown weapons, duplicated ids, non-positive
## prices, upgrades without effects or with effects that do not target their own weapon, and any stat
## outside ProgressEffects (no HP/energy/damage-to-player/healing stat exists there).

@export var items: Array = []


func item(id: String) -> ShopItem:
    for entry in items:
        if entry is ShopItem and entry.id == id:
            return entry
    return null


func weapons() -> Array:
    return items.filter(func(entry): return entry.kind == ShopItem.WEAPON)


func upgrades() -> Array:
    return items.filter(func(entry): return entry.kind == ShopItem.UPGRADE)


func upgrades_for(weapon_id: String) -> Array:
    return items.filter(func(entry): return entry.kind == ShopItem.UPGRADE and entry.weapon_id == weapon_id)


## Weapon ids in WeaponSlots catalog order (UI grouping of upgrades).
func upgraded_weapon_ids() -> Array[String]:
    var result: Array[String] = []
    for id in WeaponSlots.CATALOG_ORDER:
        if not upgrades_for(String(id)).is_empty():
            result.append(String(id))
    return result


func validation_errors() -> Array[String]:
    var errors: Array[String] = []
    var seen := {}
    var initial := SaveData.initial_weapon_ids()
    for entry in items:
        if not entry is ShopItem:
            errors.append("every entry must be a ShopItem")
            continue
        if entry.id == "" or seen.has(entry.id):
            errors.append("duplicated or empty id '%s'" % entry.id)
        seen[entry.id] = true
        if not WeaponSlots.CATALOG.has(StringName(entry.weapon_id)):
            errors.append("%s: unknown weapon %s" % [entry.id, entry.weapon_id])
        if entry.cost <= 0:
            errors.append("%s: cost must be > 0" % entry.id)
        match entry.kind:
            ShopItem.WEAPON:
                if initial.has(entry.weapon_id):
                    errors.append("%s: initial weapon %s cannot be sold" % [entry.id, entry.weapon_id])
                if entry.id != entry.weapon_id:
                    errors.append("%s: a weapon product must use the weapon id" % entry.id)
                if not entry.effects.is_empty():
                    errors.append("%s: weapons carry no effects" % entry.id)
            ShopItem.UPGRADE:
                if entry.effects.is_empty():
                    errors.append("%s: needs at least one effect" % entry.id)
                for effect in entry.effects:
                    var problem := ProgressEffects.effect_error(effect)
                    if problem != "":
                        errors.append("%s: %s" % [entry.id, problem])
                    elif effect is Dictionary and str(effect.get("target", "")) != entry.weapon_id:
                        errors.append("%s: effects must target %s" % [entry.id, entry.weapon_id])
            _:
                errors.append("%s: unknown kind %s" % [entry.id, entry.kind])
    var sold := {}
    for entry in weapons():
        if sold.has(entry.weapon_id):
            errors.append("weapon %s sold twice" % entry.weapon_id)
        sold[entry.weapon_id] = true
    return errors

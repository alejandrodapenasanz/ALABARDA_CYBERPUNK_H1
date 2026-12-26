class_name WeaponSlots
extends Node
## H07 · Three free slots (D-026/D-027): any combination of the catalog weapons (six approved models
## plus the Uzi added by the creator in D-051), no duplicates of the
## same model (D-033), a slot may be empty. 1/2/3 behaviour:
## - unarmed + slot key → draw that slot;
## - same equipped slot → holster animation, then unarmed;
## - another slot → direct switch: the current weapon is interrupted and hidden, the new one plays
##   its draw animation (no forced unarmed state in between);
## - empty slot, or a press while the weapon is mid attack/draw/holster → ignored (deterministic).
## Each slot keeps its own Weapon node, so ammo persists per weapon. Interrupted reloads add nothing.

signal equipped_changed(slot: int, weapon: Weapon)
signal loadout_changed

const SLOT_COUNT := 3
const UNARMED := -1
const CATALOG := {
    &"katana": "res://resources/weapons/katana.tres",
    &"pistol_suppressed": "res://resources/weapons/pistol_suppressed.tres",
    &"rifle_suppressed": "res://resources/weapons/rifle_suppressed.tres",
    &"chainsword": "res://resources/weapons/chainsword.tres",
    &"revolver": "res://resources/weapons/revolver.tres",
    &"shotgun_double": "res://resources/weapons/shotgun_double.tres",
    &"uzi": "res://resources/weapons/uzi.tres",
    # D-106 · creator-supplied guns: suppressed SMG (MP5SD), TEC-9, Desert Eagle (laser), MAC-10.
    &"smg_suppressed": "res://resources/weapons/smg_suppressed.tres",
    &"tec9": "res://resources/weapons/tec9.tres",
    &"deagle": "res://resources/weapons/deagle.tres",
    &"mac10": "res://resources/weapons/mac10.tres",
}
const CATALOG_ORDER: Array[StringName] = [&"katana", &"pistol_suppressed", &"rifle_suppressed",
        &"chainsword", &"revolver", &"shotgun_double", &"uzi", &"smg_suppressed", &"tec9", &"deagle", &"mac10"]
## D-106 · Range-only variant of the Desert Eagle with the other supplied model, until the creator picks.
const RANGE_DEAGLES := {&"deagle_ps1": "DESERT EAGLE (PS1)"}
## D-061 · Temporary slot keys let the player compare all three models in the range.
## Only pistol_suppressed belongs to the shop and save. Its selector chooses the middle pickup.
const RANGE_PISTOLS := {
    &"heavy_pistol": "HEAVY PISTOL",
    &"hudson": "HUDSON H9",
    &"beretta_m9": "BERETTA M9",
}
const INITIAL_LOADOUT: Array[StringName] = [&"katana", &"pistol_suppressed", &"shotgun_double"]
## Provisional (not a creator decision): spawn with slot 2 (pistol) equipped, as B1 did with its weapon.
const INITIAL_SLOT := 1
const MOUNT := Transform3D(Basis.IDENTITY, Vector3(0.32, -0.28, -0.55))

var loadout: Array[StringName] = []
var weapons: Array = [null, null, null]
var equipped_slot := UNARMED
## Selected destination remains valid when its weapon is holstered.
var selected_slot := INITIAL_SLOT
var mount: Node3D
var aim_node: Node3D
var shooter: Node
var exclude: Array[RID] = []
var overdrive := {"active": false, "rate": 1.0, "power": 1.0}
## B4 · Optional `func(base: WeaponData) -> WeaponData` (ProgressEffects.weapon_data): installed
## firmware/upgrades produce a modified copy for every spawned weapon. Unset = catalog data.
var data_provider: Callable
## B4 · Firmware A4 "Recarga táctica": seconds after which a holstered firearm refills its magazine
## (0 = off, the B2 behaviour). Uses player time; the reserve stays infinite (D-005).
var tactical_reload_s := 0.0
var _holstered_time: Dictionary = {}


static func data_for(id: StringName) -> WeaponData:
    if RANGE_PISTOLS.has(id):
        # Keep the base id for the rig, upgrades and shot events. Never edit the cached resource.
        var base := load(CATALOG[&"pistol_suppressed"]) as WeaponData
        var pistol := base.duplicate() as WeaponData
        pistol.pistol_model = String(id).to_upper()
        pistol.display_name = RANGE_PISTOLS[id]
        return pistol
    if RANGE_DEAGLES.has(id):
        var deagle := (load(CATALOG[&"deagle"]) as WeaponData).duplicate() as WeaponData
        deagle.deagle_model = "PS1"
        deagle.display_name = RANGE_DEAGLES[id]
        return deagle
    if not CATALOG.has(id):
        return null
    return load(CATALOG[id]) as WeaponData


static func extra_range_pistols() -> Array[StringName]:
    var primary := StringName(data_for(&"pistol_suppressed").pistol_model.to_lower())
    var extras: Array[StringName] = []
    for model in RANGE_PISTOLS:
        if model != primary:
            extras.append(model)
    return extras


## Creates the weapons of `initial` under `weapon_mount` and equips `start_slot` instantly (no draw).
func setup(weapon_mount: Node3D, view: Node3D, owner_node: Node, excluded: Array[RID],
        initial: Array[StringName] = INITIAL_LOADOUT, start_slot: int = INITIAL_SLOT) -> void:
    mount = weapon_mount
    aim_node = view
    shooter = owner_node
    exclude = excluded
    loadout = [&"", &"", &""]
    for index in range(SLOT_COUNT):
        var id: StringName = initial[index] if index < initial.size() else &""
        if id != &"" and is_valid_assignment(index, id):
            loadout[index] = id
            weapons[index] = _spawn(id)
    loadout_changed.emit()
    if start_slot >= 0 and start_slot < SLOT_COUNT and weapons[start_slot] != null:
        selected_slot = start_slot
        equipped_slot = start_slot
        weapons[start_slot].visible = true
        equipped_changed.emit(equipped_slot, weapons[start_slot])


## B5 · H18 · Slot drawn at spawn: slot 2 as before when it holds a weapon, otherwise the first filled slot
## (all empty = unarmed; an empty slot never blocks the player).
static func start_slot_for(ids: Array[StringName]) -> int:
    if INITIAL_SLOT < ids.size() and ids[INITIAL_SLOT] != &"":
        return INITIAL_SLOT
    for index in range(mini(ids.size(), SLOT_COUNT)):
        if ids[index] != &"":
            return index
    return INITIAL_SLOT


## B5 · H18 · Applies a whole loadout chosen in the arsenal (three free slots, &"" = empty, no duplicate
## model). Unchanged slots keep their Weapon (and ammo). If the equipped slot changes, the new weapon is
## shown at once (no draw animation) or the player ends unarmed when that slot was emptied.
func replace_loadout(ids: Array[StringName]) -> bool:
    if ids.size() != SLOT_COUNT or is_busy():
        return false
    for index in range(SLOT_COUNT):
        if ids[index] != &"" and (not CATALOG.has(ids[index]) or ids.count(ids[index]) > 1):
            return false
    var equipped_before := equipped_slot
    for index in range(SLOT_COUNT):
        if loadout[index] == ids[index]:
            continue
        if weapons[index] != null:
            weapons[index].queue_free()
        loadout[index] = ids[index]
        weapons[index] = _spawn(ids[index]) if ids[index] != &"" else null
        if index == equipped_before:
            equipped_slot = UNARMED
            if weapons[index] != null:
                equipped_slot = index
                weapons[index].visible = true
            equipped_changed.emit(equipped_slot, weapons[index] if equipped_slot != UNARMED else null)
    loadout_changed.emit()
    return true


func current() -> Weapon:
    return weapons[equipped_slot] if equipped_slot != UNARMED else null


func is_busy() -> bool:
    var weapon := current()
    return weapon != null and weapon.attack_machine.is_busy()


func is_valid_assignment(slot: int, id: StringName) -> bool:
    if slot < 0 or slot >= SLOT_COUNT:
        return false
    if not CATALOG.has(id) and not extra_range_pistols().has(id) and not RANGE_DEAGLES.has(id):
        return false
    for index in range(loadout.size()):
        if index != slot and loadout[index] == id:
            return false  # D-033: no duplicates of the same model
    return true


## Handles a 1/2/3 press. Returns true when it started a draw/holster/switch.
func select(slot: int) -> bool:
    if slot < 0 or slot >= SLOT_COUNT or weapons[slot] == null or is_busy():
        return false
    if slot == equipped_slot:
        var weapon: Weapon = weapons[slot]
        if not weapon.holster():
            return false
        weapon.attack_machine.holstered.connect(_on_holstered.bind(weapon), CONNECT_ONE_SHOT)
        selected_slot = slot
        return true
    var previous := current()
    if previous != null:
        previous.interrupt()
        previous.visible = false
    equipped_slot = slot
    selected_slot = slot
    var next: Weapon = weapons[slot]
    next.visible = true
    next.draw()
    equipped_changed.emit(equipped_slot, next)
    return true


## Replaces the weapon of a slot (training-arena armory until H18). Rejects duplicates/unknown ids.
func assign(slot: int, id: StringName) -> bool:
    if not is_valid_assignment(slot, id) or loadout[slot] == id or is_busy():
        return false
    var was_equipped := slot == equipped_slot
    if weapons[slot] != null:
        weapons[slot].queue_free()
    loadout[slot] = id
    weapons[slot] = _spawn(id)
    loadout_changed.emit()
    if was_equipped:
        weapons[slot].visible = true
        weapons[slot].draw()
        equipped_changed.emit(slot, weapons[slot])
    return true


## Next catalog weapon for `slot` that is not already in another slot.
func next_free_id(slot: int) -> StringName:
    var start := CATALOG_ORDER.find(loadout[slot]) if slot >= 0 and slot < loadout.size() else -1
    for step in range(1, CATALOG_ORDER.size() + 1):
        var candidate: StringName = CATALOG_ORDER[(start + step) % CATALOG_ORDER.size()]
        if is_valid_assignment(slot, candidate) and candidate != loadout[slot]:
            return candidate
    return &""


func _physics_process(delta: float) -> void:
    tick_tactical_reload(delta)


func tick_tactical_reload(delta: float) -> void:
    if tactical_reload_s <= 0.0 or not is_finite(delta) or delta <= 0.0:
        return
    for slot in range(SLOT_COUNT):
        var weapon: Weapon = weapons[slot]
        if weapon == null or slot == equipped_slot or not weapon.data.uses_ammo()                 or weapon.attack_machine.ammo >= weapon.attack_machine.magazine_size:
            _holstered_time.erase(slot)
            continue
        _holstered_time[slot] = _holstered_time.get(slot, 0.0) + delta
        if _holstered_time[slot] >= tactical_reload_s:
            weapon.attack_machine.ammo = weapon.attack_machine.magazine_size
            _holstered_time.erase(slot)


func interrupt_current() -> void:
    var weapon := current()
    if weapon != null:
        weapon.interrupt()


func set_overdrive(active: bool, rate_scale: float = 1.0, power_scale: float = 1.0) -> void:
    overdrive = {"active": active, "rate": rate_scale, "power": power_scale}
    for weapon in weapons:
        if weapon != null:
            weapon.set_overdrive(active, rate_scale, power_scale)


func display_name(slot: int) -> String:
    var weapon: Weapon = weapons[slot] if slot >= 0 and slot < SLOT_COUNT else null
    return weapon.data.display_name if weapon != null else "EMPTY"


func _spawn(id: StringName) -> Weapon:
    var weapon := Weapon.new()
    weapon.name = "Weapon_%s" % String(id)
    weapon.data = data_provider.call(data_for(id)) if data_provider.is_valid() else data_for(id)
    weapon.transform = MOUNT
    weapon.visible = false
    weapon.aim_node = aim_node
    weapon.shooter = shooter
    weapon.exclude = exclude
    mount.add_child(weapon)
    weapon.set_overdrive(overdrive.active, overdrive.rate, overdrive.power)
    return weapon


func _on_holstered(weapon: Weapon) -> void:
    if current() != weapon:
        return
    weapon.visible = false
    weapon.model.position = Vector3.ZERO
    equipped_slot = UNARMED
    equipped_changed.emit(UNARMED, null)

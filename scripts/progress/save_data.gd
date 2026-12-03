class_name SaveData
extends RefCounted
## H13 · Persistent progress (SaveData), versioned and validated. ONLY permanent actions live here:
## credits, owned weapons, physical upgrades, firmware, difficulty setting and the H18 reservations
## (loadout, equipped ultimate, trophies, flags). Damage, HP/energy, corpses, alarms, stealth and any
## other attempt state belong to the scene (RunState) and are never serialized.
##
## JSON layout, schema 1 (strings everywhere so the file stays readable and stable):
## {schema_version, save_counter, credits, difficulty, weapons{id:{state,paid}}, upgrades{id:{state,paid}},
##  firmware{id:{state,paid}}, loadout[3], equipped_ultimate, trophies[], flags{}, transactions[]}
## `paid` stores what was charged, so a refund is exact even if catalog prices change later.
## Schema 0 = any older dictionary without schema_version (pre-versioned format: credits +
## owned_weapons list); it is migrated, never rejected. A newer schema is refused (never downgraded).
## Starting values approved by the creator as PROVISIONAL (D-042): 2000 credits, initial weapons.

const SCHEMA_VERSION := 1
const STARTING_CREDITS := 2000
const LEDGER_LIMIT := 128
const DIFFICULTIES: Array[String] = ["easy", "normal", "hard"]
const DEFAULT_DIFFICULTY := "normal"
const DEFAULT_ULTIMATE := "dead_eye"

## Item states. Weapons: OWNED (usable) or PENDING_DELIVERY (bought, waiting for the physical delivery
## of H17). Upgrades: PENDING_DELIVERY → INSTALLED (H17 mounting). Firmware: PURCHASED (USB not
## installed, no effect) → INSTALLED (effect active until respec).
const OWNED := "owned"
const PENDING_DELIVERY := "pending_delivery"
const PURCHASED := "purchased"
const INSTALLED := "installed"
const WEAPON_STATES: Array[String] = [OWNED, PENDING_DELIVERY]
const UPGRADE_STATES: Array[String] = [PENDING_DELIVERY, INSTALLED]
const FIRMWARE_STATES: Array[String] = [PURCHASED, INSTALLED]

var save_counter := 0
var credits := STARTING_CREDITS
var difficulty := DEFAULT_DIFFICULTY
var weapons: Dictionary = {}
var upgrades: Dictionary = {}
var firmware: Dictionary = {}
var loadout: Array = []
var equipped_ultimate := DEFAULT_ULTIMATE
var trophies: Array = []
var flags: Dictionary = {}
var transactions: Array = []
## Filled by parse(): what was migrated/repaired while reading (shown as notices, never silent).
var repairs: PackedStringArray = []


static func initial_weapon_ids() -> Array[String]:
    var ids: Array[String] = []
    for id in WeaponSlots.INITIAL_LOADOUT:
        ids.append(String(id))
    return ids


## New game (P-005, D-042): 2000 credits, katana + suppressed pistol + double shotgun owned, no firmware
## or upgrades, NORMAL difficulty, Dead Eye equipped.
static func new_game() -> SaveData:
    var data := SaveData.new()
    for id in initial_weapon_ids():
        data.weapons[id] = {"state": OWNED, "paid": 0}
    data.loadout = initial_weapon_ids()
    return data


func duplicate_data() -> SaveData:
    var copy := SaveData.new()
    copy.save_counter = save_counter
    copy.credits = credits
    copy.difficulty = difficulty
    copy.weapons = weapons.duplicate(true)
    copy.upgrades = upgrades.duplicate(true)
    copy.firmware = firmware.duplicate(true)
    copy.loadout = loadout.duplicate()
    copy.equipped_ultimate = equipped_ultimate
    copy.trophies = trophies.duplicate()
    copy.flags = flags.duplicate(true)
    copy.transactions = transactions.duplicate(true)
    return copy


func to_dict() -> Dictionary:
    return {
        "schema_version": SCHEMA_VERSION,
        "save_counter": save_counter,
        "credits": credits,
        "difficulty": difficulty,
        "weapons": weapons.duplicate(true),
        "upgrades": upgrades.duplicate(true),
        "firmware": firmware.duplicate(true),
        "loadout": loadout.duplicate(),
        "equipped_ultimate": equipped_ultimate,
        "trophies": trophies.duplicate(),
        "flags": flags.duplicate(true),
        "transactions": transactions.duplicate(true),
    }


func to_json() -> String:
    return JSON.stringify(to_dict(), "  ", true)


func has_transaction(id: String) -> bool:
    if id == "":
        return false
    for entry in transactions:
        if entry.get("id", "") == id:
            return true
    return false


func record_transaction(id: String, kind: String, item: String, delta: int) -> void:
    transactions.append({"id": id, "kind": kind, "item": item, "delta": delta})
    while transactions.size() > LEDGER_LIMIT:
        transactions.pop_front()


func item_state(table: Dictionary, id: String) -> String:
    var entry: Variant = table.get(id)
    return entry.get("state", "") if entry is Dictionary else ""


## Reads a JSON text. Returns {ok, data, error, migrated_from}.
static func parse_json(text: String) -> Dictionary:
    var json := JSON.new()
    if json.parse(text) != OK:
        return _fail("JSON_INVALID: %s (line %d)" % [json.get_error_message(), json.get_error_line()])
    return parse(json.data)


## Validates (and migrates) a decoded dictionary. Never trusts types: anything malformed is an error
## so the store can try a backup instead of loading a broken state.
static func parse(raw: Variant) -> Dictionary:
    if not raw is Dictionary:
        return _fail("ROOT_NOT_OBJECT")
    var dict: Dictionary = raw
    var version := 0
    if dict.has("schema_version"):
        if not _is_whole(dict.schema_version):
            return _fail("SCHEMA_VERSION_INVALID")
        version = int(dict.schema_version)
    if version > SCHEMA_VERSION:
        return {"ok": false, "data": null, "error": "FUTURE_VERSION %d" % version, "future": true, "migrated_from": version}
    if version < 0:
        return _fail("SCHEMA_VERSION_INVALID")
    var migrated_from := version
    while version < SCHEMA_VERSION:
        var step: Dictionary = _migrate(version, dict)
        if not step.ok:
            return _fail(step.error)
        dict = step.dict
        version += 1
    var result := _from_v1(dict)
    if result.ok and migrated_from < SCHEMA_VERSION:
        result.data.repairs.append("MIGRATED schema %d -> %d" % [migrated_from, SCHEMA_VERSION])
    result["migrated_from"] = migrated_from
    return result


## Migration steps, one per version. 0 → 1: unversioned {credits, owned_weapons[]} format.
static func _migrate(from_version: int, dict: Dictionary) -> Dictionary:
    match from_version:
        0:
            var owned: Variant = dict.get("owned_weapons", [])
            if not owned is Array:
                return {"ok": false, "error": "MIGRATION_0: owned_weapons must be a list"}
            var out := {"schema_version": 1, "save_counter": 0, "credits": dict.get("credits", STARTING_CREDITS),
                    "difficulty": dict.get("difficulty", DEFAULT_DIFFICULTY), "weapons": {}, "upgrades": {},
                    "firmware": {}, "loadout": initial_weapon_ids(), "equipped_ultimate": DEFAULT_ULTIMATE,
                    "trophies": [], "flags": {}, "transactions": []}
            for id in owned:
                if not id is String:
                    return {"ok": false, "error": "MIGRATION_0: weapon ids must be strings"}
                out.weapons[id] = {"state": OWNED, "paid": 0}
            return {"ok": true, "dict": out}
    return {"ok": false, "error": "NO_MIGRATION_FROM %d" % from_version}


static func _from_v1(dict: Dictionary) -> Dictionary:
    var data := SaveData.new()
    for key in ["save_counter", "credits"]:
        if not _is_whole(dict.get(key)) or int(dict.get(key)) < 0:
            return _fail("%s must be a whole number >= 0" % key)
    data.save_counter = int(dict.save_counter)
    data.credits = int(dict.credits)
    var difficulty_value: Variant = dict.get("difficulty")
    if not difficulty_value is String or not DIFFICULTIES.has(difficulty_value):
        return _fail("difficulty must be one of %s" % [DIFFICULTIES])
    data.difficulty = difficulty_value
    for spec in [["weapons", WEAPON_STATES], ["upgrades", UPGRADE_STATES], ["firmware", FIRMWARE_STATES]]:
        var table: Variant = dict.get(spec[0])
        var error := _check_items(table, spec[1])
        if error != "":
            return _fail("%s: %s" % [spec[0], error])
        var normalized := {}
        for id in table:
            normalized[id] = {"state": table[id].state, "paid": int(table[id].paid)}  # JSON numbers are floats
        data.set(spec[0], normalized)
    var loadout_value: Variant = dict.get("loadout")
    if not loadout_value is Array or loadout_value.size() > WeaponSlots.SLOT_COUNT:
        return _fail("loadout must be a list of up to 3 ids")
    for id in loadout_value:
        if not id is String:
            return _fail("loadout ids must be strings")
    data.loadout = (loadout_value as Array).duplicate()
    if not dict.get("equipped_ultimate") is String:
        return _fail("equipped_ultimate must be a string")
    data.equipped_ultimate = dict.equipped_ultimate
    if not dict.get("trophies") is Array or not dict.get("flags") is Dictionary:
        return _fail("trophies must be a list and flags an object")
    data.trophies = (dict.trophies as Array).duplicate()
    data.flags = (dict.flags as Dictionary).duplicate(true)
    var ledger: Variant = dict.get("transactions")
    if not ledger is Array:
        return _fail("transactions must be a list")
    for entry in ledger:
        if not entry is Dictionary or not entry.get("id") is String or not _is_whole(entry.get("delta")):
            return _fail("transactions entries need id and delta")
        data.transactions.append({"id": entry.id, "kind": String(entry.get("kind", "")),
                "item": String(entry.get("item", "")), "delta": int(entry.delta)})
    # The three initial weapons can never be lost: guarantees the game stays playable without credits.
    for id in initial_weapon_ids():
        if data.item_state(data.weapons, id) != OWNED:
            data.weapons[id] = {"state": OWNED, "paid": 0}
            data.repairs.append("REPAIRED initial weapon %s" % id)
    return {"ok": true, "data": data, "error": ""}


static func _check_items(table: Variant, states: Array[String]) -> String:
    if not table is Dictionary:
        return "must be an object"
    for id in table:
        var entry: Variant = table[id]
        if not id is String or id == "":
            return "ids must be non-empty strings"
        if not entry is Dictionary or not states.has(entry.get("state")):
            return "%s has an invalid state" % id
        if not _is_whole(entry.get("paid")) or int(entry.get("paid")) < 0:
            return "%s paid must be a whole number >= 0" % id
    return ""


static func _is_whole(value: Variant) -> bool:
    if value is int:
        return true
    return value is float and is_finite(value) and is_equal_approx(value, roundf(value))


static func _fail(error: String) -> Dictionary:
    return {"ok": false, "data": null, "error": error, "migrated_from": -1}

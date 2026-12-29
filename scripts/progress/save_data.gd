class_name SaveData
extends RefCounted
## H13 · Persistent progress (SaveData), versioned and validated. ONLY permanent actions live here:
## credits, owned weapons, physical upgrades, firmware, difficulty setting and the H18 reservations
## (loadout, equipped ultimate, trophies, flags). Damage, HP/energy, corpses, alarms, stealth and any
## other attempt state belong to the scene (RunState) and are never serialized.
##
## JSON layout, schema 2 (strings everywhere so the file stays readable and stable):
## {schema_version, save_counter, credits, difficulty, weapons{id:{state,paid}}, upgrades{id:{state,paid}},
##  firmware{id:{state,paid}}, loadout[3], equipped_ultimate, trophies[], flags{}, transactions[],
##  deliveries[{key, kind, item, stage, step, seq}], delivery_seq}
## B5 (H17) · `deliveries` is the persistent physical queue: one entry per bought item that is not usable
## yet (weapon/upgrade PENDING_DELIVERY, firmware PURCHASED). Stages: QUEUED (on its way) → DELIVERED (in
## the safehouse: at the door, carried or on the floor) ⇄ BENCH (on the workbench; `step` = assembly
## steps already done). Completing the assembly / USB install removes the entry and makes the item usable.
## The inventory tables stay the source of truth: reconcile_deliveries() rebuilds the queue from them.
## `paid` stores what was charged, so a refund is exact even if catalog prices change later.
## Schema 0 = any older dictionary without schema_version (pre-versioned format: credits +
## owned_weapons list); it is migrated, never rejected. A newer schema is refused (never downgraded).
## Starting values approved by the creator as PROVISIONAL (D-042): 2000 credits, initial weapons.
## B6 (H20/H21) · schema 3 adds `contracts`: {completed, by_difficulty{easy,normal,hard}, last{}} — the
## record of won contracts (the last breakdown is shown on the PC). Rewards themselves are the trophies,
## flags and credits written by GameState.complete_contract in the same transaction.
## D-107 · optional `contracts.progress` {level, difficulty, general_alarm, ghost_failed, kills, seconds}: the
## next level of the contract in progress (levels completed so far are kept between sessions). Absent = no
## contract in progress. An invalid entry is dropped with a repair notice, never rejecting the whole save.

const SCHEMA_VERSION := 3
const STARTING_CREDITS := 2000
const LEDGER_LIMIT := 128
const DIFFICULTIES: Array[String] = ["easy", "normal", "hard"]
const DEFAULT_DIFFICULTY := "normal"
const DEFAULT_ULTIMATE := "dead_eye"
## Ultimate ids (mirror of UltimateController.ORDER, checked by a unit test; kept here as plain strings
## so the save layer never references gameplay scripts).
const ULTIMATES: Array[String] = ["dead_eye", "aimbot", "overdrive"]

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
## B5 · Delivery kinds and stages (H17).
const KIND_WEAPON := "weapon"
const KIND_UPGRADE := "upgrade"
const KIND_FIRMWARE := "firmware"
const DELIVERY_KINDS: Array[String] = [KIND_WEAPON, KIND_UPGRADE, KIND_FIRMWARE]
const QUEUED := "queued"
const DELIVERED := "delivered"
const BENCH := "bench"
const DELIVERY_STAGES: Array[String] = [QUEUED, DELIVERED, BENCH]
## Workbench steps: weapon 4, upgrade 3, firmware = one USB install. PROVISIONAL_VALUE.
const ASSEMBLY_STEPS := {"weapon": 4, "upgrade": 3, "firmware": 1}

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
var deliveries: Array = []
var delivery_seq := 0
var contracts: Dictionary = empty_contract_record()
## Filled by parse(): what was migrated/repaired while reading (shown as notices, never silent).
var repairs: PackedStringArray = []


static func empty_contract_record() -> Dictionary:
    return {"completed": 0, "by_difficulty": {"easy": 0, "normal": 0, "hard": 0}, "last": {}}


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
    copy.deliveries = deliveries.duplicate(true)
    copy.delivery_seq = delivery_seq
    copy.contracts = contracts.duplicate(true)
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
        "deliveries": deliveries.duplicate(true),
        "delivery_seq": delivery_seq,
        "contracts": contracts.duplicate(true),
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


# --- B5 · Delivery queue (H17) and loadout (H18) -----------------------------------------------

static func delivery_key(kind: String, item: String) -> String:
    return "%s:%s" % [kind, item]


func find_delivery(key: String) -> Dictionary:
    for entry in deliveries:
        if entry.key == key:
            return entry
    return {}


## Adds a QUEUED delivery at the end of the queue (purchase order). No-op if it already exists.
func enqueue_delivery(kind: String, item: String) -> void:
    var key := delivery_key(kind, item)
    if not find_delivery(key).is_empty():
        return
    delivery_seq += 1
    deliveries.append({"key": key, "kind": kind, "item": item, "stage": QUEUED, "step": 0, "seq": delivery_seq})


func remove_delivery(key: String) -> void:
    deliveries = deliveries.filter(func(entry): return entry.key != key)


func remove_deliveries_of_kind(kind: String) -> void:
    deliveries = deliveries.filter(func(entry): return entry.kind != kind)


## Deliveries in purchase order.
func ordered_deliveries() -> Array:
    var result := deliveries.duplicate()
    result.sort_custom(func(a, b): return a.seq < b.seq)
    return result


func deliveries_in(stage: String) -> Array:
    return ordered_deliveries().filter(func(entry): return entry.stage == stage)


## Items that must be travelling: weapon/upgrade PENDING_DELIVERY and firmware PURCHASED.
func pending_delivery_keys() -> Array[String]:
    var keys: Array[String] = []
    for spec in [[KIND_WEAPON, weapons, PENDING_DELIVERY], [KIND_UPGRADE, upgrades, PENDING_DELIVERY],
            [KIND_FIRMWARE, firmware, PURCHASED]]:
        for id in spec[1]:
            if spec[1][id].state == spec[2]:
                keys.append(delivery_key(spec[0], id))
    return keys


## Makes the queue match the inventory: exactly one delivery per pending item, none for anything else,
## at most one on the bench, steps within range. Returns what was repaired (empty = consistent).
## Never charges or refunds: credits and item states are the truth, the queue only follows them.
func reconcile_deliveries() -> PackedStringArray:
    var fixes := PackedStringArray()
    var expected := pending_delivery_keys()
    var kept: Array = []
    var seen := {}
    var bench_used := false
    for entry in ordered_deliveries():
        if not expected.has(entry.key) or seen.has(entry.key):
            fixes.append("REMOVED delivery %s" % entry.key)
            continue
        seen[entry.key] = true
        var fixed: Dictionary = entry.duplicate()
        if fixed.stage == BENCH:
            if bench_used:
                fixed.stage = DELIVERED
                fixes.append("MOVED %s from the bench to the door" % entry.key)
            bench_used = true
        var limit: int = int(ASSEMBLY_STEPS.get(fixed.kind, 1)) - 1
        if fixed.step < 0 or fixed.step > limit:
            fixed.step = clampi(fixed.step, 0, limit)
            fixes.append("CLAMPED step of %s" % entry.key)
        kept.append(fixed)
    for entry in kept:
        delivery_seq = maxi(delivery_seq, int(entry.seq))
    for key in expected:
        if not seen.has(key):
            delivery_seq += 1
            var parts := key.split(":", true, 1)
            kept.append({"key": key, "kind": parts[0], "item": parts[1], "stage": QUEUED, "step": 0, "seq": delivery_seq})
            fixes.append("QUEUED missing delivery %s" % key)
    if not fixes.is_empty():
        deliveries = kept
    return fixes


## Exactly three slots as saved ("" = empty slot). Callers still validate ownership (GameState).
func loadout_slots() -> Array[String]:
    var result: Array[String] = []
    for index in range(3):
        result.append(String(loadout[index]) if index < loadout.size() else "")
    return result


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
    var result := _from_current(dict)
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
        1:
            # B5 · schema 2 adds the delivery queue; reconcile_deliveries() fills it from the inventory.
            var out: Dictionary = dict.duplicate(true)
            out.schema_version = 2
            out.deliveries = []
            out.delivery_seq = 0
            return {"ok": true, "dict": out}
        2:
            # B6 · schema 3 adds the record of won contracts (none yet).
            var out: Dictionary = dict.duplicate(true)
            out.schema_version = 3
            out.contracts = empty_contract_record()
            return {"ok": true, "dict": out}
    return {"ok": false, "error": "NO_MIGRATION_FROM %d" % from_version}


static func _from_current(dict: Dictionary) -> Dictionary:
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
    var queue: Variant = dict.get("deliveries")
    if not queue is Array or not _is_whole(dict.get("delivery_seq")) or int(dict.get("delivery_seq")) < 0:
        return _fail("deliveries must be a list and delivery_seq a whole number >= 0")
    data.delivery_seq = int(dict.delivery_seq)
    for entry in queue:
        if not entry is Dictionary or not entry.get("key") is String or not entry.get("item") is String \
                or not DELIVERY_KINDS.has(entry.get("kind")) or not DELIVERY_STAGES.has(entry.get("stage")) \
                or not _is_whole(entry.get("step")) or not _is_whole(entry.get("seq")):
            return _fail("deliveries entries need key, kind, item, stage, step and seq")
        data.deliveries.append({"key": entry.key, "kind": entry.kind, "item": entry.item, "stage": entry.stage,
                "step": int(entry.step), "seq": int(entry.seq)})
    var record: Variant = dict.get("contracts")
    var record_error := _check_contracts(record)
    if record_error != "":
        return _fail("contracts: %s" % record_error)
    data.contracts = {"completed": int(record.completed), "by_difficulty": {}, "last": (record.last as Dictionary).duplicate(true)}
    for difficulty in DIFFICULTIES:
        data.contracts.by_difficulty[difficulty] = int(record.by_difficulty.get(difficulty, 0))
    if record.has("progress"):
        var progress := normalized_progress(record.progress)
        if progress.is_empty():
            data.repairs.append("REPAIRED contract progress (invalid, dropped)")
        else:
            data.contracts.progress = progress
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


static func _check_contracts(record: Variant) -> String:
    if not record is Dictionary:
        return "must be an object"
    if not _is_whole(record.get("completed")) or int(record.get("completed")) < 0:
        return "completed must be a whole number >= 0"
    var by: Variant = record.get("by_difficulty")
    if not by is Dictionary:
        return "by_difficulty must be an object"
    for key in by:
        if not DIFFICULTIES.has(key) or not _is_whole(by[key]) or int(by[key]) < 0:
            return "by_difficulty has an invalid entry %s" % key
    if not record.get("last") is Dictionary:
        return "last must be an object"
    return ""


## D-107 · Validated copy of a contract progress entry ({} when it is not valid).
static func normalized_progress(value: Variant) -> Dictionary:
    if not value is Dictionary:
        return {}
    var entry: Dictionary = value
    if not _is_whole(entry.get("level")) or int(entry.level) < 2 or int(entry.level) > 5:
        return {}
    if not DIFFICULTIES.has(entry.get("difficulty")):
        return {}
    var kills: Variant = entry.get("kills", 0)
    var seconds: Variant = entry.get("seconds", 0.0)
    if not _is_whole(kills) or int(kills) < 0 or not (seconds is float or seconds is int) or float(seconds) < 0.0:
        return {}
    return {"level": int(entry.level), "difficulty": String(entry.difficulty),
            "general_alarm": bool(entry.get("general_alarm", false)), "ghost_failed": bool(entry.get("ghost_failed", false)),
            "kills": int(kills), "seconds": float(seconds)}


static func _is_whole(value: Variant) -> bool:
    if value is int:
        return true
    return value is float and is_finite(value) and is_equal_approx(value, roundf(value))


static func _fail(error: String) -> Dictionary:
    return {"ok": false, "data": null, "error": error, "migrated_from": -1}

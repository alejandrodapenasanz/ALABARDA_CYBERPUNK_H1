class_name GameState
extends RefCounted
## H13 · Owner of persistent progress: credits (single currency), inventory with stable ids, difficulty
## setting, and the transaction/autosave rules every later system uses (H14 firmware, H15 shop).
##
## Transaction contract (all mutations go through transact()):
## - Idempotent: a transaction id that was already applied returns {ok, duplicate} without charging.
## - Safe: the change is applied to a COPY of SaveData and saved atomically (autosave, D-013); only
##   if the save succeeds does the copy become the live state. A failed save changes nothing.
## - Credits can never become negative; prices/refunds are whole numbers.
## - A save from a newer schema blocks every write (the game runs from memory, nothing is lost).
## Result dictionaries: {ok: bool, code: String, delta: int, duplicate: bool}.

signal changed

const FIRMWARE_TREE := preload("res://resources/progress/firmware_tree.tres")
## Path, not a const preload: preloading it here made GameState part of a script cycle that leaked at exit.
const SHOP_CATALOG_PATH := "res://resources/progress/shop_catalog.tres"
## H14 firmware status of a node (UI and tests).
const LOCKED := "locked"
const AVAILABLE := "available"

var store: SaveStore
var data: SaveData
var notices: PackedStringArray = []
var save_blocked := false
var source := "new"
var _auto_id := 0
## H14 · Tree in use (tests may inject a fixture tree before any firmware call).
var firmware_tree: FirmwareTree = FIRMWARE_TREE
## H15 · Commercial catalog in use (tests may inject a fixture catalog).
var catalog: ShopCatalog = load(SHOP_CATALOG_PATH)


## Loads (or recovers) the save at `save_path` ("" = default slot). A recovered or repaired state is
## written back at once so the main file is valid again; a brand-new game is only written on its
## first transaction (opening the game never creates files by itself).
static func open(save_path: String = "") -> GameState:
    var state := GameState.new()
    state.store = SaveStore.new(save_path)
    var loaded := state.store.load_state()
    state.data = loaded.data
    state.notices = loaded.notices
    state.save_blocked = loaded.blocked
    state.source = loaded.source
    if loaded.needs_write and state.store.save(state.data) != OK:
        state.notices.append("NO SE PUDO REESCRIBIR EL GUARDADO RECUPERADO: %s" % state.store.last_error)
    return state


func credits() -> int:
    return data.credits


func weapon_state(id: String) -> String:
    return data.item_state(data.weapons, id)


## Usable weapon (initial or delivered). A purchased weapon pending delivery (H17) is not usable yet.
func owns_weapon(id: String) -> bool:
    return weapon_state(id) == SaveData.OWNED


func difficulty_profile() -> DifficultyProfile:
    return DifficultyProfile.load_profile(data.difficulty)


func next_transaction_id(kind: String) -> String:
    _auto_id += 1
    return "%s-%d-%d-%d" % [kind, data.save_counter, Time.get_ticks_usec(), _auto_id]


## Generic transaction. `apply(draft: SaveData) -> Dictionary` mutates the draft and returns
## {ok, code, delta}. See the class contract.
func transact(transaction_id: String, kind: String, item: String, apply: Callable) -> Dictionary:
    if transaction_id != "" and data.has_transaction(transaction_id):
        return {"ok": true, "code": "DUPLICATE", "delta": 0, "duplicate": true}
    if save_blocked:
        return _result(false, "SAVE_BLOCKED")
    var draft := data.duplicate_data()
    var outcome: Dictionary = apply.call(draft)
    if not outcome.get("ok", false):
        return _result(false, outcome.get("code", "REJECTED"))
    if draft.credits < 0:
        return _result(false, "NEGATIVE_CREDITS")
    var delta := int(outcome.get("delta", 0))
    draft.record_transaction(transaction_id if transaction_id != "" else next_transaction_id(kind), kind, item, delta)
    draft.save_counter += 1
    if store.save(draft) != OK:
        return _result(false, "SAVE_FAILED")
    data = draft
    changed.emit()
    return {"ok": true, "code": outcome.get("code", "OK"), "delta": delta, "duplicate": false}


## Adds credits (future contract rewards H21; fixtures). Rejects non-positive amounts.
func grant_credits(amount: int, transaction_id: String = "", reason: String = "grant") -> Dictionary:
    return transact(transaction_id, "grant", reason, func(draft: SaveData) -> Dictionary:
        if amount <= 0:
            return {"ok": false, "code": "INVALID_AMOUNT"}
        draft.credits += amount
        return {"ok": true, "delta": amount})


## Difficulty is a setting: it never touches credits, inventory or firmware. Applies from the next attempt.
func set_difficulty(id: String, transaction_id: String = "") -> Dictionary:
    return transact(transaction_id, "difficulty", id, func(draft: SaveData) -> Dictionary:
        if not SaveData.DIFFICULTIES.has(id):
            return {"ok": false, "code": "UNKNOWN_DIFFICULTY"}
        if draft.difficulty == id:
            return {"ok": false, "code": "UNCHANGED"}
        draft.difficulty = id
        return {"ok": true, "delta": 0})


func next_difficulty() -> String:
    var index := SaveData.DIFFICULTIES.find(data.difficulty)
    return SaveData.DIFFICULTIES[(index + 1) % SaveData.DIFFICULTIES.size()]


## Effects for a new attempt: difficulty + installed firmware + installed upgrades. Never cached.
func build_effects() -> ProgressEffects:
    var effects := ProgressEffects.new(difficulty_profile())
    _add_installed_effects(effects)
    return effects


## INSTALLED firmware (H14) and INSTALLED physical upgrades (H15). Bought-but-not-installed items
## never contribute: buying does not activate anything (D-006).
func _add_installed_effects(effects: ProgressEffects) -> void:
    for item in firmware_tree.nodes:
        if data.item_state(data.firmware, item.id) == SaveData.INSTALLED:
            effects.add_source("firmware:" + item.id, item.effects)
    for item in catalog.upgrades():
        if data.item_state(data.upgrades, item.id) == SaveData.INSTALLED:
            effects.add_source("upgrade:" + item.id, item.effects)


# --- H14 · Firmware -----------------------------------------------------------------------------

## LOCKED (prerequisite missing) / AVAILABLE (can be bought) / PURCHASED (USB pending) / INSTALLED.
func firmware_status(id: String) -> String:
    var state := data.item_state(data.firmware, id)
    if state != "":
        return state
    var item := firmware_tree.node(id)
    if item == null:
        return ""
    for requirement in item.requires:
        if data.item_state(data.firmware, requirement) == "":
            return LOCKED
    return AVAILABLE


## Buys a perk: needs its prerequisites bought and enough credits. It does not activate any effect.
func buy_firmware(id: String, transaction_id: String = "") -> Dictionary:
    return transact(transaction_id, "buy_firmware", id, func(draft: SaveData) -> Dictionary:
        var item := firmware_tree.node(id)
        if item == null:
            return {"ok": false, "code": "UNKNOWN_ITEM"}
        if draft.item_state(draft.firmware, id) != "":
            return {"ok": false, "code": "ALREADY_OWNED"}
        for requirement in item.requires:
            if draft.item_state(draft.firmware, requirement) == "":
                return {"ok": false, "code": "MISSING_PREREQUISITE"}
        if draft.credits < item.cost:
            return {"ok": false, "code": "INSUFFICIENT_CREDITS"}
        draft.credits -= item.cost
        draft.firmware[id] = {"state": SaveData.PURCHASED, "paid": item.cost}
        return {"ok": true, "delta": -item.cost})


## USB installation (provisional interaction in B4; the physical USB flow is H17). Only once per perk,
## only when bought and with every prerequisite already installed. Effects apply from the next attempt.
func install_firmware(id: String, transaction_id: String = "") -> Dictionary:
    return transact(transaction_id, "install_firmware", id, func(draft: SaveData) -> Dictionary:
        var item := firmware_tree.node(id)
        if item == null:
            return {"ok": false, "code": "UNKNOWN_ITEM"}
        var state := draft.item_state(draft.firmware, id)
        if state == "":
            return {"ok": false, "code": "NOT_PURCHASED"}
        if state == SaveData.INSTALLED:
            return {"ok": false, "code": "ALREADY_INSTALLED"}
        for requirement in item.requires:
            if draft.item_state(draft.firmware, requirement) != SaveData.INSTALLED:
                return {"ok": false, "code": "PREREQUISITE_NOT_INSTALLED"}
        draft.firmware[id] = {"state": SaveData.INSTALLED, "paid": int(draft.firmware[id].paid)}
        return {"ok": true, "delta": 0})


## Full respec: every bought perk (installed or not) is removed and exactly what was paid is refunded.
## With nothing to refund it changes nothing (safe to repeat).
func respec_firmware(transaction_id: String = "") -> Dictionary:
    if transaction_id != "" and data.has_transaction(transaction_id):
        return {"ok": true, "code": "DUPLICATE", "delta": 0, "duplicate": true}
    if data.firmware.is_empty():
        return {"ok": true, "code": "NOTHING_TO_REFUND", "delta": 0, "duplicate": false}
    return transact(transaction_id, "respec", "firmware", func(draft: SaveData) -> Dictionary:
        var refund := 0
        for id in draft.firmware:
            refund += int(draft.firmware[id].paid)
        draft.firmware = {}
        draft.credits += refund
        return {"ok": true, "delta": refund})


func firmware_refund_total() -> int:
    var total := 0
    for id in data.firmware:
        total += int(data.firmware[id].paid)
    return total


## Bought perks whose USB can be installed now (prerequisites installed), in tree order.
func installable_firmware() -> PackedStringArray:
    var result := PackedStringArray()
    for item in firmware_tree.nodes:
        if data.item_state(data.firmware, item.id) != SaveData.PURCHASED:
            continue
        if Array(item.requires).all(func(r): return data.item_state(data.firmware, r) == SaveData.INSTALLED):
            result.append(item.id)
    return result


# --- H15 · Commercial catalog (weapons + physical upgrades) -------------------------------------

## Weapon: OWNED (initial or delivered) / PENDING_DELIVERY (bought, H17 delivers it) / AVAILABLE.
func weapon_shop_status(id: String) -> String:
    var state := weapon_state(id)
    return state if state != "" else AVAILABLE


## Upgrade: INSTALLED / PENDING_DELIVERY / AVAILABLE / LOCKED (its weapon was never bought).
func upgrade_status(id: String) -> String:
    var state := data.item_state(data.upgrades, id)
    if state != "":
        return state
    var item := catalog.item(id)
    if item == null or item.kind != ShopItem.UPGRADE:
        return ""
    return AVAILABLE if weapon_state(item.weapon_id) != "" else LOCKED


## Buys one of the non-initial weapons. It is NOT handed over or equipped: it stays PENDING_DELIVERY
## until the physical delivery of H17. Initial weapons are always owned and never sold.
func buy_weapon(id: String, transaction_id: String = "") -> Dictionary:
    return transact(transaction_id, "buy_weapon", id, func(draft: SaveData) -> Dictionary:
        if SaveData.initial_weapon_ids().has(id):
            return {"ok": false, "code": "INITIAL_ITEM"}
        var item := catalog.item(id)
        if item == null or item.kind != ShopItem.WEAPON:
            return {"ok": false, "code": "UNKNOWN_ITEM"}
        if draft.item_state(draft.weapons, id) != "":
            return {"ok": false, "code": "ALREADY_OWNED"}
        if draft.credits < item.cost:
            return {"ok": false, "code": "INSUFFICIENT_CREDITS"}
        draft.credits -= item.cost
        draft.weapons[id] = {"state": SaveData.PENDING_DELIVERY, "paid": item.cost}
        return {"ok": true, "delta": -item.cost})


## Buys a physical upgrade (once). Requires its weapon bought (owned or pending delivery). It stays
## PENDING_DELIVERY with no effect until H17 mounts it (INSTALLED); only installed upgrades apply.
func buy_upgrade(id: String, transaction_id: String = "") -> Dictionary:
    return transact(transaction_id, "buy_upgrade", id, func(draft: SaveData) -> Dictionary:
        var item := catalog.item(id)
        if item == null or item.kind != ShopItem.UPGRADE:
            return {"ok": false, "code": "UNKNOWN_ITEM"}
        if draft.item_state(draft.upgrades, id) != "":
            return {"ok": false, "code": "ALREADY_OWNED"}
        if draft.item_state(draft.weapons, item.weapon_id) == "":
            return {"ok": false, "code": "NOT_OWNED_WEAPON"}
        if draft.credits < item.cost:
            return {"ok": false, "code": "INSUFFICIENT_CREDITS"}
        draft.credits -= item.cost
        draft.upgrades[id] = {"state": SaveData.PENDING_DELIVERY, "paid": item.cost}
        return {"ok": true, "delta": -item.cost})


## Loadout of a new attempt: initial weapons are always playable whatever the credits (no economic
## lock); weapons pending delivery are never usable. The arena floor pickups stay free (D-034).
func playable_weapon_ids() -> Array[String]:
    var result: Array[String] = []
    for id in WeaponSlots.CATALOG_ORDER:
        if owns_weapon(String(id)):
            result.append(String(id))
    return result


func _result(ok: bool, code: String) -> Dictionary:
    return {"ok": ok, "code": code, "delta": 0, "duplicate": false}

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
    var needs_write: bool = loaded.needs_write
    # B5 · The delivery queue follows the inventory (migrated saves, interrupted or edited files):
    # nothing bought is lost and nothing is duplicated. Repairs are shown, never silent.
    var fixes := state.data.reconcile_deliveries()
    if not fixes.is_empty():
        state.notices.append("DELIVERIES REPAIRED: %s" % ", ".join(fixes))
        needs_write = needs_write or not state.save_blocked
    if needs_write and state.store.save(state.data) != OK:
        state.notices.append("COULD NOT REWRITE THE RECOVERED SAVE: %s" % state.store.last_error)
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
    return {"ok": true, "code": outcome.get("code", "OK"), "delta": delta, "duplicate": false,
            "key": outcome.get("key", "")}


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
        draft.enqueue_delivery(SaveData.KIND_FIRMWARE, id)  # B5 · the USB travels like any package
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
        draft.remove_delivery(SaveData.delivery_key(SaveData.KIND_FIRMWARE, id))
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
        draft.remove_deliveries_of_kind(SaveData.KIND_FIRMWARE)  # no orphan USB packages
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
        draft.enqueue_delivery(SaveData.KIND_WEAPON, id)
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
        draft.enqueue_delivery(SaveData.KIND_UPGRADE, id)
        return {"ok": true, "delta": -item.cost})


## Loadout of a new attempt: initial weapons are always playable whatever the credits (no economic
## lock); weapons pending delivery are never usable. The arena floor pickups stay free (D-034).
func playable_weapon_ids() -> Array[String]:
    var result: Array[String] = []
    for id in WeaponSlots.CATALOG_ORDER:
        if owns_weapon(String(id)):
            result.append(String(id))
    return result


# --- B5 · H17 Physical deliveries ---------------------------------------------------------------
## Purchase → QUEUED → (doorbell) DELIVERED at the door → BENCH → assembly steps / USB install → usable.
## Every transition is one transaction (autosaved, refused when illegal), so repeating an action, a
## failed save or closing the game mid-way never loses or duplicates an item. Carrying a package is not
## saved: a carried/dropped package keeps its last saved stage (door or bench) and reappears there.

## Packages that may wait at the door at the same time (the rest stays queued). PROVISIONAL_VALUE.
const DOOR_CAPACITY := 3


func deliveries() -> Array:
    return data.ordered_deliveries()


func delivery(key: String) -> Dictionary:
    return data.find_delivery(key)


func bench_delivery() -> Dictionary:
    var on_bench := data.deliveries_in(SaveData.BENCH)
    return on_bench[0] if not on_bench.is_empty() else {}


func delivery_steps(key: String) -> int:
    return int(SaveData.ASSEMBLY_STEPS.get(delivery(key).get("kind", ""), 1))


## Display name of the item a delivery carries.
func delivery_name(key: String) -> String:
    var entry := delivery(key)
    if entry.is_empty():
        return key
    match entry.kind:
        SaveData.KIND_FIRMWARE:
            var node := firmware_tree.node(entry.item)
            return "USB %s %s" % [entry.item, node.display_name if node != null else ""]
        _:
            var item := catalog.item(entry.item)
            return item.display_name if item != null else entry.item


## Doorbell: the oldest QUEUED package arrives at the door (if there is room). Returns its key.
func arrive_next_delivery(transaction_id: String = "") -> Dictionary:
    return transact(transaction_id, "delivery_arrive", "door", func(draft: SaveData) -> Dictionary:
        if draft.deliveries_in(SaveData.DELIVERED).size() >= DOOR_CAPACITY:
            return {"ok": false, "code": "DOOR_FULL"}
        var queued := draft.deliveries_in(SaveData.QUEUED)
        if queued.is_empty():
            return {"ok": false, "code": "QUEUE_EMPTY"}
        queued[0].stage = SaveData.DELIVERED
        return {"ok": true, "delta": 0, "key": queued[0].key})


func place_on_bench(key: String, transaction_id: String = "") -> Dictionary:
    return transact(transaction_id, "bench_place", key, func(draft: SaveData) -> Dictionary:
        var entry := draft.find_delivery(key)
        if entry.is_empty():
            return {"ok": false, "code": "UNKNOWN_DELIVERY"}
        if entry.stage != SaveData.DELIVERED:
            return {"ok": false, "code": "NOT_DELIVERED"}
        if not draft.deliveries_in(SaveData.BENCH).is_empty():
            return {"ok": false, "code": "BENCH_OCCUPIED"}
        entry.stage = SaveData.BENCH
        return {"ok": true, "delta": 0, "key": key})


## Takes a package back off the bench (e.g. an upgrade whose weapon is not assembled yet). Completed
## assembly steps are kept.
func take_from_bench(key: String, transaction_id: String = "") -> Dictionary:
    return transact(transaction_id, "bench_take", key, func(draft: SaveData) -> Dictionary:
        var entry := draft.find_delivery(key)
        if entry.is_empty():
            return {"ok": false, "code": "UNKNOWN_DELIVERY"}
        if entry.stage != SaveData.BENCH:
            return {"ok": false, "code": "NOT_ON_BENCH"}
        entry.stage = SaveData.DELIVERED
        return {"ok": true, "delta": 0, "key": key})


## Why the package on the bench cannot be worked on now ("" = it can).
func bench_blocker(key: String) -> String:
    var entry := delivery(key)
    if entry.is_empty():
        return "UNKNOWN_DELIVERY"
    if entry.stage != SaveData.BENCH:
        return "NOT_ON_BENCH"
    match entry.kind:
        SaveData.KIND_UPGRADE:
            var item := catalog.item(entry.item)
            if item == null or not owns_weapon(item.weapon_id):
                return "WEAPON_NOT_ASSEMBLED"
        SaveData.KIND_FIRMWARE:
            var node := firmware_tree.node(entry.item)
            if node == null:
                return "UNKNOWN_ITEM"
            for requirement in node.requires:
                if data.item_state(data.firmware, requirement) != SaveData.INSTALLED:
                    return "PREREQUISITE_NOT_INSTALLED"
    return ""


## One assembly step of the weapon/upgrade on the bench. The last step makes it usable: weapon OWNED,
## upgrade INSTALLED (its effect applies from the next attempt). code STEP or COMPLETED.
func assembly_step(key: String, transaction_id: String = "") -> Dictionary:
    return transact(transaction_id, "assembly_step", key, func(draft: SaveData) -> Dictionary:
        var entry := draft.find_delivery(key)
        if entry.is_empty():
            return {"ok": false, "code": "UNKNOWN_DELIVERY"}
        if entry.stage != SaveData.BENCH:
            return {"ok": false, "code": "NOT_ON_BENCH"}
        if entry.kind == SaveData.KIND_FIRMWARE:
            return {"ok": false, "code": "USE_USB"}
        if entry.kind == SaveData.KIND_UPGRADE:
            var item := catalog.item(entry.item)
            if item == null or draft.item_state(draft.weapons, item.weapon_id) != SaveData.OWNED:
                return {"ok": false, "code": "WEAPON_NOT_ASSEMBLED"}
        entry.step += 1
        if entry.step < int(SaveData.ASSEMBLY_STEPS[entry.kind]):
            return {"ok": true, "delta": 0, "code": "STEP", "key": key}
        var table: Dictionary = draft.weapons if entry.kind == SaveData.KIND_WEAPON else draft.upgrades
        table[entry.item] = {"state": SaveData.OWNED if entry.kind == SaveData.KIND_WEAPON else SaveData.INSTALLED,
                "paid": int(table[entry.item].paid)}
        draft.remove_delivery(key)
        return {"ok": true, "delta": 0, "code": "COMPLETED", "key": key})


## Installs the firmware USB that is on the bench (once; prerequisites must be installed). Effects apply
## from the next attempt and stay until a respec.
func install_usb(key: String, transaction_id: String = "") -> Dictionary:
    var entry := delivery(key)
    if entry.is_empty():
        return _result(false, "UNKNOWN_DELIVERY")
    if entry.kind != SaveData.KIND_FIRMWARE:
        return _result(false, "NOT_A_USB")
    if entry.stage != SaveData.BENCH:
        return _result(false, "NOT_ON_BENCH")
    return install_firmware(entry.item, transaction_id)


# --- B5 · H18 Arsenal, ultimate and showcase ----------------------------------------------------

## Saved loadout ready for a new attempt: exactly three slots, only usable (OWNED) weapons, no duplicate
## models; anything else becomes an empty slot (&""). Empty slots are allowed (P-011 still decides
## whether the contract can start with fewer than three weapons).
func saved_loadout() -> Array[StringName]:
    var result: Array[StringName] = []
    for id in data.loadout_slots():
        var usable := id != "" and owns_weapon(id) and not result.has(StringName(id))
        result.append(StringName(id) if usable else &"")
    return result


## Why `id` cannot go into a slot ("" = it can). "" as id means "empty the slot".
func loadout_blocker(id: String) -> String:
    if id == "":
        return ""
    if not WeaponSlots.CATALOG.has(StringName(id)):
        return "UNKNOWN_ITEM"
    match weapon_state(id):
        SaveData.OWNED:
            return ""
        SaveData.PENDING_DELIVERY:
            return "WEAPON_NOT_ASSEMBLED"
    return "NOT_OWNED_WEAPON"


## Saves the three slots (any three usable weapons, no categories, no duplicate model; "" = empty).
func set_loadout(ids: Array, transaction_id: String = "") -> Dictionary:
    return transact(transaction_id, "loadout", ",".join(ids), func(draft: SaveData) -> Dictionary:
        if ids.size() != WeaponSlots.SLOT_COUNT:
            return {"ok": false, "code": "INVALID_LOADOUT"}
        var seen := {}
        for raw in ids:
            var id := String(raw)
            if id == "":
                continue
            if seen.has(id):
                return {"ok": false, "code": "DUPLICATE_WEAPON"}
            seen[id] = true
            if not WeaponSlots.CATALOG.has(StringName(id)):
                return {"ok": false, "code": "UNKNOWN_ITEM"}
            var state := draft.item_state(draft.weapons, id)
            if state == SaveData.PENDING_DELIVERY:
                return {"ok": false, "code": "WEAPON_NOT_ASSEMBLED"}
            if state != SaveData.OWNED:
                return {"ok": false, "code": "NOT_OWNED_WEAPON"}
        var normalized: Array = ids.map(func(raw): return String(raw))
        if JSON.stringify(normalized) == JSON.stringify(Array(draft.loadout_slots())):
            return {"ok": false, "code": "UNCHANGED"}
        draft.loadout = normalized
        return {"ok": true, "delta": 0})


## Puts `id` ("" = empty) into `slot`, keeping the other two slots as saved.
func assign_loadout_slot(slot: int, id: String, transaction_id: String = "") -> Dictionary:
    if slot < 0 or slot >= WeaponSlots.SLOT_COUNT:
        return _result(false, "INVALID_SLOT")
    var ids: Array = saved_loadout().map(func(value): return String(value))
    if id != "" and ids.has(id) and ids.find(id) != slot:
        return _result(false, "DUPLICATE_WEAPON")
    ids[slot] = id
    return set_loadout(ids, transaction_id)


func saved_ultimate() -> String:
    return data.equipped_ultimate if SaveData.ULTIMATES.has(data.equipped_ultimate) else SaveData.DEFAULT_ULTIMATE


func set_equipped_ultimate(id: String, transaction_id: String = "") -> Dictionary:
    return transact(transaction_id, "ultimate", id, func(draft: SaveData) -> Dictionary:
        if not SaveData.ULTIMATES.has(id):
            return {"ok": false, "code": "UNKNOWN_ITEM"}
        if draft.equipped_ultimate == id:
            return {"ok": false, "code": "UNCHANGED"}
        draft.equipped_ultimate = id
        return {"ok": true, "delta": 0})


## Firmware perks whose USB is installed (read-only view for the arsenal; activation is the USB only).
func installed_firmware_ids() -> Array[String]:
    var result: Array[String] = []
    for item in firmware_tree.nodes:
        if data.item_state(data.firmware, item.id) == SaveData.INSTALLED:
            result.append(item.id)
    return result


func has_trophy(id: String) -> bool:
    return data.trophies.has(id)


# --- B6 · H19 Contract start ---------------------------------------------------------------------

## Why the Yakuza contract cannot start with the saved loadout ("" = it can). P-011 resolved by D-055:
## one usable weapon is enough; zero weapons is refused. Empty slots stay allowed in the arsenal.
func contract_start_blocker() -> String:
    for id in saved_loadout():
        if id != &"":
            return ""
    return "NO_WEAPONS"


func _result(ok: bool, code: String) -> Dictionary:
    return {"ok": ok, "code": code, "delta": 0, "duplicate": false}


# --- B6 · H20/H21 Contract victory --------------------------------------------------------------

const CONTRACT_TROPHY := "yakuza_contract"
const BOSS_TROPHY := "yakuza_boss"
const SHURIKEN_FLAG := "shuriken_unlocked"


## Victory of ONE contract attempt, in one autosaved transaction keyed by the attempt id: trophies (contract
## and boss), the future-shuriken flag (never a playable weapon, D-010), the record of won contracts and the
## payout credits of `breakdown` ({base, bonuses, total}; {} = no credits). Repeating the same attempt id pays
## nothing (idempotent), a defeat never calls this, and nothing here touches HP, energy or weapons.
## `info` adds {seconds, kills} to the record shown on the PC.
func complete_contract(attempt_id: String, difficulty: String, breakdown: Dictionary = {}, info: Dictionary = {}) -> Dictionary:
    if attempt_id == "":
        return _result(false, "INVALID_ATTEMPT")
    return transact("contract-win-" + attempt_id, "contract_win", difficulty, func(draft: SaveData) -> Dictionary:
        if not SaveData.DIFFICULTIES.has(difficulty):
            return {"ok": false, "code": "UNKNOWN_DIFFICULTY"}
        var total := int(breakdown.get("total", 0))
        if total < 0:
            return {"ok": false, "code": "INVALID_AMOUNT"}
        var first_boss := not draft.trophies.has(BOSS_TROPHY)
        for trophy in [CONTRACT_TROPHY, BOSS_TROPHY]:
            if not draft.trophies.has(trophy):
                draft.trophies.append(trophy)
        draft.flags[SHURIKEN_FLAG] = true
        draft.contracts.erase("progress")  # D-107 · the contract is over: no level left in progress
        draft.credits += total
        draft.contracts.completed = int(draft.contracts.completed) + 1
        draft.contracts.by_difficulty[difficulty] = int(draft.contracts.by_difficulty.get(difficulty, 0)) + 1
        draft.contracts.last = {"attempt": attempt_id, "difficulty": difficulty,
                "base": int(breakdown.get("base", 0)), "bonuses": (breakdown.get("bonuses", []) as Array).duplicate(true),
                "total": total, "seconds": int(info.get("seconds", 0)), "kills": int(info.get("kills", 0))}
        return {"ok": true, "delta": total, "code": "FIRST_BOSS" if first_boss else "OK"})


## D-107 · A level of the contract is complete: saves the next level and the contract-wide state, keyed by
## the attempt id (idempotent). The contract can be left and continued later from that level.
func save_contract_progress(attempt_id: String, progress: Dictionary) -> Dictionary:
    var clean := SaveData.normalized_progress(progress)
    if attempt_id == "" or clean.is_empty():
        return _result(false, "INVALID_PROGRESS")
    return transact("contract-level-" + attempt_id, "contract_level", "level_%d" % clean.level, func(draft: SaveData) -> Dictionary:
        draft.contracts.progress = clean
        return {"ok": true, "delta": 0})


## D-107 · Saved progress of the contract in progress ({} = none: it starts at level 1).
func contract_progress() -> Dictionary:
    return (data.contracts.get("progress", {}) as Dictionary).duplicate()


func contracts_completed() -> int:
    return int(data.contracts.get("completed", 0))


func last_contract() -> Dictionary:
    return data.contracts.get("last", {})

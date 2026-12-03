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

var store: SaveStore
var data: SaveData
var notices: PackedStringArray = []
var save_blocked := false
var source := "new"
var _auto_id := 0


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


## Extended by H14 (firmware) and H15 (upgrades); kept as a separate hook so H13 stands on its own.
func _add_installed_effects(_effects: ProgressEffects) -> void:
    pass


func _result(ok: bool, code: String) -> Dictionary:
    return {"ok": ok, "code": code, "delta": 0, "duplicate": false}

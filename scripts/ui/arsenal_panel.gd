class_name ArsenalPanel
extends ShopTerminal
## B5 · H18 · Arsenal of the safehouse (F on the weapon wall). Same panel, mouse and keyboard control as
## the PC terminal (ShopTerminal):
## - SLOT 1/2/3: put any usable weapon in any slot (free slots, no categories, D-027) or empty it; the
##   same model never goes in two slots (D-033); weapons pending delivery/assembly or never bought are
##   refused. Saved (GameState.set_loadout) and applied at once to the player in the safehouse.
## - ULTIMATE: the one equipped ultimate, saved.
## - FIRMWARE: read-only list of the perks whose USB is installed; nothing is activated from here.
## Whether a contract may start with fewer than three weapons stays P-011: empty slots are only allowed.

const ARSENAL := "arsenal"
const SLOT_TABS: Array[String] = ["SLOT 1", "SLOT 2", "SLOT 3"]


func title_text() -> String:
    return "ARSENAL · SAFEHOUSE"


func tabs() -> Array[String]:
    return ["SLOT 1", "SLOT 2", "SLOT 3", "ULTIMATE", "FIRMWARE"]


func _build_rows(tab_name: String) -> Array:
    if SLOT_TABS.has(tab_name):
        return _slot_rows(SLOT_TABS.find(tab_name))
    match tab_name:
        "ULTIMATE":
            return _ultimate_rows()
        "FIRMWARE":
            return _installed_firmware_rows()
    return []


func _slot_rows(slot: int) -> Array:
    var saved := game_state.saved_loadout()
    var current := "EMPTY" if saved[slot] == &"" else WeaponSlots.data_for(saved[slot]).display_name
    var result: Array = [{"text": "── SLOT %d · now: %s ──" % [slot + 1, current], "selectable": false},
            {"text": "%-22s %s" % ["— EMPTY —", "[IN THIS SLOT]" if saved[slot] == &"" else "empty the slot"],
                "selectable": true, "action": _assign.bind(slot, "")}]
    for id in WeaponSlots.CATALOG_ORDER:
        result.append({"text": "%-22s %s" % [WeaponSlots.data_for(id).display_name, _weapon_note(id, slot, saved)],
                "selectable": true, "action": _assign.bind(slot, String(id))})
    var filled := saved.filter(func(value): return value != &"").size()
    result.append({"text": "Weapons in slots: %d/3 · deploying with fewer than 3: PENDING (P-011)" % filled, "selectable": false})
    return result


func _weapon_note(id: StringName, slot: int, saved: Array[StringName]) -> String:
    var in_slot := saved.find(id)
    if in_slot == slot:
        return "[IN THIS SLOT]"
    if in_slot >= 0:
        return "IN SLOT %d" % (in_slot + 1)
    match game_state.loadout_blocker(String(id)):
        "":
            return "AVAILABLE"
        "WEAPON_NOT_ASSEMBLED":
            return "PENDING DELIVERY / ASSEMBLY"
    return "NOT BOUGHT"


func _ultimate_rows() -> Array:
    var result: Array = [{"text": "── EQUIPPED ULTIMATE (Q activates it with 100 energy) ──", "selectable": false}]
    for id in SaveData.ULTIMATES:
        result.append({"text": "%-14s %s" % [UltimateController.NAMES[StringName(id)],
                "[EQUIPPED]" if game_state.saved_ultimate() == id else ""], "selectable": true,
                "action": _equip_ultimate.bind(id)})
    return result


func _installed_firmware_rows() -> Array:
    var result: Array = [{"text": "── INSTALLED FIRMWARE (read-only) ──", "selectable": false}]
    for id in game_state.installed_firmware_ids():
        var node := game_state.firmware_tree.node(id)
        result.append({"text": "%-3s %-18s %s" % [id, node.display_name, node.description], "selectable": false})
    if result.size() == 1:
        result.append({"text": "None. Firmware activates by installing its USB on the WORKBENCH.", "selectable": false})
    else:
        result.append({"text": "Active until a respec. Activated by installing its USB on the WORKBENCH, never here.", "selectable": false})
    return result


func _assign(slot: int, id: String) -> void:
    var result := game_state.assign_loadout_slot(slot, id, game_state.next_transaction_id("loadout"))
    var label := "EMPTY" if id == "" else WeaponSlots.data_for(StringName(id)).display_name
    if not result.ok:
        _say("SLOT %d · %s: %s" % [slot + 1, label, _loadout_text(result.code, id)])
        return
    var applied := player == null or player.weapon_slots.replace_loadout(game_state.saved_loadout())
    _say("SLOT %d · %s%s" % [slot + 1, label, "" if applied else " · saved, applies when the attempt restarts"])


func _equip_ultimate(id: String) -> void:
    if player != null and player.ultimate.is_active():
        _say("WAIT FOR THE ACTIVE ULTIMATE TO END")
        return
    var result := game_state.set_equipped_ultimate(id, game_state.next_transaction_id("ultimate"))
    if not result.ok and result.code != "UNCHANGED":
        _say("ULTIMATE: %s" % _code_text(result.code))
        return
    if player != null:
        player.ultimate.set_equipped(StringName(id))
    _say("ULTIMATE EQUIPPED: %s" % UltimateController.NAMES[StringName(id)])


func _loadout_text(code: String, id: String) -> String:
    match code:
        "DUPLICATE_WEAPON":
            return "already in another slot (no duplicates)"
        "WEAPON_NOT_ASSEMBLED":
            return "pending delivery or assembly on the WORKBENCH"
        "NOT_OWNED_WEAPON":
            return "you don't own it: buy it on the PC"
        "UNCHANGED":
            return "no change" if id != "" else "the slot was already empty"
    return _code_text(code)


func _keys_text() -> String:
    return "↑↓ choose · ←→ tab · F assign · ESC exit · MOUSE: click selects, click again confirms"

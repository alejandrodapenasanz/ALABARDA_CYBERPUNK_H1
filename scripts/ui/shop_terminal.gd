class_name ShopTerminal
extends Control
## B4 → B5 · Terminal of the safehouse computer (H16): catalog prices, ownership and availability,
## firmware purchases/respec and the contract board. Opened with F on the PC of the safehouse (the B4
## arena console was retired: it stood inside the turret's range). Modern mouse + keyboard control:
##   keyboard: ↑/↓ (or W/S) select · ←/→ (or A/D) tab · F/ENTER confirm · R twice = full respec · ESC/TAB close
##   mouse: the cursor is shown while open · click a tab to open it · click a row to select it, click the
##   selected row again to confirm · wheel scrolls the selection.
## While open the player gets no input (E/F/fire/move/look do nothing in the world); closing restores the
## captured mouse and the FPS. Every action is a GameState transaction (idempotent, autosaved); installed
## firmware applies from the next attempt, so `closed(true)` asks the game to restart the attempt.
## Font: HomeVideo 20 px (A-003, D-020 terminal reference); layout/colours provisional, not approved art.
## Subclasses (ArsenalPanel, H18) reuse rows/cursor/tabs/mouse and override tabs()/_build_rows()/title_text().
## H17 · Buying only queues a physical delivery (ENTREGAS tab shows the queue in order). Firmware is
## installed only with its delivered USB on the workbench: the B4/H16 provisional USB mode was removed.
## D-092 · Desktop windows: open_window(tab) shows ONE option (no tab bar) inside a browser window of the
## laptop desktop (PcDesktop). ESC/TAB or the window's X close only that window (window_closed) and keep
## the session; close() ends the whole session as before (closed), e.g. on shutdown or contract accepted.
## D-093 · A window whose option has a web page (WEB_PAGES) shows that page instead of the text panel:
## WEAPONS is the KAGE ARMS web shop (WeaponShopPage). The page gets the left clicks; ESC/TAB still close.
## D-094 · CONTRACTS is THE BLACK LEDGER dark-web board (ContractBoardPage).
## D-096 · The other three options are web pages too: FIRMWARE is KAGEWARE.net (FirmwarePage), UPGRADES
## is STREET STEEL (UpgradesPage) and DELIVERIES is SILENT RUNNER courier tracking (DeliveriesPage). Every
## desktop window is now a web page with period ads; the text panel stays for the classic open().

signal opened(mode: String)
signal closed(effects_changed: bool)
signal message(text: String)
## B6 · The player accepted the Yakuza contract at this difficulty (the game starts it).
signal contract_requested(difficulty: String)
## D-092 · A desktop window was closed; the PC session goes on (back to the desktop).
signal window_closed

const CONTRACT_CONFIG_PATH := "res://resources/progress/contract_yakuza.tres"

const HOME_VIDEO := preload("res://resources/art_samples/font/HomeVideo-Regular.ttf")
const SHOP := "shop"
const ROWS_VISIBLE := 14
const FONT_SIZE := 20
const PANEL_POS := Vector2(170, 90)
const PANEL_SIZE := Vector2(940, 540)
## D-072 · Fitted panel (laptop screen): text scale and reserved heights.
const FIT_SCALE := 0.8
const FOOTER_HEIGHT := 68.0
const DETAIL_LINES := 2
const STATUS_TEXT := {
    "locked": "LOCKED", "available": "AVAILABLE", "purchased": "BOUGHT · USB PENDING",
    "installed": "INSTALLED", "owned": "OWNED", "pending_delivery": "PENDING DELIVERY",
}
## H15 · LOCKED upgrades read differently from locked firmware.
const UPGRADE_LOCKED_TEXT := "NEEDS THE WEAPON"

var game_state: GameState
var player: PlayerController
var mode := SHOP
var tab := 0
var cursor := 0
## [{text: String, selectable: bool, action: Callable}]
var rows: Array = []
var effects_dirty := false
var respec_armed := false
var last_message := ""
## Mouse mode this terminal asked for (VISIBLE while open). Kept because headless runs ignore mouse modes.
var requested_mouse_mode: int = Input.MOUSE_MODE_CAPTURED
## D-092 · Option shown alone in a desktop window ("" = classic panel with every tab).
var single_tab := ""
## D-092 · True from open() until close(): desktop windows reopen inside the same session.
var session := false
## D-093 · Web page shown in place of the text panel for the open window (null = text panel).
var web_page: Control
var _pages: Dictionary = {}
var _mouse_before: int = Input.MOUSE_MODE_CAPTURED
var _first_visible := 0
var _panel: Panel
var _title: Label
var _tabs_box: HBoxContainer
var _tab_labels: Array[Label] = []
var _body: Label
var _footer: Label
## D-072 · Full text of the selected row when the list has to cut it.
var _detail: Label
var _style: StyleBoxFlat
## D-072 · Screen rectangle (viewport coords) the panel must fit, e.g. the laptop screen in the access
## close-up. Empty = the classic centred panel.
var _fit_rect := Rect2()


func _ready() -> void:
    visible = false
    process_mode = Node.PROCESS_MODE_ALWAYS  # D-075: usable while the world is frozen at the PC
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _panel = Panel.new()
    _style = StyleBoxFlat.new()
    _style.border_color = Color("3fd0a0")
    _style.set_border_width_all(2)
    _panel.add_theme_stylebox_override("panel", _style)
    _panel.clip_contents = true  # D-072: nothing is drawn outside the panel
    _panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(_panel)
    _title = _make_label(_panel, Vector2(24, 12), Color("9fffd8"))
    _tabs_box = HBoxContainer.new()
    _tabs_box.position = Vector2(24, 40)
    _tabs_box.add_theme_constant_override("separation", 18)
    _tabs_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _panel.add_child(_tabs_box)
    _body = _make_label(_panel, Vector2(24, 76), Color("d8ffe9"))
    _detail = _make_label(_panel, Vector2.ZERO, Color("8fc9b0"))
    _detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _detail.max_lines_visible = DETAIL_LINES
    _footer = _make_label(_panel, Vector2.ZERO, Color("efde99"))
    _footer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _apply_frame()


## D-072 · Fits the panel into `rect` (viewport coordinates), e.g. the laptop screen seen in the access
## close-up; Rect2() restores the classic panel. The panel is scaled by FIT_SCALE so the text keeps its
## proportions, and its logical size fills the rectangle.
func fit_to(rect: Rect2) -> void:
    _fit_rect = rect
    _apply_frame()
    if web_page != null:
        web_page.fit_to(rect)
    if visible:
        _render()


func _apply_frame() -> void:
    if _fit_rect.has_area():
        _panel.scale = Vector2.ONE * FIT_SCALE
        _panel.position = _fit_rect.position
        _panel.size = _fit_rect.size / FIT_SCALE
        _style.bg_color = Color(0.0, 0.0, 0.0, 1.0)
    else:
        _panel.scale = Vector2.ONE
        _panel.position = PANEL_POS
        _panel.size = PANEL_SIZE
        _style.bg_color = Color(0.02, 0.05, 0.04, 0.94)
    var inner := _panel.size.x - 48.0
    _body.size.x = inner
    _detail.size.x = inner
    _footer.size.x = inner
    _footer.position = Vector2(24, _panel.size.y - FOOTER_HEIGHT)
    _detail.position = Vector2(24, _footer.position.y - DETAIL_LINES * FONT_SIZE - 14)


## Characters of one body line that fit inside the panel.
func max_columns() -> int:
    var glyph := HOME_VIDEO.get_string_size("M", HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
    return floori((_panel.size.x - 48.0) / glyph)


## Viewport rectangle the panel covers (scale included).
func panel_rect() -> Rect2:
    if web_page != null:
        return web_page.page_rect()
    return _panel.get_global_rect()


## D-093 · Options that open as a web page in the desktop window.
static func has_web_page(tab_name: String) -> bool:
    return tab_name in ["FIRMWARE", "WEAPONS", "UPGRADES", "DELIVERIES", "CONTRACTS"]


func _new_web_page(tab_name: String) -> Control:
    match tab_name:
        "WEAPONS":
            return WeaponShopPage.new()
        "CONTRACTS":
            return ContractBoardPage.new()
        "FIRMWARE":
            return FirmwarePage.new()
        "UPGRADES":
            return UpgradesPage.new()
        "DELIVERIES":
            return DeliveriesPage.new()
    return null


func _show_page() -> void:
    _hide_page()
    if not has_web_page(single_tab):
        return
    if not _pages.has(single_tab):
        var page := _new_web_page(single_tab)
        page.set("terminal", self)
        add_child(page)
        _pages[single_tab] = page
    web_page = _pages[single_tab]
    web_page.fit_to(_fit_rect if _fit_rect.has_area() else Rect2(PANEL_POS, PANEL_SIZE))
    web_page.visible = true
    web_page.open_page()
    _panel.visible = false


func _hide_page() -> void:
    web_page = null
    for page in _pages.values():
        page.visible = false
    if _panel != null:
        _panel.visible = true


## D-093 · Purchase from a web page: same transaction and message as the text row. Returns the message.
func purchase_weapon(id: String) -> String:
    _buy_weapon(id)
    refresh()
    return last_message


## D-096 · Firmware purchase from a web page: same transaction and message as the text row.
func purchase_firmware(id: String) -> String:
    _buy_firmware(id)
    refresh()
    return last_message


## D-096 · Upgrade purchase from a web page: same transaction and message as the text row.
func purchase_upgrade(id: String) -> String:
    _buy_upgrade(id)
    refresh()
    return last_message


## D-096 · Full firmware respec from a web page (the page asks to confirm first, so no R×2 here).
## Same transaction, refund and message as the text panel. Returns the message.
func respec_now() -> String:
    respec_armed = true
    var before := tab
    tab = maxi(tabs().find("FIRMWARE"), 0)
    request_respec()
    tab = before
    return last_message


## D-096 · Status line of a firmware perk (bought ones show where their USB is).
func firmware_status_text(id: String) -> String:
    var status := game_state.firmware_status(id)
    if status == SaveData.PURCHASED:
        return "USB " + _pending_text(SaveData.KIND_FIRMWARE, id, "PENDING")
    return STATUS_TEXT.get(status, status)


## D-096 · Status line of a physical upgrade.
func upgrade_status_text(id: String) -> String:
    var status := game_state.upgrade_status(id)
    if status == GameState.LOCKED:
        return UPGRADE_LOCKED_TEXT
    return _pending_text(SaveData.KIND_UPGRADE, id, STATUS_TEXT.get(status, status))


## D-094 · Contract request from a web page: same check and signal as the contract row. Returns the
## message (the refusal reason when it cannot start).
func request_contract(difficulty: String) -> String:
    last_message = ""
    _request_contract(difficulty)
    if visible:
        refresh()
    return last_message


## D-093 · Stock line of a catalog weapon, with the delivery stage while it is on its way.
func weapon_status_text(id: String) -> String:
    var status := game_state.weapon_shop_status(id)
    return _pending_text(SaveData.KIND_WEAPON, id, STATUS_TEXT.get(status, status))


func _make_label(parent: Control, pos: Vector2, color: Color) -> Label:
    var label := Label.new()
    label.position = pos
    label.add_theme_font_override("font", HOME_VIDEO)
    label.add_theme_font_size_override("font_size", FONT_SIZE)
    label.add_theme_color_override("font_color", color)
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(label)
    return label


func is_open() -> bool:
    return visible


func open(new_mode: String = SHOP) -> bool:
    if visible or game_state == null:
        return false
    session = true
    mode = new_mode
    tab = 0
    cursor = 0
    respec_armed = false
    last_message = ""
    visible = true
    if player != null:
        player.input_enabled = false
        player.manual_heal.stop()
        player.set_secondary_held(false)
    _mouse_before = Input.mouse_mode
    _set_mouse(Input.MOUSE_MODE_VISIBLE)
    refresh()
    opened.emit(mode)
    return true


## D-092 · Opens one option as a desktop window. The first window starts the session (player input off,
## mouse shown); later ones reuse it.
func open_window(tab_name: String) -> bool:
    if visible or game_state == null or not _shop_tabs().has(tab_name):
        return false
    single_tab = tab_name
    if not session:
        if not open(SHOP):
            return false
        _show_page()
        return true
    mode = SHOP
    tab = 0
    cursor = 0
    respec_armed = false
    last_message = ""
    visible = true
    refresh()
    _show_page()
    opened.emit(mode)
    return true


## ESC/TAB: a desktop window closes alone (session kept); the classic panel closes the session.
func close_window() -> void:
    if single_tab == "":
        close()
        return
    if not visible:
        return
    visible = false
    _hide_page()
    window_closed.emit()


func close() -> void:
    if not visible and not session:
        return
    visible = false
    session = false
    single_tab = ""
    _hide_page()
    if player != null:
        player.input_enabled = true
    # Back to the FPS: recapture the mouse unless it was already free before opening (ESC in game).
    var captured := _mouse_before == Input.MOUSE_MODE_CAPTURED or (player != null and player.capture_mouse_on_ready)
    _set_mouse(Input.MOUSE_MODE_CAPTURED if captured else Input.MOUSE_MODE_VISIBLE)
    var dirty := effects_dirty
    effects_dirty = false
    closed.emit(dirty)


func _set_mouse(new_mode: int) -> void:
    requested_mouse_mode = new_mode
    if player == null or player.capture_mouse_on_ready:  # tests run with capture disabled
        Input.mouse_mode = new_mode


func title_text() -> String:
    return "KAGEMORI.NET  //  %s" % single_tab if single_tab != "" else "PC · SAFEHOUSE"


func tabs() -> Array[String]:
    if single_tab != "":
        return [single_tab]
    return _shop_tabs()


func _shop_tabs() -> Array[String]:
    return ["FIRMWARE", "WEAPONS", "UPGRADES", "DELIVERIES", "CONTRACTS"]


func refresh() -> void:
    rows = _build_rows(tabs()[tab])
    cursor = clampi(cursor, 0, maxi(rows.size() - 1, 0))
    if not rows.is_empty() and not rows[cursor].selectable:
        move_cursor(1)
    _render()


func _build_rows(tab_name: String) -> Array:
    match tab_name:
        "FIRMWARE":
            return _firmware_rows()
        "DELIVERIES":
            return _delivery_rows()
        "CONTRACTS":
            return _contract_rows()
    return _extra_rows(tab_name)


## H15 tabs: price, ownership and availability of the catalog (weapons and physical upgrades).
func _extra_rows(tab_name: String) -> Array:
    match tab_name:
        "WEAPONS":
            return _weapon_rows()
        "UPGRADES":
            return _upgrade_rows()
    return []


## B6 · H19 · Contract board: the Yakuza contract at each difficulty. Choosing one asks the game to start
## it (`contract_requested`); the game saves the difficulty and checks P-011 (D-055: one weapon is enough,
## zero is refused). The contract starts on floor 1 of the next attempt.
func _contract_rows() -> Array:
    var config: ContractConfig = load(CONTRACT_CONFIG_PATH)
    var result: Array = [{"text": "── YAKUZA CONTRACT · THREE-FLOOR TOWER ──", "selectable": false}]
    for difficulty in SaveData.DIFFICULTIES:
        var profile := DifficultyProfile.load_profile(difficulty)
        var current := "  (current difficulty)" if difficulty == game_state.data.difficulty else ""
        result.append({"text": "ACCEPT CONTRACT · %-8s base %d cr · max %d cr%s" % [profile.display_name,
                config.base_for(difficulty), config.max_payout(difficulty), current], "selectable": true,
                "action": _request_contract.bind(difficulty)})
    result.append({"text": "Floor 1 infiltration · floor 2 combat · floor 3 boss. Dying restarts on floor 1.",
            "selectable": false})
    result.append({"text": "── PREPARATION ──", "selectable": false})
    var names := PackedStringArray()
    var filled := 0
    if player != null:
        for slot in range(WeaponSlots.SLOT_COUNT):
            names.append("%d %s" % [slot + 1, player.weapon_slots.display_name(slot)])
            if player.weapon_slots.loadout[slot] != &"":
                filled += 1
    result.append({"text": "WEAPONS IN SLOTS (%d/3): %s" % [filled, "  ".join(names)], "selectable": false})
    result.append({"text": "1 weapon is enough to deploy (P-011, D-055); with 0 the contract is refused", "selectable": false})
    result.append({"text": "── SECONDARY OBJECTIVES (Normal bonus; Easy ×0.75 · Hard ×1.4) ──", "selectable": false})
    for objective in config.objectives:
        result.append({"text": "+%d  %s: %s" % [objective.bonus, objective.display_name, objective.description],
                "selectable": false})
    result.append({"text": "Only a win pays; dying or abandoning pays 0. Every new win pays again.", "selectable": false})
    result.append({"text": "── HISTORY · %d contracts completed ──" % game_state.contracts_completed(), "selectable": false})
    var last := game_state.last_contract()
    if last.is_empty():
        result.append({"text": "No contract completed yet.", "selectable": false})
    else:
        var seconds := int(last.get("seconds", 0))
        result.append({"text": "LAST: %s · base %d + bonus %d = %d cr · %02d:%02d · %d kills" % [
                DifficultyProfile.load_profile(last.difficulty).display_name, int(last.base),
                int(last.total) - int(last.base), int(last.total), seconds / 60, seconds % 60, int(last.get("kills", 0))],
                "selectable": false})
    return result


func _request_contract(difficulty: String) -> void:
    if game_state.contract_start_blocker() != "":
        _say("CONTRACT REJECTED: equip at least one weapon in the ARSENAL")
        return
    _say("YAKUZA CONTRACT ACCEPTED · %s" % DifficultyProfile.load_profile(difficulty).display_name)
    contract_requested.emit(difficulty)


## H17 · The persistent delivery queue in purchase order, with where each package is now.
func _delivery_rows() -> Array:
    var result: Array = [{"text": "── DELIVERIES (purchase order) ──", "selectable": false}]
    var queue_count := 0
    for entry in game_state.deliveries():
        if entry.stage == SaveData.QUEUED:
            queue_count += 1
        result.append({"text": "%-30s %s" % [game_state.delivery_name(entry.key), delivery_stage_text(entry, queue_count)],
                "selectable": false})
    if result.size() == 1:
        result.append({"text": "No pending deliveries. What you buy will arrive at the safehouse door.", "selectable": false})
    return result


func delivery_stage_text(entry: Dictionary, queue_position: int = 0) -> String:
    match entry.stage:
        SaveData.QUEUED:
            return "IN TRANSIT%s" % (" (#%d in queue)" % queue_position if queue_position > 0 else "")
        SaveData.DELIVERED:
            return "AT THE DOOR · take it to the workbench"
        SaveData.BENCH:
            if entry.kind == SaveData.KIND_FIRMWARE:
                return "ON THE WORKBENCH · USB ready to install"
            return "ON THE WORKBENCH · assembly %d/%d" % [int(entry.step), game_state.delivery_steps(entry.key)]
    return entry.stage


## Status column of a bought item: where its package is, instead of a generic "pending".
func _pending_text(kind: String, id: String, fallback: String) -> String:
    var entry := game_state.delivery(SaveData.delivery_key(kind, id))
    return fallback if entry.is_empty() else delivery_stage_text(entry).get_slice(" · ", 0)


func _weapon_rows() -> Array:
    var result: Array = [{"text": "── STARTING WEAPONS (always owned) ──", "selectable": false}]
    for id in SaveData.initial_weapon_ids():
        result.append({"text": "%-21s %8s  %s" % [WeaponSlots.data_for(StringName(id)).display_name, "—",
                STATUS_TEXT.owned], "selectable": false})
    result.append({"text": "── CATALOG (couriered to the door) ──", "selectable": false})
    for item in game_state.catalog.weapons():
        var status := game_state.weapon_shop_status(item.id)
        var status_text: String = _pending_text(SaveData.KIND_WEAPON, item.id, STATUS_TEXT.get(status, status))
        result.append({"text": "%-21s %5d cr  %-22s %s" % [item.display_name, item.cost,
                status_text, item.description], "selectable": true,
                "action": _buy_weapon.bind(item.id)})
    return result


func _upgrade_rows() -> Array:
    var result: Array = []
    for weapon_id in game_state.catalog.upgraded_weapon_ids():
        var weapon_state := game_state.weapon_state(weapon_id)
        var owner_note := "" if weapon_state != "" else "  (you need the weapon)"
        result.append({"text": "── %s%s ──" % [WeaponSlots.data_for(StringName(weapon_id)).display_name, owner_note],
                "selectable": false})
        for item in game_state.catalog.upgrades_for(weapon_id):
            var status := game_state.upgrade_status(item.id)
            var status_text: String = UPGRADE_LOCKED_TEXT if status == GameState.LOCKED \
                    else _pending_text(SaveData.KIND_UPGRADE, item.id, STATUS_TEXT.get(status, status))
            result.append({"text": "%-21s %5d cr  %-22s %s" % [item.display_name, item.cost,
                    status_text, item.description], "selectable": true,
                    "action": _buy_upgrade.bind(item.id)})
    return result


func _firmware_rows() -> Array:
    var result: Array = []
    for branch in FirmwareTree.BRANCHES:
        result.append({"text": "── %s ──" % branch, "selectable": false})
        for item in game_state.firmware_tree.branch_nodes(branch):
            var status := game_state.firmware_status(item.id)
            var needs := "" if item.requires.is_empty() else "  [requires %s]" % ", ".join(item.requires)
            var status_text: String = STATUS_TEXT.get(status, status)
            if status == SaveData.PURCHASED:
                status_text = "USB " + _pending_text(SaveData.KIND_FIRMWARE, item.id, "PENDING")
            result.append({"text": "%-3s %-18s %5d cr  %-24s %s%s" % [item.id, item.display_name, item.cost,
                    status_text, item.description, needs], "selectable": true,
                    "action": _buy_firmware.bind(item.id)})
    return result


func move_cursor(step: int) -> void:
    if rows.is_empty():
        return
    for attempt in range(rows.size()):
        cursor = (cursor + step + rows.size()) % rows.size()
        if rows[cursor].selectable:
            break
    _render()


func change_tab(step: int) -> void:
    var count := tabs().size()
    if count <= 1:
        return
    select_tab((tab + step + count) % count)


func select_tab(index: int) -> void:
    tab = clampi(index, 0, tabs().size() - 1)
    cursor = 0
    respec_armed = false
    refresh()


func confirm() -> void:
    respec_armed = false
    if rows.is_empty() or not rows[cursor].selectable or not rows[cursor].has("action"):
        return
    rows[cursor].action.call()
    refresh()


## R pressed twice on the firmware tab = full respec with exact refund.
func request_respec() -> void:
    if mode != SHOP or tabs()[tab] != "FIRMWARE":
        return
    if not respec_armed:
        respec_armed = true
        _say("RESPEC: press R again to refund %d cr and uninstall all firmware" % game_state.firmware_refund_total())
        _render()
        return
    respec_armed = false
    var result := game_state.respec_firmware(game_state.next_transaction_id("respec"))
    if result.ok and result.delta > 0:
        effects_dirty = true
        _say("RESPEC COMPLETE · +%d cr · effects removed" % result.delta)
    else:
        _say("RESPEC: %s" % _code_text(result.code))
    refresh()


func _buy_firmware(id: String) -> void:
    var result := game_state.buy_firmware(id, game_state.next_transaction_id("fw"))
    _say("%s BOUGHT · the USB will arrive at the door; install it on the WORKBENCH" % id if result.ok
            else "%s: %s" % [id, _code_text(result.code)])


func _buy_weapon(id: String) -> void:
    var result := game_state.buy_weapon(id, game_state.next_transaction_id("weapon"))
    var label := game_state.catalog.item(id).display_name
    _say("%s BOUGHT · it will arrive at the door; assemble it on the WORKBENCH" % label if result.ok
            else "%s: %s" % [label, _code_text(result.code)])


func _buy_upgrade(id: String) -> void:
    var result := game_state.buy_upgrade(id, game_state.next_transaction_id("upgrade"))
    var label := game_state.catalog.item(id).display_name
    _say("%s BOUGHT · it will arrive at the door; mount it on the WORKBENCH" % label if result.ok
            else "%s: %s" % [label, _code_text(result.code)])


func _say(text: String) -> void:
    last_message = text
    message.emit(text)


static func _code_text(code: String) -> String:
    return {"INSUFFICIENT_CREDITS": "INSUFFICIENT CREDITS", "ALREADY_OWNED": "ALREADY BOUGHT",
            "MISSING_PREREQUISITE": "BUY ITS PREREQUISITES FIRST", "NOT_PURCHASED": "NOT BOUGHT",
            "ALREADY_INSTALLED": "ALREADY INSTALLED", "PREREQUISITE_NOT_INSTALLED": "INSTALL ITS PREREQUISITES FIRST",
            "NOTHING_TO_REFUND": "NOTHING TO REFUND", "SAVE_FAILED": "SAVE ERROR · no changes",
            "SAVE_BLOCKED": "SAVE BLOCKED · no changes", "NOT_OWNED_WEAPON": "YOU NEED THE WEAPON",
            "INITIAL_ITEM": "STARTING WEAPON ALREADY OWNED"}.get(code, code)


func _keys_text() -> String:
    var keys := "↑↓ choose · F confirm · ESC exit"
    if tabs().size() > 1:
        keys = "↑↓ choose · ←→ tab · F confirm · ESC exit"
    if mode == SHOP and tabs()[tab] == "FIRMWARE":
        keys += " · R×2 respec"
    return keys + " · MOUSE: click selects, click again confirms"


func _render() -> void:
    if _title == null:
        return
    if web_page != null:
        web_page.refresh()
    var tab_names := tabs()
    _title.text = "%s   //   CREDITS %d" % [title_text(), game_state.credits()]
    while _tab_labels.size() < tab_names.size():
        var label := _make_label(_tabs_box, Vector2.ZERO, Color("9fffd8"))
        _tab_labels.append(label)
    for i in range(_tab_labels.size()):
        _tab_labels[i].visible = i < tab_names.size()
        if i < tab_names.size():
            _tab_labels[i].text = "[%s]" % tab_names[i] if i == tab else " %s " % tab_names[i]
            _tab_labels[i].add_theme_color_override("font_color", Color("ffffff") if i == tab else Color("6fb79a"))
    _first_visible = clampi(cursor - ROWS_VISIBLE / 2, 0, maxi(rows.size() - ROWS_VISIBLE, 0))
    var lines := PackedStringArray()
    var columns := max_columns()
    _detail.text = ""
    for i in range(_first_visible, mini(_first_visible + ROWS_VISIBLE, rows.size())):
        var line: String = ("> " if i == cursor else "  ") + rows[i].text
        if line.length() > columns:  # D-072: cut the row, the selected one is shown whole below
            line = line.substr(0, columns - 3) + "..."
            if i == cursor:
                _detail.text = rows[i].text
        lines.append(line)
    _body.text = "\n".join(lines)
    _footer.text = "%s\n%s" % [last_message, _keys_text()]


## Row under a viewport position (-1 = none). Uses the rendered line height of the body label.
func row_at(viewport_pos: Vector2) -> int:
    if _body == null:
        return -1
    var local := (viewport_pos - _body.get_global_rect().position) / _panel.scale
    if local.x < 0 or local.x > _panel.size.x - 48 or local.y < 0:
        return -1
    var line := floori(local.y / row_height())
    var index := _first_visible + line
    return index if line < ROWS_VISIBLE and index < rows.size() else -1


func row_height() -> float:
    return float(_body.get_line_height()) + float(_body.get_theme_constant("line_spacing"))


## Viewport position of the middle of a row (tests and tooling).
func row_center(index: int) -> Vector2:
    var origin := _body.get_global_rect().position
    return origin + Vector2(60, (index - _first_visible + 0.5) * row_height()) * _panel.scale


func tab_at(viewport_pos: Vector2) -> int:
    for i in range(mini(_tab_labels.size(), tabs().size())):
        if _tab_labels[i].get_global_rect().has_point(viewport_pos):
            return i
    return -1


func tab_center(index: int) -> Vector2:
    return _tab_labels[index].get_global_rect().get_center()


## Mouse: click a tab opens it; click a row selects it, a click on the selected row confirms; wheel scrolls.
func handle_click(viewport_pos: Vector2) -> void:
    var tab_index := tab_at(viewport_pos)
    if tab_index >= 0:
        if tab_index != tab:
            select_tab(tab_index)
        return
    var index := row_at(viewport_pos)
    if index < 0 or not rows[index].selectable:
        return
    if index == cursor:
        confirm()
    else:
        cursor = index
        respec_armed = false
        _render()


func _input(event: InputEvent) -> void:
    if not visible:
        return
    if web_page != null:  # D-093: the page is mouse driven; ESC/TAB close the window
        if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
            web_page.handle_click(event.position)
        elif event is InputEventKey and event.pressed and not event.echo \
                and (event.keycode == KEY_ESCAPE or event.keycode == KEY_TAB):
            close_window()
        get_viewport().set_input_as_handled()
        return
    if event is InputEventMouseButton and event.pressed:
        match event.button_index:
            MOUSE_BUTTON_LEFT:
                handle_click(event.position)
            MOUSE_BUTTON_WHEEL_UP:
                move_cursor(-1)
            MOUSE_BUTTON_WHEEL_DOWN:
                move_cursor(1)
    if event is InputEventMouse:
        get_viewport().set_input_as_handled()  # no camera look / fire / recapture behind the panel
        return
    if not event is InputEventKey or not event.pressed:
        return
    match event.keycode:
        KEY_UP, KEY_W:
            move_cursor(-1)
        KEY_DOWN, KEY_S:
            move_cursor(1)
        KEY_LEFT, KEY_A:
            change_tab(-1)
        KEY_RIGHT, KEY_D:
            change_tab(1)
        KEY_F, KEY_ENTER:
            if not event.echo:
                confirm()
        KEY_R:
            if not event.echo:
                request_respec()
        KEY_ESCAPE, KEY_TAB:
            close_window()
    # every key is swallowed while the terminal is open (E, 1/2/3, Q... never reach the world)
    get_viewport().set_input_as_handled()

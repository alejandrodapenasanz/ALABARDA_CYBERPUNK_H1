class_name ShopTerminal
extends Control
## B4 · PROVISIONAL terminal of the training arena (not the H16 safehouse computer): price, ownership
## and availability of the catalog, firmware purchases/respec and a provisional USB station to install
## bought firmware (the physical USB flow is H17). Keyboard only, the mouse stays captured:
##   ↑/↓ (or W/S) select · ←/→ (or A/D) tab · F confirm · R twice = full respec · ESC/TAB close.
## While open the player gets no input (E/F/fire/move do nothing in the world). Every action is a
## GameState transaction (idempotent, autosaved); installed firmware applies from the next attempt, so
## `closed(true)` asks the game to restart the attempt.
## Font: HomeVideo 20 px (A-003, D-020 terminal reference); layout/colours provisional, not approved art.

signal opened(mode: String)
signal closed(effects_changed: bool)
signal message(text: String)

const HOME_VIDEO := preload("res://resources/art_samples/font/HomeVideo-Regular.ttf")
const SHOP := "shop"
const USB := "usb"
const ROWS_VISIBLE := 14
const STATUS_TEXT := {
    "locked": "BLOQUEADO", "available": "DISPONIBLE", "purchased": "COMPRADO · USB PENDIENTE",
    "installed": "INSTALADO", "owned": "EN PROPIEDAD", "pending_delivery": "PENDIENTE DE ENTREGA",
}
## H15 · LOCKED upgrades read differently from locked firmware.
const UPGRADE_LOCKED_TEXT := "NECESITA EL ARMA"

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
var _title: Label
var _body: Label
var _footer: Label


func _ready() -> void:
    visible = false
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var panel := Panel.new()
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.02, 0.05, 0.04, 0.94)
    style.border_color = Color("3fd0a0")
    style.set_border_width_all(2)
    panel.add_theme_stylebox_override("panel", style)
    panel.position = Vector2(170, 90)
    panel.size = Vector2(940, 540)
    panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(panel)
    _title = _make_label(panel, Vector2(24, 16), Color("9fffd8"))
    _body = _make_label(panel, Vector2(24, 64), Color("d8ffe9"))
    _footer = _make_label(panel, Vector2(24, 478), Color("efde99"))


func _make_label(parent: Control, pos: Vector2, color: Color) -> Label:
    var label := Label.new()
    label.position = pos
    label.add_theme_font_override("font", HOME_VIDEO)
    label.add_theme_font_size_override("font_size", 20)
    label.add_theme_color_override("font_color", color)
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(label)
    return label


func is_open() -> bool:
    return visible


func open(new_mode: String = SHOP) -> bool:
    if visible or game_state == null:
        return false
    mode = new_mode
    tab = 0
    cursor = 0
    respec_armed = false
    last_message = ""
    visible = true
    if player != null:
        player.input_enabled = false
        player.manual_heal.stop()
    refresh()
    opened.emit(mode)
    return true


func close() -> void:
    if not visible:
        return
    visible = false
    if player != null:
        player.input_enabled = true
    var dirty := effects_dirty
    effects_dirty = false
    closed.emit(dirty)


func tabs() -> Array[String]:
    if mode == USB:
        return ["USB · INSTALAR FIRMWARE"]
    return _shop_tabs()


func _shop_tabs() -> Array[String]:
    return ["FIRMWARE", "ARMAS", "MEJORAS"]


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
        "USB · INSTALAR FIRMWARE":
            return _usb_rows()
    return _extra_rows(tab_name)


## H15 tabs: price, ownership and availability of the catalog (weapons and physical upgrades).
func _extra_rows(tab_name: String) -> Array:
    match tab_name:
        "ARMAS":
            return _weapon_rows()
        "MEJORAS":
            return _upgrade_rows()
    return []


func _weapon_rows() -> Array:
    var result: Array = [{"text": "── ARMAS INICIALES (siempre en propiedad) ──", "selectable": false}]
    for id in SaveData.initial_weapon_ids():
        result.append({"text": "%-20s %8s  %s" % [WeaponSlots.data_for(StringName(id)).display_name, "—",
                STATUS_TEXT.owned], "selectable": false})
    result.append({"text": "── CATÁLOGO (la entrega física llega con H17) ──", "selectable": false})
    for item in game_state.catalog.weapons():
        var status := game_state.weapon_shop_status(item.id)
        result.append({"text": "%-20s %5d cr  %-22s %s" % [item.display_name, item.cost,
                STATUS_TEXT.get(status, status), item.description], "selectable": true,
                "action": _buy_weapon.bind(item.id)})
    return result


func _upgrade_rows() -> Array:
    var result: Array = []
    for weapon_id in game_state.catalog.upgraded_weapon_ids():
        var weapon_state := game_state.weapon_state(weapon_id)
        var owner_note := "" if weapon_state != "" else "  (necesitas el arma)"
        result.append({"text": "── %s%s ──" % [WeaponSlots.data_for(StringName(weapon_id)).display_name, owner_note],
                "selectable": false})
        for item in game_state.catalog.upgrades_for(weapon_id):
            var status := game_state.upgrade_status(item.id)
            var status_text: String = UPGRADE_LOCKED_TEXT if status == GameState.LOCKED else STATUS_TEXT.get(status, status)
            result.append({"text": "%-20s %5d cr  %-22s %s" % [item.display_name, item.cost,
                    status_text, item.description], "selectable": true,
                    "action": _buy_upgrade.bind(item.id)})
    return result


func _firmware_rows() -> Array:
    var result: Array = []
    for branch in FirmwareTree.BRANCHES:
        result.append({"text": "── %s ──" % branch, "selectable": false})
        for item in game_state.firmware_tree.branch_nodes(branch):
            var status := game_state.firmware_status(item.id)
            var needs := "" if item.requires.is_empty() else "  [requiere %s]" % ", ".join(item.requires)
            result.append({"text": "%-3s %-18s %5d cr  %-24s %s%s" % [item.id, item.display_name, item.cost,
                    STATUS_TEXT.get(status, status), item.description, needs], "selectable": true,
                    "action": _buy_firmware.bind(item.id)})
    return result


func _usb_rows() -> Array:
    var result: Array = []
    var installable := game_state.installable_firmware()
    for item in game_state.firmware_tree.nodes:
        var status := game_state.firmware_status(item.id)
        if status != SaveData.PURCHASED and status != SaveData.INSTALLED:
            continue
        var note := "INSTALADO" if status == SaveData.INSTALLED else ("F · INSTALAR" if installable.has(item.id)
                else "instala antes %s" % ", ".join(item.requires))
        result.append({"text": "%-3s %-18s %-26s %s" % [item.id, item.display_name, note, item.description],
                "selectable": true, "action": _install_firmware.bind(item.id)})
    if result.is_empty():
        result.append({"text": "No hay firmware comprado. Cómpralo en la TERMINAL DE COMPRAS.", "selectable": false})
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
    tab = (tab + step + count) % count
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
        _say("RESPEC: pulsa R otra vez para reembolsar %d cr y desinstalar todo el firmware" % game_state.firmware_refund_total())
        _render()
        return
    respec_armed = false
    var result := game_state.respec_firmware(game_state.next_transaction_id("respec"))
    if result.ok and result.delta > 0:
        effects_dirty = true
        _say("RESPEC COMPLETO · +%d cr · efectos retirados" % result.delta)
    else:
        _say("RESPEC: %s" % _code_text(result.code))
    refresh()


func _buy_firmware(id: String) -> void:
    var result := game_state.buy_firmware(id, game_state.next_transaction_id("fw"))
    _say("%s COMPRADO · instálalo en la ESTACIÓN USB" % id if result.ok else "%s: %s" % [id, _code_text(result.code)])


func _buy_weapon(id: String) -> void:
    var result := game_state.buy_weapon(id, game_state.next_transaction_id("weapon"))
    var label := game_state.catalog.item(id).display_name
    _say("%s COMPRADO · pendiente de entrega (H17)" % label if result.ok else "%s: %s" % [label, _code_text(result.code)])


func _buy_upgrade(id: String) -> void:
    var result := game_state.buy_upgrade(id, game_state.next_transaction_id("upgrade"))
    var label := game_state.catalog.item(id).display_name
    _say("%s COMPRADO · pendiente de entrega y montaje (H17)" % label if result.ok
            else "%s: %s" % [label, _code_text(result.code)])


func _install_firmware(id: String) -> void:
    var result := game_state.install_firmware(id, game_state.next_transaction_id("usb"))
    if result.ok:
        effects_dirty = true
        _say("%s INSTALADO · activo desde el reinicio del intento" % id)
    else:
        _say("%s: %s" % [id, _code_text(result.code)])


func _say(text: String) -> void:
    last_message = text
    message.emit(text)


static func _code_text(code: String) -> String:
    return {"INSUFFICIENT_CREDITS": "CRÉDITOS INSUFICIENTES", "ALREADY_OWNED": "YA COMPRADO",
            "MISSING_PREREQUISITE": "COMPRA ANTES SUS REQUISITOS", "NOT_PURCHASED": "NO COMPRADO",
            "ALREADY_INSTALLED": "YA INSTALADO", "PREREQUISITE_NOT_INSTALLED": "INSTALA ANTES SUS REQUISITOS",
            "NOTHING_TO_REFUND": "NADA QUE REEMBOLSAR", "SAVE_FAILED": "ERROR AL GUARDAR · sin cambios",
            "SAVE_BLOCKED": "GUARDADO BLOQUEADO · sin cambios", "NOT_OWNED_WEAPON": "NECESITAS EL ARMA",
            "INITIAL_ITEM": "ARMA INICIAL YA EN PROPIEDAD"}.get(code, code)


func _render() -> void:
    if _title == null:
        return
    var tab_names := tabs()
    var header := PackedStringArray()
    for i in range(tab_names.size()):
        header.append("[%s]" % tab_names[i] if i == tab else " %s " % tab_names[i])
    _title.text = "%s   //   %s   //   CRÉDITOS %d" % [
            "TERMINAL DE COMPRAS (provisional)" if mode == SHOP else "ESTACIÓN USB (provisional)",
            "  ".join(header), game_state.credits()]
    var first := clampi(cursor - ROWS_VISIBLE / 2, 0, maxi(rows.size() - ROWS_VISIBLE, 0))
    var lines := PackedStringArray()
    for i in range(first, mini(first + ROWS_VISIBLE, rows.size())):
        lines.append(("> " if i == cursor else "  ") + rows[i].text)
    _body.text = "\n".join(lines)
    var keys := "↑↓ elegir · F confirmar · ESC salir"
    if tab_names.size() > 1:
        keys = "↑↓ elegir · ←→ pestaña · F confirmar · ESC salir"
    if mode == SHOP and tab_names[tab] == "FIRMWARE":
        keys += " · R×2 respec"
    _footer.text = "%s\n%s" % [last_message, keys]


func _input(event: InputEvent) -> void:
    if not visible:
        return
    if event is InputEventMouse:
        get_viewport().set_input_as_handled()  # no camera look / fire behind the panel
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
            close()
    # every key is swallowed while the terminal is open (E, 1/2/3, Q... never reach the world)
    get_viewport().set_input_as_handled()

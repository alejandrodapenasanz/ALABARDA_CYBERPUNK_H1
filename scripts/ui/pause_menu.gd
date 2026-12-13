class_name PauseMenu
extends Control
## B7 · H22 · Pause menu (D-055): Esc freezes the world (SceneTree.paused) and opens MENÚ / OPCIONES /
## CONTROLES / MIRA. Esc again resumes. Runs with PROCESS_MODE_ALWAYS so it keeps working while the game is
## paused. Keyboard (↑/↓ or W/S choose, ←/→ or A/D change a value or the tab, TAB next tab, F/ENTER
## accept) and mouse (click a tab; click a row accepts; on a value, left click raises and right click
## lowers). Abandoning the contract and quitting ask for a second confirmation.
## Every option change is validated and saved by GameSettings and applied by the game (`settings_changed`).

signal opened
signal resumed
signal settings_changed
signal abandon_requested
signal quit_requested

const HOME_VIDEO := preload("res://resources/art_samples/font/HomeVideo-Regular.ttf")
const TABS: Array[String] = ["MENÚ", "OPCIONES", "CONTROLES", "MIRA"]
const OPTIONS: Array[String] = ["mouse_sensitivity", "master_volume", "fov", "window_mode", "resolution",
        "psx_enabled", "help_visible", "captions", "gloves_enabled"]
const OPTION_NAMES := {
    "mouse_sensitivity": "SENSIBILIDAD DEL RATÓN", "master_volume": "VOLUMEN", "fov": "CAMPO DE VISIÓN",
    "window_mode": "VENTANA", "resolution": "RESOLUCIÓN", "psx_enabled": "EFECTO PSX (F10)",
    "help_visible": "AYUDA EN PANTALLA (F1)", "captions": "SUBTÍTULOS DE SONIDO",
    "gloves_enabled": "GUANTES",
}
const ROW_HEIGHT := 30.0

var settings: GameSettings
## () -> bool: the game allows pausing now (no terminal open...).
var can_open: Callable = func() -> bool: return true
## () -> bool: a contract is in progress (shows ABANDONAR CONTRATO).
var in_contract: Callable = func() -> bool: return false
var recapture_mouse := true

var tab := 0
var cursor := 0
var rows: Array = []
var message := ""
var armed := ""
var capturing: StringName = &""

var _panel: Panel
var _tabs_box: HBoxContainer
var _rows_box: VBoxContainer
var _footer: Label
var _preview_panel: ColorRect
var _preview: GameCrosshair
var _preset_tiles: Array[ColorRect] = []


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    visible = false
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    var shade := ColorRect.new()
    shade.color = Color(0, 0, 0, 0.55)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(shade)
    _panel = Panel.new()
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.03, 0.04, 0.05, 0.95)
    style.border_color = Color("88dfe7")
    style.set_border_width_all(2)
    _panel.add_theme_stylebox_override("panel", style)
    _panel.position = Vector2(240, 90)
    _panel.size = Vector2(800, 540)
    _panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(_panel)
    var title := _make_label("PAUSA  //  ALABARDA", 26, Color("88dfe7"))
    title.position = Vector2(24, 14)
    _panel.add_child(title)
    _tabs_box = HBoxContainer.new()
    _tabs_box.position = Vector2(24, 56)
    _tabs_box.add_theme_constant_override("separation", 28)
    _panel.add_child(_tabs_box)
    for index in range(TABS.size()):
        var tab_label := _make_label(TABS[index], 22, Color.WHITE)
        tab_label.mouse_filter = Control.MOUSE_FILTER_STOP
        tab_label.gui_input.connect(_on_tab_input.bind(index))
        _tabs_box.add_child(tab_label)
    _rows_box = VBoxContainer.new()
    _rows_box.position = Vector2(24, 100)
    _rows_box.add_theme_constant_override("separation", 2)
    _panel.add_child(_rows_box)
    _footer = _make_label("", 16, Color("b6c4d6"))
    _footer.position = Vector2(24, 486)
    _panel.add_child(_footer)
    _build_preview()


func _build_preview() -> void:
    _preview_panel = ColorRect.new()
    _preview_panel.position = Vector2(482, 106)
    _preview_panel.size = Vector2(288, 246)
    _preview_panel.color = Color("1b2936")
    _preview_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _preview_panel.visible = false
    _panel.add_child(_preview_panel)
    var light := Polygon2D.new()
    light.polygon = PackedVector2Array([Vector2(242, 0), Vector2(288, 0), Vector2(288, 246), Vector2(46, 246)])
    light.color = Color("b7c8ce")
    _preview_panel.add_child(light)
    var title := _make_label("VISTA PREVIA", 16, Color("88dfe7"))
    title.position = Vector2(14, 12)
    title.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _preview_panel.add_child(title)
    _preview = preload("res://scenes/ui/crosshair.tscn").instantiate()
    _preview_panel.add_child(_preview)
    var caption := _make_label("TIPOS DE MIRA", 16, Color("88dfe7"))
    caption.position = Vector2(0, 266)
    _preview_panel.add_child(caption)
    for preset in GameCrosshair.PRESETS:
        var tile := ColorRect.new()
        tile.size = Vector2(36, 40)
        tile.position = Vector2(_preset_tiles.size() * 42, 294)
        tile.tooltip_text = preset
        tile.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
        tile.gui_input.connect(_on_preset_input.bind(preset))
        _preview_panel.add_child(tile)
        _preset_tiles.append(tile)
        var sample: GameCrosshair = preload("res://scenes/ui/crosshair.tscn").instantiate()
        tile.add_child(sample)
        sample.apply(GameCrosshair.PRESETS[preset])
        var radius := sample.crosshairGap + sample.crosshairSize + sample.crosshairThickness * 1.5
        sample.scale = Vector2.ONE * minf(1.0, 15.0 / radius)


func _make_label(text: String, size: int, color: Color) -> Label:
    var label := Label.new()
    label.text = text
    label.add_theme_font_override("font", HOME_VIDEO)
    label.add_theme_font_size_override("font_size", size)
    label.add_theme_color_override("font_color", color)
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return label


func is_open() -> bool:
    return visible


func open() -> bool:
    if visible or not can_open.call():
        return false
    visible = true
    tab = 0
    cursor = 0
    message = ""
    armed = ""
    capturing = &""
    get_tree().paused = true
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    _rebuild()
    opened.emit()
    return true


func close() -> void:
    if not visible:
        return
    visible = false
    capturing = &""
    armed = ""
    get_tree().paused = false
    if recapture_mouse:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    resumed.emit()


func select_tab(index: int) -> void:
    tab = posmod(index, TABS.size())
    cursor = 0
    armed = ""
    capturing = &""
    _rebuild()
    _skip_to_selectable(1)


func move_cursor(direction: int) -> void:
    if rows.is_empty():
        return
    for i in range(rows.size()):
        cursor = posmod(cursor + direction, rows.size())
        if rows[cursor].selectable:
            break
    armed = ""
    _render()


func _skip_to_selectable(direction: int) -> void:
    if not rows.is_empty() and not rows[cursor].selectable:
        move_cursor(direction)


## ←/→: change the selected value, or the tab when the row has no value.
func adjust(direction: int) -> void:
    if rows.is_empty():
        return
    var row: Dictionary = rows[cursor]
    if row.kind == "option":
        settings.step(row.id, direction)
        _changed("")
    elif row.kind == "preset":
        var names := GameCrosshair.PRESETS.keys()
        var index := names.find(_preview.preset_name())
        _choose_preset(names[posmod(maxi(0, index) + direction, names.size())])
    elif row.kind == "crosshair":
        _preview.adjust(settings.crosshair, row.id, direction)
        _changed("")
    else:
        select_tab(tab + direction)


func confirm() -> void:
    if rows.is_empty():
        return
    var row: Dictionary = rows[cursor]
    match row.kind:
        "resume":
            close()
        "abandon", "quit":
            if armed != row.kind:
                armed = row.kind
                message = "Pulsa otra vez para confirmar: %s" % ("se pierde el contrato, sin pago" if row.kind == "abandon" else "el progreso ya está guardado")
                _render()
                return
            armed = ""
            close()
            if row.kind == "abandon":
                abandon_requested.emit()
            else:
                quit_requested.emit()
        "option":
            settings.step(row.id, 1)
            _changed("")
        "crosshair", "preset":
            adjust(1)
        "reset_crosshair":
            settings.crosshair.clear()
            _changed("MIRA RESTABLECIDA")
        "reset_options":
            settings.reset_options()
            _changed("OPCIONES RESTABLECIDAS")
        "bind":
            capturing = row.id
            message = "Pulsa la tecla para %s  (ESC cancela)" % GameSettings.ACTION_NAMES[row.id]
            _render()
        "reset_bindings":
            settings.reset_bindings()
            settings.apply_bindings()
            _changed("CONTROLES RESTABLECIDOS")


## Assigns the captured key to the action being remapped. Returns GameSettings.remap's code.
func capture_key(keycode: int) -> String:
    if capturing == &"":
        return ""
    var action := capturing
    capturing = &""
    var code := settings.remap(action, keycode)
    if code == "OK":
        settings.apply_bindings()
        _changed("%s → %s" % [GameSettings.ACTION_NAMES[action], settings.key_name(action)])
    else:
        message = "TECLA RECHAZADA: %s" % (
                "reservada (ESC, F1, F10, INTRO, TAB)" if code == "RESERVED"
                else "ya usada por %s" % GameSettings.ACTION_NAMES.get(StringName(code.trim_prefix("IN_USE:")), code))
        _render()
    return code


func _changed(text: String) -> void:
    if not settings.save():
        text = "%s  (NO SE PUDO GUARDAR)" % text if text != "" else "NO SE PUDO GUARDAR"
    message = text
    settings_changed.emit()
    _rebuild()


# --- input -----------------------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
    if visible or not event is InputEventKey or not event.pressed or event.echo:
        return
    if event.keycode == KEY_ESCAPE and open():
        get_viewport().set_input_as_handled()


func _input(event: InputEvent) -> void:
    if not visible:
        return
    if event is InputEventMouse:
        return  # rows and tabs handle their own clicks (gui_input)
    get_viewport().set_input_as_handled()  # nothing reaches the paused world
    if not event is InputEventKey or not event.pressed or event.echo:
        return
    if capturing != &"":
        if event.keycode == KEY_ESCAPE:
            capturing = &""
            message = "Cambio cancelado"
            _render()
        else:
            capture_key(event.keycode)
        return
    match event.keycode:
        KEY_ESCAPE:
            close()
        KEY_UP, KEY_W:
            move_cursor(-1)
        KEY_DOWN, KEY_S:
            move_cursor(1)
        KEY_LEFT, KEY_A:
            adjust(-1)
        KEY_RIGHT, KEY_D:
            adjust(1)
        KEY_TAB:
            select_tab(tab + 1)
        KEY_F, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
            confirm()


func _on_tab_input(event: InputEvent, index: int) -> void:
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        select_tab(index)


func _on_preset_input(event: InputEvent, preset: String) -> void:
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        cursor = 0
        _choose_preset(preset)


func _choose_preset(preset: String) -> void:
    settings.crosshair = GameCrosshair.PRESETS[preset].duplicate()
    _changed("")


func _on_row_input(event: InputEvent, index: int) -> void:
    if not event is InputEventMouseButton or not event.pressed or capturing != &"":
        return
    if index >= rows.size() or not rows[index].selectable:
        return
    if cursor != index:
        armed = ""
    cursor = index
    if rows[index].kind in ["option", "crosshair", "preset"] and event.button_index == MOUSE_BUTTON_RIGHT:
        adjust(-1)
    elif event.button_index == MOUSE_BUTTON_LEFT:
        confirm()


# --- content ---------------------------------------------------------------------------------------

func _rebuild() -> void:
    _preview_panel.visible = TABS[tab] == "MIRA"
    if _preview_panel.visible:
        _preview.apply(settings.crosshair)
        _preview.set_motion(0.5)
        var chosen := GameCrosshair.PRESETS.keys().find(_preview.preset_name())
        for i in _preset_tiles.size():
            _preset_tiles[i].color = Color("366072") if chosen == i else Color("1b2936")
    rows = _rows_for(TABS[tab])
    cursor = clampi(cursor, 0, maxi(rows.size() - 1, 0))
    _render()


func _rows_for(tab_name: String) -> Array:
    var result: Array = []
    match tab_name:
        "MENÚ":
            result.append({"text": "CONTINUAR", "kind": "resume", "selectable": true})
            if in_contract.call():
                result.append({"text": "ABANDONAR CONTRATO (sin pago, vuelves a la guarida)", "kind": "abandon", "selectable": true})
            result.append({"text": "SALIR DEL JUEGO", "kind": "quit", "selectable": true})
            result.append({"text": "", "kind": "info", "selectable": false})
            result.append({"text": "El mundo está en pausa. ESC vuelve al juego.", "kind": "info", "selectable": false})
        "OPCIONES":
            for option in OPTIONS:
                result.append({"text": "%-26s ◄ %s ►" % [OPTION_NAMES[option], option_value_text(option)],
                        "kind": "option", "id": option, "selectable": true})
            result.append({"text": "RESTABLECER OPCIONES", "kind": "reset_options", "selectable": true})
            if DisplayServer.get_name() == "headless":
                result.append({"text": "(sin pantalla: ventana y resolución se guardan pero no se aplican)", "kind": "info", "selectable": false})
        "CONTROLES":
            for action in GameSettings.REMAPPABLE:
                result.append({"text": "%-20s %s" % [GameSettings.ACTION_NAMES[action], settings.key_name(action)],
                        "kind": "bind", "id": action, "selectable": true})
            result.append({"text": "RESTABLECER CONTROLES", "kind": "reset_bindings", "selectable": true})
            result.append({"text": "Ratón: CLIC atacar · CLIC DCHO secundaria (fijos). Doble toque de una dirección = dash.",
                    "kind": "info", "selectable": false})
        "MIRA":
            result.append({"text": "%-22s ◄ %s ►" % ["TIPO DE MIRA", _preview.preset_name()],
                    "kind": "preset", "selectable": true})
            for key in GameCrosshair.LABELS:
                result.append({"text": "%-22s ◄ %s ►" % [GameCrosshair.LABELS[key], _preview.value_text(key)],
                        "kind": "crosshair", "id": key, "selectable": true})
            result.append({"text": "RESTABLECER MIRA", "kind": "reset_crosshair", "selectable": true})
    return result


func option_value_text(option: String) -> String:
    match option:
        "mouse_sensitivity":
            return "x%.2f" % settings.mouse_sensitivity
        "master_volume":
            return "%d %%" % roundi(settings.master_volume * 100.0)
        "fov":
            return "%d°" % roundi(settings.fov)
        "window_mode":
            return "PANTALLA COMPLETA" if settings.window_mode == "fullscreen" else "VENTANA"
        "resolution":
            return "%d×%d" % [settings.resolution.x, settings.resolution.y]
    return "SÍ" if settings.get(option) else "NO"


func text() -> String:
    return "\n".join(rows.map(func(row): return row.text))


func _render() -> void:
    if _rows_box == null:
        return
    for index in range(_tabs_box.get_child_count()):
        var tab_label: Label = _tabs_box.get_child(index)
        tab_label.text = ("[%s]" if index == tab else " %s ") % TABS[index]
        tab_label.add_theme_color_override("font_color", Color("ffe9b0") if index == tab else Color("7f8a99"))
    for child in _rows_box.get_children():
        _rows_box.remove_child(child)
        child.queue_free()
    for index in range(rows.size()):
        var row: Dictionary = rows[index]
        var selected: bool = index == cursor and row.selectable
        var prefix := "> " if selected else "  "
        var shown: String = row.text
        if row.kind == "bind" and capturing == row.get("id", &""):
            shown = "%-20s ..." % GameSettings.ACTION_NAMES[row.id]
        var label := _make_label(prefix + shown, 16 if _preview_panel.visible else 18,
                Color("ffe9b0") if selected else (Color("ddfaff") if row.selectable else Color("7f8a99")))
        label.custom_minimum_size = Vector2(440, 21) if _preview_panel.visible else Vector2(740, ROW_HEIGHT - 2)
        label.mouse_filter = Control.MOUSE_FILTER_STOP
        label.gui_input.connect(_on_row_input.bind(index))
        _rows_box.add_child(label)
    _footer.text = (message + "\n" if message != "" else "\n") \
            + "↑↓ elegir · ←→ cambiar · TAB pestaña · F/INTRO aceptar · ESC continuar"

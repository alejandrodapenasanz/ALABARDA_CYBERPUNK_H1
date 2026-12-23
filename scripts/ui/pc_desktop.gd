class_name PcDesktop
extends Control
## D-092 · Vintage desktop of the safehouse laptop, shown after the login (PcAccessSequence), fitted to
## the laptop screen as seen from the close-up. A generic late-90s look of our own (grey bevels, navy
## title bars, pixel icons), no real OS branding:
## - wallpaper: the creator's image A-030 (cropped to cover the screen), teal if the file is missing;
## - one icon per terminal option (FIRMWARE, WEAPONS, UPGRADES, DELIVERIES, CONTRACTS): a click selects,
##   a double click opens it like a web page in a "KageNet Navigator" window; the page itself is the
##   ShopTerminal showing only that option (open_window), fitted to content_rect();
## - taskbar: the open window, SHUT DOWN (leaves the PC) and a clock.
## Keyboard on the desktop: ↑/↓ choose icon, ENTER/F open, ESC/TAB shut down. With a window open the keys
## belong to the page (ESC closes the window). Draws and reports clicks only: the access sequence decides.

signal option_requested(tab_name: String)
signal window_close_requested
signal shutdown_requested

const FONT := preload("res://resources/art_samples/font/HomeVideo-Regular.ttf")
const WALLPAPER := "res://resources/local_experiments/pc_desktop/wallpaper.png"
## Logical height of the desktop; everything scales with the laptop screen height.
const BASE_HEIGHT := 600.0
## Vertical centre of the wallpaper crop (0 top, 1 bottom): keeps the painting in view.
const WALLPAPER_FOCUS_Y := 0.45
const TASKBAR_H := 30.0
const ICON_PX := 3.0  # 16×16 sprites drawn at 48×48 logical
const ICON_STEP := 92.0
const TITLE_H := 22.0
const ADDRESS_H := 26.0
const TEXT_SIZE := 14
const TEAL := Color("008080")
const FACE := Color("c0c0c0")
const LIGHT := Color("ffffff")
const SHADE := Color("808080")
const DARK := Color("000000")
const NAVY := Color("000080")
const TITLE_END := Color("1084d0")
const OPTIONS: Array[Dictionary] = [
    {"tab": "FIRMWARE", "label": "Firmware.exe", "url": "firmware", "icon": "chip",
            "address": "http://www.kageware.net/downloads/firmware.asp"},  # D-096
    {"tab": "WEAPONS", "label": "Weapons", "url": "weapons", "icon": "pistol"},
    {"tab": "UPGRADES", "label": "Upgrades", "url": "upgrades", "icon": "wrench",
            "address": "http://www.streetsteel.com/parts.html"},  # D-096
    {"tab": "DELIVERIES", "label": "Deliveries", "url": "deliveries", "icon": "box",
            "address": "http://track.silentrunner.net/track.cgi"},  # D-096
    {"tab": "CONTRACTS", "label": "Contracts", "url": "contracts", "icon": "contract",
            "address": "http://blkledg3rx7q2vd4.onion/board"},  # D-094: dark-web board
]
const PALETTE := {
    "k": Color("000000"), "w": Color("ffffff"), "g": Color("c0c0c0"), "d": Color("808080"),
    "y": Color("ffd84a"), "r": Color("d02020"), "c": Color("40e0d0"), "G": Color("1f8f3a"),
    "o": Color("b07a3a"),
}
const SPRITES := {
    "chip": [
        "................", "...k.k.k.k.k....", "...k.k.k.k.k....", "..kkkkkkkkkkk...",
        ".kkdddddddddkk..", "..kdGGGGGGGdk...", ".kkdGcccccGdkk..", "..kdGcwwwcGdk...",
        ".kkdGcwwwcGdkk..", "..kdGcccccGdk...", ".kkdGGGGGGGdkk..", "..kdddddddddk...",
        "..kkkkkkkkkkk...", "...k.k.k.k.k....", "...k.k.k.k.k....", "................"],
    "pistol": [
        "................", "................", "................", ".kkkkkkkkkkkkk..",
        "kdddddddddddddk.", "kgggggggggggggk.", "kddddddddddddk..", ".kkkkkkdddkkk...",
        "......kdkdk.....", ".....kddkk......", "....kddk........", "...kdddk........",
        "...kdddk........", "..kkkkk.........", "................", "................"],
    "wrench": [
        "................", "...........kk...", "..........kgk...", ".........kgk.kk.",
        ".........kggggk.", "........kgggkk..", ".......kgggk....", "......kgggk.....",
        ".....kgggk......", "....kgggk.......", "...kgggk........", ".kkggk..........",
        "kggggk..........", "kk.kgk..........", "...kk...........", "................"],
    "box": [
        "................", "................", "..kkkkkkkkkkkk..", "..koooooyyoook..",
        "..koooooyyoook..", "..kkkkkkkkkkkk..", "..koooooyyoook..", "..koooooyyoook..",
        "..koooooyyoook..", "..kooowwwwwook..", "..kooowkkkwook..", "..kooowwwwwook..",
        "..koooooooooook.", "..kkkkkkkkkkkk..", "................", "................"],
    "contract": [
        "................", "..kkkkkkkkk.....", "..kwwwwwwwkk....", "..kwkkkkwwwkk...",
        "..kwwwwwwwwwk...", "..kwkkkkkkkwk...", "..kwwwwwwwwwk...", "..kwkkkkkkkwk...",
        "..kwwwwwwwwwk...", "..kwkkkkwwwwk...", "..kwwwwwwrrrk...", "..kwwwwwrrrrrk..",
        "..kwwwwwrrrrrk..", "..kkkkkkkrrrk...", "..........r.r...", "................"],
}

## Icon index selected with a single click (-1 = none).
var selected := -1
## Option shown in the open window ("" = no window).
var window_tab := ""
var _screen_rect := Rect2()
var _frame: Control
var _wallpaper: Texture2D
var _font: FontFile
var _clock_left := 0.0


func _ready() -> void:
    name = "PcDesktop"
    visible = false
    process_mode = Node.PROCESS_MODE_ALWAYS  # D-075: the world is paused at the PC
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _font = FONT.duplicate()
    _font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
    if ResourceLoader.exists(WALLPAPER):
        _wallpaper = load(WALLPAPER) as Texture2D
    _frame = Control.new()
    _frame.name = "Screen"
    _frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _frame.clip_contents = true
    _frame.draw.connect(_paint)
    add_child(_frame)


## Viewport rectangle of the laptop screen (the desktop fills it).
func fit_to(rect: Rect2) -> void:
    _screen_rect = rect
    if _frame != null:
        _frame.position = rect.position
        _frame.size = rect.size
        _frame.queue_redraw()


func open_desktop() -> void:
    selected = -1
    window_tab = ""
    visible = true
    _frame.queue_redraw()


func close_desktop() -> void:
    window_tab = ""
    visible = false


func set_window(tab_name: String) -> void:
    window_tab = tab_name
    _frame.queue_redraw()


func has_wallpaper() -> bool:
    return _wallpaper != null


# --- Layout (logical units → viewport) -----------------------------------------------------------

func ui_scale() -> float:
    return _screen_rect.size.y / BASE_HEIGHT if _screen_rect.size.y > 0.0 else 1.0


func logical_width() -> float:
    return _screen_rect.size.x / ui_scale()


## Logical rect (frame space before scaling) → viewport rect.
func to_viewport(logical: Rect2) -> Rect2:
    var s := ui_scale()
    return Rect2(_screen_rect.position + logical.position * s, logical.size * s)


func _icon_logical(index: int) -> Rect2:
    return Rect2(10.0, 14.0 + index * ICON_STEP, 92.0, 78.0)


func icon_rect(index: int) -> Rect2:
    return to_viewport(_icon_logical(index))


func _window_logical() -> Rect2:
    var left := 118.0
    return Rect2(left, 12.0, logical_width() - left - 12.0, BASE_HEIGHT - TASKBAR_H - 22.0)


func window_rect() -> Rect2:
    return to_viewport(_window_logical())


func _close_logical() -> Rect2:
    var w := _window_logical()
    return Rect2(w.end.x - 4.0 - 20.0, w.position.y + 4.0, 20.0, TITLE_H - 4.0)


func close_button_rect() -> Rect2:
    return to_viewport(_close_logical())


func _content_logical() -> Rect2:
    var w := _window_logical()
    var top := 4.0 + TITLE_H + ADDRESS_H + 4.0
    return Rect2(w.position.x + 6.0, w.position.y + top, w.size.x - 12.0, w.size.y - top - 6.0)


## Viewport rect of the page area of the window, where the ShopTerminal is fitted.
func content_rect() -> Rect2:
    return to_viewport(_content_logical())


func _taskbar_logical() -> Rect2:
    return Rect2(0.0, BASE_HEIGHT - TASKBAR_H, logical_width(), TASKBAR_H)


func _clock_logical() -> Rect2:
    var bar := _taskbar_logical()
    return Rect2(bar.end.x - 70.0, bar.position.y + 4.0, 66.0, TASKBAR_H - 7.0)


func _shutdown_logical() -> Rect2:
    var clock := _clock_logical()
    return Rect2(clock.position.x - 6.0 - 108.0, clock.position.y, 108.0, clock.size.y)


func shutdown_button_rect() -> Rect2:
    return to_viewport(_shutdown_logical())


func url_of(tab_name: String) -> String:
    for option in OPTIONS:
        if option.tab == tab_name:
            return option.get("address", "http://www.kagemori.net/%s.html" % option.url)
    return "about:blank"


func label_of(tab_name: String) -> String:
    for option in OPTIONS:
        if option.tab == tab_name:
            return option.label
    return tab_name


# --- Input -------------------------------------------------------------------------------------

## Left click at a viewport position. Returns true when the desktop used it; false lets the page (the
## ShopTerminal) handle a click inside the open window.
func handle_click(pos: Vector2, double: bool) -> bool:
    if shutdown_button_rect().has_point(pos):
        shutdown_requested.emit()
        return true
    if window_tab != "":
        if close_button_rect().has_point(pos):
            window_close_requested.emit()
            return true
        if window_rect().has_point(pos):
            return false
    for index in range(OPTIONS.size()):
        if icon_rect(index).has_point(pos):
            selected = index
            _frame.queue_redraw()
            if double:
                option_requested.emit(OPTIONS[index].tab)
            return true
    if _screen_rect.has_point(pos):
        selected = -1
        _frame.queue_redraw()
        return true
    return false


func _input(event: InputEvent) -> void:
    if not visible:
        return
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        if handle_click(event.position, event.double_click) or window_tab == "":
            get_viewport().set_input_as_handled()
        return
    if window_tab != "":
        return  # the page has the keyboard, wheel and its own clicks
    if event is InputEventMouse:
        get_viewport().set_input_as_handled()
        return
    if not event is InputEventKey or not event.pressed:
        return
    if not event.echo:
        match event.keycode:
            KEY_UP, KEY_W:
                select_step(-1)
            KEY_DOWN, KEY_S:
                select_step(1)
            KEY_ENTER, KEY_F:
                if selected >= 0:
                    option_requested.emit(OPTIONS[selected].tab)
            KEY_ESCAPE, KEY_TAB:
                shutdown_requested.emit()
    get_viewport().set_input_as_handled()  # nothing reaches the world behind the PC


func select_step(step: int) -> void:
    selected = 0 if selected < 0 else (selected + step + OPTIONS.size()) % OPTIONS.size()
    _frame.queue_redraw()


func _process(delta: float) -> void:
    if not visible:
        return
    _clock_left -= delta
    if _clock_left <= 0.0:
        _clock_left = 1.0
        _frame.queue_redraw()


# --- Drawing (frame space, scaled by ui_scale) ---------------------------------------------------

func _paint() -> void:
    var s := ui_scale()
    _frame.draw_set_transform(Vector2.ZERO, 0.0, Vector2(s, s))
    _draw_wallpaper()
    for index in range(OPTIONS.size()):
        _draw_icon(index)
    if window_tab != "":
        _draw_window()
    _draw_taskbar()
    _frame.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_wallpaper() -> void:
    var area := Rect2(0.0, 0.0, logical_width(), BASE_HEIGHT)
    if _wallpaper == null:
        _frame.draw_rect(area, TEAL)
        return
    # Cover the screen keeping the image aspect; crop around WALLPAPER_FOCUS_Y.
    var image := Vector2(_wallpaper.get_size())
    var aspect := area.size.x / area.size.y
    var source := Rect2(Vector2.ZERO, image)
    if image.x / image.y < aspect:
        source.size.y = image.x / aspect
        source.position.y = clampf(image.y * WALLPAPER_FOCUS_Y - source.size.y * 0.5, 0.0, image.y - source.size.y)
    else:
        source.size.x = image.y * aspect
        source.position.x = (image.x - source.size.x) * 0.5
    _frame.draw_texture_rect_region(_wallpaper, area, source)


func _draw_icon(index: int) -> void:
    var box := _icon_logical(index)
    var option: Dictionary = OPTIONS[index]
    var origin := Vector2(box.position.x + (box.size.x - 16.0 * ICON_PX) * 0.5, box.position.y)
    var picked := index == selected
    var rows: Array = SPRITES.get(option.icon, [])
    for y in range(mini(rows.size(), 16)):
        var row: String = rows[y]
        for x in range(mini(row.length(), 16)):
            var key := row[x]
            if not PALETTE.has(key):
                continue
            var color: Color = PALETTE[key]
            if picked:
                color = color.lerp(NAVY, 0.45)  # classic selected-icon tint
            _frame.draw_rect(Rect2(origin + Vector2(x, y) * ICON_PX, Vector2.ONE * ICON_PX), color)
    var text: String = option.label
    var width := _text_width(text)
    var at := Vector2(box.position.x + (box.size.x - width) * 0.5, box.position.y + 16.0 * ICON_PX + 18.0)
    if picked:
        _frame.draw_rect(Rect2(at + Vector2(-3, -TEXT_SIZE), Vector2(width + 6, TEXT_SIZE + 5)), NAVY)
        _frame.draw_rect(Rect2(at + Vector2(-3, -TEXT_SIZE), Vector2(width + 6, TEXT_SIZE + 5)), LIGHT, false, 1.0)
    else:
        _text(at + Vector2(1, 1), text, DARK)
    _text(at, text, LIGHT)


func _draw_window() -> void:
    var w := _window_logical()
    _bevel(w, true)
    # Title bar: navy to blue, page title and the close button.
    var title := Rect2(w.position + Vector2(4, 4), Vector2(w.size.x - 8, TITLE_H))
    var bands := 24
    for i in bands:
        var band := Rect2(title.position + Vector2(title.size.x * i / bands, 0),
                Vector2(title.size.x / bands + 1.0, title.size.y))
        _frame.draw_rect(band, NAVY.lerp(TITLE_END, float(i) / bands))
    _text(title.position + Vector2(8, 16), "%s - KageNet Navigator" % label_of(window_tab), LIGHT)
    var close := _close_logical()
    _bevel(close, true)
    _frame.draw_line(close.position + Vector2(6, 4), close.end - Vector2(6, 4), DARK, 2.0)
    _frame.draw_line(Vector2(close.position.x + 6, close.end.y - 4), Vector2(close.end.x - 6, close.position.y + 4), DARK, 2.0)
    # Address bar: "Location:" and a sunken field with the page URL.
    var bar_y := title.end.y + 3.0
    _text(Vector2(w.position.x + 10, bar_y + 17), "Location:", DARK)
    var field := Rect2(w.position.x + 92, bar_y + 2, w.size.x - 104, ADDRESS_H - 6)
    _bevel(field, false, LIGHT)
    _text(field.position + Vector2(6, 15), url_of(window_tab), DARK)
    # Page area: sunken frame; the terminal page is drawn over it.
    var page := _content_logical()
    _bevel(page.grow(2.0), false, DARK)


func _draw_taskbar() -> void:
    var bar := _taskbar_logical()
    _frame.draw_rect(bar, FACE)
    _frame.draw_line(bar.position, Vector2(bar.end.x, bar.position.y), LIGHT, 1.0)
    var menu := Rect2(bar.position + Vector2(4, 4), Vector2(78, TASKBAR_H - 7))
    _bevel(menu, true)
    _frame.draw_rect(Rect2(menu.position + Vector2(6, 5), Vector2(12, 12)), Color("d02020"))
    _frame.draw_rect(Rect2(menu.position + Vector2(9, 8), Vector2(6, 6)), DARK)
    _text(menu.position + Vector2(24, 16), "KAGE", DARK)
    if window_tab != "":
        var task := Rect2(menu.end.x + 6, menu.position.y, 190, menu.size.y)
        _bevel(task, false, Color("dcdcdc"))
        _text(task.position + Vector2(8, 16), "KageNet - %s" % label_of(window_tab), DARK)
    var shutdown := _shutdown_logical()
    _bevel(shutdown, true)
    _text(shutdown.position + Vector2(10, 16), "SHUT DOWN", DARK)
    var clock := _clock_logical()
    _bevel(clock, false)
    var now := Time.get_time_dict_from_system()
    _text(clock.position + Vector2(12, 16), "%02d:%02d" % [now.hour, now.minute], DARK)


## Classic 3D bevel: raised (light top-left) or sunken (dark top-left), filled with `fill`.
func _bevel(rect: Rect2, raised: bool, fill: Color = FACE) -> void:
    _frame.draw_rect(rect, fill)
    var top_left := LIGHT if raised else SHADE
    var bottom_right := DARK if raised else LIGHT
    _frame.draw_line(rect.position, Vector2(rect.end.x, rect.position.y), top_left, 1.0)
    _frame.draw_line(rect.position, Vector2(rect.position.x, rect.end.y), top_left, 1.0)
    _frame.draw_line(Vector2(rect.position.x, rect.end.y), rect.end, bottom_right, 1.0)
    _frame.draw_line(Vector2(rect.end.x, rect.position.y), rect.end, bottom_right, 1.0)


func _text_width(text: String) -> float:
    return _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE).x


func _text(pos: Vector2, text: String, color: Color) -> void:
    _frame.draw_string(_font, pos.round(), text, HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE, color)

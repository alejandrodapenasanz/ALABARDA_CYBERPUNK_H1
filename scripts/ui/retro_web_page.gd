class_name RetroWebPage
extends Control
## D-096 · Shared base of the laptop's early-2000s web pages added with D-096 (FIRMWARE, UPGRADES,
## DELIVERIES), same craft as KAGE ARMS (D-093) and The Black Ledger (D-094):
## - drawn on one canvas in page units (BASE_WIDTH wide, scaled to the browser area);
## - clickable areas registered while painting (_hit), answered by handle_click(); hit_center()/has_hit()
##   for tests and tooling;
## - banner ads (RetroAds) whose pop-up is modal while open;
## - a confirm dialog ("Message from webpage", OK/Cancel) for actions that need one;
## - period web fonts (WebFonts, D-095).
## Subclasses implement _paint_page(h) and may override _reset(). `terminal` is typed loosely on purpose:
## a ShopTerminal type hint here would close a script cycle.

const BASE_WIDTH := 800.0
const FOOTER_H := 20.0

## A ShopTerminal (game_state and the purchase helpers).
var terminal: Control
## Result of the last action, shown in a box on the page.
var notice := ""
var ads := RetroAds.new()
## Confirm dialog waiting for OK: {title, lines: Array[String], action: Callable} (empty = none).
var dialog: Dictionary = {}
var _rect := Rect2()
var _canvas: Control
## Clickable areas of the last paint: [{rect: Rect2 (page units), action: Callable, key: String}].
var _hits: Array[Dictionary] = []
var _time := 0.0
var _font: Font
var _bold: Font


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _font == null:
		_font = WebFonts.verdana()
		_bold = WebFonts.verdana(true)
	_canvas = Control.new()
	_canvas.name = "Page"
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.clip_contents = true
	_canvas.draw.connect(_paint)
	add_child(_canvas)


## Viewport rectangle of the browser page area.
func fit_to(rect: Rect2) -> void:
	_rect = rect
	if _canvas != null:
		_canvas.position = rect.position
		_canvas.size = rect.size
		_canvas.queue_redraw()


func page_rect() -> Rect2:
	return _rect


## Fresh visit: subclass state reset, no notice, no pop-up, no dialog.
func open_page() -> void:
	notice = ""
	dialog = {}
	ads.close()
	_reset()
	refresh()


func _reset() -> void:
	pass


func refresh() -> void:
	if _canvas != null:
		_canvas.queue_redraw()


func page_scale() -> float:
	return _rect.size.x / BASE_WIDTH if _rect.size.x > 0.0 else 1.0


func logical_height() -> float:
	return _rect.size.y / page_scale()


func _process(delta: float) -> void:
	if is_visible_in_tree():
		_time += delta
		_canvas.queue_redraw()  # ads, marquees and blinking badges


## Opens the OK/Cancel dialog; OK runs `action`.
func ask(title: String, lines: Array[String], action: Callable) -> void:
	dialog = {"title": title, "lines": lines, "action": action}
	refresh()


func confirm_dialog() -> void:
	var action: Callable = dialog.get("action", Callable())
	dialog = {}
	if action.is_valid():
		action.call()
	refresh()


func cancel_dialog() -> void:
	dialog = {}
	refresh()


## Left click at a viewport position: the topmost link, button or ad under it.
func handle_click(pos: Vector2) -> bool:
	var local := (pos - _rect.position) / page_scale()
	for index in range(_hits.size() - 1, -1, -1):
		if _hits[index].rect.has_point(local):
			_hits[index].action.call()
			refresh()
			return true
	return false


func hit_center(key: String) -> Vector2:
	for hit in _hits:
		if hit.get("key", "") == key:
			return _rect.position + hit.rect.get_center() * page_scale()
	return Vector2(-1, -1)


func has_hit(key: String) -> bool:
	for hit in _hits:
		if hit.get("key", "") == key:
			return true
	return false


# --- Painting ---------------------------------------------------------------------------------------

func _paint() -> void:
	_hits.clear()
	if terminal == null:
		return
	var s := page_scale()
	var h := logical_height()
	_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2(s, s))
	_paint_page(h)
	if not dialog.is_empty():
		_hits.clear()  # modal: only the dialog answers
		_draw_dialog(h)
	elif ads.is_open():
		_hits.clear()
		ads.draw_popup(_canvas, BASE_WIDTH, h, _hit)
	_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _paint_page(_h: float) -> void:
	pass


## One ad slot: the ad of `pool` for the current time; a click opens its pop-up. Skipped when the slot
## is too small to read.
func _ad(rect: Rect2, slot: String, pool: Array, offset: int = 0) -> void:
	if rect.size.x < 60.0 or rect.size.y < 30.0:
		return
	var id := RetroAds.rotating(pool, _time, offset)
	ads.draw_ad(_canvas, rect, id, _time)
	_hit(rect, ads.open.bind(id), "ad_%s" % slot)


func _draw_dialog(h: float) -> void:
	var lines: Array = dialog.get("lines", [])
	var box := Rect2((BASE_WIDTH - 380) * 0.5, h * 0.5 - 70, 380, 100 + lines.size() * 14)
	_canvas.draw_rect(Rect2(box.position + Vector2(4, 4), box.size), Color(0, 0, 0, 0.55))
	_bevel(box, Color("c0c0c0"))
	var title := Rect2(box.position + Vector2(3, 3), Vector2(box.size.x - 6, 18))
	_gradient_h(title, Color("000080"), Color("1084d0"))
	var tahoma := WebFonts.tahoma()
	_txt(title.position + Vector2(6, 13), String(dialog.get("title", "Message from webpage")), 11, Color.WHITE,
			WebFonts.tahoma(true))
	var close := Rect2(title.end.x - 17, title.position.y + 2, 14, 13)
	_bevel(close, Color("c0c0c0"))
	_txt(close.position + Vector2(4, 10), "x", 10, Color.BLACK, WebFonts.tahoma(true))
	_hit(close, cancel_dialog, "dialog_close")
	var icon := box.position + Vector2(28, 54)
	_canvas.draw_colored_polygon(PackedVector2Array([icon + Vector2(0, -16), icon + Vector2(15, 12), icon + Vector2(-15, 12)]),
			Color("ffd800"))
	_canvas.draw_polyline(PackedVector2Array([icon + Vector2(0, -16), icon + Vector2(15, 12), icon + Vector2(-15, 12),
			icon + Vector2(0, -16)]), Color.BLACK, 1.0)
	_txt(icon + Vector2(-2, 9), "!", 14, Color.BLACK, WebFonts.arial(true))
	for i in lines.size():
		_fit_txt(Vector2(box.position.x + 56, box.position.y + 46 + i * 15), String(lines[i]), box.size.x - 66, 11,
				Color.BLACK, tahoma)
	var ok := Rect2(box.get_center().x - 84, box.end.y - 32, 76, 22)
	_bevel(ok, Color("c0c0c0"))
	_canvas.draw_rect(ok.grow(-3.0), Color.BLACK, false, 1.0)
	_txt(Vector2(ok.get_center().x - _width("OK", 11, tahoma) * 0.5, ok.position.y + 15), "OK", 11, Color.BLACK, tahoma)
	_hit(ok, confirm_dialog, "confirm")
	var cancel := Rect2(box.get_center().x + 8, box.end.y - 32, 76, 22)
	_bevel(cancel, Color("c0c0c0"))
	_txt(Vector2(cancel.get_center().x - _width("Cancel", 11, tahoma) * 0.5, cancel.position.y + 15), "Cancel", 11,
			Color.BLACK, tahoma)
	_hit(cancel, cancel_dialog, "abort")


## Yellow (or red for refusals) box with the last answer. Returns the y below it.
func _draw_notice(pos: Vector2, width: float) -> float:
	if notice == "":
		return pos.y
	var box := Rect2(pos, Vector2(width, 22))
	var bad := notice.contains("INSUFFICIENT") or notice.contains("FIRST") or notice.contains("NEED") \
			or notice.contains("ERROR") or notice.contains("unavailable")
	_canvas.draw_rect(box, Color("ffe0e0") if bad else Color("ffffcc"))
	_canvas.draw_rect(box, Color("e04040") if bad else Color("e0c000"), false, 1.0)
	_fit_txt(box.position + Vector2(8, 15), notice, width - 16, 11, Color("600000") if bad else Color("403000"))
	return box.end.y + 6


# --- Primitives -------------------------------------------------------------------------------------

func _txt(pos: Vector2, text: String, size: int, color: Color, font: Font = null) -> void:
	_canvas.draw_string(font if font != null else _font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


## Text shrunk (down to 7) until it fits `max_width`.
func _fit_txt(pos: Vector2, text: String, max_width: float, size: int, color: Color, font: Font = null) -> void:
	var fitted := size
	while fitted > 7 and _width(text, fitted, font) > max_width:
		fitted -= 1
	_txt(pos, text, fitted, color, font)


func _width(text: String, size: int, font: Font = null) -> float:
	return (font if font != null else _font).get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


## Text centred on `center_x`.
func _center_txt(center_x: float, y: float, text: String, size: int, color: Color, font: Font = null) -> void:
	_txt(Vector2(center_x - _width(text, size, font) * 0.5, y), text, size, color, font)


## Underlined link; registers its click area. Returns its width.
func _link(pos: Vector2, text: String, size: int, action: Callable, color: Color, key: String, font: Font = null) -> float:
	var width := _width(text, size, font)
	_txt(pos, text, size, color, font)
	_canvas.draw_line(pos + Vector2(0, 2), pos + Vector2(width, 2), color, 1.0)
	_hit(Rect2(pos + Vector2(-2, -size), Vector2(width + 4, size + 6)), action, key)
	return width


func _hit(rect: Rect2, action: Callable, key: String) -> void:
	_hits.append({"rect": rect, "action": action, "key": key})


## Raised button with centred text; registers it when `action` is valid (else it is drawn greyed).
func _button(rect: Rect2, text: String, size: int, fill: Color, color: Color, action: Callable, key: String) -> void:
	_bevel(rect, fill)
	_center_txt(rect.get_center().x, rect.get_center().y + size * 0.38, text, size, color, _bold)
	if action.is_valid():
		_hit(rect, action, key)


func _bevel(rect: Rect2, fill: Color) -> void:
	_canvas.draw_rect(rect, fill)
	_canvas.draw_line(rect.position, Vector2(rect.end.x, rect.position.y), fill.lightened(0.6), 1.0)
	_canvas.draw_line(rect.position, Vector2(rect.position.x, rect.end.y), fill.lightened(0.6), 1.0)
	_canvas.draw_line(Vector2(rect.position.x, rect.end.y), rect.end, fill.darkened(0.6), 1.0)
	_canvas.draw_line(Vector2(rect.end.x, rect.position.y), rect.end, fill.darkened(0.6), 1.0)


func _gradient_h(rect: Rect2, from: Color, to: Color, bands: int = 24) -> void:
	for i in bands:
		_canvas.draw_rect(Rect2(rect.position.x + rect.size.x * i / bands, rect.position.y, rect.size.x / bands + 1.0,
				rect.size.y), from.lerp(to, float(i) / bands))


func _gradient_v(rect: Rect2, from: Color, to: Color, bands: int = 16) -> void:
	for i in bands:
		_canvas.draw_rect(Rect2(rect.position.x, rect.position.y + rect.size.y * i / bands, rect.size.x,
				rect.size.y / bands + 1.0), from.lerp(to, float(i) / bands))


## Scrolling one-line marquee across `bar`.
func _marquee(bar: Rect2, text: String, size: int, color: Color, speed: float = 55.0, font: Font = null) -> void:
	var width := _width(text, size, font)
	var x := bar.end.x - fmod(_time * speed, width + bar.size.x)
	_txt(Vector2(x, bar.position.y + bar.size.y * 0.5 + size * 0.38), text, size, color, font)


## Thousands-grouped credits, "1,700 cr".
static func credits_text(cost: int) -> String:
	var digits := str(absi(cost))
	var grouped := ""
	for i in digits.length():
		if i > 0 and (digits.length() - i) % 3 == 0:
			grouped += ","
		grouped += digits[i]
	return "%s%s cr" % ["-" if cost < 0 else "", grouped]

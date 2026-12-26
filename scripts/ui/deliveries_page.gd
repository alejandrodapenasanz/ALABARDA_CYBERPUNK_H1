class_name DeliveriesPage
extends RetroWebPage
## D-096 · The DELIVERIES option of the laptop desktop as an early-2000s courier tracking site, "SILENT
## RUNNER Courier": white corporate page, orange nav bar, a "Track your shipments" table with one row per
## package of the persistent delivery queue (tracking number, item, status, 3-step progress), a tracking
## history box for the selected package, a service status box and period ads. Read only: the queue itself
## is the H17 delivery flow (door → workbench); nothing here changes it.

const HEADER_H := 58.0
const NAV_H := 20.0
const MAIN_X := 10.0
const MAIN_W := 580.0
const SIDE_X := 600.0
const SIDE_W := 190.0
const ROW_H := 24.0
const MAX_ROWS := 6
const NAVY := Color("1a2a6c")
const ORANGE := Color("ff7a00")
const LINK := Color("0000cc")
const MUTED := Color("707070")
const GOOD := Color("008000")
const TRANSIT := Color("d06000")
const STEPS: Array[String] = ["Shipped", "At your door", "Workbench"]
const BANNER_ADS := ["money", "visitor", "noodles"]
const SIDE_ADS := ["ringtones", "virus", "drone", "smileys"]
const UNAVAILABLE := "This service is unavailable in your area."

## Delivery key of the selected package ("" = the first one).
var selected := ""


func _ready() -> void:
	name = "DeliveriesPage"
	_font = WebFonts.verdana()
	_bold = WebFonts.verdana(true)
	super._ready()


func _reset() -> void:
	selected = ""


func entries() -> Array:
	return terminal.game_state.deliveries()


func select(key: String) -> void:
	selected = key
	notice = ""
	refresh()


func unavailable() -> void:
	notice = UNAVAILABLE
	refresh()


## Selected entry (the first package when none was picked), {} when the queue is empty.
func current() -> Dictionary:
	var list := entries()
	for entry in list:
		if entry.key == selected:
			return entry
	return list[0] if not list.is_empty() else {}


## 0 shipped (queued), 1 at the door, 2 on the workbench.
static func step_of(entry: Dictionary) -> int:
	return {SaveData.QUEUED: 0, SaveData.DELIVERED: 1, SaveData.BENCH: 2}.get(entry.get("stage", ""), 0)


static func tracking_number(entry: Dictionary) -> String:
	var letter := {SaveData.KIND_WEAPON: "W", SaveData.KIND_UPGRADE: "U", SaveData.KIND_FIRMWARE: "F"}
	return "SR-%05d-%s" % [10417 + int(entry.get("seq", 0)) * 37, letter.get(entry.get("kind", ""), "X")]


## Position in the courier queue of each queued package (1 = next to arrive).
func queue_positions() -> Dictionary:
	var result := {}
	var place := 0
	for entry in entries():
		if entry.stage == SaveData.QUEUED:
			place += 1
			result[entry.key] = place
	return result


func count_at(stage: String) -> int:
	var count := 0
	for entry in entries():
		if entry.stage == stage:
			count += 1
	return count


# --- Painting ---------------------------------------------------------------------------------------

func _paint_page(h: float) -> void:
	_canvas.draw_rect(Rect2(0, 0, BASE_WIDTH, h), Color.WHITE)
	_draw_header()
	_draw_nav()
	var y := _draw_tracking()
	y = _draw_notice(Vector2(MAIN_X, y + 8), MAIN_W)
	_draw_history(y + 4, h)
	_draw_side(h)
	_draw_footer(h)


func _draw_header() -> void:
	# Logo: speed lines and the name in heavy type.
	for i in 3:
		_canvas.draw_rect(Rect2(14 + i * 6, 14 + i * 9, 26 - i * 6, 5), ORANGE)
	var logo := WebFonts.arial_black()
	_txt(Vector2(48, 32), "SILENT RUNNER", 22, NAVY, logo)
	_txt(Vector2(50, 46), "C O U R I E R", 10, ORANGE, _bold)
	_txt(Vector2(58 + _width("C O U R I E R", 10, _bold), 46), "-  We deliver. We forget.", 9, MUTED)
	_ad(Rect2(300, 6, 290, 44), "banner", BANNER_ADS)
	var login := Rect2(602, 6, 188, 44)
	_canvas.draw_rect(login, Color("f4f4f8"))
	_canvas.draw_rect(login, Color("b0b0c8"), false, 1.0)
	_txt(login.position + Vector2(8, 15), "Welcome, customer #4417", 9, NAVY, _bold)
	_txt(login.position + Vector2(8, 30), "Account: SAFEHOUSE", 9, MUTED)
	_link(login.position + Vector2(8, 41), "Log out", 9, unavailable, LINK, "logout")
	_canvas.draw_rect(Rect2(0, HEADER_H - 4, BASE_WIDTH, 4), NAVY)


func _draw_nav() -> void:
	var bar := Rect2(0, HEADER_H, BASE_WIDTH, NAV_H)
	_gradient_v(bar, Color("ff9a30"), Color("e06000"), 6)
	var x := 14.0
	var entries_nav := [["Track", select.bind(""), "nav_track"], ["Ship", unavailable, "nav_ship"],
			["Rates", unavailable, "nav_rates"], ["Locations", unavailable, "nav_locations"], ["Help", unavailable, "nav_help"]]
	for entry in entries_nav:
		x += _link(Vector2(x, HEADER_H + 14), entry[0], 11, entry[1], Color.WHITE, entry[2], _bold) + 10.0
		_txt(Vector2(x, HEADER_H + 14), "|", 11, Color("ffd0a0"))
		x += 14.0
	var date := Time.get_date_dict_from_system()
	var today := "Today: %02d/%02d/2003" % [date.month, date.day]
	_txt(Vector2(BASE_WIDTH - 12 - _width(today, 9), HEADER_H + 14), today, 9, Color.WHITE)


## Search box and the shipments table. Returns the y below it.
func _draw_tracking() -> float:
	var top := HEADER_H + NAV_H + 22
	_txt(Vector2(MAIN_X, top), "Track your shipments", 16, NAVY, WebFonts.arial(true))
	var field := Rect2(MAIN_X + 230, top - 14, 220, 18)
	_canvas.draw_rect(field, Color.WHITE)
	_canvas.draw_rect(field, Color("7a7a7a"), false, 1.0)
	_txt(field.position + Vector2(5, 13), "all shipments of this account", 9, MUTED)
	_button(Rect2(field.end.x + 6, field.position.y, 60, 18), "Track!", 10, Color("e0e0e0"), Color.BLACK,
			select.bind(""), "track")
	var table_top := top + 10
	var cols := [0.0, 120.0, 300.0, 448.0]
	var heads := ["Tracking #", "Item", "Status", "Progress"]
	_canvas.draw_rect(Rect2(MAIN_X, table_top, MAIN_W, 18), NAVY)
	for i in heads.size():
		_txt(Vector2(MAIN_X + cols[i] + 6, table_top + 13), heads[i], 10, Color.WHITE, _bold)
	var list := entries()
	var picked := current()
	var positions := queue_positions()
	if list.is_empty():
		var empty := Rect2(MAIN_X, table_top + 18, MAIN_W, 52)
		_canvas.draw_rect(empty, Color("f6f6fa"))
		_txt(empty.position + Vector2(10, 20), "No shipments found for this account.", 11, Color("303030"), _bold)
		_fit_txt(empty.position + Vector2(10, 38),
				"What you buy on KAGE ARMS, STREET STEEL or KAGEWARE is couriered to your safehouse door.", MAIN_W - 20, 10,
				MUTED)
		_canvas.draw_rect(Rect2(MAIN_X, table_top, MAIN_W, 70), Color("9090b0"), false, 1.0)
		return table_top + 70
	var shown := mini(list.size(), MAX_ROWS)
	for i in shown:
		var entry: Dictionary = list[i]
		var row := Rect2(MAIN_X, table_top + 18 + i * ROW_H, MAIN_W, ROW_H)
		var is_picked: bool = not picked.is_empty() and entry.key == picked.key
		_canvas.draw_rect(row, Color("ffffcc") if is_picked else (Color("f4f4fa") if i % 2 == 0 else Color.WHITE))
		_link(row.position + Vector2(cols[0] + 6, 16), tracking_number(entry), 10, select.bind(entry.key), LINK,
				"row_%d" % i, WebFonts.courier(true))
		_fit_txt(row.position + Vector2(cols[1] + 6, 16), terminal.game_state.delivery_name(entry.key),
				cols[2] - cols[1] - 10, 10, Color("202020"))
		var status := _status_text(entry, positions.get(entry.key, 0))
		_fit_txt(row.position + Vector2(cols[2] + 6, 16), status, cols[3] - cols[2] - 10, 9, _status_color(entry), _bold)
		_draw_progress(Vector2(row.position.x + cols[3] + 14, row.position.y + 12), step_of(entry), MAIN_W - cols[3] - 28)
		_hit(row, select.bind(entry.key), "select_%d" % i)
	var bottom := table_top + 18 + shown * ROW_H
	if list.size() > shown:
		_txt(Vector2(MAIN_X + 6, bottom + 14), "...and %d more shipment%s" % [list.size() - shown,
				"" if list.size() - shown == 1 else "s"], 9, MUTED)
		bottom += 18
	_canvas.draw_rect(Rect2(MAIN_X, table_top, MAIN_W, table_top + 18 + shown * ROW_H - table_top), Color("9090b0"),
			false, 1.0)
	return bottom


func _status_text(entry: Dictionary, queue_position: int) -> String:
	return terminal.delivery_stage_text(entry, queue_position).get_slice(" · ", 0)


func _status_color(entry: Dictionary) -> Color:
	match step_of(entry):
		1:
			return GOOD
		2:
			return NAVY
	return TRANSIT


## Three dots joined by a line; the reached ones filled.
func _draw_progress(at: Vector2, step: int, width: float) -> void:
	var gap := width / 2.0
	_canvas.draw_line(at, at + Vector2(width, 0), Color("c0c0d0"), 2.0)
	_canvas.draw_line(at, at + Vector2(gap * step, 0), ORANGE, 2.0)
	for i in 3:
		var dot := at + Vector2(gap * i, 0)
		_canvas.draw_circle(dot, 5.0, ORANGE if i <= step else Color.WHITE)
		_canvas.draw_arc(dot, 5.0, 0.0, TAU, 12, Color("806040"), 1.0)


func _draw_history(y: float, h: float) -> void:
	var entry := current()
	if entry.is_empty():
		return
	var lines := history_lines(entry)
	var box := Rect2(MAIN_X, y, MAIN_W, 22 + lines.size() * 14 + 6)
	if box.end.y > h - FOOTER_H - 4:
		return
	_canvas.draw_rect(box, Color("f8f8fc"))
	_canvas.draw_rect(Rect2(box.position, Vector2(box.size.x, 18)), Color("e4e4f0"))
	_txt(box.position + Vector2(8, 13), "Tracking history for %s" % tracking_number(entry), 10, NAVY, _bold)
	for i in lines.size():
		var done: bool = lines[i][0]
		_txt(box.position + Vector2(10, 34 + i * 14), "»" if done else "·", 10, ORANGE if done else MUTED, _bold)
		_fit_txt(box.position + Vector2(24, 34 + i * 14), lines[i][1], MAIN_W - 34, 10,
				Color("202020") if done else MUTED)
	_canvas.draw_rect(box, Color("9090b0"), false, 1.0)


## [[reached: bool, text: String], ...] of a package.
func history_lines(entry: Dictionary) -> Array:
	var step := step_of(entry)
	var item_name: String = terminal.game_state.delivery_name(entry.key)
	var lines: Array = [[true, "Order received: %s" % item_name]]
	var place: int = queue_positions().get(entry.key, 0)
	if step == 0:
		lines.append([true, "In transit - #%d in the courier queue" % place if place > 0 else "In transit"])
	else:
		lines.append([true, "In transit - delivered"])
	lines.append([step >= 1, "At your safehouse door - pick it up (F) and take it to the WORKBENCH"])
	var bench := "On the workbench"
	if step == 2:
		bench = _status_text(entry, 0) + " - " + terminal.delivery_stage_text(entry).get_slice(" · ", 1)
	lines.append([step >= 2, bench])
	return lines


func _draw_side(h: float) -> void:
	var box := Rect2(SIDE_X, HEADER_H + NAV_H + 8, SIDE_W, 96)
	_canvas.draw_rect(box, Color("f8f8fc"))
	_canvas.draw_rect(Rect2(box.position, Vector2(box.size.x, 18)), ORANGE)
	_txt(box.position + Vector2(6, 13), "Service status", 10, Color.WHITE, _bold)
	var blink := int(_time * 2.0) % 2 == 0
	_canvas.draw_circle(box.position + Vector2(12, 31), 4.0, Color("20c020") if blink else Color("106010"))
	_txt(box.position + Vector2(22, 35), "All routes: ON TIME", 10, GOOD, _bold)
	_txt(box.position + Vector2(8, 54), "In transit: %d" % count_at(SaveData.QUEUED), 10, Color("303030"))
	_txt(box.position + Vector2(8, 69), "At your door: %d" % count_at(SaveData.DELIVERED), 10, Color("303030"))
	_txt(box.position + Vector2(8, 84), "On your bench: %d" % count_at(SaveData.BENCH), 10, Color("303030"))
	_canvas.draw_rect(box, Color("9090b0"), false, 1.0)
	var ad_top := box.end.y + 14
	_txt(Vector2(SIDE_X, ad_top - 2), "advertisement", 8, Color("a0a0a0"))
	_ad(Rect2(SIDE_X, ad_top, SIDE_W, h - FOOTER_H - 8 - ad_top), "side", SIDE_ADS, 3)


func _draw_footer(h: float) -> void:
	var top := h - FOOTER_H
	_canvas.draw_rect(Rect2(0, top, BASE_WIDTH, FOOTER_H), NAVY)
	_center_txt(BASE_WIDTH * 0.5, top + 14,
			"© 1998-2003 Silent Runner Courier  ·  No signatures. No records.  ·  Terms of carriage  ·  Contact us",
			9, Color("c0c8f0"))

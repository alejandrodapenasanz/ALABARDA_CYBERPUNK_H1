class_name FirmwarePage
extends RetroWebPage
## D-096 · The FIRMWARE option of the laptop desktop as an early-2000s software download portal,
## "KAGEWARE.net Firmware Center": blue header, folder tabs per branch (REFLEX, ASSAULT, SYSTEM), a file
## table with chip icon, version, fake size, price and a green "Download »" button, a "My system" box with
## the full uninstall (respec, asked in a dialog) and period ads.
## Buying is the same GameState purchase as the terminal row (the USB is couriered to the door; it is
## installed on the workbench); "Uninstall all" is the same respec, exact refund.

const HEADER_H := 58.0
const NAV_H := 24.0
const MAIN_X := 10.0
const MAIN_W := 590.0
const SIDE_X := 612.0
const SIDE_W := 178.0
const ROW_H := 46.0
const NAVY := Color("003366")
const LINK := Color("0000cc")
const PRICE := Color("cc0000")
const MUTED := Color("707070")
const GOOD := Color("008000")
const TRANSIT := Color("d06000")
const BANNER_ADS := ["drone", "money", "noodles", "visitor"]
const SIDE_ADS := ["virus", "smileys", "ringtones", "chrome"]

## Branch shown in the file table.
var branch := "REFLEX"


func _ready() -> void:
	name = "FirmwarePage"
	_font = WebFonts.verdana()
	_bold = WebFonts.verdana(true)
	super._ready()


func _reset() -> void:
	branch = FirmwareTree.BRANCHES[0]


func select_branch(value: String) -> void:
	branch = value
	notice = ""
	refresh()


func nodes() -> Array:
	return terminal.game_state.firmware_tree.branch_nodes(branch)


func buy(id: String) -> void:
	if terminal.game_state.firmware_status(id) != GameState.AVAILABLE:
		return
	notice = terminal.purchase_firmware(id)
	refresh()


func ask_uninstall() -> void:
	var refund: int = terminal.game_state.firmware_refund_total()
	if refund <= 0:
		notice = "Nothing to uninstall: no firmware bought yet."
		refresh()
		return
	var lines: Array[String] = ["Every firmware will be removed from your implant.",
			"You get back exactly what you paid: %s." % credits_text(refund),
			"Effects stop from your next attempt. Continue?"]
	ask("Uninstall all firmware", lines, _uninstall)


func _uninstall() -> void:
	notice = terminal.respec_now()


func installed_count() -> int:
	var count := 0
	for item in terminal.game_state.firmware_tree.nodes:
		if terminal.game_state.firmware_status(item.id) == SaveData.INSTALLED:
			count += 1
	return count


func pending_count() -> int:
	var count := 0
	for item in terminal.game_state.firmware_tree.nodes:
		if terminal.game_state.firmware_status(item.id) == SaveData.PURCHASED:
			count += 1
	return count


## Fake but stable file size of a perk.
static func size_text(cost: int) -> String:
	return "%.2f MB" % (0.37 + cost / 431.0)


# --- Painting ---------------------------------------------------------------------------------------

func _paint_page(h: float) -> void:
	_canvas.draw_rect(Rect2(0, 0, BASE_WIDTH, h), Color.WHITE)
	_draw_header()
	_draw_tabs()
	var y := _draw_table()
	y = _draw_notice(Vector2(MAIN_X, y + 8), MAIN_W)
	_draw_howto(y + 4, h)
	_draw_side(h)
	_draw_footer(h)


func _draw_header() -> void:
	_gradient_h(Rect2(0, 0, BASE_WIDTH, HEADER_H), Color("001a40"), Color("0066cc"))
	var logo := WebFonts.arial_black()
	_txt(Vector2(16, 35), "KAGEWARE", 26, Color(0, 0, 0, 0.6), logo)
	_txt(Vector2(14, 33), "KAGEWARE", 26, Color.WHITE, logo)
	_txt(Vector2(16 + _width("KAGEWARE", 26, logo), 33), ".net", 16, Color("ffcc00"), _bold)
	_txt(Vector2(16, 50), "Firmware for your cyberware since 2000", 10, Color("cfe2ff"))
	_ad(Rect2(300, 6, 290, 46), "banner", BANNER_ADS)
	var account := Rect2(602, 6, 188, 46)
	_canvas.draw_rect(account, Color("f0f4ff"))
	_canvas.draw_rect(account, Color("7090c0"), false, 1.0)
	_txt(account.position + Vector2(8, 14), "My account", 9, NAVY, _bold)
	_txt(account.position + Vector2(8, 37), credits_text(terminal.game_state.credits()), 17, GOOD, WebFonts.courier(true))


func _draw_tabs() -> void:
	var bar := Rect2(0, HEADER_H, BASE_WIDTH, NAV_H)
	_canvas.draw_rect(bar, Color("dde6f4"))
	_canvas.draw_line(Vector2(0, bar.end.y - 1), Vector2(BASE_WIDTH, bar.end.y - 1), Color("7090c0"), 1.0)
	var x := MAIN_X
	for value in FirmwareTree.BRANCHES:
		var label := "%s (%d)" % [value, terminal.game_state.firmware_tree.branch_nodes(value).size()]
		var tab := Rect2(x, HEADER_H + 4, _width(label, 11, _bold) + 26, NAV_H - 4)
		var active: bool = value == branch
		_canvas.draw_rect(tab, Color.WHITE if active else Color("b8c8e4"))
		_canvas.draw_line(tab.position, Vector2(tab.end.x, tab.position.y), Color("7090c0"), 1.0)
		_canvas.draw_line(tab.position, Vector2(tab.position.x, tab.end.y), Color("7090c0"), 1.0)
		_canvas.draw_line(Vector2(tab.end.x, tab.position.y), tab.end, Color("7090c0"), 1.0)
		if active:
			_canvas.draw_line(Vector2(tab.position.x + 1, tab.end.y), Vector2(tab.end.x - 1, tab.end.y), Color.WHITE, 2.0)
		_txt(tab.position + Vector2(13, 14), label, 11, NAVY if active else LINK, _bold)
		_hit(tab, select_branch.bind(value), "branch_%s" % value)
		x = tab.end.x + 4
	var hint := "All files digitally signed by KAGEMORI"
	_txt(Vector2(MAIN_X + MAIN_W - _width(hint, 9), HEADER_H + 16), hint, 9, MUTED)


## File table of the branch. Returns the y below it.
func _draw_table() -> float:
	var top := HEADER_H + NAV_H + 22
	_txt(Vector2(MAIN_X, top), "%s firmware" % branch.capitalize(), 15, NAVY, _bold)
	var list := nodes()
	var count := "%d file%s" % [list.size(), "" if list.size() == 1 else "s"]
	_txt(Vector2(MAIN_X + MAIN_W - _width(count, 10), top), count, 10, MUTED)
	var table_top := top + 8
	var cols := [0.0, 340.0, 412.0, 488.0]
	var heads := ["File", "Size", "Price", "Download"]
	_gradient_h(Rect2(MAIN_X, table_top, MAIN_W, 18), Color("335c99"), Color("6a8fc8"))
	for i in heads.size():
		_txt(Vector2(MAIN_X + cols[i] + 6, table_top + 13), heads[i], 10, Color.WHITE, _bold)
	for i in list.size():
		var item = list[i]
		var row := Rect2(MAIN_X, table_top + 18 + i * ROW_H, MAIN_W, ROW_H)
		_canvas.draw_rect(row, Color("f2f5fb") if i % 2 == 0 else Color.WHITE)
		_draw_chip(row.position + Vector2(8, 10))
		var title := "%s  %s" % [item.id, item.display_name]
		_txt(row.position + Vector2(36, 16), title, 11, NAVY, _bold)
		_txt(row.position + Vector2(42 + _width(title, 11, _bold), 16), "v1.%d" % int(item.cost / 100.0), 9, MUTED)
		_fit_txt(row.position + Vector2(36, 30), item.description, cols[1] - 40, 10, Color("303030"))
		var status: String = terminal.game_state.firmware_status(item.id)
		var needs := "No requirements" if item.requires.is_empty() else "Requires: %s" % ", ".join(item.requires)
		_txt(row.position + Vector2(36, 42), needs, 9, PRICE if status == GameState.LOCKED else MUTED)
		_txt(row.position + Vector2(cols[1] + 6, 26), size_text(item.cost), 10, Color("303030"))
		_txt(row.position + Vector2(cols[2] + 6, 26), credits_text(item.cost), 11, PRICE, _bold)
		var button := Rect2(row.position.x + cols[3] + 6, row.position.y + 12, MAIN_W - cols[3] - 12, 22)
		if status == GameState.AVAILABLE:
			_button(button, "Download »", 11, Color("3aa53a"), Color.WHITE, buy.bind(item.id), "buy_%s" % item.id)
		elif status == GameState.LOCKED:
			_button(button, "Locked", 10, Color("c8c8c8"), Color("808080"), Callable(), "")
		elif status == SaveData.INSTALLED:
			_center_txt(button.get_center().x, button.position.y + 15, "INSTALLED", 10, GOOD, _bold)
		else:
			_fit_txt(Vector2(button.position.x, button.position.y + 15), terminal.firmware_status_text(item.id),
						button.size.x, 10, TRANSIT, _bold)
	var bottom := table_top + 18 + list.size() * ROW_H
	_canvas.draw_rect(Rect2(MAIN_X, table_top, MAIN_W, bottom - table_top), Color("8aa0c8"), false, 1.0)
	return bottom


func _draw_chip(at: Vector2) -> void:
	for i in 4:
		_canvas.draw_line(at + Vector2(3 + i * 5, -2), at + Vector2(3 + i * 5, 18), Color("909090"), 1.0)
	_canvas.draw_rect(Rect2(at + Vector2(0, 2), Vector2(20, 14)), Color("1f6f3a"))
	_canvas.draw_rect(Rect2(at + Vector2(6, 6), Vector2(8, 6)), Color("d0d0d0"))
	_canvas.draw_rect(Rect2(at + Vector2(0, 2), Vector2(20, 14)), Color.BLACK, false, 1.0)


func _draw_howto(y: float, h: float) -> void:
	var box := Rect2(MAIN_X, y, MAIN_W, 48)
	if box.end.y > h - FOOTER_H - 4:
		return
	_canvas.draw_rect(box, Color("fffbe0"))
	_canvas.draw_rect(box, Color("e0c860"), false, 1.0)
	_txt(box.position + Vector2(8, 15), "How it works:", 10, NAVY, _bold)
	_fit_txt(box.position + Vector2(8, 29), "1. Buy the firmware.   2. The USB stick is couriered to your safehouse door.",
			MAIN_W - 16, 10, Color("303030"))
	_fit_txt(box.position + Vector2(8, 42), "3. Install it on your WORKBENCH. Effects start on your next attempt.",
			MAIN_W - 16, 10, Color("303030"))
	var badges_y := box.end.y + 10
	if badges_y + 16 > h - FOOTER_H - 4:
		return
	var badge := Rect2(MAIN_X, badges_y, 104, 16)
	_canvas.draw_rect(badge, Color("2a8a2a"))
	_txt(badge.position + Vector2(8, 12), "100% CLEAN", 9, Color.WHITE, _bold)
	var pick := Rect2(badge.end.x + 8, badges_y, 132, 16)
	_canvas.draw_rect(pick, Color("ffcc00"))
	_txt(pick.position + Vector2(8, 12), "***** EDITORS' PICK", 9, Color("402000"), _bold)
	_txt(Vector2(pick.end.x + 12, badges_y + 12), "Best viewed with KageNet Navigator 4.0 at 800x600", 9, MUTED)


func _draw_side(h: float) -> void:
	var box := Rect2(SIDE_X, HEADER_H + NAV_H + 8, SIDE_W, 118)
	_canvas.draw_rect(box, Color("f4f7fc"))
	_gradient_h(Rect2(box.position, Vector2(box.size.x, 18)), Color("335c99"), Color("6a8fc8"))
	_txt(box.position + Vector2(6, 13), "My system", 10, Color.WHITE, _bold)
	var total: int = terminal.game_state.firmware_tree.nodes.size()
	_txt(box.position + Vector2(8, 34), "Installed: %d of %d" % [installed_count(), total], 10, Color("303030"))
	_txt(box.position + Vector2(8, 49), "USB on its way: %d" % pending_count(), 10, Color("303030"))
	_txt(box.position + Vector2(8, 64), "Refund value:", 10, Color("303030"))
	_txt(box.position + Vector2(8 + _width("Refund value: ", 10), 64),
			credits_text(terminal.game_state.firmware_refund_total()), 10, PRICE, _bold)
	var button := Rect2(box.position.x + 8, box.position.y + 76, box.size.x - 16, 22)
	_button(button, "Uninstall all...", 11, Color("c04040"), Color.WHITE, ask_uninstall, "uninstall")
	_txt(box.position + Vector2(8, 111), "Full refund, no questions asked", 8, MUTED)
	_canvas.draw_rect(box, Color("8aa0c8"), false, 1.0)
	var ad_top := box.end.y + 12
	_txt(Vector2(SIDE_X, ad_top - 2), "advertisement", 8, Color("a0a0a0"))
	_ad(Rect2(SIDE_X, ad_top, SIDE_W, h - FOOTER_H - 8 - ad_top), "side", SIDE_ADS, 1)


func _draw_footer(h: float) -> void:
	var top := h - FOOTER_H
	_canvas.draw_rect(Rect2(0, top, BASE_WIDTH, FOOTER_H), Color("dde6f4"))
	_canvas.draw_line(Vector2(0, top), Vector2(BASE_WIDTH, top), Color("7090c0"), 1.0)
	_center_txt(BASE_WIDTH * 0.5, top + 14,
			"© 2000-2003 KAGEWARE.net  ·  All firmware digitally signed  ·  Privacy policy  ·  webmaster@kageware.net",
			9, MUTED)

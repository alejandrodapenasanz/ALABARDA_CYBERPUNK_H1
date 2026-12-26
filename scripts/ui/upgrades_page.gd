class_name UpgradesPage
extends RetroWebPage
## D-096 · The UPGRADES option of the laptop desktop as an early-2000s tuning-parts shop, "STREET STEEL
## Performance Parts": black page, flame header, chrome logo, a sidebar to pick the weapon, part cards with a
## STAGE sticker, price and BUY NOW, "under construction" sections and period ads.
## Buying is the same GameState purchase as the terminal row: the part is couriered to the door and mounted
## on the workbench. Parts of a weapon you do not own are shown but cannot be bought (NEEDS THE WEAPON).

const HEADER_H := 66.0
const NAV_H := 20.0
const SIDEBAR_W := 150.0
const MAIN_X := 160.0
const MAIN_W := 630.0
const CARD := Vector2(305.0, 150.0)
const CARD_GAP := 20.0
const BG := Color("000000")
const PANEL := Color("141414")
const BORDER := Color("3a3a3a")
const TEXT := Color("e0e0e0")
const MUTED := Color("8a8a8a")
const HOT := Color("ff7a00")
const NEON := Color("39ff14")
const WARN := Color("ff4040")
const TRANSIT := Color("ffb000")
const LINK := Color("ffcc00")
const BANNER_ADS := ["noodles", "drone", "ringtones"]
const SIDE_ADS := ["chrome", "money", "smileys", "visitor"]
const UNDER_CONSTRUCTION := "This section is UNDER CONSTRUCTION! Come back soon!!"

## Weapon id whose parts are shown.
var weapon := ""


func _ready() -> void:
	name = "UpgradesPage"
	_font = WebFonts.verdana()
	_bold = WebFonts.verdana(true)
	super._ready()


## Fresh visit: the first weapon you own that takes parts (else the first one).
func _reset() -> void:
	var ids: Array[String] = weapons()
	weapon = ids[0] if not ids.is_empty() else ""
	for id in ids:
		if owns(id):
			weapon = id
			break


func weapons() -> Array[String]:
	return terminal.game_state.catalog.upgraded_weapon_ids()


func owns(weapon_id: String) -> bool:
	return terminal.game_state.weapon_state(weapon_id) != ""


func parts(weapon_id: String = weapon) -> Array:
	return terminal.game_state.catalog.upgrades_for(weapon_id)


func select_weapon(weapon_id: String) -> void:
	weapon = weapon_id
	notice = ""
	refresh()


func buy(id: String) -> void:
	if terminal.game_state.upgrade_status(id) != GameState.AVAILABLE:
		return
	notice = terminal.purchase_upgrade(id)
	refresh()


func under_construction() -> void:
	notice = UNDER_CONSTRUCTION
	refresh()


func weapon_name(weapon_id: String) -> String:
	var data := WeaponSlots.data_for(StringName(weapon_id))
	return data.display_name if data != null else weapon_id


# --- Painting ---------------------------------------------------------------------------------------

func _paint_page(h: float) -> void:
	_canvas.draw_rect(Rect2(0, 0, BASE_WIDTH, h), BG)
	_draw_header()
	_draw_nav()
	_draw_sidebar(h)
	_draw_parts(h)
	_draw_footer(h)


func _draw_header() -> void:
	_gradient_v(Rect2(0, 0, BASE_WIDTH, HEADER_H), Color("000000"), Color("3a0000"))
	# Flames licking up from the bottom of the header.
	var base := HEADER_H
	for i in 40:
		var x := i * 20.0
		var tall := 18.0 + 10.0 * sin(_time * 6.0 + i * 1.7) + 8.0 * sin(i * 2.3)
		_canvas.draw_colored_polygon(PackedVector2Array([Vector2(x - 4, base), Vector2(x + 10, base - tall),
				Vector2(x + 24, base)]), Color("c02000"))
		_canvas.draw_colored_polygon(PackedVector2Array([Vector2(x + 2, base), Vector2(x + 10, base - tall * 0.6),
				Vector2(x + 18, base)]), Color("ffa000"))
	var logo := WebFonts.impact()
	_txt(Vector2(17, 41), "STREET STEEL", 36, Color("000000"), logo)
	_txt(Vector2(14, 38), "STREET STEEL", 36, Color("d8d8e0"), logo)
	_txt(Vector2(14, 38), "STREET STEEL", 36, Color(1, 1, 1, 0.25 + 0.2 * sin(_time * 2.0)), logo)  # chrome glint
	_txt(Vector2(16, 54), "Performance parts for serious hardware", 10, Color("ffcc66"), _bold)
	_ad(Rect2(330, 8, 250, 48), "banner", BANNER_ADS)
	var cash := Rect2(592, 8, 198, 44)
	_canvas.draw_rect(cash, Color("000000"))
	_canvas.draw_rect(cash, NEON, false, 1.0)
	_txt(cash.position + Vector2(8, 14), "YOUR CASH", 9, NEON, _bold)
	_txt(cash.position + Vector2(8, 36), credits_text(terminal.game_state.credits()), 18, NEON, WebFonts.courier(true))


func _draw_nav() -> void:
	var bar := Rect2(0, HEADER_H, BASE_WIDTH, NAV_H)
	_gradient_v(bar, Color("707070"), Color("1a1a1a"), 6)
	var x := 14.0
	var entries := [["Home", select_weapon.bind(weapon), "nav_home"], ["Parts", select_weapon.bind(weapon), "nav_parts"],
			["Dyno", under_construction, "nav_dyno"], ["Forum", under_construction, "nav_forum"],
			["Guestbook", under_construction, "nav_guestbook"]]
	for entry in entries:
		x += _link(Vector2(x, HEADER_H + 14), entry[0], 11, entry[1], Color.WHITE, entry[2], _bold) + 8.0
		_txt(Vector2(x, HEADER_H + 14), "|", 11, Color("a0a0a0"))
		x += 12.0
	var shipping := "FREE SHIPPING ON ALL PARTS!!!"
	if int(_time * 2.0) % 2 == 0:
		_txt(Vector2(BASE_WIDTH - 12 - _width(shipping, 10, _bold), HEADER_H + 14), shipping, 10, Color("ffff00"), _bold)


func _draw_sidebar(h: float) -> void:
	var top := HEADER_H + NAV_H + 8
	_gradient_h(Rect2(6, top, SIDEBAR_W - 12, 18), Color("800000"), Color("ff4000"))
	_txt(Vector2(12, top + 13), "PICK YOUR WEAPON", 10, Color.WHITE, _bold)
	var y := top + 34
	# One size for every name (the largest at which they all fit, not below 10); a name still too long
	# at 10 shrinks alone.
	var font_size := 11
	for id in weapons():
		while font_size > 10 and _width(weapon_name(id), font_size, _bold) > SIDEBAR_W - 34.0:
			font_size -= 1
	for id in weapons():
		var owned := owns(id)
		var active := id == weapon
		if active:
			_canvas.draw_rect(Rect2(6, y - 12, SIDEBAR_W - 12, 16), Color("401000"))
		_txt(Vector2(10, y), "»", 11, HOT)
		var color := (Color.WHITE if active else LINK) if owned else Color("707070")
		var name_size := font_size
		while name_size > 7 and _width(weapon_name(id), name_size, _bold) > SIDEBAR_W - 34.0:
			name_size -= 1
		_link(Vector2(22, y), weapon_name(id), name_size, select_weapon.bind(id), color, "weapon_%s" % id, _bold)
		y += 18.0
	_txt(Vector2(10, y + 4), "grey = not in your arsenal", 8, MUTED)
	var ad_top := y + 22
	_txt(Vector2(6, ad_top - 2), "advertisement", 8, Color("606060"))
	_ad(Rect2(6, ad_top, SIDEBAR_W - 12, h - FOOTER_H - 8 - ad_top), "side", SIDE_ADS, 2)


func _draw_parts(h: float) -> void:
	var top := HEADER_H + NAV_H + 30
	if weapon == "":
		_txt(Vector2(MAIN_X, top), "No parts in stock.", 14, TEXT, _bold)
		return
	_txt(Vector2(MAIN_X, top), weapon_name(weapon), 24, Color.WHITE, WebFonts.impact())
	var list := parts()
	var count := "%d part%s in stock" % [list.size(), "" if list.size() == 1 else "s"]
	_txt(Vector2(MAIN_X + MAIN_W - _width(count, 10), top), count, 10, MUTED)
	var owned := owns(weapon)
	var line := "In your arsenal: bolt these on!" if owned else "You need this weapon first: get it at KAGE ARMS."
	_txt(Vector2(MAIN_X, top + 18), line, 10, NEON if owned else WARN, _bold)
	var card_top := top + 30
	for i in list.size():
		var cell := Vector2(i % 2, floori(i / 2.0))
		_draw_card(list[i], i + 1, Rect2(Vector2(MAIN_X, card_top) + cell * (CARD + Vector2(CARD_GAP, 12)), CARD))
	var rows := ceili(list.size() / 2.0)
	var y := card_top + rows * (CARD.y + 12)
	y = _draw_notice(Vector2(MAIN_X, y), MAIN_W)
	if y + 12 < h - FOOTER_H - 4:
		_fit_txt(Vector2(MAIN_X, y + 10),
				"Parts arrive at your safehouse door. Mount them on the WORKBENCH (3 steps). Stats apply from your next attempt.",
				MAIN_W, 9, MUTED)


func _draw_card(item, stage: int, card: Rect2) -> void:
	_canvas.draw_rect(card, PANEL)
	_gradient_h(Rect2(card.position, Vector2(card.size.x, 4)), Color("ff2000"), Color("ffa000"))
	_canvas.draw_rect(card, BORDER, false, 1.0)
	var sticker := Rect2(card.end.x - 70, card.position.y + 12, 60, 18)
	_canvas.draw_rect(sticker, Color("ffd000"))
	_canvas.draw_rect(sticker, Color.BLACK, false, 1.0)
	_center_txt(sticker.get_center().x, sticker.position.y + 13, "STAGE %d" % stage, 10, Color.BLACK, _bold)
	_fit_txt(card.position + Vector2(10, 28), item.display_name, card.size.x - 90, 15, HOT, WebFonts.arial_black())
	_fit_txt(card.position + Vector2(10, 50), item.description, card.size.x - 20, 12, TEXT)
	_txt(card.position + Vector2(10, 66), "Fits: %s" % weapon_name(item.weapon_id), 9, MUTED)
	_txt(card.position + Vector2(10, 104), credits_text(item.cost), 26, NEON, WebFonts.impact())
	var status: String = terminal.game_state.upgrade_status(item.id)
	var button := Rect2(card.end.x - 130, card.end.y - 36, 120, 26)
	if status == GameState.AVAILABLE:
		_button(button, "BUY NOW!", 12, Color("d01010"), Color.WHITE, buy.bind(item.id), "buy_%s" % item.id)
		if int(_time * 2.0) % 2 == 0:
			_txt(card.position + Vector2(10, 128), "IN STOCK - ships today!", 9, NEON, _bold)
	else:
		var color := WARN if status == GameState.LOCKED else (NEON if status == SaveData.INSTALLED else TRANSIT)
		var label := "LOCKED" if status == GameState.LOCKED else ("INSTALLED" if status == SaveData.INSTALLED else "ON ITS WAY")
		_button(button, label, 10, Color("3a3a3a"), Color("909090"), Callable(), "")
		_fit_txt(card.position + Vector2(10, 128), terminal.upgrade_status_text(item.id), card.size.x - 150, 9, color, _bold)


func _draw_footer(h: float) -> void:
	var top := h - FOOTER_H
	_canvas.draw_rect(Rect2(0, top, BASE_WIDTH, FOOTER_H), Color("0a0a0a"))
	_canvas.draw_line(Vector2(0, top), Vector2(BASE_WIDTH, top), Color("3a0000"), 1.0)
	_center_txt(BASE_WIDTH * 0.5, top + 14,
			"© 2001-2003 STREET STEEL  ·  Sign our guestbook!  ·  Webring: << prev | random | next >>  ·  No refunds on installed parts",
			9, Color("6a6a6a"))

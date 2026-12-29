class_name ContractBoardPage
extends Control
## D-094 · The CONTRACTS option of the laptop desktop as an early-2000s dark-web market, "The Black Ledger",
## shown by the ShopTerminal in place of its text panel (ShopTerminal.has_web_page). Same craft as the
## weapons shop (D-093), dark: tiled black background, plain browser fonts, grey-bordered tables with
## maroon header rows, underlined links, a red phishing-warning marquee, a .onion address in the bar.
## - Home: listings table of the Yakuza contract, one row per difficulty (EASY, NORMAL, HARD) with a risk
##   bar, escrow pay, max payout and an "Order »" button; vendor box, buyer feedback, order history.
## - Click a listing title: listing page with the job description (floors intel, ContractRun), terms table
##   (ContractConfig/DifficultyProfile), bonus objectives, loadout check and "Order now »".
## - Order asks to confirm in a grey "Message from webpage" dialog; OK makes the same request as the
##   terminal row (contract_requested: the game starts the contract and closes the PC, or explains the
##   refusal, shown on the page). Cancel goes back.
## Mouse driven; ESC/TAB close the window (ShopTerminal). `terminal` is typed loosely on purpose: a
## ShopTerminal type hint here would close a script cycle.

const BASE_WIDTH := 800.0
const HEADER_H := 62.0
const NAV_H := 18.0
const MARQUEE_H := 16.0
const SIDEBAR_W := 150.0
const MAIN_X := 160.0
const MAIN_W := 630.0
const FOOTER_H := 20.0
const CONFIG_PATH := "res://resources/progress/contract_yakuza.tres"
const ADDRESS := "http://blkledg3rx7q2vd4.onion/board"
const USER := "anon_4417"
const BG := Color("000000")
const TILE := Color("0c0c0c")
const PANEL := Color("101010")
const ROW_ALT := Color("161616")
const BORDER := Color("4a4a4a")
const HEAD_DARK := Color("2a0000")
const HEAD_LIGHT := Color("6a0000")
const TEXT := Color("c8c8c8")
const MUTED := Color("787878")
const LINK := Color("7aa7ff")
const VISITED := Color("b48cff")
const MONEY := Color("66ff66")
const WARN := Color("ff3b3b")
const HOT := Color("ffff55")
const RISK := {"easy": 2, "normal": 3, "hard": 5}
const RISK_COLORS := {"easy": Color("40c040"), "normal": Color("e0a000"), "hard": Color("e02020")}
const LISTING_TITLES := {
	"easy": "Kagemori tower job (light security)",
	"normal": "Kagemori tower job (standard)",
	"hard": "Kagemori tower job (full alert)",
}
## D-107 · one line per level of the contract (each level is a checkpoint of three or four floors).
const LEVEL_INTEL := {
	1: "Bathhouse. Steam, a dojo and five ninjas.",
	2: "Casino. Keep your gun away on the floor.",
	3: "Red Lotus club. Her cameras never sleep.",
	4: "Central Hospital. Steel under the skin.",
	5: "The tower. The boss. That is the job.",
}
const FEEDBACK: Array[Array] = [
	["ronin_x", "+1", "paid in full, escrow released same nite. A+++ would do again"],
	["gh0st_99", "+1", "vendor legit. dont get spotted in the bathhouse lol"],
	["n3on_kat", "-1", "3rd floor was HOT. bring something louder than a knife"],
]
const MARQUEE := "!!! ALWAYS CHECK THE .ONION ADDRESS - PHISHING MIRRORS EVERYWHERE !!!     *** ESCROW ONLY - NEVER PAY UPFRONT ***     NEW LISTING FROM KAGEMORI-GUMI     *** NO NAMES. NO FACES. NO REFUNDS. ***     "
const BANNER_ADS := ["virus", "money", "chrome"]
const SIDE_ADS := ["visitor", "drone", "noodles"]
const OFFLINE := "This section is offline (mirror down). Try again later."

## A ShopTerminal (game_state, request_contract).
var terminal: Control
## Difficulty of the listing page; "" = home (listings table).
var listing := ""
## Difficulty waiting for OK in the dialog ("" = no dialog).
var pending := ""
## Answer of the last request (or an offline section), shown in a box on the page.
var notice := ""
var config: ContractConfig
## D-096 · Period banner ads; a click opens their pop-up (modal while open).
var ads := RetroAds.new()
var _rect := Rect2()
var _canvas: Control
## Clickable areas of the last paint: [{rect: Rect2 (page units), action: Callable, key: String}].
var _hits: Array[Dictionary] = []
## Listings already opened this visit (purple links).
var _visited: Dictionary = {}
var _time := 0.0
var _font: Font
var _bold: Font
## D-095 · Unstyled-HTML heading (Times New Roman) and counters/keys (Courier New).
var _title: Font
var _mono: Font


func _ready() -> void:
	name = "ContractBoardPage"
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	config = load(CONFIG_PATH) as ContractConfig
	# D-095 · period fonts of a 2000s dark-web board: Tahoma body like the phpBB-style forums, the
	# heading in plain Times New Roman (unstyled HTML) and Courier New for counters and PGP keys
	_font = WebFonts.tahoma()
	_bold = WebFonts.tahoma(true)
	_title = WebFonts.times(true)
	_mono = WebFonts.courier(true)
	_canvas = Control.new()
	_canvas.name = "Page"
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.clip_contents = true
	_canvas.draw.connect(_paint)
	add_child(_canvas)


func fit_to(rect: Rect2) -> void:
	_rect = rect
	if _canvas != null:
		_canvas.position = rect.position
		_canvas.size = rect.size
		_canvas.queue_redraw()


func page_rect() -> Rect2:
	return _rect


## Fresh visit: listings, no dialog, no notice.
func open_page() -> void:
	listing = ""
	pending = ""
	notice = ""
	ads.close()
	_visited.clear()
	refresh()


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
		_canvas.queue_redraw()  # marquee, blinking HOT


# --- State ---------------------------------------------------------------------------------------

func go_home() -> void:
	listing = ""
	notice = ""
	refresh()


func open_listing(difficulty: String) -> void:
	listing = difficulty
	_visited[difficulty] = true
	notice = ""
	refresh()


func offline() -> void:
	notice = OFFLINE
	refresh()


func ask_accept(difficulty: String) -> void:
	pending = difficulty
	notice = ""
	refresh()


func abort() -> void:
	pending = ""
	refresh()


## OK: the terminal asks the game to start the contract. If it is refused the page stays open and
## shows why; if it starts, the game closes the PC session.
func confirm() -> void:
	if pending == "":
		return
	var difficulty := pending
	pending = ""
	notice = terminal.request_contract(difficulty)
	refresh()


func loadout_names() -> Array[String]:
	var names: Array[String] = []
	for id in terminal.game_state.saved_loadout():
		names.append("empty" if id == &"" else WeaponSlots.data_for(id).display_name)
	return names


func can_deploy() -> bool:
	return terminal.game_state.contract_start_blocker() == ""


func current_difficulty() -> String:
	return String(terminal.game_state.data.difficulty)


static func scale_text(value: float) -> String:
	return "×%s" % String.num(value, 2).trim_suffix("0").trim_suffix(".") if not is_equal_approx(value, 1.0) else "×1"


static func credits_text(value: int) -> String:
	var digits := str(value)
	var grouped := ""
	for i in digits.length():
		if i > 0 and (digits.length() - i) % 3 == 0:
			grouped += ","
		grouped += digits[i]
	return "%s cr" % grouped


## Left click at a viewport position: with the dialog open only its buttons answer.
func handle_click(pos: Vector2) -> bool:
	var local := (pos - _rect.position) / page_scale()
	for index in range(_hits.size() - 1, -1, -1):
		if _hits[index].rect.has_point(local):
			_hits[index].action.call()
			return true
	return false


func hit_center(key: String) -> Vector2:
	for hit in _hits:
		if hit.key == key:
			return _rect.position + hit.rect.get_center() * page_scale()
	return Vector2(-1, -1)


func has_hit(key: String) -> bool:
	for hit in _hits:
		if hit.key == key:
			return true
	return false


# --- Drawing (page units, BASE_WIDTH wide) ---------------------------------------------------------

func _paint() -> void:
	_hits.clear()
	if terminal == null or config == null:
		return
	var s := page_scale()
	var h := logical_height()
	_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2(s, s))
	_draw_background(h)
	_draw_header()
	_draw_nav()
	_draw_marquee()
	_draw_sidebar()
	if listing != "":
		_draw_listing(listing)
	else:
		_draw_home()
	_draw_footer(h)
	if pending != "":
		_hits.clear()  # modal: only the dialog answers
		_draw_dialog(h)
	elif ads.is_open():
		_hits.clear()
		ads.draw_popup(_canvas, BASE_WIDTH, h, _hit)
	_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Black page with a dark 8 px checker tile, like a background GIF.
func _draw_background(h: float) -> void:
	_canvas.draw_rect(Rect2(0, 0, BASE_WIDTH, h), BG)
	var y := 0.0
	var row := 0
	while y < h:
		var x := 8.0 if row % 2 == 1 else 0.0
		while x < BASE_WIDTH:
			_canvas.draw_rect(Rect2(x, y, 8, 8), TILE)
			x += 16.0
		y += 8.0
		row += 1


func _draw_header() -> void:
	_canvas.draw_string(_title, Vector2(16, 36), "The Black Ledger", HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color("700000"))
	_canvas.draw_string(_title, Vector2(14, 34), "The Black Ledger", HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color("eeeeee"))
	_txt(Vector2(16, 52), "anonymous contract exchange  -  escrow since 2001", 11, MUTED)
	_ad(Rect2(330, 8, 244, 46), "banner", BANNER_ADS)
	var box := Rect2(586, 8, 202, 48)
	_table_box(box, "Welcome back")
	_txt(box.position + Vector2(6, 30), "logged in as", 10, MUTED)
	_txt(box.position + Vector2(84, 30), USER, 10, TEXT, _bold)
	_txt(box.position + Vector2(6, 43), "balance", 10, MUTED)
	_txt(box.position + Vector2(84, 43), credits_text(terminal.game_state.credits()), 11, MONEY, _bold)


func _draw_nav() -> void:
	var bar := Rect2(0, HEADER_H, BASE_WIDTH, NAV_H)
	_canvas.draw_rect(bar, Color("1c1c1c"))
	_canvas.draw_line(bar.position, Vector2(bar.end.x, bar.position.y), Color("3a3a3a"), 1.0)
	_canvas.draw_line(Vector2(0, bar.end.y), bar.end, Color("050505"), 1.0)
	var x := 14.0
	var entries := [["Home", go_home, "nav_home"], ["Listings", go_home, "nav_listings"], ["Escrow", offline, "nav_escrow"],
			["Forum", offline, "nav_forum"], ["FAQ", offline, "nav_faq"], ["PGP key", offline, "nav_pgp"]]
	for entry in entries:
		x += _link(Vector2(x, HEADER_H + 13), entry[0], 11, entry[1], LINK, entry[2]) + 8.0
		_txt(Vector2(x, HEADER_H + 13), "|", 11, Color("444444"))
		x += 12.0
	var online := "users online: %d" % (17 + int(_time / 9.0) % 6)
	_txt(Vector2(BASE_WIDTH - 12 - _width(online, 10), HEADER_H + 13), online, 10, MUTED)


func _draw_marquee() -> void:
	var top := HEADER_H + NAV_H
	_canvas.draw_rect(Rect2(0, top, BASE_WIDTH, MARQUEE_H), Color("180000"))
	var width := _width(MARQUEE, 10)
	var x := BASE_WIDTH - fmod(_time * 55.0, width + BASE_WIDTH)
	_txt(Vector2(x, top + 12), MARQUEE, 10, WARN, _bold)


func _draw_sidebar() -> void:
	var y := HEADER_H + NAV_H + MARQUEE_H + 10
	var cats := Rect2(6, y, SIDEBAR_W - 10, 92)
	_table_box(cats, "Categories")
	var rows := [["Wetwork", 1], ["Retrieval", 0], ["Sabotage", 0], ["Data", 0]]
	for i in rows.size():
		var at := Vector2(cats.position.x + 8, cats.position.y + 34 + i * 15)
		if rows[i][1] > 0:
			var width := _link(at, rows[i][0], 11, go_home, LINK, "category_wetwork")
			_txt(at + Vector2(width + 4, 0), "(%d)" % rows[i][1], 11, TEXT)
		else:
			_txt(at, "%s (0)" % rows[i][0], 11, Color("505050"))
	y = cats.end.y + 8
	var vendor := Rect2(6, y, SIDEBAR_W - 10, 86)
	_table_box(vendor, "Vendor")
	var vx := vendor.position.x + 8
	_txt(Vector2(vx, vendor.position.y + 33), "kagemori-gumi", 11, TEXT, _bold)
	_txt(Vector2(vx, vendor.position.y + 47), "*****", 12, HOT, _bold)
	_txt(Vector2(vx + 38, vendor.position.y + 47), "(312 deals)", 10, MUTED)
	_txt(Vector2(vx, vendor.position.y + 60), "99.1% positive", 10, MONEY)
	var badge := Rect2(vx, vendor.position.y + 66, 92, 14)
	_canvas.draw_rect(badge, Color("204020"))
	_canvas.draw_rect(badge, Color("40a040"), false, 1.0)
	_txt(badge.position + Vector2(5, 11), "TRUSTED VENDOR", 9, Color("a0ffa0"), _bold)
	y = vendor.end.y + 12
	_txt(Vector2(10, y), "hits since 2001:", 9, MUTED)
	var counter := Rect2(10, y + 4, 84, 18)
	_canvas.draw_rect(counter, Color("000000"))
	_canvas.draw_rect(counter, Color("333333"), false, 1.0)
	_canvas.draw_string(_mono, counter.position + Vector2(4, 15), "%07d" % (66613 + terminal.game_state.contracts_completed()),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 15, WARN)
	_txt(Vector2(10, y + 38), "JavaScript OFF advised", 9, Color("5a5a5a"))
	_txt(Vector2(10, y + 50), "Best viewed in 800x600", 9, Color("5a5a5a"))
	var ad_top := y + 64
	_txt(Vector2(6, ad_top - 2), "sponsored", 8, Color("4a4a4a"))
	_ad(Rect2(6, ad_top, SIDEBAR_W - 10, logical_height() - FOOTER_H - 8 - ad_top), "side", SIDE_ADS, 1)


func _draw_home() -> void:
	var top := HEADER_H + NAV_H + MARQUEE_H + 18
	var x := MAIN_X
	x += _link(Vector2(x, top), "Home", 10, go_home, LINK, "crumb_home")
	_txt(Vector2(x, top), "  »  Wetwork", 10, MUTED)
	_txt(Vector2(MAIN_X, top + 22), "Wetwork listings", 16, Color("eeeeee"), _bold)
	_txt(Vector2(MAIN_X + MAIN_W - 150, top + 22), "3 listings, 1 vendor", 10, MUTED)
	# Listings table.
	var table_top := top + 30
	var cols := [0.0, 300.0, 382.0, 470.0, 548.0]
	var heads := ["Listing", "Risk", "Escrow pays", "Max", ""]
	var header := Rect2(MAIN_X, table_top, MAIN_W, 18)
	_head_row(header)
	for i in heads.size():
		_txt(Vector2(MAIN_X + cols[i] + 6, table_top + 13), heads[i], 10, Color.WHITE, _bold)
	var row_h := 34.0
	var current := current_difficulty()
	for i in SaveData.DIFFICULTIES.size():
		var difficulty: String = SaveData.DIFFICULTIES[i]
		var row := Rect2(MAIN_X, table_top + 18 + i * row_h, MAIN_W, row_h)
		_canvas.draw_rect(row, PANEL if i % 2 == 0 else ROW_ALT)
		var title := _listing_title(difficulty)
		var color := VISITED if _visited.has(difficulty) else LINK
		var width := _link(row.position + Vector2(6, 15), title, 11, open_listing.bind(difficulty), color,
				"listing_%s" % difficulty, _bold)
		if difficulty == "hard" and int(_time * 2.0) % 2 == 0:
			_hot_badge(row.position + Vector2(10 + width, 5))
		var sub := "kagemori-gumi - 5 levels - bonus %s" % scale_text(float(config.bonus_scale.get(difficulty, 1.0)))
		_txt(row.position + Vector2(6, 28), sub, 9, MUTED)
		if difficulty == current:
			_txt(row.position + Vector2(cols[1] - 70, 28), "« your level", 9, HOT)
		_risk_bar(difficulty, row.position + Vector2(cols[1] + 6, 12))
		_txt(row.position + Vector2(cols[2] + 6, 21), credits_text(config.base_for(difficulty)), 11, MONEY, _bold)
		_txt(row.position + Vector2(cols[3] + 6, 21), credits_text(config.max_payout(difficulty)), 11, TEXT)
		var button := Rect2(row.position.x + cols[4] + 6, row.position.y + 8, 70, 18)
		_bevel(button, Color("3a3a3a"))
		_txt(button.position + Vector2(13, 13), "Order »", 10, Color.WHITE, _bold)
		_hit(button, ask_accept.bind(difficulty), "accept_%s" % difficulty)
	var table := Rect2(MAIN_X, table_top, MAIN_W, 18 + SaveData.DIFFICULTIES.size() * row_h)
	_canvas.draw_rect(table, BORDER, false, 1.0)
	for c in range(1, cols.size()):
		_canvas.draw_line(Vector2(MAIN_X + cols[c], table_top), Vector2(MAIN_X + cols[c], table.end.y), Color("2a2a2a"), 1.0)
	var y := table.end.y + 10
	y = _draw_notice(y)
	_draw_kit(Vector2(MAIN_X, y + 12))
	# Feedback.
	var fb := Rect2(MAIN_X, y + 24, MAIN_W, 18 + FEEDBACK.size() * 16)
	_head_row(Rect2(fb.position, Vector2(fb.size.x, 18)))
	_txt(fb.position + Vector2(6, 13), "Latest feedback for kagemori-gumi", 10, Color.WHITE, _bold)
	for i in FEEDBACK.size():
		var line: Array = FEEDBACK[i]
		var at := fb.position + Vector2(0, 18 + i * 16)
		_canvas.draw_rect(Rect2(at, Vector2(fb.size.x, 16)), PANEL if i % 2 == 0 else ROW_ALT)
		_txt(at + Vector2(6, 12), line[1], 10, MONEY if line[1] == "+1" else WARN, _bold)
		_txt(at + Vector2(26, 12), line[0], 10, LINK)
		_txt(at + Vector2(96, 12), line[2], 10, TEXT)
	_canvas.draw_rect(fb, BORDER, false, 1.0)
	_draw_history(Vector2(MAIN_X, fb.end.y + 16))


func _draw_listing(difficulty: String) -> void:
	var profile := DifficultyProfile.load_profile(difficulty)
	var top := HEADER_H + NAV_H + MARQUEE_H + 18
	var x := MAIN_X
	x += _link(Vector2(x, top), "Home", 10, go_home, LINK, "crumb_home")
	_txt(Vector2(x, top), "  »  ", 10, MUTED)
	x += _width("  »  ", 10)
	x += _link(Vector2(x, top), "Wetwork", 10, go_home, LINK, "crumb_category")
	_txt(Vector2(x, top), "  »  listing #YK-%04d" % (451 + SaveData.DIFFICULTIES.find(difficulty)), 10, MUTED)
	_txt(Vector2(MAIN_X, top + 22), _listing_title(difficulty), 16, Color("eeeeee"), _bold)
	if difficulty == "hard" and int(_time * 2.0) % 2 == 0:
		_hot_badge(Vector2(MAIN_X + _width(_listing_title(difficulty), 16, _bold) + 8, top + 10))
	# Description on the left.
	var left := Rect2(MAIN_X, top + 32, 340, 150)
	_table_box(left, "Job description")
	var lx := left.position.x + 8
	var ly := left.position.y + 34
	_txt(Vector2(lx, ly), "Target: the clan boss, top floor of the tower.", 10, TEXT)
	for level in range(1, ContractRun.LEVEL_COUNT + 1):
		_txt(Vector2(lx, ly + level * 14), "Level %d:" % level, 10, TEXT, _bold)
		_fit_txt(Vector2(lx + 56, ly + level * 14), LEVEL_INTEL.get(level, "?"), left.size.x - 70.0, 10, MUTED)
	var rules_y := ly + (ContractRun.LEVEL_COUNT + 1) * 14 + 6
	_fit_txt(Vector2(lx, rules_y), "Only a finished job pays. Die or walk away and you get nothing.", left.size.x - 16.0, 9, WARN)
	_fit_txt(Vector2(lx, rules_y + 12), "Dying restarts the level. Finished levels are saved.", left.size.x - 16.0, 9, MUTED)
	# Terms on the right.
	var right := Rect2(MAIN_X + 350, top + 32, MAIN_W - 350, 150)
	var terms := [
		["Vendor", "kagemori-gumi"],
		["Escrow pays", credits_text(config.base_for(difficulty))],
		["Max payout", credits_text(config.max_payout(difficulty))],
		["Bonus multiplier", scale_text(float(config.bonus_scale.get(difficulty, 1.0)))],
		["Guards toughness", scale_text(profile.enemy_health_scale)],
		["Guards damage", scale_text(profile.enemy_damage_scale)],
		["Spotting speed", scale_text(1.0 / profile.enemy_detect_time_scale)],
	]
	_head_row(Rect2(right.position, Vector2(right.size.x, 18)))
	_txt(right.position + Vector2(6, 13), "Terms", 10, Color.WHITE, _bold)
	for i in terms.size():
		var row := Rect2(right.position + Vector2(0, 18 + i * 15), Vector2(right.size.x, 15))
		_canvas.draw_rect(row, PANEL if i % 2 == 0 else ROW_ALT)
		_txt(row.position + Vector2(6, 11), terms[i][0], 10, MUTED)
		_txt(row.position + Vector2(118, 11), terms[i][1], 10, MONEY if i in [1, 2] else TEXT, _bold)
	var terms_box := Rect2(right.position, Vector2(right.size.x, 18 + terms.size() * 15))
	_canvas.draw_rect(terms_box, BORDER, false, 1.0)
	var button := Rect2(right.position.x, terms_box.end.y + 8, 130, 22)
	_bevel(button, Color("5a0000"))
	_txt(button.position + Vector2(20, 15), "Order now »", 12, Color.WHITE, _bold)
	_hit(button, ask_accept.bind(difficulty), "accept_%s" % difficulty)
	_risk_bar(difficulty, Vector2(button.end.x + 12, button.position.y + 4))
	# Bonus objectives across the page.
	var y := left.end.y + 12
	var objectives := config.objectives
	var bonus := Rect2(MAIN_X, y, MAIN_W, 18 + objectives.size() * 15)
	_head_row(Rect2(bonus.position, Vector2(bonus.size.x, 18)))
	_txt(bonus.position + Vector2(6, 13), "Bonus objectives (paid on top, %s on this listing)"
			% scale_text(float(config.bonus_scale.get(difficulty, 1.0))), 10, Color.WHITE, _bold)
	for i in objectives.size():
		var objective = objectives[i]
		var row := Rect2(bonus.position + Vector2(0, 18 + i * 15), Vector2(bonus.size.x, 15))
		_canvas.draw_rect(row, PANEL if i % 2 == 0 else ROW_ALT)
		_txt(row.position + Vector2(6, 11), "+%d" % int(objective.bonus), 10, MONEY, _bold)
		_fit_txt(row.position + Vector2(44, 11), String(objective.display_name), 140.0, 10, TEXT, _bold)
		_fit_txt(row.position + Vector2(190, 11), String(objective.description), MAIN_W - 196.0, 9, MUTED)
	_canvas.draw_rect(bonus, BORDER, false, 1.0)
	y = _draw_notice(bonus.end.y + 8)
	_draw_kit(Vector2(MAIN_X, y + 12))
	_link(Vector2(MAIN_X, y + 32), "« back to listings", 11, go_home, LINK, "back")


## Yellow box with the last answer (refusal, acceptance, offline section). Returns the y below it.
func _draw_notice(y: float) -> float:
	if notice == "":
		return y
	var box := Rect2(MAIN_X, y, MAIN_W, 20)
	var refused := notice.contains("REJECTED") or notice == OFFLINE
	_canvas.draw_rect(box, Color("2a0000") if refused else Color("002a00"))
	_canvas.draw_rect(box, WARN if refused else MONEY, false, 1.0)
	_txt(box.position + Vector2(8, 14), notice, 10, WARN if refused else MONEY, _bold)
	return box.end.y + 4


## One line: the saved loadout and whether the vendor will take the order.
func _draw_kit(pos: Vector2) -> void:
	var names := loadout_names()
	var deployable := can_deploy()
	_txt(pos, "Your kit:", 10, MUTED)
	_txt(pos + Vector2(60, 0), ", ".join(names), 10, TEXT)
	var status := "ready to go" if deployable else "no weapons - visit the arsenal first"
	_txt(pos + Vector2(MAIN_W - _width(status, 10, _bold), 0), status, 10, MONEY if deployable else WARN, _bold)


func _draw_history(pos: Vector2) -> void:
	var done: int = terminal.game_state.contracts_completed()
	var last: Dictionary = terminal.game_state.last_contract()
	_txt(pos, "Your order history:", 10, MUTED)
	if last.is_empty():
		_txt(pos + Vector2(120, 0), "no completed orders yet.", 10, TEXT)
		return
	var seconds := int(last.get("seconds", 0))
	_txt(pos + Vector2(120, 0), "%d completed. Last: %s, %s paid, %02d:%02d, %d kills." % [done,
			DifficultyProfile.load_profile(String(last.get("difficulty", "normal"))).display_name,
			credits_text(int(last.get("total", 0))), seconds / 60, seconds % 60, int(last.get("kills", 0))], 10, TEXT)


func _draw_footer(h: float) -> void:
	var top := h - FOOTER_H
	_canvas.draw_rect(Rect2(0, top, BASE_WIDTH, FOOTER_H), Color("0a0a0a"))
	_canvas.draw_line(Vector2(0, top), Vector2(BASE_WIDTH, top), Color("2a2a2a"), 1.0)
	var text := "© 2001-2004 The Black Ledger  -  Powered by LedgerBoard 2.0.4  -  PGP 7F3A 91C2 0D4E B6A8  -  we keep no logs"
	_txt(Vector2((BASE_WIDTH - _width(text, 9)) * 0.5, top + 14), text, 9, Color("4a4a4a"))


## Grey Windows-style "Message from webpage" box with OK / Cancel.
func _draw_dialog(h: float) -> void:
	var box := Rect2((BASE_WIDTH - 360) * 0.5, h * 0.5 - 70, 360, 128)
	_canvas.draw_rect(Rect2(box.position + Vector2(4, 4), box.size), Color(0, 0, 0, 0.6))
	_bevel(box, Color("c0c0c0"))
	var title := Rect2(box.position + Vector2(3, 3), Vector2(box.size.x - 6, 18))
	var bands := 24
	for i in bands:
		_canvas.draw_rect(Rect2(title.position.x + title.size.x * i / bands, title.position.y, title.size.x / bands + 1.0,
				title.size.y), Color("000080").lerp(Color("1084d0"), float(i) / bands))
	_txt(title.position + Vector2(6, 13), "Message from webpage", 10, Color.WHITE, _bold)
	var close := Rect2(title.end.x - 17, title.position.y + 2, 14, 13)
	_bevel(close, Color("c0c0c0"))
	_txt(close.position + Vector2(4, 11), "x", 10, Color.BLACK, _bold)
	_hit(close, abort, "dialog_close")
	# Warning icon.
	var icon := box.position + Vector2(26, 52)
	_canvas.draw_colored_polygon(PackedVector2Array([icon + Vector2(0, -16), icon + Vector2(15, 12), icon + Vector2(-15, 12)]),
			Color("ffd800"))
	_canvas.draw_polyline(PackedVector2Array([icon + Vector2(0, -16), icon + Vector2(15, 12), icon + Vector2(-15, 12),
			icon + Vector2(0, -16)]), Color.BLACK, 1.0)
	_txt(icon + Vector2(-2, 9), "!", 14, Color.BLACK, _bold)
	var tx := box.position.x + 56
	var profile := DifficultyProfile.load_profile(pending)
	_txt(Vector2(tx, box.position.y + 44), "Order: %s (%s)" % [config.display_name, profile.display_name], 10, Color.BLACK, _bold)
	_txt(Vector2(tx, box.position.y + 60), "Escrow holds the payment until the job is done.", 10, Color.BLACK)
	_txt(Vector2(tx, box.position.y + 74), "You start on level %d. No refunds. Continue?" % int(terminal.game_state.contract_progress().get("level", 1)), 10, Color.BLACK)
	var ok := Rect2(box.get_center().x - 84, box.end.y - 32, 76, 22)
	_bevel(ok, Color("c0c0c0"))
	_canvas.draw_rect(ok.grow(-3.0), Color.BLACK, false, 1.0)  # default button focus
	_txt(ok.position + Vector2(29, 15), "OK", 11, Color.BLACK)
	_hit(ok, confirm, "confirm")
	var cancel := Rect2(box.get_center().x + 8, box.end.y - 32, 76, 22)
	_bevel(cancel, Color("c0c0c0"))
	_txt(cancel.position + Vector2(17, 15), "Cancel", 11, Color.BLACK)
	_hit(cancel, abort, "abort")


# --- Primitives ----------------------------------------------------------------------------------

## D-096 · One ad slot: the ad of `pool` for the current time; a click opens its pop-up.
func _ad(rect: Rect2, slot: String, pool: Array, offset: int = 0) -> void:
	if rect.size.x < 60.0 or rect.size.y < 30.0:
		return
	var id := RetroAds.rotating(pool, _time, offset)
	ads.draw_ad(_canvas, rect, id, _time)
	_hit(rect, ads.open.bind(id), "ad_%s" % slot)


func _listing_title(difficulty: String) -> String:
	return String(LISTING_TITLES.get(difficulty, "Kagemori tower job"))


func _risk_bar(difficulty: String, pos: Vector2) -> void:
	var level: int = RISK.get(difficulty, 3)
	var color: Color = RISK_COLORS.get(difficulty, TEXT)
	for i in 5:
		var cell := Rect2(pos + Vector2(i * 13, 0), Vector2(11, 10))
		_canvas.draw_rect(cell, color if i < level else Color("262626"))
		_canvas.draw_rect(cell, Color("000000"), false, 1.0)


func _hot_badge(pos: Vector2) -> void:
	var badge := Rect2(pos, Vector2(30, 13))
	_canvas.draw_rect(badge, Color("ff0000"))
	_txt(badge.position + Vector2(4, 10), "HOT!", 9, HOT, _bold)


## Maroon gradient header row, like a <th> with a background image.
func _head_row(rect: Rect2) -> void:
	var bands := 16
	for i in bands:
		_canvas.draw_rect(Rect2(rect.position.x + rect.size.x * i / bands, rect.position.y, rect.size.x / bands + 1.0,
				rect.size.y), HEAD_DARK.lerp(HEAD_LIGHT, float(i) / bands))
	_canvas.draw_line(rect.position, Vector2(rect.end.x, rect.position.y), Color("8a2020"), 1.0)


## Bordered table with a header row titled `title`.
func _table_box(rect: Rect2, title: String) -> void:
	_canvas.draw_rect(rect, PANEL)
	_head_row(Rect2(rect.position, Vector2(rect.size.x, 18)))
	_txt(rect.position + Vector2(6, 13), title, 10, Color.WHITE, _bold)
	_canvas.draw_rect(rect, BORDER, false, 1.0)


func _txt(pos: Vector2, text: String, size: int, color: Color, font: Font = null) -> void:
	_canvas.draw_string(font if font != null else _font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


## Text shrunk (down to 7 px) until it fits `max_width`.
func _fit_txt(pos: Vector2, text: String, max_width: float, size: int, color: Color, font: Font = null) -> void:
	var fitted := size
	while fitted > 7 and _width(text, fitted, font) > max_width:
		fitted -= 1
	_txt(pos, text, fitted, color, font)


func _width(text: String, size: int, font: Font = null) -> float:
	return (font if font != null else _font).get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


## Underlined link; registers its click area. Returns its width.
func _link(pos: Vector2, text: String, size: int, action: Callable, color: Color, key: String, font: Font = null) -> float:
	var width := _width(text, size, font)
	_txt(pos, text, size, color, font)
	_canvas.draw_line(pos + Vector2(0, 2), pos + Vector2(width, 2), color, 1.0)
	_hit(Rect2(pos + Vector2(-2, -size), Vector2(width + 4, size + 6)), action, key)
	return width


func _hit(rect: Rect2, action: Callable, key: String) -> void:
	_hits.append({"rect": rect, "action": action, "key": key})


func _bevel(rect: Rect2, fill: Color) -> void:
	_canvas.draw_rect(rect, fill)
	_canvas.draw_line(rect.position, Vector2(rect.end.x, rect.position.y), fill.lightened(0.5), 1.0)
	_canvas.draw_line(rect.position, Vector2(rect.position.x, rect.end.y), fill.lightened(0.5), 1.0)
	_canvas.draw_line(Vector2(rect.position.x, rect.end.y), rect.end, fill.darkened(0.6), 1.0)
	_canvas.draw_line(Vector2(rect.end.x, rect.position.y), rect.end, fill.darkened(0.6), 1.0)

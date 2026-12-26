class_name RetroAds
extends RefCounted
## D-096 · Early-2000s banner ads for the laptop's web pages (KageNet Navigator). Original, in-world
## parodies of the period's ads (punch-the-target games, "you are the 1,000,000th visitor", fake virus
## warnings, work-from-home money, free ringtones and smileys), no real brands or products.
## - draw_ad() paints one ad in any rectangle: wide rects get a horizontal banner layout (animation,
##   text, button), tall ones a stacked "skyscraper/box" layout. Texts shrink to fit. Animated (blink,
##   rainbow, moving drone, fake scan bar, rising $...) from the page clock.
## - rotating() picks the ad of a slot for the current time (ads rotate every ROTATE_S seconds).
## - A click on an ad opens its pop-up (open); draw_popup() paints the grey modal message box and
##   registers its OK / x through the page's hit callback. Nothing is ever bought or sent.
## Fonts: period web fonts (WebFonts, D-095).

const ROTATE_S := 7.0
const ADS := {
	"drone": {
		"style": "blink", "bg": [Color("ffff00"), Color("ff4040")],
		"lines": [["PUNCH THE DRONE!", "impact", 22, Color("000080")],
				["WIN 500 cr INSTANTLY!!", "arial_black", 12, Color("cc0000")]],
		"cta": "CLICK HERE", "anim": "drone",
		"popup": ["WINNER!!!", "Too slow! The drone got away.", "Try again to win your FREE prize!"],
	},
	"visitor": {
		"style": "rainbow", "bg": [],
		"lines": [["CONGRATULATIONS!!!", "impact", 20, Color.WHITE],
				["You are visitor #1,000,000", "verdana_bold", 11, Color.WHITE],
				["Claim your FREE cyberarm!", "comic_bold", 12, Color("ffff00")]],
		"cta": "CLAIM NOW >>", "anim": "stars",
		"popup": ["Prize Center", "To claim your prize, send 499 cr", "in processing fees. Act now!"],
	},
	"virus": {
		"style": "window", "bg": [Color("c0c0c0")], "title": "ImplantGuard 2003",
		"lines": [["WARNING!", "arial_black", 16, Color("e00000")],
				["Your implant may be INFECTED!", "verdana_bold", 10, Color.BLACK]],
		"cta": "SCAN NOW", "anim": "progress",
		"popup": ["ImplantGuard 2003", "Scan complete: 2,417 threats found!", "Buy the full version to remove them."],
	},
	"money": {
		"style": "gradient", "bg": [Color("004000"), Color("00a000")],
		"lines": [["MAKE 5,000 cr", "impact", 20, Color("ffff00")],
				["A WEEK FROM HOME!!!", "arial_black", 12, Color.WHITE],
				["ask me how", "comic", 11, Color.WHITE]],
		"cta": "FIND OUT >>", "anim": "dollars",
		"popup": ["Opportunity", "Thank you for your interest!", "An agent will call your implant in 48 h."],
	},
	"noodles": {
		"style": "gradient", "bg": [Color("ff7000"), Color("c00000")],
		"lines": [["HOT SYNTH-NOODLES", "impact", 18, Color("ffff00")],
				["IN YOUR AREA", "arial_black", 12, Color.WHITE],
				["2 for 1 - open 24/7", "verdana_bold", 10, Color.WHITE]],
		"cta": "ORDER >>", "anim": "steam",
		"popup": ["Ramen-Ya 24/7", "Sorry, we do not deliver to your district.", "Have a nice day!"],
	},
	"ringtones": {
		"style": "gradient", "bg": [Color("000060"), Color("3030ff")],
		"lines": [["FREE RINGTONES", "impact", 20, Color("00ffff")],
				["for your skull phone!", "comic_bold", 12, Color.WHITE],
				["text CHROME to 6666", "courier_bold", 11, Color("ffff00")]],
		"cta": "GET IT >>", "anim": "notes",
		"popup": ["Subscription", "Subscription confirmed!", "You will be charged 9 cr every week."],
	},
	"smileys": {
		"style": "blink", "bg": [Color("ffffcc"), Color("ffd040")],
		"lines": [["FREE SMILEYS!", "comic_bold", 20, Color("e000a0")],
				["for your KageMail", "verdana_bold", 10, Color("000080")]],
		"cta": "DOWNLOAD", "anim": "smiley",
		"popup": ["SmileyPack Setup", "Installing SmileyPack... 0%", "Error 0x0000DEAD. Please reboot."],
	},
	"chrome": {
		"style": "gradient", "bg": [Color("181818"), Color("5a5a5a")],
		"lines": [["LOSE 10 KG OF MEAT", "impact", 18, Color.WHITE],
				["Go full chrome!", "comic_bold", 12, Color("40ffff")],
				["Surgeons HATE him", "verdana_bold", 10, Color("ff6060")]],
		"cta": "LEARN HOW", "anim": "",
		"popup": ["One weird trick", "This page has been removed.", "(Error 404 - File not found)"],
	},
}

## Ad id whose pop-up is open ("" = none).
var popup := ""


static func ids() -> Array:
	return ADS.keys()


## Ad shown in a slot at time `t`: rotates through `pool`, `offset` staggers slots of the same page.
static func rotating(pool: Array, t: float, offset: int = 0) -> String:
	if pool.is_empty():
		return ""
	return String(pool[(int(t / ROTATE_S) + offset) % pool.size()])


func open(id: String) -> void:
	if ADS.has(id):
		popup = id


func close() -> void:
	popup = ""


func is_open() -> bool:
	return popup != ""


# --- Ads ---------------------------------------------------------------------------------------------

func draw_ad(c: CanvasItem, rect: Rect2, id: String, t: float) -> void:
	var ad: Dictionary = ADS.get(id, ADS["drone"])
	_background(c, rect, ad, t)
	var inner := rect.grow(-4.0)
	if ad.style == "window":
		var bar := Rect2(rect.position + Vector2(2, 2), Vector2(rect.size.x - 4, 12))
		_gradient_h(c, bar, Color("800000"), Color("e04040"))
		_text(c, bar.position + Vector2(3, 10), String(ad.get("title", "")), WebFonts.tahoma(true), 8, Color.WHITE)
		inner = Rect2(inner.position.x, bar.end.y + 2, inner.size.x, inner.end.y - bar.end.y - 2)
	var anim: String = ad.get("anim", "")
	if rect.size.x >= rect.size.y * 2.2:
		_draw_wide(c, inner, ad, anim, t)
	else:
		_draw_tall(c, inner, ad, anim, t)
	c.draw_rect(rect, Color.BLACK, false, 1.0)


## Banner: [animation] [text lines] [button].
func _draw_wide(c: CanvasItem, inner: Rect2, ad: Dictionary, anim: String, t: float) -> void:
	var x := inner.position.x
	if anim != "":
		var side := minf(inner.size.y, inner.size.x * 0.22)
		_anim(c, Rect2(x, inner.position.y, side, inner.size.y), anim, t)
		x += side + 4.0
	var cta_size := clampi(int(inner.size.y * 0.24), 7, 11)
	var cta_w := _width(String(ad.cta), WebFonts.verdana(true), cta_size) + 12.0
	var cta := Rect2(inner.end.x - cta_w, inner.get_center().y - (cta_size + 8) * 0.5, cta_w, cta_size + 8)
	_button(c, cta, String(ad.cta), cta_size, t)
	_lines(c, Rect2(x, inner.position.y, cta.position.x - 4.0 - x, inner.size.y), ad.lines)


## Box / skyscraper: text lines, animation, button at the bottom.
func _draw_tall(c: CanvasItem, inner: Rect2, ad: Dictionary, anim: String, t: float) -> void:
	var cta_size := clampi(int(inner.size.y * 0.1), 7, 11)
	var cta_h := cta_size + 8.0
	var cta_w := minf(inner.size.x, _width(String(ad.cta), WebFonts.verdana(true), cta_size) + 14.0)
	_button(c, Rect2(inner.get_center().x - cta_w * 0.5, inner.end.y - cta_h, cta_w, cta_h), String(ad.cta), cta_size, t)
	var anim_h := 0.0
	if anim != "" and inner.size.y >= 70.0:
		anim_h = clampf(inner.size.y * 0.3, 14.0, 48.0)
		_anim(c, Rect2(inner.position.x, inner.end.y - cta_h - 3.0 - anim_h, inner.size.x, anim_h), anim, t)
	_lines(c, Rect2(inner.position, Vector2(inner.size.x, inner.size.y - cta_h - anim_h - 5.0)), ad.lines)


## Text lines centred in `area`, each shrunk to fit its width, all scaled down to fit its height.
func _lines(c: CanvasItem, area: Rect2, lines: Array) -> void:
	if area.size.x < 10.0 or area.size.y < 6.0:
		return
	var sizes: Array[int] = []
	var total := 0.0
	for line in lines:
		var size := _fit(String(line[0]), _font(String(line[1])), area.size.x, int(line[2]))
		sizes.append(size)
		total += size * 1.1
	if total > area.size.y:
		var k := area.size.y / total
		total = 0.0
		for i in sizes.size():
			sizes[i] = maxi(6, int(sizes[i] * k))
			total += sizes[i] * 1.1
	var gap := maxf(0.0, (area.size.y - total) / (lines.size() + 1))
	var y := area.position.y + gap
	for i in lines.size():
		var font := _font(String(lines[i][1]))
		var text := String(lines[i][0])
		var width := _width(text, font, sizes[i])
		var at := Vector2(area.position.x + (area.size.x - width) * 0.5, y + sizes[i] * 0.95)
		if lines[i][1] == "impact" or lines[i][1] == "arial_black":
			_text(c, at + Vector2(1, 1), text, font, sizes[i], Color(0, 0, 0, 0.75))  # drop shadow
		_text(c, at, text, font, sizes[i], lines[i][3])
		y += sizes[i] * 1.1 + gap


func _button(c: CanvasItem, rect: Rect2, text: String, size: int, t: float) -> void:
	c.draw_rect(rect, Color("c0c0c0"))
	c.draw_line(rect.position, Vector2(rect.end.x, rect.position.y), Color.WHITE, 1.0)
	c.draw_line(rect.position, Vector2(rect.position.x, rect.end.y), Color.WHITE, 1.0)
	c.draw_line(Vector2(rect.position.x, rect.end.y), rect.end, Color("404040"), 1.0)
	c.draw_line(Vector2(rect.end.x, rect.position.y), rect.end, Color("404040"), 1.0)
	var font := WebFonts.verdana(true)
	var width := _width(text, font, size)
	var color := Color("0000cc") if int(t * 3.0) % 2 == 0 else Color("cc0000")
	_text(c, Vector2(rect.get_center().x - width * 0.5, rect.get_center().y + size * 0.38), text, font, size, color)


func _background(c: CanvasItem, rect: Rect2, ad: Dictionary, t: float) -> void:
	var colors: Array = ad.bg
	match String(ad.style):
		"blink":
			c.draw_rect(rect, colors[int(t * 2.5) % 2])
		"rainbow":
			var bands := 12
			for i in bands:
				var hue := fmod(t * 0.25 + float(i) / bands * 0.5, 1.0)
				c.draw_rect(Rect2(rect.position.x + rect.size.x * i / bands, rect.position.y, rect.size.x / bands + 1.0,
						rect.size.y), Color.from_hsv(hue, 0.85, 0.85))
		"gradient":
			var bands := 10
			for i in bands:
				c.draw_rect(Rect2(rect.position.x, rect.position.y + rect.size.y * i / bands, rect.size.x,
						rect.size.y / bands + 1.0), (colors[0] as Color).lerp(colors[1], float(i) / bands))
		_:
			c.draw_rect(rect, colors[0] if not colors.is_empty() else Color("c0c0c0"))


# --- Animations --------------------------------------------------------------------------------------

func _anim(c: CanvasItem, area: Rect2, kind: String, t: float) -> void:
	var center := area.get_center()
	var unit := minf(area.size.x, area.size.y)
	match kind:
		"drone":
			# The target flies left and right; a red crosshair chases it a bit late.
			var swing := maxf(0.0, area.size.x * 0.5 - unit * 0.35)
			var at := Vector2(center.x + sin(t * 2.4) * swing, center.y + sin(t * 4.1) * unit * 0.12)
			var r := unit * 0.22
			c.draw_rect(Rect2(at - Vector2(r, r * 0.4), Vector2(r * 2.0, r * 0.8)), Color("303030"))
			var blade := r * (0.9 if int(t * 12.0) % 2 == 0 else 0.5)
			for side in [-1.0, 1.0]:
				c.draw_line(at + Vector2(side * r - blade, -r * 0.7), at + Vector2(side * r + blade, -r * 0.7), Color.BLACK, 1.5)
				c.draw_line(at + Vector2(side * r, -r * 0.4), at + Vector2(side * r, -r * 0.7), Color.BLACK, 1.0)
			c.draw_circle(at, r * 0.18, Color("ff0000") if int(t * 4.0) % 2 == 0 else Color("400000"))
			var aim := Vector2(center.x + sin((t - 0.35) * 2.4) * swing, center.y)
			c.draw_arc(aim, r * 1.1, 0.0, TAU, 20, Color("e00000"), 1.5)
			c.draw_line(aim - Vector2(r * 1.5, 0), aim + Vector2(r * 1.5, 0), Color("e00000"), 1.0)
			c.draw_line(aim - Vector2(0, r * 1.5), aim + Vector2(0, r * 1.5), Color("e00000"), 1.0)
		"stars":
			for i in 7:
				var phase := fmod(t * 1.7 + i * 0.37, 1.0)
				var p := area.position + Vector2(area.size.x * fmod(i * 0.61 + 0.1, 1.0), area.size.y * fmod(i * 0.43 + 0.2, 1.0))
				var s := unit * 0.16 * (1.0 - absf(phase - 0.5) * 2.0)
				c.draw_line(p - Vector2(s, 0), p + Vector2(s, 0), Color("ffffa0"), 1.5)
				c.draw_line(p - Vector2(0, s), p + Vector2(0, s), Color("ffffa0"), 1.5)
		"progress":
			var bar := Rect2(area.position.x + 2, center.y - 5, area.size.x - 4, 10)
			c.draw_rect(bar, Color.WHITE)
			c.draw_rect(bar, Color("808080"), false, 1.0)
			var done := fmod(t / 3.0, 1.0)
			var blocks := int((bar.size.x - 4) / 7.0)
			for i in int(blocks * done):
				c.draw_rect(Rect2(bar.position.x + 2 + i * 7, bar.position.y + 2, 5, 6), Color("000080"))
			_text(c, Vector2(bar.position.x, bar.position.y - 2), "Scanning... %d%%" % int(done * 100.0),
					WebFonts.tahoma(), 8, Color.BLACK)
		"dollars":
			var font := WebFonts.comic(true)
			for i in 5:
				var phase := fmod(t * 0.6 + i * 0.2, 1.0)
				var p := Vector2(area.position.x + area.size.x * (0.1 + 0.2 * i), area.end.y - phase * area.size.y)
				_text(c, p, "$", font, int(maxf(8.0, unit * 0.45)), Color("ffff00") if i % 2 == 0 else Color("a0ff80"))
		"steam":
			var bowl := Vector2(center.x, area.end.y - unit * 0.25)
			var r := unit * 0.32
			var points := PackedVector2Array()
			for i in 13:
				var a := PI * i / 12.0
				points.append(bowl + Vector2(cos(a) * r, sin(a) * r * 0.8))
			c.draw_colored_polygon(points, Color.WHITE)
			c.draw_line(bowl - Vector2(r, 0), bowl + Vector2(r, 0), Color("c00000"), 2.0)
			for k in 3:
				var line := PackedVector2Array()
				for j in 6:
					var y := bowl.y - 3.0 - j * unit * 0.09
					line.append(Vector2(bowl.x + (k - 1) * r * 0.5 + sin(t * 4.0 + j + k) * 2.0, y))
				c.draw_polyline(line, Color(1, 1, 1, 0.8), 1.0)
		"notes":
			var font := WebFonts.arial(true)
			for i in 3:
				var bounce := absf(sin(t * 3.0 + i * 1.2)) * unit * 0.25
				_text(c, Vector2(area.position.x + area.size.x * (0.2 + 0.3 * i), center.y + unit * 0.25 - bounce),
						"♪" if i % 2 == 0 else "♫", font, int(maxf(8.0, unit * 0.5)), Color("ffff00"))
		"smiley":
			var r := unit * 0.32
			var at := Vector2(center.x + sin(t * 1.8) * (area.size.x * 0.5 - r - 2.0),
					center.y - absf(sin(t * 5.0)) * (area.size.y * 0.5 - r))
			c.draw_circle(at, r, Color("ffe000"))
			c.draw_arc(at, r, 0.0, TAU, 20, Color.BLACK, 1.0)
			c.draw_circle(at + Vector2(-r * 0.35, -r * 0.25), maxf(1.0, r * 0.12), Color.BLACK)
			c.draw_circle(at + Vector2(r * 0.35, -r * 0.25), maxf(1.0, r * 0.12), Color.BLACK)
			c.draw_arc(at + Vector2(0, r * 0.05), r * 0.55, 0.3, PI - 0.3, 10, Color.BLACK, 1.5)


# --- Pop-up -----------------------------------------------------------------------------------------

## Grey message box of the open ad, centred in the page. `hit` is the page's (rect, action, key)
## registrar: OK and x close the pop-up.
func draw_popup(c: CanvasItem, page_w: float, page_h: float, hit: Callable) -> void:
	if popup == "":
		return
	var text: Array = ADS[popup].popup
	var box := Rect2((page_w - 330.0) * 0.5, page_h * 0.5 - 62.0, 330.0, 112.0)
	c.draw_rect(Rect2(box.position + Vector2(4, 4), box.size), Color(0, 0, 0, 0.55))
	_button_frame(c, box)
	var title := Rect2(box.position + Vector2(3, 3), Vector2(box.size.x - 6, 18))
	_gradient_h(c, title, Color("000080"), Color("1084d0"))
	_text(c, title.position + Vector2(6, 13), String(text[0]), WebFonts.tahoma(true), 11, Color.WHITE)
	var x_box := Rect2(title.end.x - 17, title.position.y + 2, 14, 13)
	_button_frame(c, x_box)
	_text(c, x_box.position + Vector2(4, 10), "x", WebFonts.tahoma(true), 10, Color.BLACK)
	hit.call(x_box, close, "popup_close")
	var icon := box.position + Vector2(28, 50)
	c.draw_circle(icon, 14.0, Color("1060e0"))
	c.draw_arc(icon, 14.0, 0.0, TAU, 24, Color("002060"), 1.0)
	_text(c, icon + Vector2(-3, 7), "i", WebFonts.times(true), 20, Color.WHITE)
	var font := WebFonts.tahoma()
	_text(c, Vector2(box.position.x + 54, box.position.y + 46), String(text[1]), font, 11, Color.BLACK)
	_text(c, Vector2(box.position.x + 54, box.position.y + 62), String(text[2]), font, 11, Color.BLACK)
	var ok := Rect2(box.get_center().x - 38, box.end.y - 30, 76, 22)
	_button_frame(c, ok)
	c.draw_rect(ok.grow(-3.0), Color.BLACK, false, 1.0)
	_text(c, Vector2(ok.get_center().x - _width("OK", font, 11) * 0.5, ok.position.y + 15), "OK", font, 11, Color.BLACK)
	hit.call(ok, close, "popup_ok")


# --- Primitives -------------------------------------------------------------------------------------

static func _font(key: String) -> Font:
	match key:
		"impact":
			return WebFonts.impact()
		"arial_black":
			return WebFonts.arial_black()
		"comic":
			return WebFonts.comic()
		"comic_bold":
			return WebFonts.comic(true)
		"courier_bold":
			return WebFonts.courier(true)
		"verdana_bold":
			return WebFonts.verdana(true)
	return WebFonts.verdana()


static func _width(text: String, font: Font, size: int) -> float:
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


## Largest size <= `size` (down to 6) at which `text` fits `max_width`.
static func _fit(text: String, font: Font, max_width: float, size: int) -> int:
	var fitted := size
	while fitted > 6 and _width(text, font, fitted) > max_width:
		fitted -= 1
	return fitted


static func _text(c: CanvasItem, pos: Vector2, text: String, font: Font, size: int, color: Color) -> void:
	c.draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


static func _gradient_h(c: CanvasItem, rect: Rect2, from: Color, to: Color) -> void:
	var bands := 20
	for i in bands:
		c.draw_rect(Rect2(rect.position.x + rect.size.x * i / bands, rect.position.y, rect.size.x / bands + 1.0,
				rect.size.y), from.lerp(to, float(i) / bands))


static func _button_frame(c: CanvasItem, rect: Rect2) -> void:
	c.draw_rect(rect, Color("c0c0c0"))
	c.draw_line(rect.position, Vector2(rect.end.x, rect.position.y), Color.WHITE, 1.0)
	c.draw_line(rect.position, Vector2(rect.position.x, rect.end.y), Color.WHITE, 1.0)
	c.draw_line(Vector2(rect.position.x, rect.end.y), rect.end, Color("404040"), 1.0)
	c.draw_line(Vector2(rect.end.x, rect.position.y), rect.end, Color("404040"), 1.0)

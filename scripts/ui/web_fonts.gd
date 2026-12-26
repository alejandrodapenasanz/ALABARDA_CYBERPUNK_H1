class_name WebFonts
extends RefCounted
## D-095 · Fonts of the laptop's web pages. The pages imitate early-2000s sites, so they use the fonts
## every PC of the time had (the "core fonts for the web"): Verdana/Tahoma for body text (forums, shops,
## dark-web boards), Times New Roman for unstyled HTML headings, Courier New for PGP keys, counters and
## tracking numbers, Impact / Arial Black / Comic Sans MS for logos and banner ads.
## They are SystemFonts: read from the player's system, never copied into the project (nothing to
## redistribute). Each list ends with common Linux/macOS equivalents; if nothing matches, Godot uses the
## system default font. The rest of the game (HUD, ultimates, terminals) stays on HomeVideo.

const VERDANA: Array[String] = ["Verdana", "Tahoma", "DejaVu Sans", "Arial", "Liberation Sans"]
const TAHOMA: Array[String] = ["Tahoma", "Verdana", "DejaVu Sans", "Arial", "Liberation Sans"]
const ARIAL: Array[String] = ["Arial", "Helvetica", "Liberation Sans", "DejaVu Sans"]
const TIMES: Array[String] = ["Times New Roman", "Times", "Liberation Serif", "DejaVu Serif", "serif"]
const COURIER: Array[String] = ["Courier New", "Courier", "Liberation Mono", "DejaVu Sans Mono", "monospace"]
const IMPACT: Array[String] = ["Impact", "Haettenschweiler", "Arial Black", "DejaVu Sans Condensed", "Arial"]
const ARIAL_BLACK: Array[String] = ["Arial Black", "Arial", "Liberation Sans", "DejaVu Sans"]
const COMIC: Array[String] = ["Comic Sans MS", "Comic Neue", "Chalkboard", "Arial"]

static var _cache: Dictionary = {}


## Shared SystemFont for `names` (first one installed wins). Grayscale antialiasing with full hinting,
## close to how Windows XP drew small web text.
static func get_font(names: Array[String], bold: bool = false, italic: bool = false) -> Font:
	var key := "%s|%s|%s" % [",".join(names), bold, italic]
	if not _cache.has(key):
		var font := SystemFont.new()
		font.font_names = PackedStringArray(names)
		font.font_weight = 700 if bold else 400
		font.font_italic = italic
		font.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
		font.hinting = TextServer.HINTING_NORMAL
		font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
		font.allow_system_fallback = true
		_cache[key] = font
	return _cache[key]


static func verdana(bold: bool = false) -> Font:
	return get_font(VERDANA, bold)


static func tahoma(bold: bool = false) -> Font:
	return get_font(TAHOMA, bold)


static func arial(bold: bool = false) -> Font:
	return get_font(ARIAL, bold)


static func times(bold: bool = false) -> Font:
	return get_font(TIMES, bold)


static func courier(bold: bool = false) -> Font:
	return get_font(COURIER, bold)


static func impact() -> Font:
	return get_font(IMPACT)


static func arial_black() -> Font:
	return get_font(ARIAL_BLACK, true)


static func comic(bold: bool = false) -> Font:
	return get_font(COMIC, bold)

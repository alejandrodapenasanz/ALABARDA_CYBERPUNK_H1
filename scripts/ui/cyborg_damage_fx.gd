class_name CyborgDamageFx
extends Control
## D-076 · Damage feedback of a cyborg: when the player is hurt the HUD behaves like an implant's system
## failing, with vintage ASCII error signals instead of a plain red flash:
## - every hit: an ASCII error window (typed in, blinking, then gone) with a diagnostic that depends on
##   the damage type and an integrity bar, a short burst of ASCII interference and a chevron next to the
##   crosshair towards the damage source;
## - low health: persistent WARNING/ATTENTION/DANGER windows, one more for every 10 % below 50 %
##   (1 at <= 50 %, 2 at <= 40 % ... 5 at <= 10 %), each in its own fixed slot; from 20 % down the main one
##   turns into DANGER, blinks faster and static appears on the edges.
## Everything is drawn at low resolution (PIXEL) in a SubViewport and shown through the CRT shader
## hud_crt.gdshader (scanlines, RGB split, glow, flicker, tearing on hits), to match the PSX look.
## Red is the approved health colour. Nothing is ever drawn over the aiming area (AIM_CLEAR around the
## centre), the hit windows never cover the persistent ones and everything stays inside SAFE_MARGIN:
## layout() is checked by tests. Draws only; it never changes health, damage or controls. Pausable (D-075).
## D-079/D-080 · The cyborg's vision glitches: a full-screen shader (screen_glitch.gdshader) over the 3D
## view, under the HUD. Every hit gives ONE short glitch (HIT_GLITCH_S, a fixed pattern per hit); below
## 50 % health the glitch is permanent and the view gets harder to read the lower the health
## (glitch_level()). Can be turned off (glitch_enabled).

const FONT := preload("res://resources/art_samples/font/HomeVideo-Regular.ttf")
const CRT_SHADER := preload("res://resources/shaders/psx/hud_crt.gdshader")
const GLITCH_SHADER := preload("res://resources/shaders/psx/screen_glitch.gdshader")
## Health at which the screen glitch starts (0 above it, 1 at 0 %). PROVISIONAL_VALUE.
const GLITCH_FROM := 0.5
## Length of the single glitch every hit gives.
const HIT_GLITCH_S := 0.2
const RED := Color(1.0, 0.24, 0.22)
const WHITE := Color(0.95, 0.93, 0.9)
const DARK := Color(0.06, 0.0, 0.02)
## Font sizes are multiples of PIXEL so the glyphs land on whole HUD pixels.
const SIZE := 16
const SMALL := 12
const TITLE_SIZE := 20
## Size of one HUD pixel in logical pixels (1280x720).
const PIXEL := 2
const SAFE_MARGIN := 16.0
## Half size of the central area kept clear for aiming.
const AIM_CLEAR := Vector2(170, 120)
const POPUP_LIFE := 1.6
const TYPE_S := 0.25
## Even margin between the ASCII frame of a hit window and its dark backing.
const POPUP_PAD := 6.0
const MAX_POPUPS := 3
const BANDS_S := 0.28
const DIRECTION_LIFE := 1.1
const NOISE := "#%&@*+=-:/\\|01"

## Health percentages at which each persistent window appears. PROVISIONAL_VALUE (creator's request).
const PANEL_THRESHOLDS := [50, 40, 30, 20, 10]
## From this many windows on (<= 20 %) the HUD is in DANGER.
const DANGER_PANELS := 4
const PANEL_SIZE := Vector2(400, 112)
const PANEL_BOOT_S := 0.35
## Persistent windows after the first one (which shows health): title and three lines. "%s" lines are
## filled with live data in _panel_body().
const PANELS := [
    {"title": "WARNING", "lines": []},
    {"title": "ATTENTION", "lines": ["SERVOS :: RESPONSE DEGRADED", "LATENCY %s", "> compensating movement..."]},
    {"title": "WARNING", "lines": ["DERMAL ARMOR :: 3 BREACHES", "%s", "> partial seal in progress"]},
    {"title": "DANGER", "lines": ["NEURAL BUS :: PACKETS LOST", "ERR 01600-9902  ERR 01050-1014", "> disconnect imminent"]},
    {"title": "DANGER", "lines": ["CORE :: CASCADE FAILURE", "!!! EMERGENCY SHUTDOWN !!!", "> rerouting power to support"]},
]

const MESSAGES := {
    DamageInfo.HITSCAN: ["ERR 0x%02X :: DERMAL BREACH", "CHEST PLATE :: BALLISTIC IMPACT", "OPTIC SENSOR :: NOISE %d%%"],
    DamageInfo.PROJECTILE: ["PROJECTILE :: PLATE PIERCED", "ERR 0x%02X :: COOLANT LEAK", "CHASSIS :: DEFORMATION DETECTED"],
    DamageInfo.MELEE: ["KINETIC IMPACT :: DAMPERS", "L-ARM SERVO :: OVERLOAD", "ERR 0x%02X :: NEURAL BUS SATURATED"],
    DamageInfo.ENVIRONMENT: ["CRITICAL TEMP :: HEATSINK", "ERR 0x%02X :: SHORT CIRCUIT", "NEURAL BUS :: PACKETS LOST"],
}
const AFTERS := ["> rerouting power...", "> isolating damaged sector", "> recalibrating servos", "> temporary patch applied"]

var player: PlayerController
var health_ratio := 1.0
var popups: Array[Dictionary] = []
var _bands_left := 0.0
var _bands_seed := 0
var _band_strength := 0.0
var _direction_left := 0.0
var _direction_angle := 0.0
var _time := 0.0
var _rng := RandomNumberGenerator.new()
var _panel_since: Array[float] = [-1.0, -1.0, -1.0, -1.0, -1.0]
var _error_code := "ERR 10000-0000"
var _viewport: SubViewport
var _canvas: Control
var _screen: TextureRect
var _font: FontFile
var _glitch: ColorRect
var _hit_glitch := 0.0
var _hit_strength := 0.0
var _hit_seed := 0.0
## Esc -> OPTIONS -> SCREEN GLITCH (photosensitivity / taste).
var glitch_enabled := true


func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    # Same font without smoothing: crisp fat pixels once drawn at low resolution.
    _font = FONT.duplicate()
    _font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
    _font.hinting = TextServer.HINTING_NORMAL
    # Screen glitch first: it distorts the 3D view only; the windows and the rest of the HUD stay on top.
    _glitch = ColorRect.new()
    _glitch.name = "ScreenGlitch"
    _glitch.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _glitch.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var glitch_material := ShaderMaterial.new()
    glitch_material.shader = GLITCH_SHADER
    _glitch.material = glitch_material
    _glitch.visible = false
    add_child(_glitch)
    _viewport = SubViewport.new()
    _viewport.name = "LowRes"
    _viewport.transparent_bg = true
    _viewport.disable_3d = true
    _viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
    _viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    add_child(_viewport)
    _canvas = Control.new()
    _canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _canvas.draw.connect(_paint)
    _viewport.add_child(_canvas)
    _screen = TextureRect.new()
    _screen.name = "Crt"
    _screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _screen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    _screen.stretch_mode = TextureRect.STRETCH_SCALE
    _screen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    _screen.texture = _viewport.get_texture()
    var material := ShaderMaterial.new()
    material.shader = CRT_SHADER
    _screen.material = material
    add_child(_screen)
    resized.connect(_fit_viewport)
    _fit_viewport()


func _fit_viewport() -> void:
    var screen := screen_size()
    _viewport.size = Vector2i(ceili(screen.x / PIXEL), ceili(screen.y / PIXEL))
    _viewport.canvas_transform = Transform2D.IDENTITY.scaled(Vector2.ONE / PIXEL)
    _canvas.size = screen


func screen_size() -> Vector2:
    return size if size.x > 0.0 else get_viewport_rect().size


func _redraw() -> void:
    if _canvas != null:
        _canvas.queue_redraw()


## Called for every hit the player takes.
func on_damaged(info: DamageInfo, applied: float, maximum: float) -> void:
    if applied <= 0.0:
        return
    # The health signal arrives after this one: the windows must already show the new integrity.
    health_ratio = clampf(health_ratio - applied / maxf(maximum, 1.0), 0.0, 1.0)
    _update_panels()
    var strength := clampf(applied / maxf(maximum, 1.0) * 4.0, 0.35, 1.0)
    _bands_left = BANDS_S * (0.6 + strength * 0.6)
    _band_strength = strength
    _bands_seed = _rng.randi()
    _hit_glitch = 1.0
    _hit_strength = clampf(0.6 + strength * 0.4, 0.0, 1.0)
    _hit_seed = _rng.randf() * 100.0  # a new pattern: each hit is its own glitch
    _add_popup(info.damage_type if MESSAGES.has(info.damage_type) else DamageInfo.ENVIRONMENT)
    var origin: Variant = _origin_of(info)
    if origin != null and player != null:
        var local: Vector3 = player.camera.global_transform.affine_inverse() * (origin as Vector3)
        if Vector2(local.x, local.z).length() > 0.3:
            _direction_angle = atan2(local.x, -local.z)  # 0 = ahead, +PI/2 = right
            _direction_left = DIRECTION_LIFE
    _redraw()


func set_health(current: float, maximum: float) -> void:
    health_ratio = clampf(current / maxf(maximum, 1.0), 0.0, 1.0)
    _update_panels()
    _redraw()


## Screen glitch strength from health: 0 above GLITCH_FROM, rising to 1 at 0 %.
func glitch_level() -> float:
    return clampf((GLITCH_FROM - health_ratio) / GLITCH_FROM, 0.0, 1.0)


## Time left of the current hit glitch, as a fraction (1 right after the hit, 0 when over).
func hit_glitch() -> float:
    return _hit_glitch


func clear() -> void:
    _hit_glitch = 0.0
    popups.clear()
    _bands_left = 0.0
    _direction_left = 0.0
    _redraw()


## Persistent windows on screen for the current health: one more every 10 % below 50 %.
func panel_count() -> int:
    var percent := int(ceil(health_ratio * 100.0 - 0.001))
    var count := 0
    for threshold in PANEL_THRESHOLDS:
        if percent <= threshold:
            count += 1
    return count


func danger() -> bool:
    return panel_count() >= DANGER_PANELS


func _update_panels() -> void:
    var count := panel_count()
    for i in PANEL_THRESHOLDS.size():
        if i >= count:
            _panel_since[i] = -1.0
        elif _panel_since[i] < 0.0:
            _panel_since[i] = _time
            if i == 0:
                _error_code = "ERR %05d-%04d" % [_rng.randi_range(1000, 1999) * 10, _rng.randi_range(1000, 9999)]


## Fixed slot of persistent window `index`: bottom centre, middle left, middle right, bottom left,
## bottom right (all clear of the aim area and of the HUD text at the top).
func panel_rect(index: int) -> Rect2:
    var screen := screen_size()
    var bottom := screen.y - SAFE_MARGIN - 8.0 - PANEL_SIZE.y  # the hatched feet hang 6 px below
    var middle := roundf(screen.y * 0.317)
    var left := SAFE_MARGIN + 8.0
    var right := screen.x - SAFE_MARGIN - 8.0 - PANEL_SIZE.x
    var slots := [Vector2(roundf((screen.x - PANEL_SIZE.x) * 0.5), bottom), Vector2(left, middle),
            Vector2(right, middle), Vector2(left, bottom), Vector2(right, bottom)]
    return Rect2(slots[index], PANEL_SIZE)


func visible_panel_rects() -> Array[Rect2]:
    var rects: Array[Rect2] = []
    for i in panel_count():
        rects.append(panel_rect(i))
    return rects


func _origin_of(info: DamageInfo) -> Variant:
    if info.source is Node3D and is_instance_valid(info.source):
        return (info.source as Node3D).global_position
    if info.position != Vector3.ZERO:
        return info.position
    return null


func _add_popup(type: StringName) -> void:
    var pool: Array = MESSAGES[type]
    var text: String = pool[_rng.randi() % pool.size()]
    if text.contains("%02X"):
        text = text % _rng.randi_range(16, 255)
    elif text.contains("%d"):
        text = text % _rng.randi_range(30, 95)
    var lines := PackedStringArray(["[!] " + text, "INTEGRITY " + _bar(health_ratio, 10), AFTERS[_rng.randi() % AFTERS.size()]])
    var box := _boxed(lines)
    # The backing fits the ASCII frame exactly, with the same margin on every side.
    var text_size := Vector2(box[0].length() * char_width(SIZE),
            (box.size() - 1) * line_step(SIZE) + FONT.get_ascent(SIZE) + FONT.get_descent(SIZE))
    var box_size := text_size + Vector2.ONE * POPUP_PAD * 2.0
    var spot: Variant = _free_spot(box_size)
    if spot == null:
        return  # no room left between the persistent windows: the bands and the chevron still show the hit
    popups.append({"lines": box, "size": box_size, "age": 0.0, "pos": spot})
    while popups.size() > MAX_POPUPS:
        popups.pop_front()


static func char_width(font_size: int) -> float:
    return FONT.get_string_size("M", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x


static func line_step(font_size: int) -> float:
    return font_size + 4.0


static func _bar(ratio: float, cells: int) -> String:
    var filled := clampi(int(round(ratio * cells)), 0, cells)
    return "[" + "#".repeat(filled) + ".".repeat(cells - filled) + "] %3d%%" % int(round(ratio * 100.0))


static func _boxed(lines: PackedStringArray) -> PackedStringArray:
    var width := 0
    for line in lines:
        width = maxi(width, line.length())
    var result := PackedStringArray(["+-[ SYSTEMS ]" + "-".repeat(maxi(width - 10, 0)) + "+"])
    for line in lines:
        result.append("| " + line + " ".repeat(width - line.length()) + " |")
    result.append("+" + "-".repeat(width + 2) + "+")
    return result


## Spot for a new hit window: lower two thirds, inside the safe margin, out of the aim area, away from
## the persistent windows and the other hit windows. null when there is no room.
func _free_spot(box_size: Vector2) -> Variant:
    var screen := screen_size()
    var blocked: Array[Rect2] = [aim_rect()]
    blocked.append_array(visible_panel_rects())
    for other in popups:
        blocked.append(Rect2(other.pos, other.size))
    var x_max := screen.x - SAFE_MARGIN - box_size.x
    var y_min := screen.y * 0.34
    var y_max := screen.y - SAFE_MARGIN - box_size.y
    if x_max < SAFE_MARGIN or y_max < y_min:
        return null
    for attempt in 48:
        var rect := Rect2(Vector2(_rng.randf_range(SAFE_MARGIN, x_max), _rng.randf_range(y_min, y_max)), box_size)
        var free := true
        for other in blocked:
            if rect.grow(8.0).intersects(other):
                free = false
                break
        if free:
            return (rect.position / PIXEL).floor() * PIXEL  # on the HUD pixel grid
    return null


func aim_rect() -> Rect2:
    var centre := screen_size() * 0.5
    return Rect2(centre - AIM_CLEAR, AIM_CLEAR * 2.0)


func safe_rect() -> Rect2:
    return Rect2(Vector2.ONE * SAFE_MARGIN, screen_size() - Vector2.ONE * SAFE_MARGIN * 2.0)


func _process(delta: float) -> void:
    _time += delta
    var active := not popups.is_empty() or _bands_left > 0.0 or _direction_left > 0.0 or panel_count() > 0
    for popup in popups:
        popup.age += delta
    popups.assign(popups.filter(func(popup): return popup.age < POPUP_LIFE))
    _bands_left = maxf(_bands_left - delta, 0.0)
    _direction_left = maxf(_direction_left - delta, 0.0)
    # At most 1/30 s per frame: a frame hitch never swallows the hit glitch.
    _hit_glitch = maxf(_hit_glitch - minf(delta, 1.0 / 30.0) / HIT_GLITCH_S, 0.0)
    if _glitch != null:
        var level := glitch_level()
        _glitch.visible = glitch_enabled and (level > 0.0 or _hit_glitch > 0.0)
        if _glitch.visible:
            var glitch_material := _glitch.material as ShaderMaterial
            glitch_material.set_shader_parameter("intensity", level)
            glitch_material.set_shader_parameter("burst", _hit_strength if _hit_glitch > 0.0 else 0.0)
            glitch_material.set_shader_parameter("hit_seed", _hit_seed)
    if _screen != null:
        var material := _screen.material as ShaderMaterial
        material.set_shader_parameter("glitch", clampf(_bands_left / BANDS_S, 0.0, 1.0) * _band_strength)
        material.set_shader_parameter("danger", 1.0 if danger() else 0.0)
        _screen.visible = active
    if active:
        _redraw()


## Everything to draw now: {text, pos (baseline), size, color}. Tests check the bounds of these lines.
func layout() -> Array[Dictionary]:
    var lines: Array[Dictionary] = []
    var screen := screen_size()
    for i in panel_count():
        lines.append_array(_panel_lines(i))
    for popup in popups:
        if _popup_blink(popup):
            continue
        var shown_chars := int(popup.age / TYPE_S * popup.lines[0].length())
        var alpha := clampf((POPUP_LIFE - popup.age) / 0.3, 0.0, 1.0)
        for i in popup.lines.size():
            var text: String = popup.lines[i].substr(0, shown_chars)
            var color := WHITE if i == popup.lines.size() - 2 else RED
            color.a = alpha
            var origin: Vector2 = popup.pos + Vector2(POPUP_PAD, POPUP_PAD + FONT.get_ascent(SIZE) + i * line_step(SIZE))
            lines.append(_line(text, origin, SIZE, color))
    if _direction_left > 0.0:
        lines.append(_direction_line(screen))
    return lines


func _popup_blink(popup: Dictionary) -> bool:
    return popup.age > POPUP_LIFE - 0.4 and fmod(popup.age, 0.12) < 0.06


func _panel_title(index: int) -> String:
    if index == 0 and danger():
        return "DANGER"
    return PANELS[index].title


func _title_rect(index: int) -> Rect2:
    var r := panel_rect(index)
    var width := _panel_title(index).length() * char_width(TITLE_SIZE) + 28.0
    return Rect2(r.position + Vector2(48, 6), Vector2(width, 28))


func _title_lit(index: int) -> bool:
    var period := 0.4 if danger() else 0.9
    return fmod(_time + index * 0.23, period) < period * 0.62


func _boot(index: int) -> float:
    var since := _panel_since[index]
    return clampf((_time - since) / PANEL_BOOT_S, 0.0, 1.0) if since >= 0.0 else 1.0


## The three body lines of window `index`, with live data.
func _panel_body(index: int) -> PackedStringArray:
    var percent := int(round(health_ratio * 100.0))
    match index:
        0:
            return PackedStringArray([
                ("CRITICAL INTEGRITY :: %d%%" if danger() else "LOW HEALTH :: INTEGRITY %d%%") % percent,
                _bar(health_ratio, 16).split("]")[0] + "]  " + _error_code,
                "> E :: REPAIR WITH ENERGY" if _can_repair() and fmod(_time, 3.2) < 1.6 else "> TAKE COVER",
            ])
        1:
            var jitter := int(fmod(_time * 7.0, 5.0))
            var latency := "[" + "|".repeat(5 + jitter) + ".".repeat(5 - jitter) + "] %d ms" % (31 + jitter * 7)
            return PackedStringArray([PANELS[1].lines[0], PANELS[1].lines[1] % latency, PANELS[1].lines[2]])
        2:
            var rng := RandomNumberGenerator.new()
            rng.seed = int(_time * 6.0)
            var dump := "0x%04X %04X %04X %04X %04X" % [rng.randi() & 0xFFFF, rng.randi() & 0xFFFF,
                    rng.randi() & 0xFFFF, rng.randi() & 0xFFFF, rng.randi() & 0xFFFF]
            return PackedStringArray([PANELS[2].lines[0], PANELS[2].lines[1] % dump, PANELS[2].lines[2]])
        4:
            var shout: String = PANELS[4].lines[1] if fmod(_time, 0.6) < 0.4 else ""
            return PackedStringArray([PANELS[4].lines[0], shout, PANELS[4].lines[2]])
    return PackedStringArray(PANELS[index].lines)


## The repair hint is shown only when there is energy to repair with.
func _can_repair() -> bool:
    return player != null and is_instance_valid(player) and player.energy != null and player.energy.energy > 0.0


func _panel_lines(index: int) -> Array[Dictionary]:
    var lines: Array[Dictionary] = []
    var r := panel_rect(index)
    var boot := _boot(index)
    var tab := _title_rect(index)
    var title_color := DARK if _title_lit(index) else RED
    lines.append(_line(_panel_title(index), Vector2(tab.position.x + 14, tab.position.y + 21), TITLE_SIZE, title_color))
    var hatch_x := tab.end.x + 10.0
    var hatch_count := int((r.end.x - 14.0 - hatch_x) / char_width(SMALL))
    lines.append(_line("/".repeat(hatch_count), Vector2(hatch_x, tab.position.y + 19), SMALL, RED))
    var body := _panel_body(index)
    for i in body.size():
        var text: String = body[i].substr(0, int(boot * body[i].length()))
        var color := WHITE if i == 1 else RED
        lines.append(_line(text, Vector2(r.position.x + 16, r.position.y + 58 + i * line_step(SIZE)), SIZE, color))
    return lines


## Chevron next to the crosshair, just outside the aim area, on the side the damage came from.
func _direction_line(screen: Vector2) -> Dictionary:
    var a := _direction_angle
    var aim := aim_rect()
    var font_size := SIZE + 8
    var text := "^^^"
    if absf(a) > PI * 0.75:
        text = "vvv"
    elif a > PI * 0.25:
        text = ">>>"
    elif a < -PI * 0.25:
        text = "<<<"
    var width := text.length() * char_width(font_size)
    var centre := screen * 0.5
    var at := Vector2(centre.x - width * 0.5, aim.position.y - 12.0 - FONT.get_descent(font_size))
    match text:
        "vvv":
            at.y = aim.end.y + 12.0 + FONT.get_ascent(font_size)
        ">>>":
            at = Vector2(aim.end.x + 14.0, centre.y + FONT.get_ascent(font_size) * 0.4)
        "<<<":
            at = Vector2(aim.position.x - 14.0 - width, centre.y + FONT.get_ascent(font_size) * 0.4)
    var color := RED
    color.a = clampf(_direction_left / 0.4, 0.0, 1.0)
    return _line(text, at, font_size, color)


func _line(text: String, pos: Vector2, font_size: int, color: Color) -> Dictionary:
    return {"text": text, "pos": pos, "size": font_size, "color": color}


static func line_rect(line: Dictionary) -> Rect2:
    var width: float = String(line.text).length() * char_width(line.size)  # drawn on a fixed grid
    return Rect2(line.pos.x, line.pos.y - FONT.get_ascent(line.size), width, FONT.get_height(line.size))


## Draws into the low-resolution canvas (shown through the CRT shader).
func _paint() -> void:
    var screen := screen_size()
    _draw_bands(screen)
    if danger():
        _draw_static(screen)
    for i in panel_count():
        _draw_panel_frame(i)
    _draw_backings()
    for line in layout():
        if line.text == "":
            continue
        var shadow := Color(0, 0, 0, 0.6 * line.color.a)
        _draw_text(line.pos + Vector2(2, 2), line.text, line.size, shadow)
        _draw_text(line.pos, line.text, line.size, line.color)


## Draws text on a fixed character grid (like a terminal): no kerning, so ASCII frames line up.
func _draw_text(pos: Vector2, text: String, font_size: int, color: Color) -> void:
    var step := char_width(font_size)
    for i in text.length():
        if text[i] != " ":
            _canvas.draw_char(_font, pos + Vector2(i * step, 0), text[i], font_size, color)


## Dark backing behind every hit window so the text reads over the weapon and bright walls.
func _draw_backings() -> void:
    for popup in popups:
        if _popup_blink(popup):
            continue
        var alpha := clampf((POPUP_LIFE - popup.age) / 0.3, 0.0, 1.0)
        var grown := minf(popup.age / TYPE_S, 1.0)
        var rect := Rect2(popup.pos, Vector2(popup.size.x * grown, popup.size.y))
        _canvas.draw_rect(rect, Color(0.02, 0.0, 0.01, 0.72 * alpha))


## Frame of a persistent window: dark body, cut corners, lit header tab, warning triangle and hatched
## feet, in the spirit of the creator's HUD reference (drawn here, nothing copied).
func _draw_panel_frame(index: int) -> void:
    var boot := _boot(index)
    var full := panel_rect(index)
    var r := Rect2(full.position, Vector2(full.size.x * boot, full.size.y))
    var cut := 12.0
    var outline := PackedVector2Array([
        r.position + Vector2(cut, 0), Vector2(r.end.x - cut, r.position.y), Vector2(r.end.x, r.position.y + cut),
        Vector2(r.end.x, r.end.y - cut), Vector2(r.end.x - cut, r.end.y), Vector2(r.position.x + cut, r.end.y),
        Vector2(r.position.x, r.end.y - cut), r.position + Vector2(0, cut), r.position + Vector2(cut, 0)])
    if r.size.x > cut * 2.0 + 1.0:
        var body := outline.duplicate()
        body.remove_at(body.size() - 1)
        _canvas.draw_colored_polygon(body, Color(DARK, 0.78))
    else:
        _canvas.draw_rect(r, Color(DARK, 0.78))  # still booting: too narrow for the cut corners
    _canvas.draw_polyline(outline, RED, 2.0)
    _canvas.draw_line(r.position + Vector2(8, 40), Vector2(r.end.x - 8, r.position.y + 40), Color(RED, 0.5), 2.0)
    if boot < 1.0:
        return
    var tab := _title_rect(index)
    if _title_lit(index):
        _canvas.draw_rect(tab, RED)
    else:
        _canvas.draw_rect(tab, RED, false, 2.0)
    # Warning triangle with "!".
    var c := Vector2(full.position.x + 26, tab.get_center().y + 1)
    var triangle := PackedVector2Array([c + Vector2(0, -12), c + Vector2(13, 11), c + Vector2(-13, 11), c + Vector2(0, -12)])
    _canvas.draw_polyline(triangle, RED, 2.0)
    _canvas.draw_rect(Rect2(c + Vector2(-1, -5), Vector2(2.5, 9)), RED)
    _canvas.draw_rect(Rect2(c + Vector2(-1, 6), Vector2(2.5, 2.5)), RED)
    # Hatched feet under the bottom edge corners.
    for side in [0.0, 1.0]:
        var x0: float = lerpf(full.position.x + 20, full.end.x - 20 - 70, side)
        for k in 7:
            var x := x0 + k * 10.0
            _canvas.draw_colored_polygon(PackedVector2Array([Vector2(x, full.end.y + 2), Vector2(x + 5, full.end.y + 2),
                    Vector2(x + 1, full.end.y + 6), Vector2(x - 4, full.end.y + 6)]), RED)


## Short burst of corrupted rows; it skips the aim area and the HUD text at the top.
func _draw_bands(screen: Vector2) -> void:
    if _bands_left <= 0.0:
        return
    var rng := RandomNumberGenerator.new()
    rng.seed = _bands_seed + int(_time * 20.0)  # re-rolls 20 times per second
    var aim := aim_rect()
    var columns := int(screen.x / char_width(SMALL))
    for band in 2 + int(_band_strength * 4.0):
        var y := rng.randf_range(screen.y * 0.32, screen.y - SAFE_MARGIN)
        if y > aim.position.y - 10.0 and y < aim.end.y + 10.0:
            continue
        var row := ""
        for i in columns:
            row += NOISE[rng.randi() % NOISE.length()] if rng.randf() < 0.55 else " "
        var color := RED
        color.a = 0.18 + 0.3 * _band_strength * (_bands_left / BANDS_S)
        _canvas.draw_rect(Rect2(0, y - SMALL, screen.x, SMALL + 3), Color(RED, color.a * 0.25))
        _canvas.draw_string(_font, Vector2(0, y), row, HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, color)


## Faint static along the edges while health is critical.
func _draw_static(screen: Vector2) -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = int(_time * 8.0)
    var color := Color(RED, 0.14 + 0.08 * sin(_time * 6.0))
    for i in 26:
        var edge := rng.randi() % 4
        var at := Vector2(rng.randf_range(0, screen.x), rng.randf_range(0, screen.y))
        match edge:
            0: at.y = rng.randf_range(0, 40)
            1: at.y = screen.y - rng.randf_range(0, 40)
            2: at.x = rng.randf_range(0, 40)
            3: at.x = screen.x - rng.randf_range(0, 40)
        _canvas.draw_string(_font, at, NOISE[rng.randi() % NOISE.length()].repeat(rng.randi_range(2, 6)),
                HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, color)

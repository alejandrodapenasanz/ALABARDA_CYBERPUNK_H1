class_name CyborgDamageFx
extends Control
## D-076 · Damage feedback of a cyborg: when the player is hurt the HUD behaves like an implant's system
## failing, with vintage ASCII error signals instead of a plain red flash:
## - ASCII error windows near the screen edges (typed in, blinking, then gone) with a diagnostic that
##   depends on the damage type and an integrity bar;
## - a short burst of ASCII interference bands;
## - an ASCII chevron on the edge towards the damage source;
## - while health is low (<= LOW_RATIO) a fixed WARNING panel at the bottom centre (header tab,
##   triangle, hatching, error code, integrity bar, hint); at <= CRITICAL_RATIO it turns into DANGER,
##   blinks faster and faint static appears on the edges.
## Red is the approved health colour. Nothing is ever drawn over the aiming area (AIM_CLEAR around the
## centre) and everything stays inside SAFE_MARGIN of the screen: layout() is checked by tests.
## Draws only; it never changes health, damage or controls. Pausable with the world (D-075).

const FONT := preload("res://resources/art_samples/font/HomeVideo-Regular.ttf")
const RED := Color(1.0, 0.24, 0.22)
const WHITE := Color(0.95, 0.93, 0.9)
const SIZE := 15
const SMALL := 12
const SAFE_MARGIN := 16.0
## Half size of the central area kept clear for aiming.
const AIM_CLEAR := Vector2(170, 120)
const POPUP_LIFE := 1.6
const TYPE_S := 0.25
const MAX_POPUPS := 3
const BANDS_S := 0.28
const DIRECTION_LIFE := 1.1
const LOW_RATIO := 0.4
const CRITICAL_RATIO := 0.2
const PANEL_SIZE := Vector2(470, 118)
const PANEL_BOOT_S := 0.35
const TITLE_SIZE := 20
const DARK := Color(0.06, 0.0, 0.02)
const NOISE := "#%&@*+=-:/\\|01"

const MESSAGES := {
    DamageInfo.HITSCAN: ["ERR 0x%02X :: BRECHA DERMICA", "PLACA PECTORAL :: IMPACTO BALISTICO", "SENSOR OPTICO :: RUIDO %d%%"],
    DamageInfo.PROJECTILE: ["PROYECTIL :: PLACA PERFORADA", "ERR 0x%02X :: FUGA DE REFRIGERANTE", "CHASIS :: DEFORMACION DETECTADA"],
    DamageInfo.MELEE: ["IMPACTO CINETICO :: AMORTIGUADORES", "SERVO BRAZO-I :: SOBRECARGA", "ERR 0x%02X :: BUS NEURAL SATURADO"],
    DamageInfo.ENVIRONMENT: ["TEMP CRITICA :: DISIPADOR", "ERR 0x%02X :: CORTOCIRCUITO", "BUS NEURAL :: PAQUETES PERDIDOS"],
}
const AFTERS := ["> redirigiendo energia...", "> aislando sector dañado", "> recalibrando servos", "> parche temporal aplicado"]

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
var _low_since := -1.0
var _error_code := ""


func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func screen_size() -> Vector2:
    return size if size.x > 0.0 else get_viewport_rect().size


## Called for every hit the player takes.
func on_damaged(info: DamageInfo, applied: float, maximum: float) -> void:
    if applied <= 0.0:
        return
    # The health signal arrives after this one: the window must already show the new integrity.
    health_ratio = clampf(health_ratio - applied / maxf(maximum, 1.0), 0.0, 1.0)
    _update_warning()
    var strength := clampf(applied / maxf(maximum, 1.0) * 4.0, 0.35, 1.0)
    _bands_left = BANDS_S * (0.6 + strength * 0.6)
    _band_strength = strength
    _bands_seed = _rng.randi()
    _add_popup(info.damage_type if MESSAGES.has(info.damage_type) else DamageInfo.ENVIRONMENT)
    var origin: Variant = _origin_of(info)
    if origin != null and player != null:
        var local: Vector3 = player.camera.global_transform.affine_inverse() * (origin as Vector3)
        if Vector2(local.x, local.z).length() > 0.3:
            _direction_angle = atan2(local.x, -local.z)  # 0 = ahead, +PI/2 = right
            _direction_left = DIRECTION_LIFE
    queue_redraw()


func set_health(current: float, maximum: float) -> void:
    health_ratio = clampf(current / maxf(maximum, 1.0), 0.0, 1.0)
    _update_warning()
    queue_redraw()


## 0 = fine, 1 = low health (WARNING), 2 = critical (DANGER).
func warning_level() -> int:
    if health_ratio <= CRITICAL_RATIO:
        return 2
    return 1 if health_ratio <= LOW_RATIO else 0


func _update_warning() -> void:
    if warning_level() == 0:
        _low_since = -1.0
    elif _low_since < 0.0:
        _low_since = _time
        _error_code = "ERR %05d-%04d" % [_rng.randi_range(1000, 1999) * 10, _rng.randi_range(1000, 9999)]


func clear() -> void:
    popups.clear()
    _bands_left = 0.0
    _direction_left = 0.0
    queue_redraw()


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
    var lines := PackedStringArray(["[!] " + text, "INTEGRIDAD " + _bar(health_ratio, 10), AFTERS[_rng.randi() % AFTERS.size()]])
    var box := _boxed(lines)
    var box_size := Vector2(box[0].length() * char_width(SIZE), box.size() * line_step(SIZE))
    var popup := {"lines": box, "size": box_size, "age": 0.0, "pos": Vector2.ZERO}
    popup.pos = _free_spot(box_size)
    popups.append(popup)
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
    var result := PackedStringArray(["+-[ SISTEMA ]" + "-".repeat(maxi(width - 10, 0)) + "+"])
    for line in lines:
        result.append("| " + line + " ".repeat(width - line.length()) + " |")
    result.append("+" + "-".repeat(width + 2) + "+")
    return result


## Spot for a new window: random edge area, inside the safe margin, out of the aim area, away from the
## other windows and from the HUD text block at the top left.
func _free_spot(box_size: Vector2) -> Vector2:
    var screen := screen_size()
    var best := Vector2(SAFE_MARGIN, screen.y - SAFE_MARGIN - box_size.y)
    for attempt in 24:
        var candidate := Vector2(
                _rng.randf_range(SAFE_MARGIN, screen.x - SAFE_MARGIN - box_size.x),
                _rng.randf_range(screen.y * 0.34, screen.y - SAFE_MARGIN - box_size.y))
        var rect := Rect2(candidate, box_size)
        if rect.intersects(aim_rect()) or rect.grow(6.0).intersects(warning_rect()):
            continue
        var overlaps := false
        for other in popups:
            if rect.grow(8.0).intersects(Rect2(other.pos, other.size)):
                overlaps = true
        if not overlaps:
            return candidate
        best = candidate
    return best


func aim_rect() -> Rect2:
    var centre := screen_size() * 0.5
    return Rect2(centre - AIM_CLEAR, AIM_CLEAR * 2.0)


## Low-health panel at the bottom centre; windows and chevrons never cover it.
func warning_rect() -> Rect2:
    var screen := screen_size()
    return Rect2((screen.x - PANEL_SIZE.x) * 0.5, screen.y - SAFE_MARGIN - 6.0 - PANEL_SIZE.y, PANEL_SIZE.x, PANEL_SIZE.y)


## Header tab of the panel (filled red with dark text when lit).
func _title_rect() -> Rect2:
    var r := warning_rect()
    var width := FONT.get_string_size(_title(), HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE).x + 28.0
    return Rect2(r.position + Vector2(48, 6), Vector2(width, 28))


func _title() -> String:
    return "DANGER" if warning_level() == 2 else "WARNING"


func _title_lit() -> bool:
    var period := 0.4 if warning_level() == 2 else 0.9
    return fmod(_time, period) < period * 0.62


func _boot() -> float:
    return clampf((_time - _low_since) / PANEL_BOOT_S, 0.0, 1.0) if _low_since >= 0.0 else 1.0


## The E hint is shown only when there is energy to repair with.
func _can_repair() -> bool:
    return player != null and is_instance_valid(player) and player.energy != null and player.energy.energy > 0.0


func _warning_lines() -> Array[Dictionary]:
    var lines: Array[Dictionary] = []
    if warning_level() == 0:
        return lines
    var r := warning_rect()
    var boot := _boot()
    var tab := _title_rect()
    var title_color := DARK if _title_lit() else RED
    lines.append(_line(_title(), Vector2(tab.position.x + 14, tab.position.y + 21), TITLE_SIZE, title_color))
    var hatch_x := tab.end.x + 10.0
    var hatch_count := int((r.end.x - 14.0 - hatch_x) / char_width(SMALL))
    lines.append(_line("/".repeat(hatch_count), Vector2(hatch_x, tab.position.y + 19), SMALL, RED))
    var percent := int(round(health_ratio * 100.0))
    var body := PackedStringArray([
        ("INTEGRIDAD CRITICA :: %d%%" if warning_level() == 2 else "SALUD BAJA :: INTEGRIDAD %d%%") % percent,
        _bar(health_ratio, 20).split("]")[0] + "]  " + _error_code,
        "> E :: REPARAR CON ENERGIA" if _can_repair() and fmod(_time, 3.2) < 1.6 else "> BUSCA COBERTURA",
    ])
    for i in body.size():
        var text: String = body[i].substr(0, int(boot * body[i].length()))
        var color := WHITE if i == 1 else RED
        lines.append(_line(text, Vector2(r.position.x + 16, r.position.y + 58 + i * line_step(SIZE)), SIZE, color))
    return lines


func safe_rect() -> Rect2:
    return Rect2(Vector2.ONE * SAFE_MARGIN, screen_size() - Vector2.ONE * SAFE_MARGIN * 2.0)


func _process(delta: float) -> void:
    _time += delta
    var active := not popups.is_empty() or _bands_left > 0.0 or _direction_left > 0.0 or warning_level() > 0
    for popup in popups:
        popup.age += delta
    popups.assign(popups.filter(func(popup): return popup.age < POPUP_LIFE))
    _bands_left = maxf(_bands_left - delta, 0.0)
    _direction_left = maxf(_direction_left - delta, 0.0)
    if active:
        queue_redraw()


## Everything to draw now: {text, pos (baseline), size, color}. Tests check the bounds of these lines.
func layout() -> Array[Dictionary]:
    var lines: Array[Dictionary] = []
    var screen := screen_size()
    for popup in popups:
        var shown_chars := int(popup.age / TYPE_S * popup.lines[0].length())
        var blink: bool = popup.age > POPUP_LIFE - 0.4 and fmod(popup.age, 0.12) < 0.06
        if blink:
            continue
        var alpha := clampf((POPUP_LIFE - popup.age) / 0.3, 0.0, 1.0)
        for i in popup.lines.size():
            var text: String = popup.lines[i].substr(0, shown_chars)
            var color := RED if i == 0 or i == popup.lines.size() - 1 or i == 1 else WHITE
            color.a = alpha
            lines.append(_line(text, popup.pos + Vector2(0, FONT.get_ascent(SIZE) + i * line_step(SIZE)), SIZE, color))
    if _direction_left > 0.0:
        lines.append(_direction_line(screen))
    lines.append_array(_warning_lines())
    return lines


func _direction_line(screen: Vector2) -> Dictionary:
    var a := _direction_angle
    var text := "^^^"
    if absf(a) > PI * 0.75:
        text = "vvv"
    elif a > PI * 0.25:
        text = ">>>"
    elif a < -PI * 0.25:
        text = "<<<"
    var width := FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE + 8).x
    var centre := screen * 0.5
    var radius := Vector2(screen.x * 0.5 - SAFE_MARGIN - width, screen.y * 0.5 - SAFE_MARGIN - 30.0)
    var at := centre + Vector2(sin(a) * radius.x, -cos(a) * radius.y) - Vector2(width * 0.5, -10.0)
    var panel := warning_rect().grow(8.0)
    if Rect2(at.x, at.y - FONT.get_ascent(SIZE + 8), width, FONT.get_height(SIZE + 8)).intersects(panel):
        at.y = panel.position.y - FONT.get_descent(SIZE + 8)  # just above the low-health panel
    var color := RED
    color.a = clampf(_direction_left / 0.4, 0.0, 1.0)
    return _line(text, at, SIZE + 8, color)


func _line(text: String, pos: Vector2, font_size: int, color: Color) -> Dictionary:
    return {"text": text, "pos": pos, "size": font_size, "color": color}


static func line_rect(line: Dictionary) -> Rect2:
    var width := FONT.get_string_size(line.text, HORIZONTAL_ALIGNMENT_LEFT, -1, line.size).x
    return Rect2(line.pos.x, line.pos.y - FONT.get_ascent(line.size), width, FONT.get_height(line.size))


func _draw() -> void:
    var screen := screen_size()
    _draw_bands(screen)
    if warning_level() == 2:
        _draw_static(screen)
    _draw_backings()
    _draw_warning_frame()
    for line in layout():
        if line.text == "":
            continue
        var shadow := Color(0, 0, 0, 0.6 * line.color.a)
        draw_string(FONT, line.pos + Vector2(1, 1), line.text, HORIZONTAL_ALIGNMENT_LEFT, -1, line.size, shadow)
        draw_string(FONT, line.pos, line.text, HORIZONTAL_ALIGNMENT_LEFT, -1, line.size, line.color)


## Dark CRT backing behind every window so the text reads over the weapon and bright walls.
func _draw_backings() -> void:
    for popup in popups:
        if popup.age > POPUP_LIFE - 0.4 and fmod(popup.age, 0.12) < 0.06:
            continue
        var alpha := clampf((POPUP_LIFE - popup.age) / 0.3, 0.0, 1.0)
        var grown := minf(popup.age / TYPE_S, 1.0)
        var rect := Rect2(popup.pos, Vector2(popup.size.x * grown, popup.size.y)).grow(4.0)
        draw_rect(rect, Color(0.02, 0.0, 0.01, 0.72 * alpha))


## Frame of the low-health panel: dark CRT body, cut corners, lit header tab, warning triangle and
## hatched feet, in the spirit of the creator's HUD reference (drawn here, nothing copied).
func _draw_warning_frame() -> void:
    if warning_level() == 0:
        return
    var boot := _boot()
    var full := warning_rect()
    var r := Rect2(full.position, Vector2(full.size.x * boot, full.size.y))
    var cut := 12.0
    draw_rect(r, Color(DARK, 0.78))
    var outline := PackedVector2Array([
        r.position + Vector2(cut, 0), Vector2(r.end.x - cut, r.position.y), Vector2(r.end.x, r.position.y + cut),
        Vector2(r.end.x, r.end.y - cut), Vector2(r.end.x - cut, r.end.y), Vector2(r.position.x + cut, r.end.y),
        Vector2(r.position.x, r.end.y - cut), r.position + Vector2(0, cut), r.position + Vector2(cut, 0)])
    draw_polyline(outline, RED, 2.0)
    draw_line(r.position + Vector2(8, 40), Vector2(r.end.x - 8, r.position.y + 40), Color(RED, 0.5), 1.0)
    if boot < 1.0:
        return
    var tab := _title_rect()
    if _title_lit():
        draw_rect(tab, RED)
    else:
        draw_rect(tab, RED, false, 2.0)
    # Warning triangle with "!".
    var c := Vector2(full.position.x + 26, tab.get_center().y + 1)
    var triangle := PackedVector2Array([c + Vector2(0, -12), c + Vector2(13, 11), c + Vector2(-13, 11), c + Vector2(0, -12)])
    draw_polyline(triangle, RED, 2.0)
    draw_rect(Rect2(c + Vector2(-1, -5), Vector2(2.5, 9)), RED)
    draw_rect(Rect2(c + Vector2(-1, 6), Vector2(2.5, 2.5)), RED)
    # Hatched feet under the bottom edge corners.
    for side in [0.0, 1.0]:
        var x0: float = lerpf(full.position.x + 20, full.end.x - 20 - 70, side)
        for k in 7:
            var x := x0 + k * 10.0
            draw_colored_polygon(PackedVector2Array([Vector2(x, full.end.y + 2), Vector2(x + 5, full.end.y + 2),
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
        draw_rect(Rect2(0, y - SMALL, screen.x, SMALL + 3), Color(RED, color.a * 0.25))
        draw_string(FONT, Vector2(0, y), row, HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, color)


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
        draw_string(FONT, at, NOISE[rng.randi() % NOISE.length()].repeat(rng.randi_range(2, 6)),
                HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, color)

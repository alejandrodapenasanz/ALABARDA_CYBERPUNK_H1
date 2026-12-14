class_name DiagnosticDisplay
extends Control
## Original looping instrumentation for the safehouse CRTs (A-015).
## Decorative diagnostics: no enemy positions, health data or gameplay side effects.
## Drawn at 400 px and sampled by the workstation at 15 Hz. No global CRT/postprocess.

enum Feed { DESKTOP, CRANIUM, HAND, RADAR, NETWORK }

const FONT := preload("res://resources/art_samples/font/HomeVideo-Regular.ttf")
# Per-monitor neon palettes: primary, secondary, highlight. Backgrounds stay dark.
const PALETTES := [
    [Color("51edff"), Color("c48aff"), Color("ff69c5")],  # desktop: ice cyan / violet
    [Color("ff62cd"), Color("59e8ff"), Color("ffe36a")],  # cranial: magenta / cyan
    [Color("ffbe52"), Color("ff6a8e"), Color("79e9ff")],  # arm: amber / coral
    [Color("b18aff"), Color("55f5dc"), Color("ff70cc")],  # radar: violet / mint
    [Color("55f5dc"), Color("ff78d1"), Color("e8ff6a")],  # network: mint / pink
]
const PERIOD := 8.0

var feed: Feed = Feed.DESKTOP
var phase := 0.0
var session_active := false
var _ink := Color("51edff")
var _dim := Color("286775")
var _grid_ink := Color("102934")
var _accent := Color("ff69c5")
var _secondary := Color("c48aff")


func _ready() -> void:
    size = Vector2(400, 400)
    mouse_filter = Control.MOUSE_FILTER_IGNORE


func advance(seconds: float) -> void:
    phase = fposmod(seconds, PERIOD) / PERIOD
    queue_redraw()


func _draw() -> void:
    _ink = PALETTES[feed][0]
    _secondary = PALETTES[feed][1]
    _accent = PALETTES[feed][2]
    _dim = _ink.darkened(0.58)
    _grid_ink = _ink.darkened(0.86)
    draw_rect(Rect2(0, 0, 400, 400), Color("070812"))
    var titles := ["ALABARDA / PRIVATE NODE", "NEURAL / CRANIAL ARRAY", "L-ARM / SERVO DIAGNOSTIC", "UPLINK / LOCAL SWEEP", "SYSTEM / SIGNAL MATRIX"]
    _text(Vector2(16, 29), titles[feed], _ink, 20)
    draw_line(Vector2(14, 40), Vector2(386, 40), _dim)
    match feed:
        Feed.DESKTOP: _desktop()
        Feed.CRANIUM: _cranium()
        Feed.HAND: _hand()
        Feed.RADAR: _radar()
        Feed.NETWORK: _network()
    draw_line(Vector2(14, 365), Vector2(386, 365), _dim)
    _text(Vector2(16, 389), "LOCAL // %s" % ("SESSION OPEN" if session_active else "LINK STABLE"), _dim, 20)
    for i in range(10):
        var lit := i <= int(phase * 10)
        draw_rect(Rect2(308 + i * 7, 377, 4, 8), _ink if lit else _dim)
    # Subtle static bezel shading, no flashing, noise or compulsory scanline effect.
    draw_rect(Rect2(2, 2, 396, 396), _dim, false, 2)


func _text(at: Vector2, value: String, tint: Color = Color.TRANSPARENT, pixels: int = 20) -> void:
    draw_string(FONT, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels, _ink if tint == Color.TRANSPARENT else tint)


func _grid(area: Rect2, spacing: int = 24) -> void:
    for x in range(int(area.position.x), int(area.end.x) + 1, spacing):
        draw_line(Vector2(x, area.position.y), Vector2(x, area.end.y), _grid_ink)
    for y in range(int(area.position.y), int(area.end.y) + 1, spacing):
        draw_line(Vector2(area.position.x, y), Vector2(area.end.x, y), _grid_ink)


func _trace(points: Array[Vector2], tint: Color = Color.TRANSPARENT, width: float = 1.0, closed: bool = false) -> void:
    var line := PackedVector2Array(points)
    if closed:
        line.append(line[0])
    draw_polyline(line, _ink if tint == Color.TRANSPARENT else tint, width)


func _wave(area: Rect2, offset: float, tint: Color) -> void:
    var points := PackedVector2Array()
    for x in range(0, int(area.size.x), 3):
        var a := float(x) / area.size.x * TAU * 2.0 + phase * TAU + offset
        points.append(area.position + Vector2(x, area.size.y * (0.5 + 0.28 * sin(a) + 0.12 * sin(a * 3.0))))
    draw_polyline(points, tint, 1.0)


func _desktop() -> void:
    _text(Vector2(24, 76), "MERCENARY", _ink, 40)
    _text(Vector2(24, 113), "WORKSTATION", _ink, 40)
    _text(Vector2(26, 140), "SECURE ACCESS / 01", _secondary)
    var labels := ["01  FIRMWARE", "02  WEAPONS / UPGRADES", "03  DELIVERIES", "04  CONTRACTS"]
    for i in range(labels.size()):
        var y := 162 + i * 32
        draw_rect(Rect2(24, y, 352, 28), Color("11152b"))
        draw_rect(Rect2(24, y, 3, 28), _dim)
        _text(Vector2(36, y + 22), labels[i])
    draw_rect(Rect2(24, 306, 352, 40), _dim, false)
    _text(Vector2(44, 334), "SESSION ACTIVE" if session_active else "[ F ]  ACCESS", _accent)


## An original mechanical head, constructed as projected polygon rings with a slow inspection turn.
func _cranium() -> void:
    _grid(Rect2(16, 52, 278, 300))
    var yaw := 0.30 + sin(phase * TAU) * 0.42
    # height, half-width, depth of a helmet-like shell; no borrowed character geometry.
    var levels := [Vector3(-86, 38, 42), Vector3(-65, 66, 54), Vector3(-16, 73, 60),
        Vector3(15, 64, 54), Vector3(44, 47, 42), Vector3(76, 35, 29)]
    var rings: Array = []
    for level in levels:
        var ring: Array[Vector2] = []
        for i in range(12):
            var a := float(i) / 12.0 * TAU
            ring.append(_project_head(Vector3(cos(a) * level.y, level.x, sin(a) * level.z), yaw))
        rings.append(ring)
        _trace(ring, _dim, 1.0, true)
    for i in range(12):
        var strip: Array[Vector2] = []
        for ring in rings:
            strip.append(ring[i])
        _trace(strip, _ink if i >= 6 else _dim)
    # Visor, sensor sockets, jaw hinges and vent teeth, all attached to the rotating shell.
    _head_path([Vector3(-53,-24,-48),Vector3(-39,-38,-53),Vector3(40,-38,-53),
        Vector3(54,-24,-48),Vector3(38,-6,-57),Vector3(-38,-6,-57)], yaw, _secondary, true)
    for side in [-1, 1]:
        var eye := _project_head(Vector3(side * 28, -22, -58), yaw)
        draw_circle(eye, 10, _ink, false, 1.0)
        draw_circle(eye, 4, _accent)
        var hinge := _project_head(Vector3(side * 48, 30, -36), yaw)
        draw_circle(hinge, 10, _dim, false, 2.0)
        draw_circle(hinge, 3, _ink)
    _head_path([Vector3(-8,-8,-57), Vector3(0,15,-69), Vector3(12,21,-54), Vector3(-8,21,-54)], yaw, _ink, true)
    _head_path([Vector3(-33,34,-39),Vector3(-30,56,-36),Vector3(30,56,-36),Vector3(33,34,-39)], yaw, _secondary, true)
    for i in range(7):
        var x := -24.0 + i * 8.0
        _head_path([Vector3(x,38,-42),Vector3(x,51,-42)], yaw, _ink)
    var scan_y := 74.0 + phase * 260.0
    draw_line(Vector2(18, scan_y), Vector2(290, scan_y), Color(_secondary, 0.65), 2)
    draw_rect(Rect2(304, 60, 78, 208), _dim, false)
    _text(Vector2(314, 83), "SYNC", _accent)
    for i in range(13):
        var width := 14.0 + (sin(i * 1.7 + phase * TAU) + 1.0) * 20.0
        draw_rect(Rect2(314, 98 + i * 12, width, 5), _ink if i < 10 else _secondary)
    _text(Vector2(28, 338), "OPTIC / BUS 02", _secondary)
    _wave(Rect2(306, 286, 74, 58), 0.0, _accent)


func _project_head(point: Vector3, yaw: float) -> Vector2:
    var turned := point.rotated(Vector3.UP, yaw)
    return Vector2(155 + turned.x * 1.35, 196 + turned.y * 1.26 + turned.z * 0.17)


func _head_path(points: Array[Vector3], yaw: float, tint: Color, closed: bool = false) -> void:
    var projected: Array[Vector2] = []
    for point in points:
        projected.append(_project_head(point, yaw))
    _trace(projected, tint, 1.5, closed)


func _hand() -> void:
    _grid(Rect2(16, 52, 270, 300))
    _text(Vector2(298, 77), "MOTOR", _accent)
    _text(Vector2(298, 100), "L-05", _secondary)
    # Palm/forearm plates and five articulated fingers. Slow flex + travelling test signal.
    _trace([Vector2(95, 348),Vector2(104, 268),Vector2(91, 220),Vector2(110, 178),
        Vector2(187, 176),Vector2(207, 220),Vector2(185, 272),Vector2(196, 348)], _ink)
    _trace([Vector2(111, 254),Vector2(121, 197),Vector2(175, 194),Vector2(188, 236),Vector2(166, 266)], _secondary)
    draw_circle(Vector2(150, 231), 22, _dim, false, 2.0)
    draw_circle(Vector2(150, 231), 10, _secondary, false, 1.0)
    for i in range(4):
        var joint := Vector2(110 + i * 24, 178)
        var flex := 0.22 * sin(phase * TAU + i * 0.25)
        var lengths := [38.0, 31.0, 23.0]
        for segment in range(3):
            var direction := Vector2(sin((i - 1.5) * 0.12 + flex * segment), -cos(flex * segment))
            var next: Vector2 = joint + direction * lengths[segment] * (0.85 if i == 3 else 1.0)
            _finger_segment(joint, next, i == int(phase * 4))
            joint = next
    var thumb := Vector2(196, 225)
    var bend := sin(phase * TAU) * 12.0
    for point in [Vector2(230, 199),Vector2(248 + bend, 169),Vector2(252 + bend, 145)]:
        _finger_segment(thumb, point, false)
        thumb = point
    for i in range(4):
        draw_line(Vector2(120 + i * 17, 278), Vector2(116 + i * 22, 348), _secondary)
    for i in range(8):
        _text(Vector2(299, 138 + i * 24), "%02d %03d" % [i + 1, 780 + int(90 * sin(phase * TAU + i))], _ink)
    _text(Vector2(26, 78), "FLEX / 08s", _secondary)
    _wave(Rect2(297, 324, 84, 24), 1.0, _accent)


func _finger_segment(start: Vector2, end: Vector2, active: bool) -> void:
    var side := (end - start).normalized().orthogonal() * 6.0
    _trace([start-side, end-side, end+side, start+side], _ink if active else _dim, 1.0, true)
    draw_line(start, end, _secondary)
    draw_circle(start, 5, _accent if active else _ink, false, 1.0)


func _radar() -> void:
    var center := Vector2(198, 202)
    _grid(Rect2(30, 58, 340, 286), 28)
    for radius in [38.0, 76.0, 114.0, 140.0]:
        draw_arc(center, radius, 0, TAU, 64, _dim)
    draw_line(center - Vector2(145, 0), center + Vector2(145, 0), _dim)
    draw_line(center - Vector2(0, 145), center + Vector2(0, 145), _dim)
    var angle := phase * TAU
    for i in range(16):
        var direction := Vector2(cos(angle - i * 0.024), sin(angle - i * 0.024))
        draw_line(center, center + direction * 139.0, Color(_ink, (1.0 - i / 16.0) * 0.4))
    draw_line(center, center + Vector2(cos(angle), sin(angle)) * 140.0, _ink, 1.5)
    for spec in [Vector2(0.7, 87),Vector2(2.4, 112),Vector2(4.2, 58),Vector2(5.5, 120)]:
        var since := fposmod(angle - spec.x, TAU) / TAU
        var at: Vector2 = center + Vector2(cos(spec.x), sin(spec.x)) * spec.y
        var tint := Color(_accent, 0.2 + 0.8 * (1.0 - since))
        draw_circle(at, 4.0, tint)
        draw_arc(at, 8.0 + since * 10.0, 0, TAU, 20, Color(tint, tint.a * 0.4))
    _text(Vector2(26, 80), "RX", _accent)
    _text(Vector2(294, 80), "%03d" % int(phase * 360), _secondary)
    _text(Vector2(29, 352), "RELAY / SIGNAL TEST", _secondary)


func _network() -> void:
    _grid(Rect2(16, 54, 368, 162))
    _wave(Rect2(24, 66, 352, 58), 0.0, _ink)
    _wave(Rect2(24, 126, 352, 58), 2.3, _secondary)
    _text(Vector2(24, 210), "UPLINK 04 / ENCRYPTED", _accent)
    var messages := ["BUS.01  CHECKSUM OK", "IO.02   HANDSHAKE OK", "MEM.03  SYNC COMPLETE", "SYS.04  RELAY READY", "AUX.05  SIGNAL CLEAN"]
    for i in range(5):
        var index := (i + int(phase * 5)) % messages.size()
        _text(Vector2(24, 238 + i * 22), messages[index], _ink if i == 4 else _dim)
    for i in range(18):
        var height := 4 + int((sin(i * 1.3 + phase * TAU) + 1.0) * 6)
        draw_rect(Rect2(24 + i * 20, 356 - height, 12, height), _secondary)

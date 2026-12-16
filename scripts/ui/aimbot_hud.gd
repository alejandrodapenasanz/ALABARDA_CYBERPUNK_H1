class_name AimbotHud
extends Control
## D-083 · Presentation of the Aimbot ultimate as a hacked targeting implant (D-038 HUD language).
## - Assist ring: the real assist cone projected on screen (it shrinks if the cone does after a manual
##   release), drawn as rotating arcs with ticks, booting up with a short scan when the ultimate starts.
## - Timer: a segmented ring around the crosshair that goes dark clockwise, plus the seconds left.
## - Targets: every visible head gets a marker; heads inside the ring get corner brackets and the locked
##   one an amber frame with a spinning diamond, LOCK tag and distance.
## Only heads the controller already sees (walls occlude, no wallhack). Drawn at low resolution through
## the HUD CRT shader like CyborgDamageFx. Draws only: never aims, fires or changes energy/duration.

const FONT := preload("res://resources/art_samples/font/HomeVideo-Regular.ttf")
const CRT_SHADER := preload("res://resources/shaders/psx/hud_crt.gdshader")
const PIXEL := 2
const MAGENTA := Color(1.0, 0.31, 0.85)
const LOCK := Color(1.0, 0.78, 0.25)
const SHADOW := Color(0.04, 0.0, 0.05, 0.75)
const BOOT_S := 0.35
const BANNER_S := 1.6
const RING_ARCS := 4
const RING_GAP_DEG := 18.0
const RING_SPIN := 0.35  # rad/s
const TIMER_RADIUS := 46.0
const TIMER_SEGMENTS := 24
const BLINK_BELOW_S := 2.0
const SIZE := 16
const SMALL := 16
## Milder RGB split than the damage HUD: thin magenta strokes fall apart with the default 1.0.
const ABERRATION := 0.35

var active := false
var time_left := 0.0
var duration := 0.0
var cone_deg := 0.0
var ring_radius := 0.0
## [{pos: Vector2, inside: bool, locked: bool, distance: float}]
var markers: Array[Dictionary] = []
var age := 0.0

var _font: FontFile
var _viewport: SubViewport
var _canvas: Control
var _screen: TextureRect


func _ready() -> void:
    name = "AimbotHud"
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _font = FONT.duplicate()
    _font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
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
    material.set_shader_parameter("aberration", ABERRATION)
    _screen.material = material
    add_child(_screen)
    resized.connect(_fit_viewport)
    _fit_viewport()
    visible = false


func _fit_viewport() -> void:
    var screen := screen_size()
    _viewport.size = Vector2i(maxi(1, ceili(screen.x / PIXEL)), maxi(1, ceili(screen.y / PIXEL)))
    _viewport.canvas_transform = Transform2D.IDENTITY.scaled(Vector2.ONE / PIXEL)
    _canvas.size = screen


func screen_size() -> Vector2:
    return size if size.x > 0.0 else get_viewport_rect().size


func center() -> Vector2:
    return (screen_size() * 0.5).round()


## Called every frame by the game with the ultimate and the camera. `shown` hides it behind menus.
func sync(ultimate: UltimateController, camera: Camera3D, shown: bool = true) -> void:
    var now_active := shown and ultimate != null and camera != null and ultimate.active_id == UltimateController.AIMBOT
    if now_active and not active:
        age = 0.0
    active = now_active
    visible = active
    markers.clear()
    if not active:
        return
    time_left = ultimate.time_left
    duration = ultimate.duration
    cone_deg = ultimate.assist_cone_deg()
    ring_radius = cone_radius(camera, cone_deg)
    var origin := camera.global_position
    for head in ultimate.visible_heads:
        if not is_instance_valid(head):
            continue
        var point: Vector3 = head.aim_point()
        if camera.is_position_behind(point):
            continue
        var pos := camera.unproject_position(point)
        markers.append({"pos": pos, "inside": pos.distance_to(center()) <= ring_radius,
                "locked": head == ultimate.locked_head, "distance": origin.distance_to(point)})
    _canvas.queue_redraw()


## Screen radius of a cone of `full_deg` around the view axis (works for any FOV and aspect).
static func cone_radius(camera: Camera3D, full_deg: float) -> float:
    var basis := camera.global_basis.orthonormalized()
    var edge := (-basis.z).rotated(basis.x, deg_to_rad(full_deg) * 0.5)
    var screen_center := camera.unproject_position(camera.global_position - basis.z)
    return camera.unproject_position(camera.global_position + edge).distance_to(screen_center)


func timer_ratio() -> float:
    return clampf(time_left / duration, 0.0, 1.0) if duration > 0.0 else 0.0


func lit_segments() -> int:
    return ceili(timer_ratio() * TIMER_SEGMENTS)


func boot() -> float:
    return clampf(age / BOOT_S, 0.0, 1.0)


func _process(delta: float) -> void:
    if active:
        age += delta
        _canvas.queue_redraw()


func _paint() -> void:
    if not active:
        return
    var c := center()
    _draw_ring(c)
    _draw_timer(c)
    for marker in markers:
        _draw_marker(marker)
    _draw_labels(c)


func _draw_ring(c: Vector2) -> void:
    var b := boot()
    var eased := 1.0 - pow(1.0 - b, 3.0)
    var radius := ring_radius * lerpf(0.3, 1.0, eased)
    if b < 1.0 and int(age * 40.0) % 3 == 0:
        return  # boot flicker
    var spin := age * RING_SPIN + (1.0 - eased) * 2.0
    var span := TAU / RING_ARCS
    var gap := deg_to_rad(RING_GAP_DEG)
    for i in RING_ARCS:
        var from := spin + i * span + gap * 0.5
        _arc(c, radius, from, from + span - gap, MAGENTA, 4.0)
    # Fixed ticks on the cardinals: the frame does not spin, only the arcs do.
    for i in 4:
        var direction := Vector2.from_angle(i * PI * 0.5)
        _line(c + direction * (radius + 4.0), c + direction * (radius + 14.0), MAGENTA, 4.0)
    # Inner hairline at 70 % for a layered scope feel.
    var inner := Color(MAGENTA, 0.45)
    for i in 8:
        var from := -spin * 1.5 + i * TAU / 8.0
        _arc(c, radius * 0.7, from, from + TAU / 16.0, inner, 2.0)


func _draw_timer(c: Vector2) -> void:
    var warn := time_left < BLINK_BELOW_S and int(age * 6.0) % 2 == 0
    var lit := lit_segments()
    var step := TAU / TIMER_SEGMENTS
    for i in TIMER_SEGMENTS:
        # Clockwise from the top; the drained ones stay as a dim trace.
        var from := -PI * 0.5 + i * step + step * 0.18
        var on := i < lit and not warn
        _arc(c, TIMER_RADIUS, from, from + step * 0.64, MAGENTA if on else Color(MAGENTA, 0.2), 6.0)
    var seconds := "%04.1f" % maxf(time_left, 0.0)
    _text(c + Vector2(-_width(seconds, SIZE) * 0.5, TIMER_RADIUS + 14.0), seconds, SIZE,
            LOCK if time_left < BLINK_BELOW_S else MAGENTA)


func _draw_marker(marker: Dictionary) -> void:
    var p: Vector2 = marker.pos
    var distance: float = marker.distance
    var half := clampf(260.0 / maxf(distance, 0.1), 9.0, 30.0)
    if marker.locked:
        half += 5.0
        _brackets(p, half, LOCK)
        var spin := age * 3.0
        var points := PackedVector2Array()
        for i in 5:
            points.append(p + Vector2.from_angle(spin + i * PI * 0.5) * 6.0)
        _polyline(points, LOCK, 4.0)
        # Keep the tag clear of the timer ring while the lock sits on the crosshair.
        var clear := TIMER_RADIUS + 12.0 - p.distance_to(center())
        var tag := p + Vector2(maxf(half + 8.0, clear), -half)
        _text(tag, "LOCK", SMALL, LOCK)
        _text(tag + Vector2(0, 18), "%.1fM" % distance, SMALL, LOCK)
    elif marker.inside:
        _brackets(p, half, MAGENTA)
    else:
        var dim := Color(MAGENTA, 0.6)
        var points := PackedVector2Array([p + Vector2(0, -5), p + Vector2(5, 0), p + Vector2(0, 5),
                p + Vector2(-5, 0), p + Vector2(0, -5)])
        _polyline(points, dim, 4.0)


func _draw_labels(c: Vector2) -> void:
    var r := ring_radius
    var corner := c + Vector2(-r, -r) * 0.72
    if age < BANNER_S:
        var banner := "> AIMBOT.EXE  ONLINE"
        var shown := int(clampf(age / (BANNER_S * 0.4), 0.0, 1.0) * banner.length())
        _text(corner + Vector2(-_width(banner, SMALL) + 8.0, -6.0), banner.substr(0, shown), SMALL, MAGENTA)
    else:
        var title := "ASSIST CONE %02d" % roundi(cone_deg)
        _text(corner + Vector2(-_width(title, SMALL) + 8.0, -6.0), title, SMALL, Color(MAGENTA, 0.85))
    var inside := 0
    for marker in markers:
        if marker.inside:
            inside += 1
    var count := "TGT %02d" % inside
    _text(c + Vector2(r, r) * 0.72 + Vector2(-4.0, 16.0), count, SMALL, Color(MAGENTA, 0.85))


func _brackets(p: Vector2, half: float, color: Color) -> void:
    var leg := maxf(4.0, half * 0.45)
    for sx in [-1.0, 1.0]:
        for sy in [-1.0, 1.0]:
            var corner := p + Vector2(sx, sy) * half
            _line(corner, corner - Vector2(sx * leg, 0), color, 4.0)
            _line(corner, corner - Vector2(0, sy * leg), color, 4.0)


## Every primitive gets a dark offset copy first so it reads over bright walls, like the damage HUD.
func _arc(c: Vector2, radius: float, from: float, to: float, color: Color, width: float) -> void:
    var points := maxi(4, int(absf(to - from) * radius / 6.0))
    _canvas.draw_arc(c + Vector2(2, 2), radius, from, to, points, Color(SHADOW, SHADOW.a * color.a), width)
    _canvas.draw_arc(c, radius, from, to, points, color, width)


func _line(a: Vector2, b: Vector2, color: Color, width: float) -> void:
    _canvas.draw_line(a + Vector2(2, 2), b + Vector2(2, 2), Color(SHADOW, SHADOW.a * color.a), width)
    _canvas.draw_line(a, b, color, width)


func _polyline(points: PackedVector2Array, color: Color, width: float) -> void:
    var shadow := PackedVector2Array()
    for point in points:
        shadow.append(point + Vector2(2, 2))
    _canvas.draw_polyline(shadow, Color(SHADOW, SHADOW.a * color.a), width)
    _canvas.draw_polyline(points, color, width)


func _width(text: String, font_size: int) -> float:
    return CyborgDamageFx.char_width(font_size) * text.length()


## Fixed character grid, same as CyborgDamageFx, so the HUD fonts line up.
func _text(pos: Vector2, text: String, font_size: int, color: Color) -> void:
    var step := CyborgDamageFx.char_width(font_size)
    pos = pos.round()
    # Dark plate behind the text so it reads over targets and bright walls.
    _canvas.draw_rect(Rect2(pos + Vector2(-3, -font_size - 1), Vector2(step * text.length() + 6, font_size + 6)),
            Color(SHADOW, 0.6 * color.a))
    for i in text.length():
        if text[i] != " ":
            _canvas.draw_char(_font, pos + Vector2(i * step + 2, 2), text[i], font_size, Color(SHADOW, SHADOW.a * color.a))
            _canvas.draw_char(_font, pos + Vector2(i * step, 0), text[i], font_size, color)

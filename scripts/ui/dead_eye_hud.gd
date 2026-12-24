class_name DeadEyeHud
extends Control
## D-091 · Presentation of the Dead Eye mark-and-execute phases (firearm equipped).
## - Marks (D-099): every left click leaves a cyan hexagonal lock reticle with a magenta glitch ghost and
##   its firing order (01, 02...) on the point the shot will go to; it snaps in, rides on the target it
##   was placed on and is projected every frame. When its shot is fired it expands, glitches and goes.
## - A warm tint with a darker vignette while the player is held still (marking and burst).
## - Marking: seconds left, mark count and the LMB / Q hint. Burst: "EXECUTING".
## The classic slowdown (melee/unarmed) shows nothing here: only the target outline (UltimateController).
## Drawn at low resolution through the HUD CRT shader like AimbotHud. Draws only: never marks or fires.

const FONT := preload("res://resources/art_samples/font/HomeVideo-Regular.ttf")
const CRT_SHADER := preload("res://resources/shaders/psx/hud_crt.gdshader")
const PIXEL := 2
## D-099 · Lock reticle colours: cyan body, magenta ghost (same magenta as AimbotHud), white core.
const CYAN := Color(0.3, 1.0, 0.93)
const GHOST := Color(1.0, 0.31, 0.85, 0.6)
const CORE := Color(0.92, 1.0, 1.0)
const TEXT := Color(1.0, 0.86, 0.62)
const TINT := Color(0.62, 0.34, 0.12, 0.14)
const SHADOW := Color(0.04, 0.0, 0.02, 0.75)
const MARK_RADIUS := 12.0
const MARK_SPIN := 1.4  # rad/s
const SPAWN_S := 0.15
const BURST_S := 0.22
## Size of the firing-order tag next to each mark.
const TAG_SIZE := 16
## D-097 · Size of the texts on the full-resolution label layer (HomeVideo reads best at 20 px).
const LABEL_SIZE := 20
const LINE_STEP := 30.0
const ABERRATION := 0.35

var active := false
var executing := false
var time_left := 0.0
var mark_count := 0
## [{pos: Vector2, fired: bool, index: int}] for marks in front of the camera.
var markers: Array[Dictionary] = []
var age := 0.0
## Mark index → seconds since its shot was seen (burst animation).
var _bursts: Dictionary = {}
## Mark index → seconds since it was first seen (snap-in animation).
var _spawns: Dictionary = {}

var _viewport: SubViewport
var _canvas: Control
var _screen: TextureRect
var _labels: Control


func _ready() -> void:
    name = "DeadEyeHud"
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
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
    # D-097 · texts at full resolution over the CRT layer: inside it they were rasterised at half size
    # without antialiasing and then split by the RGB aberration, which made them unreadable.
    _labels = Control.new()
    _labels.name = "Labels"
    _labels.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _labels.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _labels.draw.connect(_paint_labels)
    add_child(_labels)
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


## Called every frame by the game with the ultimate and the camera. `shown` hides it behind menus.
func sync(ultimate: UltimateController, camera: Camera3D, shown: bool = true) -> void:
    var now_active := shown and ultimate != null and camera != null and ultimate.locks_player()
    if now_active and not active:
        age = 0.0
        _bursts.clear()
        _spawns.clear()
    active = now_active
    visible = active
    markers.clear()
    if not active:
        _bursts.clear()
        _spawns.clear()
        _labels.queue_redraw()
        return
    executing = ultimate.is_executing()
    time_left = ultimate.time_left
    mark_count = ultimate.marks.size()
    for index in range(ultimate.marks.size()):
        var mark: Dictionary = ultimate.marks[index]
        if mark.skipped:
            continue
        if not _spawns.has(index):
            _spawns[index] = 0.0
        if mark.fired and not _bursts.has(index):
            _bursts[index] = 0.0
        if mark.fired and _bursts[index] >= BURST_S:
            continue
        var point := ultimate.mark_point(mark)
        if camera.is_position_behind(point):
            continue
        markers.append({"pos": camera.unproject_position(point), "fired": mark.fired, "index": index})
    _canvas.queue_redraw()
    _labels.queue_redraw()


func _process(delta: float) -> void:
    if not active:
        return
    age += delta
    for index in _bursts:
        _bursts[index] += delta
    for index in _spawns:
        _spawns[index] += delta
    _canvas.queue_redraw()
    _labels.queue_redraw()


func _paint() -> void:
    if not active:
        return
    _draw_tint()
    for marker in markers:
        if marker.fired:
            _draw_burst(marker.pos, _bursts.get(marker.index, 0.0) / BURST_S)
        else:
            _draw_lock(marker.pos, _spawns.get(marker.index, SPAWN_S) / SPAWN_S)


## D-097 · Texts at full resolution (see _ready).
func _paint_labels() -> void:
    if active:
        _draw_labels()


func _draw_tint() -> void:
    var screen := screen_size()
    _canvas.draw_rect(Rect2(Vector2.ZERO, screen), TINT)
    # Vignette: stacked borders that darken toward the edges.
    var steps := 6
    for i in steps:
        var inset := screen.y * 0.03 * i
        var alpha := 0.05 * (steps - i) / steps
        var color := Color(0.08, 0.03, 0.0, alpha)
        var band := screen.y * 0.03
        _canvas.draw_rect(Rect2(inset, inset, screen.x - inset * 2.0, band), color)
        _canvas.draw_rect(Rect2(inset, screen.y - inset - band, screen.x - inset * 2.0, band), color)
        _canvas.draw_rect(Rect2(inset, inset + band, band, screen.y - (inset + band) * 2.0), color)
        _canvas.draw_rect(Rect2(screen.x - inset - band, inset + band, band, screen.y - (inset + band) * 2.0), color)


## D-099 · The lock reticle: a segmented hexagon that spins, a magenta ghost copy offset to the left
## (glitch), four outer ticks and a white diamond core. `t` 0→1 snaps it in from twice its size.
func _draw_lock(p: Vector2, t: float) -> void:
    var k := clampf(t, 0.0, 1.0)
    var ease_k := 1.0 - (1.0 - k) * (1.0 - k)
    var r := MARK_RADIUS * lerpf(2.2, 1.0, ease_k)
    var alpha := lerpf(0.35, 1.0, k)
    var spin := age * MARK_SPIN
    _hex(p + Vector2(2, 2), r, spin, Color(SHADOW, SHADOW.a * alpha), 5.0)
    _hex(p + Vector2(-3, 0), r, spin, Color(GHOST, GHOST.a * alpha), 3.0)
    _hex(p, r, spin, Color(CYAN, alpha), 3.0)
    for direction in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
        _canvas.draw_line(p + direction * (r + 4.0), p + direction * (r + 10.0), Color(CYAN, alpha), 3.0)
    var c := 4.0
    _canvas.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -c), p + Vector2(c, 0),
            p + Vector2(0, c), p + Vector2(-c, 0)]), Color(CORE, alpha))


## The mark's shot was fired: the hexagon flies outward and fades, cut by a magenta glitch slice.
func _draw_burst(p: Vector2, t: float) -> void:
    var k := clampf(t, 0.0, 1.0)
    var r := MARK_RADIUS * (1.0 + k * 1.6)
    _hex(p, r, age * MARK_SPIN, Color(CYAN, 1.0 - k), 3.0)
    var slice := MARK_RADIUS * (1.5 + k * 2.5)
    _canvas.draw_line(p + Vector2(-slice, -2), p + Vector2(slice, -2), Color(GHOST, (1.0 - k) * GHOST.a), 3.0)
    _canvas.draw_line(p + Vector2(-slice * 0.6, 3), p + Vector2(slice * 0.6, 3), Color(CORE, 1.0 - k), 2.0)


## Six broken edges (each drawn from 18 % to 82 %) of a hexagon of radius `r` turned by `spin`.
func _hex(p: Vector2, r: float, spin: float, color: Color, width: float) -> void:
    for i in 6:
        var from := p + Vector2.from_angle(spin + TAU * i / 6.0) * r
        var to := p + Vector2.from_angle(spin + TAU * (i + 1) / 6.0) * r
        _canvas.draw_line(from.lerp(to, 0.18), from.lerp(to, 0.82), color, width)


func _draw_labels() -> void:
    for marker in markers:
        if not marker.fired:
            _text(marker.pos + Vector2(MARK_RADIUS + 14.0, -MARK_RADIUS), order_tag(marker.index), CYAN, TAG_SIZE)
    var y := roundf(screen_size().y * 0.78)
    _caption(y, "DEAD EYE  -  FIRING" if executing else "DEAD EYE  %.1f s" % maxf(time_left, 0.0), TEXT)
    _caption(y + LINE_STEP, marks_text(mark_count), TEXT)
    if not executing:
        _caption(y + LINE_STEP * 2.0, "CLICK: mark a target     Q: fire now", Color(TEXT, 0.8))


## D-097 · Plain-language count of the shots queued.
static func marks_text(count: int) -> String:
    if count <= 0:
        return "no targets marked"
    return "1 target marked" if count == 1 else "%d targets marked" % count


## D-099 · Firing order shown next to each mark (mark index 0 → "01").
static func order_tag(index: int) -> String:
    return "%02d" % (index + 1)


func _width(text: String, font_size: int = LABEL_SIZE) -> float:
    return FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x


## D-097 · Text on the full-resolution label layer: HomeVideo at LABEL_SIZE on a dark plate, with a
## dark offset copy, so it reads over targets and bright walls.
func _text(pos: Vector2, text: String, color: Color, font_size: int = LABEL_SIZE) -> void:
    pos = pos.round()
    var width := _width(text, font_size)
    _labels.draw_rect(Rect2(pos + Vector2(-6, -font_size - 2), Vector2(width + 12, font_size + 9)),
            Color(SHADOW, 0.7 * color.a))
    _labels.draw_string(FONT, pos + Vector2(2, 2), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size,
            Color(SHADOW, SHADOW.a * color.a))
    _labels.draw_string(FONT, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


## Centred line of the caption block under the crosshair.
func _caption(y: float, text: String, color: Color) -> void:
    _text(Vector2(screen_size().x * 0.5 - _width(text) * 0.5, y), text, color)

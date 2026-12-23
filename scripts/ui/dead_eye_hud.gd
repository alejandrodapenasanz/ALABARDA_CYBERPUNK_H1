class_name DeadEyeHud
extends Control
## D-091 · Presentation of the Dead Eye mark-and-execute phases (firearm equipped).
## - Marks: every left click leaves an X hit marker on the point the shot will go to; it rides on the
##   target it was placed on and is projected every frame. When its shot is fired it bursts and goes.
## - A warm tint with a darker vignette while the player is held still (marking and burst).
## - Marking: seconds left, mark count and the LMB / Q hint. Burst: "EXECUTING".
## The classic slowdown (melee/unarmed) shows nothing here: only the target outline (UltimateController).
## Drawn at low resolution through the HUD CRT shader like AimbotHud. Draws only: never marks or fires.

const FONT := preload("res://resources/art_samples/font/HomeVideo-Regular.ttf")
const CRT_SHADER := preload("res://resources/shaders/psx/hud_crt.gdshader")
const PIXEL := 2
const MARK := Color(1.0, 0.18, 0.12)
const RIM := Color(1.0, 0.97, 0.92)
const TEXT := Color(1.0, 0.86, 0.62)
const TINT := Color(0.62, 0.34, 0.12, 0.14)
const SHADOW := Color(0.04, 0.0, 0.02, 0.75)
const MARK_HALF := 9.0
const BURST_S := 0.18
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
    active = now_active
    visible = active
    markers.clear()
    if not active:
        _bursts.clear()
        _labels.queue_redraw()
        return
    executing = ultimate.is_executing()
    time_left = ultimate.time_left
    mark_count = ultimate.marks.size()
    for index in range(ultimate.marks.size()):
        var mark: Dictionary = ultimate.marks[index]
        if mark.skipped:
            continue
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
            _draw_x(marker.pos)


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


## The hit marker: a red X with a light rim and a dark offset shadow so it reads on any background.
func _draw_x(p: Vector2) -> void:
    var h := MARK_HALF
    for pair in [[Vector2(-h, -h), Vector2(h, h)], [Vector2(-h, h), Vector2(h, -h)]]:
        _canvas.draw_line(p + pair[0] + Vector2(2, 2), p + pair[1] + Vector2(2, 2), SHADOW, 7.0)
        _canvas.draw_line(p + pair[0], p + pair[1], RIM, 7.0)
        _canvas.draw_line(p + pair[0] * 0.86, p + pair[1] * 0.86, MARK, 3.0)


## The mark's shot was fired: the X opens out and fades.
func _draw_burst(p: Vector2, t: float) -> void:
    var k := clampf(t, 0.0, 1.0)
    var color := Color(RIM, 1.0 - k)
    var inner := MARK_HALF * (0.6 + k * 1.2)
    var outer := inner + 6.0
    for direction in [Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1)]:
        _canvas.draw_line(p + direction * inner, p + direction * outer, color, 4.0)


func _draw_labels() -> void:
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


func _width(text: String) -> float:
    return FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_SIZE).x


## D-097 · Text on the full-resolution label layer: HomeVideo at LABEL_SIZE on a dark plate, with a
## dark offset copy, so it reads over targets and bright walls.
func _text(pos: Vector2, text: String, color: Color) -> void:
    pos = pos.round()
    var width := _width(text)
    _labels.draw_rect(Rect2(pos + Vector2(-6, -LABEL_SIZE - 2), Vector2(width + 12, LABEL_SIZE + 9)),
            Color(SHADOW, 0.7 * color.a))
    _labels.draw_string(FONT, pos + Vector2(2, 2), text, HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_SIZE,
            Color(SHADOW, SHADOW.a * color.a))
    _labels.draw_string(FONT, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_SIZE, color)


## Centred line of the caption block under the crosshair.
func _caption(y: float, text: String, color: Color) -> void:
    _text(Vector2(screen_size().x * 0.5 - _width(text) * 0.5, y), text, color)

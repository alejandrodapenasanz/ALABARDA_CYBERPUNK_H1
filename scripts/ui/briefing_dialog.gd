class_name BriefingDialog
extends Control
## D-087 · Part 2 · Text box of the contract intro, at the bottom of the screen. Each line appears letter by
## letter; INTERACT (F by default), Enter or a left click first completes the line, then moves to the next.
## SPACE skips the whole intro. After the last line `completed` fires; the owner then calls fade_out().
## It opens from black and closes to black. Paused with the rest of the scene when the pause menu opens.
## D-100 · Codec-style call: bottom left, a framed portrait of the speaker (an unknown client: a dark
## silhouette with a "?" over the face, scanlines, and a flicker while the line is being typed); the
## text box sits right beside it.

signal completed
signal skip_requested

const FONT := preload("res://resources/art_samples/font/HomeVideo-Regular.ttf")
const CHARS_PER_SECOND := 42.0
const FADE_S := 0.7
const BOX_COLOR := Color(0.015, 0.02, 0.025, 0.9)
const FRAME_COLOR := Color("5fb8a8")
const TEXT_COLOR := Color("e6e0cf")
const SPEAKER_COLOR := Color("5fb8a8")
const HINT_COLOR := Color("7d8a86")
## D-100 · Portrait: square, same height as the text box, at the bottom-left corner.
const MARGIN := 28.0
const BOX_HEIGHT := 122.0
const PORTRAIT_GAP := 12.0
const PORTRAIT_BG := Color(0.07, 0.24, 0.21)
const SILHOUETTE := Color(0.0, 0.01, 0.01)
const SCANLINE := Color(0.0, 0.0, 0.0, 0.35)
const GLYPH_SIZE := 64

var speaker := ""
## Shown over the speaker's face in the portrait: the client is never identified.
var portrait_glyph := "?"
var lines: Array[String] = []
var index := 0
var box: PanelContainer
var portrait: Control
var speaker_label: Label
var text_label: Label
var hint_label: Label
var fade: ColorRect
var _revealed := 0.0
var _open := false
var _closing := false
var _time := 0.0


func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    box = PanelContainer.new()
    box.name = "Box"
    box.anchor_left = 0.0
    box.anchor_right = 0.84
    box.anchor_top = 1.0
    box.anchor_bottom = 1.0
    box.offset_left = MARGIN + BOX_HEIGHT + PORTRAIT_GAP
    box.offset_top = -MARGIN - BOX_HEIGHT
    box.offset_bottom = -MARGIN
    var style := StyleBoxFlat.new()
    style.bg_color = BOX_COLOR
    style.border_color = FRAME_COLOR
    style.border_width_top = 2
    style.border_width_bottom = 1
    style.border_width_left = 1
    style.border_width_right = 1
    style.content_margin_left = 18
    style.content_margin_right = 18
    style.content_margin_top = 10
    style.content_margin_bottom = 10
    box.add_theme_stylebox_override("panel", style)
    box.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(box)
    portrait = Control.new()
    portrait.name = "Portrait"
    portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
    portrait.anchor_top = 1.0
    portrait.anchor_bottom = 1.0
    portrait.offset_left = MARGIN
    portrait.offset_right = MARGIN + BOX_HEIGHT
    portrait.offset_top = -MARGIN - BOX_HEIGHT
    portrait.offset_bottom = -MARGIN
    portrait.draw.connect(_draw_portrait)
    add_child(portrait)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 6)
    column.mouse_filter = Control.MOUSE_FILTER_IGNORE
    box.add_child(column)
    speaker_label = _label(16, SPEAKER_COLOR)
    column.add_child(speaker_label)
    text_label = _label(18, TEXT_COLOR)
    text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
    text_label.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
    column.add_child(text_label)
    hint_label = _label(13, HINT_COLOR)
    hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    hint_label.text = "F / CLICK  CONTINUE      SPACE  SKIP BRIEFING"
    column.add_child(hint_label)
    fade = ColorRect.new()
    fade.name = "Fade"
    fade.color = Color.BLACK
    fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(fade)
    box.visible = false
    portrait.visible = false


func _label(font_size: int, color: Color) -> Label:
    var label := Label.new()
    label.add_theme_font_override("font", FONT)
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", color)
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return label


## Fades in from black and starts the first line.
func open() -> void:
    index = 0
    _open = true
    _closing = false
    speaker_label.text = speaker
    fade.modulate.a = 1.0
    box.visible = true
    portrait.visible = true
    _show_line()
    create_tween().tween_property(fade, "modulate:a", 0.0, FADE_S)


func fade_out() -> void:
    _closing = true
    box.visible = false
    portrait.visible = false
    var tween := create_tween()
    tween.tween_property(fade, "modulate:a", 1.0, FADE_S)
    await tween.finished


func is_line_complete() -> bool:
    return text_label.visible_characters < 0 or text_label.visible_characters >= text_label.get_total_character_count()


## Completes the current line, or moves to the next one; after the last line, emits `completed`.
func advance() -> void:
    if not _open or _closing:
        return
    if not is_line_complete():
        text_label.visible_characters = -1
        return
    if index >= lines.size() - 1:
        _open = false
        completed.emit()
        return
    index += 1
    _show_line()


func skip() -> void:
    if not _open or _closing:
        return
    _open = false
    skip_requested.emit()


func _show_line() -> void:
    text_label.text = lines[index] if index < lines.size() else ""
    _revealed = 0.0
    text_label.visible_characters = 0


func _process(delta: float) -> void:
    _time += delta
    if portrait.visible:
        portrait.queue_redraw()
    if not _open or _closing or is_line_complete():
        return
    _revealed += delta * CHARS_PER_SECOND
    text_label.visible_characters = mini(int(_revealed), text_label.get_total_character_count())


func _unhandled_input(event: InputEvent) -> void:
    if not _open or _closing:
        return
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        advance()
        get_viewport().set_input_as_handled()
    elif event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_SPACE:
            skip()
            get_viewport().set_input_as_handled()
        elif event.is_action(InputActions.INTERACT) or event.keycode in [KEY_ENTER, KEY_KP_ENTER]:
            advance()
            get_viewport().set_input_as_handled()


## True while the current line is still being typed: the portrait flickers as if transmitting.
func is_talking() -> bool:
    return _open and not _closing and not is_line_complete()


## D-100 · The codec portrait: dark teal screen, head-and-shoulders silhouette, a "?" where the face would
## be, scanlines and a frame like the text box. While talking, the screen brightness and the glyph flicker.
func _draw_portrait() -> void:
    var side := portrait.size.x
    var flicker := 0.0
    if is_talking():
        flicker = 0.5 + 0.5 * sin(_time * 31.0) * sin(_time * 7.0)
    portrait.draw_rect(Rect2(Vector2.ZERO, portrait.size), BOX_COLOR)
    var screen := Rect2(Vector2(6, 6), portrait.size - Vector2(12, 12))
    portrait.draw_rect(screen, PORTRAIT_BG.lightened(0.08 * flicker))
    # Silhouette: shoulders (trapezoid) and head (circle), cut by the bottom of the screen.
    var cx := side * 0.5
    var bottom := screen.end.y
    portrait.draw_colored_polygon(PackedVector2Array([Vector2(cx - side * 0.38, bottom),
            Vector2(cx - side * 0.24, bottom - side * 0.26), Vector2(cx + side * 0.24, bottom - side * 0.26),
            Vector2(cx + side * 0.38, bottom)]), SILHOUETTE)
    var head_center := Vector2(cx, bottom - side * 0.47)
    portrait.draw_circle(head_center, side * 0.2, SILHOUETTE)
    portrait.draw_arc(head_center, side * 0.2, PI * 1.1, PI * 1.9, 16, Color(FRAME_COLOR, 0.55), 1.5)  # rim light
    # The unknown face.
    var glyph_width := FONT.get_string_size(portrait_glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, GLYPH_SIZE).x
    var glyph_at := (head_center + Vector2(-glyph_width * 0.5, GLYPH_SIZE * 0.36)).round()
    portrait.draw_string(FONT, glyph_at + Vector2(3, 3), portrait_glyph, HORIZONTAL_ALIGNMENT_LEFT, -1,
            GLYPH_SIZE, Color.BLACK)
    portrait.draw_string(FONT, glyph_at, portrait_glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, GLYPH_SIZE,
            FRAME_COLOR.lightened(0.25 * flicker))
    var y := screen.position.y
    while y < screen.end.y:
        portrait.draw_line(Vector2(screen.position.x, y), Vector2(screen.end.x, y), SCANLINE, 1.0)
        y += 3.0
    portrait.draw_rect(screen, FRAME_COLOR, false, 1.0)
    portrait.draw_rect(Rect2(Vector2.ZERO, portrait.size), FRAME_COLOR, false, 2.0)

class_name BriefingDialog
extends Control
## D-087 · Part 2 · Text box of the contract intro, at the bottom of the screen. Each line appears letter by
## letter; INTERACT (F by default), Enter or a left click first completes the line, then moves to the next.
## SPACE skips the whole intro. After the last line `completed` fires; the owner then calls fade_out().
## It opens from black and closes to black. Paused with the rest of the scene when the pause menu opens.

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

var speaker := ""
var lines: Array[String] = []
var index := 0
var box: PanelContainer
var speaker_label: Label
var text_label: Label
var hint_label: Label
var fade: ColorRect
var _revealed := 0.0
var _open := false
var _closing := false


func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    box = PanelContainer.new()
    box.name = "Box"
    box.anchor_left = 0.16
    box.anchor_right = 0.84
    box.anchor_top = 1.0
    box.anchor_bottom = 1.0
    box.offset_top = -150
    box.offset_bottom = -28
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
    _show_line()
    create_tween().tween_property(fade, "modulate:a", 0.0, FADE_S)


func fade_out() -> void:
    _closing = true
    box.visible = false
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

class_name PcLoginScreen
extends Control
## D-072 · Login animation on the safehouse laptop: black screen, white monospaced text, ASCII art of an
## invented corporation (KAGEMORI CYBERNETICS), the user field fills by itself, the password appears
## character by character, then a loading bar in the middle of the screen. The player types nothing.
## Drawn in a SubViewport shown on the laptop screen. Everything is laid out in BASE units (the laptop
## feed size) from the font's real metrics, and layout() keeps every line inside SAFE_RECT: tests check it.

const FONT := preload("res://resources/art_samples/font/HomeVideo-Regular.ttf")
const BASE := Vector2(636, 400)  # D-074: aspect of the laptop screen (1.59)
const MARGIN := 22.0
const SAFE_RECT := Rect2(MARGIN, MARGIN, BASE.x - MARGIN * 2.0, BASE.y - MARGIN * 2.0)

const WHITE := Color(0.93, 0.94, 0.91)
const DIM := Color(0.55, 0.57, 0.55)
const LOGO_SIZE := 15
const BODY_SIZE := 13
const SMALL_SIZE := 11

const USER := "n0mad"
const PASSWORD_LENGTH := 11
const BAR_CELLS := 30

## Timeline in seconds since the camera reached the laptop.
const HEADER_S := 0.0
const LOGO_S := 0.35
const LOGO_ROW_S := 0.15
const BOX_S := 1.1
const USER_S := 1.4
const PASSWORD_S := 1.75
const PASSWORD_CHAR_S := 0.13
const GRANTED_S := PASSWORD_S + PASSWORD_LENGTH * PASSWORD_CHAR_S + 0.25
const LOADING_S := GRANTED_S + 0.6
const LOADING_LENGTH_S := 2.0
const DONE_S := LOADING_S + LOADING_LENGTH_S + 0.35

## Original 4-row ASCII lettering, one glyph per letter (same height, rows padded per glyph).
const GLYPHS := {
    "K": [" _  __", "| |/ /", "| ' < ", "|_|\\_\\"],
    "A": ["   _   ", "  /_\\  ", " / _ \\ ", "/_/ \\_\\"],
    "G": ["  ___ ", " / __|", "| (_ |", " \\___|"],
    "E": [" ___ ", "| __|", "| _| ", "|___|"],
    "M": [" __  __ ", "|  \\/  |", "| |\\/| |", "|_|  |_|"],
    "O": ["  ___  ", " / _ \\ ", "| (_) |", " \\___/ "],
    "R": [" ___ ", "| _ \\", "|   /", "|_|_\\"],
    "I": [" ___ ", "|_ _|", " | | ", "|___|"],
}
const LOADING_STEPS := ["descifrando credenciales", "montando /dev/kgm0", "abriendo tunel 3 saltos",
    "sincronizando mercado negro", "listo"]

var time := 0.0


func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE


func reset() -> void:
    set_time(0.0)


func set_time(seconds: float) -> void:
    time = seconds
    queue_redraw()


func is_done() -> bool:
    return time >= DONE_S


static func char_width(font_size: int) -> float:
    return FONT.get_string_size("M", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x


static func logo_rows() -> PackedStringArray:
    var rows := PackedStringArray(["", "", "", ""])
    for letter in "KAGEMORI":
        for row in 4:
            rows[row] += GLYPHS[letter][row]
    return rows


## Bounds of a laid-out line in BASE units (top-left, width and font height).
static func line_rect(line: Dictionary) -> Rect2:
    var size: int = line.size
    var width := FONT.get_string_size(line.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
    return Rect2(line.pos.x, line.pos.y - FONT.get_ascent(size), width, FONT.get_height(size))


## Lines to draw at `at` seconds: {text, pos (baseline, BASE units), size, color}.
func layout(at: float) -> Array[Dictionary]:
    var lines: Array[Dictionary] = []
    if at < LOADING_S:
        _login_lines(at, lines)
    else:
        _loading_lines(at, lines)
    return lines


func _login_lines(at: float, lines: Array[Dictionary]) -> void:
    var y := MARGIN + FONT.get_ascent(SMALL_SIZE)
    var header := "KGM-BIOS 2.04  ::  NODO 7F-A3  ::  ENLACE ESTABLECIDO"
    var typed := clampi(int((at - HEADER_S) / 0.35 * header.length()), 0, header.length())
    lines.append(_line(header.substr(0, typed), Vector2(MARGIN, y), SMALL_SIZE, DIM))
    # Logo, revealed row by row and centred.
    var rows := logo_rows()
    var logo_width := rows[0].length() * char_width(LOGO_SIZE)
    var logo_x := MARGIN + (SAFE_RECT.size.x - logo_width) * 0.5
    y += 22.0
    for row in rows.size():
        y += LOGO_SIZE
        if at >= LOGO_S + row * LOGO_ROW_S:
            lines.append(_line(rows[row], Vector2(logo_x, y), LOGO_SIZE, WHITE))
    y += 20.0
    if at >= LOGO_S + rows.size() * LOGO_ROW_S:
        lines.append(_centered("C Y B E R N E T I C S", y, BODY_SIZE, WHITE))
        lines.append(_centered("// red clandestina de acceso restringido //", y + 18.0, SMALL_SIZE, DIM))
    y += 52.0
    if at >= BOX_S:
        var inner := 40
        var user := USER if at >= USER_S else ""
        var stars := clampi(int((at - PASSWORD_S) / PASSWORD_CHAR_S) + 1, 0, PASSWORD_LENGTH) if at >= PASSWORD_S else 0
        var password := "*".repeat(stars)
        var blink := fmod(at, 0.5) < 0.25
        if at < GRANTED_S:
            if stars > 0 or at >= PASSWORD_S:
                password += "_" if blink else " "
            elif user != "":
                user += "_" if blink else " "
        var box_x := MARGIN + (SAFE_RECT.size.x - (inner + 2) * char_width(BODY_SIZE)) * 0.5
        var step := BODY_SIZE + 9.0
        for text in ["+" + "-".repeat(inner) + "+", _field("USUARIO", user, inner), _field("CLAVE", password, inner),
                "+" + "-".repeat(inner) + "+"]:
            lines.append(_line(text, Vector2(box_x, y), BODY_SIZE, WHITE))
            y += step
    if at >= GRANTED_S:
        lines.append(_centered("> ACCESO CONCEDIDO <" if fmod(at - GRANTED_S, 0.3) < 0.2 else "", y + 10.0, BODY_SIZE, WHITE))
    else:
        lines.append(_centered("canal cifrado :: traza 0% :: 3 saltos proxy", SAFE_RECT.end.y - 4.0, SMALL_SIZE, DIM))


func _loading_lines(at: float, lines: Array[Dictionary]) -> void:
    var progress := clampf((at - LOADING_S) / LOADING_LENGTH_S, 0.0, 1.0)
    # Uneven steps, like a real transfer.
    var shown := floorf(pow(progress, 1.35) * BAR_CELLS)
    var percent := int(round(shown / BAR_CELLS * 100.0))
    var centre_y := BASE.y * 0.5
    var spinner := "|/-\\"[int(at * 10.0) % 4] if progress < 1.0 else "*"
    lines.append(_centered("[ %s ] CARGANDO ENTORNO" % spinner, centre_y - 26.0, BODY_SIZE, WHITE))
    var bar := "[" + "#".repeat(int(shown)) + ".".repeat(BAR_CELLS - int(shown)) + "] %3d%%" % percent
    lines.append(_centered(bar, centre_y + 4.0, BODY_SIZE, WHITE))
    var step: String = LOADING_STEPS[mini(int(progress * (LOADING_STEPS.size() - 1)), LOADING_STEPS.size() - 1)]
    lines.append(_centered("> " + step, centre_y + 30.0, SMALL_SIZE, DIM))


func _field(label: String, value: String, inner: int) -> String:
    var text := "  %-7s : %s" % [label, value]
    return "|" + text + " ".repeat(maxi(inner - text.length(), 0)) + "|"


func _line(text: String, pos: Vector2, size: int, color: Color) -> Dictionary:
    return {"text": text, "pos": pos, "size": size, "color": color}


func _centered(text: String, baseline: float, size: int, color: Color) -> Dictionary:
    var width := FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
    return _line(text, Vector2(MARGIN + (SAFE_RECT.size.x - width) * 0.5, baseline), size, color)


func _draw() -> void:
    var k := size.y / BASE.y
    draw_rect(Rect2(Vector2.ZERO, size), Color.BLACK)
    for line in layout(time):
        if line.text == "":
            continue
        var at: Vector2 = line.pos * k
        var font_size := int(round(line.size * k))
        var glow: Color = line.color
        glow.a = 0.16
        draw_string(FONT, at + Vector2(k, 0), line.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, glow)
        draw_string(FONT, at, line.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, line.color)
    # CRT scanlines over the whole screen.
    var gap := 3.0 * k
    var y := 0.0
    while y < size.y:
        draw_rect(Rect2(0, y, size.x, k), Color(0, 0, 0, 0.22))
        y += gap

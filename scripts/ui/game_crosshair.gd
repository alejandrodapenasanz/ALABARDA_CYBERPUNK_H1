class_name GameCrosshair
extends "res://addons/customizableCrosshair/crosshair/crosshair.gd"
## D-065. Both the HUD and pause preview inherit the supplied scene. Store only
## player overrides so changes in the game's Inspector remain the default.

const LABELS := {
    "color": "COLOR", "lineStyle": "ESTILO", "size": "LONGITUD", "thickness": "GROSOR",
    "gap": "SEPARACIÓN", "dot": "PUNTO CENTRAL", "outline": "CONTORNO",
    "outlineThickness": "GROSOR DEL BORDE", "tStyle": "FORMA DE T", "dynamic": "DINÁMICA",
}
const COLORS := [Color("88f4ff"), Color.WHITE, Color("8aff69"), Color("ffda55"),
        Color("ff607a"), Color("ff89eb"), Color("ff994d")]
const COLOR_NAMES := ["CIAN", "BLANCO", "VERDE", "AMARILLO", "ROJO", "ROSA", "NARANJA"]
const STYLES := ["LÍNEA", "FLECHA", "FLECHA INV."]
const LIMITS := {"size": Vector2(1, 24), "thickness": Vector2(1, 8),
        "gap": Vector2(0, 20), "outlineThickness": Vector2(1, 4)}

var _defaults: Dictionary
var _motion := 0.0


func _ready() -> void:
    super._ready()
    _defaults = crosshairConfig.duplicate()


static func accepts(key: String, value: Variant) -> bool:
    if key == "color":
        return value is Color and COLORS.has(value)
    if key == "lineStyle":
        return value is int and value >= 0 and value < STYLES.size()
    if LIMITS.has(key):
        return value is float and value >= LIMITS[key].x and value <= LIMITS[key].y
    return LABELS.has(key) and value is bool


func apply(overrides: Dictionary) -> void:
    var config := _defaults.merged(overrides, true)
    if config != crosshairConfig:
        set_motion(0.0)
        get_crosshair_settings(config)


func adjust(overrides: Dictionary, key: String, direction: int) -> void:
    var value: Variant = crosshairConfig[key]
    if key == "color":
        value = COLORS[posmod(COLORS.find(value) + direction, COLORS.size())]
    elif key == "lineStyle":
        value = posmod(value + direction, STYLES.size())
    elif LIMITS.has(key):
        value = clampf(value + direction, LIMITS[key].x, LIMITS[key].y)
    else:
        value = not value
    if value == _defaults[key]:
        overrides.erase(key)
    else:
        overrides[key] = value


func value_text(key: String) -> String:
    var value: Variant = crosshairConfig[key]
    if key == "color":
        var index := COLORS.find(value)
        return COLOR_NAMES[index] if index >= 0 else "#" + value.to_html(false).to_upper()
    if key == "lineStyle":
        return STYLES[value]
    if LIMITS.has(key):
        return "%s px" % String.num(value, 1)
    return "SÍ" if value else "NO"


func set_motion(amount: float) -> void:
    var next := clampf(amount, 0.0, 1.0) if crosshairDynamic else 0.0
    if is_equal_approx(next, _motion):
        return
    _motion = next
    if _motion > 0.0:
        update_dynamic_offset(_motion)
    else:
        # Version 1.2.1 skips zero offsets. Restore the four lines on standstill.
        for line in get_children():
            line.position = Vector2.ZERO

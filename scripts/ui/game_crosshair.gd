class_name GameCrosshair
extends "res://addons/customizableCrosshair/crosshair/crosshair.gd"
## D-065. Both the HUD and pause preview inherit the supplied scene. Store only
## player overrides so changes in the game's Inspector remain the default.

const LABELS := {
    "color": "COLOR", "lineStyle": "ESTILO", "size": "LONGITUD", "thickness": "GROSOR",
    "gap": "SEPARACIÓN", "dot": "PUNTO CENTRAL", "outline": "CONTORNO",
    "outlineThickness": "GROSOR DEL BORDE", "tStyle": "FORMA DE T",
    "horizontalLines": "BARRAS TRANSVERSALES", "horizontalLinesPosition": "POSICIÓN BARRAS",
    "horizontalLinesThickness": "GROSOR BARRAS", "horizontalLinesLength": "LONGITUD BARRAS",
    "dynamic": "DINÁMICA",
}
const COLORS := [Color("88f4ff"), Color.WHITE, Color("8aff69"), Color("ffda55"),
        Color("ff607a"), Color("ff89eb"), Color("ff994d"), Color("59ff00")]
const COLOR_NAMES := ["CIAN", "BLANCO", "VERDE", "AMARILLO", "ROJO", "ROSA", "NARANJA", "LIMA"]
const STYLES := ["LÍNEA", "FLECHA", "FLECHA INV."]
const LIMITS := {"size": Vector2(0, 60), "thickness": Vector2(1, 16),
        "gap": Vector2(0, 48), "outlineThickness": Vector2(1, 4),
        "horizontalLinesPosition": Vector2(-32, 96), "horizontalLinesThickness": Vector2(0, 16),
        "horizontalLinesLength": Vector2(0, 96)}

## Presets use the addon's own config keys. Each is a starting point for the same editor.
const PRESETS := {
    "CLÁSICA": {},
    "BARRAS XL": {"color": Color("59ff00"), "thickness": 11.0, "size": 48.0, "gap": 34.0,
            "dot": false, "outline": true, "outlineThickness": 2.0, "horizontalLines": true,
            "horizontalLinesPosition": 0.0, "horizontalLinesThickness": 0.0, "horizontalLinesLength": 0.0,
            "lineStyle": 0, "tStyle": false, "dynamic": false},
    "BARRAS": {"color": Color("59ff00"), "thickness": 3.0, "size": 10.0, "gap": 7.0,
            "dot": false, "horizontalLines": true},
    "PUNTO": {"color": Color.WHITE, "thickness": 4.0, "size": 0.0, "dot": true},
    "T": {"color": Color("ffda55"), "size": 8.0, "tStyle": true, "dot": false},
    "FLECHA": {"color": Color("ff607a"), "lineStyle": 1, "thickness": 5.0, "size": 9.0, "dot": false},
    "INVERSA": {"color": Color("ff89eb"), "lineStyle": 2, "thickness": 5.0, "size": 9.0, "dot": false},
}

var _defaults: Dictionary
var _motion := 0.0


func _ready() -> void:
    super._ready()
    _defaults = crosshairConfig.duplicate()
    _sync_lines()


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
        _sync_lines()


func _sync_lines() -> void:
    # Even a zero-length Line2D can leave its outline visible.
    for line in get_children():
        line.visible = crosshairSize > 0.0 and (line != TopLineRef or not crosshairTStyle)


func preset_name() -> String:
    for preset in PRESETS:
        if crosshairConfig == _defaults.merged(PRESETS[preset], true):
            return preset
    return "PERSONAL"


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
        if key.begins_with("horizontalLines") and value == 0.0:
            return "AUTO"
        return "%s px" % String.num(value)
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

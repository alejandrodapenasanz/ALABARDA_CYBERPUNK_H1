class_name ScreenLoop
extends RefCounted
## D-051 · Looping GIF on a safehouse screen, converted to a sprite sheet by
## tools/art/prepare_screen_displays.py (Godot does not import GIF). One unshaded material whose
## UV window steps through the sheet with the original per-frame durations. Decorative only.

const DIR := "res://resources/local_experiments/screen_displays/"
const MANIFEST := DIR + "screen_displays.json"

var material: StandardMaterial3D
var columns := 1
var rows := 1
var ends: PackedFloat32Array = []
var loop_s := 1.0
var phase_s := 0.0
var frame := -1


## Returns null when the sheet or its manifest is missing (the caller keeps its fallback feed).
static func create(sheet_name: String, phase: float = 0.0) -> ScreenLoop:
    if not FileAccess.file_exists(MANIFEST):
        return null
    var parsed = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
    if not parsed is Dictionary or not parsed.get("sheets", {}).has(sheet_name):
        return null
    var info: Dictionary = parsed.sheets[sheet_name]
    var path: String = DIR + String(info.sheet)
    if not ResourceLoader.exists(path):
        return null
    var loop := ScreenLoop.new()
    loop.columns = int(info.columns)
    loop.rows = int(info.rows)
    var total := 0.0
    for duration in info.durations_s:
        total += float(duration)
        loop.ends.append(total)
    loop.loop_s = maxf(total, 0.001)
    loop.phase_s = phase
    loop.material = StandardMaterial3D.new()
    loop.material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    loop.material.albedo_texture = load(path)
    loop.material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
    loop.material.uv1_scale = Vector3(1.0 / loop.columns, 1.0 / loop.rows, 1.0)
    loop.advance(0.0)
    return loop


func advance(seconds: float) -> void:
    var t := fposmod(seconds + phase_s, loop_s)
    var index := ends.bsearch(t, false)
    index = clampi(index, 0, ends.size() - 1)
    if index == frame:
        return
    frame = index
    material.uv1_offset = Vector3(float(index % columns) / columns, float(floori(float(index) / columns)) / rows, 0.0)

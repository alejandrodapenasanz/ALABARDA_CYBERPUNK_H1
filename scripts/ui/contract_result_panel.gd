class_name ContractResultPanel
extends Control
## B6 · H21 · Breakdown shown after a won contract: base pay, every secondary objective (achieved with its
## bonus, or missed), total, credits after payment, time and kills. Y2K industrial software look, HomeVideo
## (A-003, D-020 terminal reference); layout provisional, not approved art. Read-only: the payment was
## already saved by the victory transaction. F / ENTER returns to the safehouse early.

signal continue_requested

const HOME_VIDEO := preload("res://resources/art_samples/font/HomeVideo-Regular.ttf")

var text := ""
var _body: Label


func _ready() -> void:
    visible = false
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var panel := Panel.new()
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.03, 0.03, 0.02, 0.93)
    style.border_color = Color("ffcf6a")
    style.set_border_width_all(2)
    panel.add_theme_stylebox_override("panel", style)
    panel.position = Vector2(260, 130)
    panel.size = Vector2(760, 440)
    panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(panel)
    _body = Label.new()
    _body.position = Vector2(28, 20)
    _body.add_theme_font_override("font", HOME_VIDEO)
    _body.add_theme_font_size_override("font_size", 20)
    _body.add_theme_color_override("font_color", Color("ffe9b0"))
    panel.add_child(_body)


## `breakdown` = ContractConfig.payout(); `config` names the missed objectives too.
func show_result(run: ContractRun, config: ContractConfig, breakdown: Dictionary, credits_after: int, saved: bool) -> void:
    var lines := PackedStringArray(["CONTRATO YAKUZA COMPLETADO  //  %s" % DifficultyProfile.load_profile(run.difficulty_id).display_name, ""])
    lines.append("PAGO BASE ................................ %6d cr" % int(breakdown.get("base", 0)))
    var paid := {}
    for entry in breakdown.get("bonuses", []):
        paid[entry.id] = entry.amount
    for objective in config.objectives:
        if paid.has(objective.id):
            lines.append("[OK] %-34s %+6d cr" % [objective.display_name, int(paid[objective.id])])
        else:
            lines.append("[X]  %-34s %6s" % [objective.display_name, "—"])
    lines.append("")
    lines.append("TOTAL .................................... %6d cr" % int(breakdown.get("total", 0)))
    lines.append("CRÉDITOS: %d%s" % [credits_after, "" if saved else "   (NO SE PUDO GUARDAR)"])
    var seconds := int(run.elapsed_s())
    lines.append("TIEMPO %02d:%02d   ·   BAJAS %d" % [seconds / 60, seconds % 60, run.kills])
    lines.append("")
    lines.append("TROFEO DEL JEFE EN LA VITRINA · SHURIKENS: arma futura (no jugable)")
    lines.append("F / ENTER: volver a la guarida")
    text = "\n".join(lines)
    _body.text = text
    visible = true


func _input(event: InputEvent) -> void:
    if not visible or not event is InputEventKey or not event.pressed or event.echo:
        return
    if event.keycode == KEY_F or event.keycode == KEY_ENTER:
        get_viewport().set_input_as_handled()
        continue_requested.emit()

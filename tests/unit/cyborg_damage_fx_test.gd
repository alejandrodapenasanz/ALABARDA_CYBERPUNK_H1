extends GdUnitTestSuite
## D-076 · Cyborg ASCII damage feedback: every hit opens an ASCII error window that stays inside the safe
## area, never covers the aiming area nor the low-health panel, shows the integrity after the hit; no
## effect without real damage; WARNING panel at <= 40 % and DANGER at <= 20 %.

const SCREEN := Vector2(1280, 720)


func _fx() -> CyborgDamageFx:
    var fx: CyborgDamageFx = auto_free(CyborgDamageFx.new())
    fx.size = SCREEN
    return fx


func _hit(type: StringName, amount: float) -> DamageInfo:
    var info := DamageInfo.new()
    info.damage_type = type
    info.amount = amount
    return info


func _all_texts(fx: CyborgDamageFx) -> String:
    return "\n".join(fx.layout().map(func(line): return line.text))


func test_no_effect_without_damage() -> void:
    var fx := _fx()
    fx.on_damaged(_hit(DamageInfo.HITSCAN, 0.0), 0.0, 100.0)
    assert_int(fx.popups.size()).is_equal(0)
    assert_int(fx.layout().size()).is_equal(0)


func test_windows_stay_inside_and_away_from_aim_and_warning() -> void:
    var types := [DamageInfo.HITSCAN, DamageInfo.PROJECTILE, DamageInfo.MELEE, DamageInfo.ENVIRONMENT]
    for round_index in 30:
        var fx := _fx()
        for i in CyborgDamageFx.MAX_POPUPS + 2:
            fx.on_damaged(_hit(types[(round_index + i) % types.size()], 9.0), 9.0, 100.0)
        assert_int(fx.popups.size()).is_less_equal(CyborgDamageFx.MAX_POPUPS)
        fx._process(CyborgDamageFx.TYPE_S + 0.05)  # fully typed
        for popup in fx.popups:
            var rect := Rect2(popup.pos, popup.size)
            assert_bool(fx.safe_rect().encloses(rect)).override_failure_message("%s outside" % rect).is_true()
            assert_bool(rect.intersects(fx.aim_rect())).override_failure_message("%s over aim" % rect).is_false()
            assert_bool(rect.intersects(fx.warning_rect())).override_failure_message("%s over warning" % rect).is_false()
        for line in fx.layout():
            if line.text == "":
                continue
            var rect := CyborgDamageFx.line_rect(line)
            assert_bool(fx.safe_rect().encloses(rect)).override_failure_message(
                    "'%s' %s outside" % [line.text, rect]).is_true()
            assert_bool(rect.intersects(fx.aim_rect())).override_failure_message(
                    "'%s' %s over aim" % [line.text, rect]).is_false()


func test_window_shows_integrity_after_the_hit_and_then_fades() -> void:
    var fx := _fx()
    fx.set_health(100.0, 100.0)
    fx.on_damaged(_hit(DamageInfo.MELEE, 18.0), 18.0, 100.0)
    fx._process(CyborgDamageFx.TYPE_S + 0.05)
    var texts := _all_texts(fx)
    assert_str(texts).contains("SISTEMA")
    assert_str(texts).contains(" 82%")
    fx._process(CyborgDamageFx.POPUP_LIFE)
    assert_int(fx.popups.size()).is_equal(0)


func test_low_health_warning_panel() -> void:
    var fx := _fx()
    fx.set_health(41.0, 100.0)
    assert_str(_all_texts(fx)).not_contains("WARNING")
    fx.set_health(40.0, 100.0)
    fx._time = CyborgDamageFx.PANEL_BOOT_S + 0.1  # booted
    var texts := _all_texts(fx)
    assert_str(texts).contains("WARNING")
    assert_str(texts).contains("SALUD BAJA :: INTEGRIDAD 40%")
    fx.set_health(20.0, 100.0)
    texts = _all_texts(fx)
    assert_str(texts).contains("DANGER")
    assert_str(texts).contains("INTEGRIDAD CRITICA :: 20%")
    assert_bool(fx.safe_rect().encloses(fx.warning_rect())).is_true()
    assert_bool(fx.warning_rect().intersects(fx.aim_rect())).is_false()
    for line in fx.layout():
        if line.text != "":
            assert_bool(fx.warning_rect().encloses(CyborgDamageFx.line_rect(line))).override_failure_message(
                    "'%s' outside the panel" % line.text).is_true()
    fx.set_health(100.0, 100.0)
    assert_int(fx.layout().size()).is_equal(0)


func test_chevron_from_behind_stays_clear_of_aim_and_panel() -> void:
    var fx := _fx()
    fx.set_health(10.0, 100.0)
    fx._direction_left = 1.0
    for angle in [PI, -PI * 0.9, PI * 0.9, 0.0, PI * 0.5, -PI * 0.5]:
        fx._direction_angle = angle
        var rect := CyborgDamageFx.line_rect(fx._direction_line(SCREEN))
        assert_bool(fx.safe_rect().encloses(rect)).is_true()
        assert_bool(rect.intersects(fx.aim_rect())).is_false()
        assert_bool(rect.intersects(fx.warning_rect())).override_failure_message("%s at %.2f" % [rect, angle]).is_false()

extends GdUnitTestSuite
## D-076 · Cyborg ASCII damage feedback: every hit opens an ASCII error window that stays inside the safe
## area, never covers the aiming area nor the persistent windows, shows the integrity after the hit; no
## effect without real damage; one persistent window more every 10 % below 50 % (1 at 50 %, 5 at 10 %), DANGER from 20 %.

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
    assert_str(texts).contains("SYSTEMS")
    assert_str(texts).contains(" 82%")
    fx._process(CyborgDamageFx.POPUP_LIFE)
    assert_int(fx.popups.size()).is_equal(0)


func test_one_more_window_every_10_percent_below_50() -> void:
    var fx := _fx()
    var expected := {100: 0, 51: 0, 50: 1, 41: 1, 40: 2, 30: 3, 21: 3, 20: 4, 11: 4, 10: 5, 1: 5, 0: 5}
    for health in expected:
        fx.set_health(float(health), 100.0)
        assert_int(fx.panel_count()).override_failure_message("health %d" % health).is_equal(expected[health])
    fx.set_health(50.0, 100.0)
    fx._time = CyborgDamageFx.PANEL_BOOT_S + 0.1  # booted
    var texts := _all_texts(fx)
    assert_str(texts).contains("WARNING")
    assert_str(texts).contains("LOW HEALTH :: INTEGRITY 50%")
    assert_str(texts).not_contains("ATTENTION")
    fx.set_health(20.0, 100.0)
    assert_bool(fx.danger()).is_true()
    assert_str(_all_texts(fx)).contains("CRITICAL INTEGRITY :: 20%")
    fx.set_health(100.0, 100.0)
    assert_int(fx.layout().size()).is_equal(0)


func test_windows_stay_in_their_slots_clear_of_aim_and_each_other() -> void:
    var fx := _fx()
    fx.set_health(5.0, 100.0)
    fx._time = CyborgDamageFx.PANEL_BOOT_S + 0.1
    var rects := fx.visible_panel_rects()
    assert_int(rects.size()).is_equal(5)
    for i in rects.size():
        # The hatched feet hang 6 px under each window.
        assert_bool(fx.safe_rect().encloses(rects[i].grow_side(SIDE_BOTTOM, 6.0))).override_failure_message("slot %d" % i).is_true()
        assert_bool(rects[i].intersects(fx.aim_rect())).override_failure_message("slot %d over aim" % i).is_false()
        assert_float(rects[i].position.y).override_failure_message("slot %d over the HUD text" % i).is_greater(215.0)
        for j in range(i + 1, rects.size()):
            assert_bool(rects[i].grow(8.0).intersects(rects[j])).override_failure_message("slots %d %d" % [i, j]).is_false()
    for line in fx.layout():
        if line.text == "":
            continue
        var rect := CyborgDamageFx.line_rect(line)
        var inside := false
        for panel in rects:
            inside = inside or panel.encloses(rect)
        assert_bool(inside).override_failure_message("'%s' %s outside its window" % [line.text, rect]).is_true()
    # Hit windows still fit around the five persistent ones, never on top of them.
    for round_index in 20:
        fx.clear()
        for i in CyborgDamageFx.MAX_POPUPS:
            fx.on_damaged(_hit(DamageInfo.MELEE, 0.5), 0.5, 100.0)
        for popup in fx.popups:
            var popup_rect := Rect2(popup.pos, popup.size)
            assert_bool(fx.safe_rect().encloses(popup_rect)).is_true()
            assert_bool(popup_rect.intersects(fx.aim_rect())).is_false()
            for panel in rects:
                assert_bool(popup_rect.intersects(panel)).override_failure_message("%s over %s" % [popup_rect, panel]).is_false()


func test_chevrons_hug_the_aim_area_clear_of_every_window() -> void:
    var fx := _fx()
    fx.set_health(5.0, 100.0)
    fx._direction_left = 1.0
    for angle in [PI, -PI * 0.9, PI * 0.9, 0.0, PI * 0.5, -PI * 0.5]:
        fx._direction_angle = angle
        var rect := CyborgDamageFx.line_rect(fx._direction_line(SCREEN))
        assert_bool(fx.safe_rect().encloses(rect)).is_true()
        assert_bool(rect.intersects(fx.aim_rect())).is_false()
        assert_float(rect.get_center().distance_to(SCREEN * 0.5)).is_less(260.0)
        for panel in fx.visible_panel_rects():
            assert_bool(rect.intersects(panel)).override_failure_message("%s at %.2f" % [rect, angle]).is_false()


func test_screen_glitch_grows_as_health_drops_and_spikes_on_hits() -> void:
    var fx := _fx()
    var expected := {100: 0.0, 60: 0.0, 50: 0.0, 40: 0.2, 25: 0.5, 10: 0.8, 0: 1.0}
    for health in expected:
        fx.set_health(float(health), 100.0)
        assert_float(fx.glitch_level()).override_failure_message("health %d" % health).is_equal_approx(expected[health], 0.001)
    fx.set_health(100.0, 100.0)
    assert_float(fx.hit_glitch()).is_equal(0.0)
    fx.on_damaged(_hit(DamageInfo.HITSCAN, 10.0), 10.0, 100.0)  # a hit glitches even at high health
    assert_float(fx.hit_glitch()).is_greater(0.3)
    fx._process(0.5)  # a frame hitch does not swallow the glitch
    assert_float(fx.hit_glitch()).is_greater(0.0)
    for frame in int(ceil((CyborgDamageFx.HIT_GLITCH_S + 0.05) * 60.0)):
        fx._process(1.0 / 60.0)
    assert_float(fx.hit_glitch()).is_equal(0.0)

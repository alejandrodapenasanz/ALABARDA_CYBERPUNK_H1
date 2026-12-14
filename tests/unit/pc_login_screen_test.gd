extends GdUnitTestSuite
## D-072 · Laptop login animation: nothing ever leaves the laptop screen (every laid-out line stays inside
## the safe area at every moment), the ASCII lettering is regular, the user fills by itself, the password
## grows one character at a time and the loading bar sits in the middle and reaches 100 %.

const STEP := 0.05


func _screen() -> PcLoginScreen:
    var screen: PcLoginScreen = auto_free(PcLoginScreen.new())
    return screen


func _texts(screen: PcLoginScreen, at: float) -> String:
    return "\n".join(screen.layout(at).map(func(line): return line.text))


func test_every_line_stays_inside_the_screen_for_the_whole_animation() -> void:
    var screen := _screen()
    var at := 0.0
    while at <= PcLoginScreen.DONE_S + 0.5:
        for line in screen.layout(at):
            if line.text == "":
                continue
            var rect := PcLoginScreen.line_rect(line)
            assert_bool(PcLoginScreen.SAFE_RECT.encloses(rect)).override_failure_message(
                    "t=%.2f '%s' %s outside %s" % [at, line.text, rect, PcLoginScreen.SAFE_RECT]).is_true()
        at += STEP


func test_ascii_lettering_rows_have_the_same_width() -> void:
    var rows := PcLoginScreen.logo_rows()
    assert_int(rows.size()).is_equal(4)
    for row in rows:
        assert_int(row.length()).is_equal(rows[0].length())
    for letter in PcLoginScreen.GLYPHS:
        var glyph: Array = PcLoginScreen.GLYPHS[letter]
        for row in glyph:
            assert_int(String(row).length()).override_failure_message(letter).is_equal(String(glyph[0]).length())


func test_user_fills_by_itself_then_password_grows_one_character_at_a_time() -> void:
    var screen := _screen()
    assert_str(_texts(screen, PcLoginScreen.USER_S - 0.05)).not_contains(PcLoginScreen.USER)
    assert_str(_texts(screen, PcLoginScreen.USER_S + 0.01)).contains(PcLoginScreen.USER)
    var previous := 0
    for i in PcLoginScreen.PASSWORD_LENGTH:
        var stars := _texts(screen, PcLoginScreen.PASSWORD_S + i * PcLoginScreen.PASSWORD_CHAR_S + 0.01).count("*")
        assert_int(stars).is_equal(previous + 1)
        previous = stars
    assert_str(_texts(screen, PcLoginScreen.GRANTED_S + 0.05)).contains("ACCESO CONCEDIDO")


func test_loading_bar_is_centred_and_reaches_100() -> void:
    var screen := _screen()
    var bar: Dictionary = screen.layout(PcLoginScreen.LOADING_S + PcLoginScreen.LOADING_LENGTH_S + 0.1)[1]
    assert_str(bar.text).contains("100%")
    var rect := PcLoginScreen.line_rect(bar)
    assert_float(rect.get_center().x).is_equal_approx(PcLoginScreen.BASE.x * 0.5, 1.0)
    assert_float(rect.get_center().y).is_equal_approx(PcLoginScreen.BASE.y * 0.5, 12.0)
    assert_bool(screen.is_done()).is_false()
    screen.set_time(PcLoginScreen.DONE_S)
    assert_bool(screen.is_done()).is_true()

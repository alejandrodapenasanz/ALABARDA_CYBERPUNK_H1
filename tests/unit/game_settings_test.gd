extends GdUnitTestSuite
## B7 · H22 · GameSettings: defaults on a missing or corrupt file, save/reload round trip, every value
## clamped or rejected, option stepping, key remapping without duplicates or reserved keys, resets and
## application to the InputMap (restored after each test).

const Fixture = preload("res://tests/support/save_fixture.gd")

var dir := ""


func before_test() -> void:
    dir = Fixture.new_dir("game_settings")


func after_test() -> void:
    GameSettings.defaults().apply_bindings()
    GameSettings.current = null
    Fixture.cleanup(dir)


func _path() -> String:
    return GameSettings.path_for_save(Fixture.path_in(dir))


func test_crosshair_overrides_validate_each_key_and_preserve_palette_colors() -> void:
    var settings := GameSettings.load_from(_path())
    assert_bool(settings.crosshair.is_empty()).is_true()
    for color in GameCrosshair.COLORS:
        settings.crosshair = {"color": color, "thickness": 4.0, "lineStyle": 2, "dot": false}
        assert_bool(settings.save()).is_true()
        var saved := GameSettings.load_from(_path())
        assert_that(saved.crosshair).is_equal(settings.crosshair)
    var config := ConfigFile.new()
    config.set_value("crosshair", "size", -5.0)
    config.set_value("crosshair", "gap", 100.0)
    config.set_value("crosshair", "lineStyle", 3)
    config.set_value("crosshair", "color", "blue")
    config.set_value("crosshair", "outline", "false")
    config.set_value("crosshair", "unknown", true)
    config.set_value("crosshair", "tStyle", true)
    assert_int(config.save(_path())).is_equal(OK)
    assert_that(GameSettings.load_from(_path()).crosshair).is_equal({"tStyle": true})


func test_missing_file_gives_defaults_and_first_launch() -> void:
    var settings := GameSettings.load_from(_path())
    assert_bool(settings.first_launch).is_true()
    assert_float(settings.mouse_sensitivity).is_equal(1.0)
    assert_float(settings.fov).is_equal(75.0)
    assert_bool(settings.psx_enabled).is_true()
    assert_bool(settings.help_visible).is_true()
    assert_bool(settings.captions).is_true()
    assert_str(settings.key_name(InputActions.INTERACT)).is_equal("F")
    assert_bool(FileAccess.file_exists(_path())).is_false()  # loading never writes
    assert_str(_path().get_file()).is_equal("settings.cfg")
    assert_str(_path().get_base_dir()).is_equal(Fixture.path_in(dir).get_base_dir())


func test_round_trip() -> void:
    var settings := GameSettings.load_from(_path())
    settings.set_sensitivity(1.75)
    settings.set_volume(0.3)
    settings.set_fov(90)
    settings.set_window_mode("fullscreen")
    settings.set_resolution(Vector2i(1920, 1080))
    settings.psx_enabled = false
    settings.help_visible = false
    settings.captions = false
    assert_str(settings.remap(InputActions.INTERACT, KEY_G)).is_equal("OK")
    assert_bool(settings.save()).is_true()
    var loaded := GameSettings.load_from(_path())
    assert_bool(loaded.first_launch).is_false()
    assert_float(loaded.mouse_sensitivity).is_equal(1.75)
    assert_float(loaded.master_volume).is_equal(0.3)
    assert_float(loaded.fov).is_equal(90.0)
    assert_str(loaded.window_mode).is_equal("fullscreen")
    assert_that(loaded.resolution).is_equal(Vector2i(1920, 1080))
    assert_bool(loaded.psx_enabled or loaded.help_visible or loaded.captions).is_false()
    assert_int(loaded.bindings[InputActions.INTERACT]).is_equal(KEY_G)


func test_invalid_values_are_clamped_or_ignored() -> void:
    var settings := GameSettings.defaults()
    assert_float(settings.set_sensitivity(99.0)).is_equal(3.0)
    assert_float(settings.set_sensitivity(-1.0)).is_equal(0.25)
    assert_float(settings.set_sensitivity(NAN)).is_equal(0.25)
    assert_float(settings.set_volume(2.0)).is_equal(1.0)
    assert_float(settings.set_fov(10)).is_equal(60.0)
    assert_float(settings.set_fov("wide")).is_equal(60.0)
    assert_str(settings.set_window_mode("borderless")).is_equal("windowed")
    assert_that(settings.set_resolution(Vector2i(123, 45))).is_equal(Vector2i(1280, 720))


func test_corrupt_or_tampered_file_falls_back_to_defaults() -> void:
    Fixture.write_text(_path(), "this is not a config file [[[")
    var settings := GameSettings.load_from(_path())
    assert_float(settings.fov).is_equal(75.0)
    Fixture.write_text(_path(), "[options]\nfov=500\nmaster_volume=\"loud\"\npsx_enabled=3\n[bindings]\ninteract=70\nheal=70\n")
    var tampered := GameSettings.load_from(_path())
    assert_float(tampered.fov).is_equal(100.0)
    assert_float(tampered.master_volume).is_equal(0.8)
    assert_bool(tampered.psx_enabled).is_true()
    # two actions on one key → whole binding table back to defaults
    assert_dict(tampered.bindings).is_equal(GameSettings.default_bindings())


func test_stepping_options() -> void:
    var settings := GameSettings.defaults()
    settings.step("mouse_sensitivity", 1)
    assert_float(settings.mouse_sensitivity).is_equal(1.25)
    settings.step("fov", -1)
    assert_float(settings.fov).is_equal(70.0)
    settings.step("master_volume", 1)
    settings.step("master_volume", 1)
    settings.step("master_volume", 1)
    assert_float(settings.master_volume).is_equal(1.0)
    settings.step("window_mode", 1)
    assert_str(settings.window_mode).is_equal("fullscreen")
    settings.step("resolution", -1)
    assert_that(settings.resolution).is_equal(Vector2i(1920, 1080))
    settings.step("captions", 1)
    assert_bool(settings.captions).is_false()
    assert_bool(settings.step("god_mode", 1)).is_false()
    settings.reset_options()
    assert_float(settings.fov).is_equal(75.0)
    assert_bool(settings.captions).is_true()


func test_remapping_rejects_duplicates_reserved_and_mouse_actions() -> void:
    var settings := GameSettings.defaults()
    assert_str(settings.remap(InputActions.RELOAD, KEY_F)).is_equal("IN_USE:interact")
    assert_str(settings.remap(InputActions.RELOAD, KEY_ESCAPE)).is_equal("RESERVED")
    assert_str(settings.remap(InputActions.RELOAD, KEY_F10)).is_equal("RESERVED")
    assert_str(settings.remap(InputActions.FIRE, KEY_K)).is_equal("NOT_REMAPPABLE")
    assert_str(settings.remap(InputActions.RELOAD, KEY_R)).is_equal("OK")  # its own key again
    assert_str(settings.remap(InputActions.RELOAD, KEY_T)).is_equal("OK")
    assert_int(settings.bindings[InputActions.RELOAD]).is_equal(KEY_T)
    settings.reset_bindings()
    assert_int(settings.bindings[InputActions.RELOAD]).is_equal(KEY_R)


func test_bindings_reach_the_input_map_and_keep_mouse_events() -> void:
    var settings := GameSettings.defaults()
    settings.remap(InputActions.MOVE_FORWARD, KEY_UP)
    settings.apply_bindings()
    var up := InputEventKey.new()
    up.keycode = KEY_UP
    var w := InputEventKey.new()
    w.keycode = KEY_W
    assert_bool(up.is_action(InputActions.MOVE_FORWARD)).is_true()
    assert_bool(w.is_action(InputActions.MOVE_FORWARD)).is_false()
    var click := InputEventMouseButton.new()
    click.button_index = MOUSE_BUTTON_LEFT
    assert_bool(click.is_action(InputActions.FIRE)).is_true()
    GameSettings.defaults().apply_bindings()
    assert_bool(w.is_action(InputActions.MOVE_FORWARD)).is_true()

extends GdUnitTestSuite
## D-100 · Contract intro as a codec call: the client's portrait (a silhouette with a "?") at the bottom
## left, the text box right beside it, and the YUBITSUME briefing text.


func test_portrait_sits_bottom_left_with_the_text_beside_it() -> void:
	var dialog := BriefingDialog.new()
	dialog.lines = ["One.", "Two."] as Array[String]
	add_child(dialog)
	var portrait: Control = dialog.get_node("Portrait")
	assert_object(portrait).is_not_null()
	assert_bool(portrait.visible).is_false()  # hidden until the call opens
	assert_float(portrait.anchor_left).is_equal(0.0)
	assert_float(portrait.anchor_top).is_equal(1.0)
	assert_float(portrait.offset_left).is_equal(BriefingDialog.MARGIN)
	assert_float(portrait.offset_bottom).is_equal(dialog.box.offset_bottom)  # same baseline as the text box
	assert_float(portrait.offset_top).is_equal(dialog.box.offset_top)  # same height
	assert_float(portrait.offset_right - portrait.offset_left).is_equal(BriefingDialog.BOX_HEIGHT)  # square
	assert_float(dialog.box.anchor_left).is_equal(0.0)
	assert_float(dialog.box.offset_left).is_greater(portrait.offset_right)  # text right beside it
	assert_str(dialog.portrait_glyph).is_equal("?")
	dialog.open()
	assert_bool(portrait.visible).is_true()
	assert_bool(dialog.is_talking()).is_true()  # first line being typed: the portrait flickers
	dialog.advance()
	assert_bool(dialog.is_talking()).is_false()
	dialog.free()


func test_briefing_tells_the_yubitsume_story() -> void:
	var text := " ".join(ContractBriefing.LINES)
	assert_int(ContractBriefing.LINES.size()).is_equal(5)
	assert_str(text).contains("Kuroda")
	assert_str(text).contains("Four lieutenants. Four fingers.")
	assert_str(text).contains("bathhouse")
	assert_str(text).contains("tower")

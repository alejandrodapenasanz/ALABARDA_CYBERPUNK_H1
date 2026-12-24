extends GdUnitTestSuite
## D-097 · Readable ultimate texts: plain-language counts and a full-resolution label layer over the CRT
## layer of the Aimbot and Dead Eye HUDs, in HomeVideo at 20 px.


func test_aimbot_counts_heads_in_plain_words() -> void:
	assert_str(AimbotHud.heads_text(0)).is_equal("no head inside the ring")
	assert_str(AimbotHud.heads_text(1)).is_equal("1 head inside the ring")
	assert_str(AimbotHud.heads_text(3)).is_equal("3 heads inside the ring")


func test_dead_eye_counts_marks_in_plain_words() -> void:
	assert_str(DeadEyeHud.marks_text(0)).is_equal("no targets marked")
	assert_str(DeadEyeHud.marks_text(1)).is_equal("1 target marked")
	assert_str(DeadEyeHud.marks_text(4)).is_equal("4 targets marked")


## D-099 · Each Dead Eye lock reticle shows its firing order.
func test_dead_eye_marks_show_their_firing_order() -> void:
	assert_str(DeadEyeHud.order_tag(0)).is_equal("01")
	assert_str(DeadEyeHud.order_tag(9)).is_equal("10")


func test_texts_are_drawn_outside_the_low_res_crt_layer() -> void:
	for hud in [AimbotHud.new(), DeadEyeHud.new()]:
		add_child(hud)
		var labels: Control = hud.get_node("Labels")
		assert_object(labels).is_not_null()
		assert_object(labels.get_parent()).is_same(hud)  # not inside the LowRes SubViewport
		assert_int(labels.get_index()).is_greater(hud.get_node("Crt").get_index())  # drawn on top
		assert_int(hud.LABEL_SIZE).is_equal(20)
		hud.free()

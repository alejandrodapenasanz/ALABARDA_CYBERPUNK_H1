extends GdUnitTestSuite
## The configured F5 scene must use the same approved core as all gameplay regressions.

const World = preload("res://tests/gameplay/support/test_world.gd")
const Main = preload("res://scripts/main.gd")

var game: Main


func before_test() -> void:
    World.release_all()
    var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
    game = auto_free(scene.instantiate())
    game.capture_mouse_on_start = false
    add_child(game)
    for frame in range(15):
        await get_tree().physics_frame


func after_test() -> void:
    World.release_all()


func test_default_scene_uses_shared_player_and_interaction() -> void:
    assert_str(game.scene_file_path).is_equal("res://scenes/main.tscn")
    assert_bool(game.player is PlayerController).is_true()
    assert_int(get_tree().get_nodes_in_group("player").size()).is_equal(1)
    game.player.global_position = Vector3(-4, 0.91, 6)
    game.player.look(Vector2.ZERO)
    for frame in range(3):
        await get_tree().physics_frame
    assert_bool(game.player.try_interact()).is_true()
    assert_bool(game.console.is_on).is_true()
    assert_int(game.console.interaction_count).is_equal(1)


func test_default_scene_health_damage_and_regen_update_hud() -> void:
    game.player.health.auto_process = false
    game.player.take_damage(30)
    assert_float(game.health_bar.value).is_equal(70.0)
    assert_str(game.health_label.text).is_equal("SALUD  70 / 100")
    game.player.health.advance(5.0)
    game.player.health.advance(6.0)
    assert_float(game.health_bar.value).is_equal(100.0)
    assert_str(game.health_label.text).is_equal("SALUD  100 / 100")


func test_default_scene_shot_reaches_target_and_updates_feedback() -> void:
    var targets: Array[TargetDummy] = []
    for child in game.get_children():
        if child is TargetDummy:
            targets.append(child)
    assert_int(targets.size()).is_equal(3)
    var target := targets[0]
    game.player.global_position = target.global_position + Vector3(0, 0.91, 4)
    game.player.camera.look_at(target.global_position + Vector3(0, 0.8, 0))
    for frame in range(2):
        await get_tree().physics_frame
    game.player.weapon.animation_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
    assert_bool(game.player.fire()).is_true()
    game.player.weapon.animation_player.advance(0.05)
    assert_float(target.health.health).is_equal(target.max_health - game.player.weapon.damage)
    assert_str(game.hud_feedback.text).contains("IMPACTO CUERPO")
    assert_float(game.player.health.health).is_equal(100.0)


func test_six_ground_weapons_are_reachable_with_f_and_equip_selected_slot() -> void:
    var pickups: Array[WeaponPickup] = []
    for node in game.get_children():
        if node is WeaponPickup:
            pickups.append(node)
    assert_int(pickups.size()).is_equal(6)
    for pickup in pickups:
        var id := pickup.weapon_id
        var existing := game.player.weapon_slots.loadout.find(id)
        if existing >= 0 and existing != game.player.weapon_slots.equipped_slot:
            game.player.select_slot(existing)
        await _settle_weapon()
        var selected := game.player.weapon_slots.selected_slot
        game.player.global_position = pickup.global_position + Vector3(0, 0.91, 1.4)
        game.player.rotation = Vector3.ZERO
        game.player.camera.rotation = Vector3.ZERO
        game.player.pitch = 0
        var to_pickup := pickup.global_position + Vector3(0, 0.18, 0) - game.player.camera.global_position
        var pitch := atan2(to_pickup.y, Vector2(to_pickup.x, to_pickup.z).length())
        game.player.look(Vector2(0, -pitch / game.player.config.mouse_sensitivity))
        for frame in range(3):
            await get_tree().physics_frame
        assert_bool(game.player.try_interact()).is_true()
        assert_int(game.player.weapon_slots.equipped_slot).is_equal(selected)
        assert_str(String(game.player.weapon.data.id)).is_equal(String(id))
        await _settle_weapon()
        await get_tree().process_frame
        assert_bool(is_instance_valid(pickup)).is_false()


func test_ultimate_selector_updates_name_and_prompt_for_each_ability() -> void:
    for id in UltimateController.ORDER:
        assert_bool(game.player.ultimate.set_equipped(id)).is_true()
        assert_str(game.ultimate_text()).contains(UltimateController.NAMES[id])
    game.player.global_position = Vector3(-12, 0.91, 6)
    game.player.look(Vector2.ZERO)
    for frame in range(3):
        await get_tree().physics_frame
    assert_bool(game.player.try_interact()).is_true()
    assert_str(game.hud_feedback.text).contains("DEAD EYE")


func _settle_weapon() -> void:
    for frame in range(120):
        if not game.player.weapon_slots.is_busy():
            return
        await get_tree().process_frame

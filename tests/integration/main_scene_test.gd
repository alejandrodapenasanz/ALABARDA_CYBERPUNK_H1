extends GdUnitTestSuite
## The configured F5 scene must use the same approved core as all gameplay regressions.

const World = preload("res://tests/support/test_world.gd")
const Main = preload("res://scripts/main.gd")
const Fixture = preload("res://tests/support/save_fixture.gd")

var game: Main
## B4 · Every instance uses an isolated save folder (never the real user://saves/progress.json).
var save_dir := ""


func before_test() -> void:
    World.release_all()
    save_dir = Fixture.new_dir("main_scene")
    var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
    game = auto_free(scene.instantiate())
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    add_child(game)
    for frame in range(15):
        await get_tree().physics_frame


func after_test() -> void:
    World.release_all()
    Fixture.cleanup(save_dir)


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
    assert_str(game.health_label.text).is_equal("HEALTH  70 / 100")
    game.player.health.advance(5.0)
    game.player.health.advance(6.0)
    assert_float(game.health_bar.value).is_equal(100.0)
    assert_str(game.health_label.text).is_equal("HEALTH  100 / 100")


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
    assert_str(game.hud_feedback.text).contains("HIT BODY")
    assert_float(game.player.health.health).is_equal(100.0)


func test_every_ground_weapon_is_reachable_with_f_and_equip_selected_slot() -> void:
    var pickups: Array[WeaponPickup] = []
    for node in game.get_children():
        if node is WeaponPickup:
            pickups.append(node)
    assert_int(pickups.size()).is_equal(WeaponSlots.CATALOG_ORDER.size() + 3)
    var pending := WeaponSlots.CATALOG_ORDER.duplicate()
    pending.append_array(WeaponSlots.extra_range_pistols())
    pending.append_array(WeaponSlots.RANGE_DEAGLES.keys())  # D-106
    for pickup in pickups:
        var id := pickup.weapon_id
        assert_bool(pending.has(id)).is_true()
        pending.erase(id)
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
        assert_str(String(game.player.weapon_slots.loadout[selected])).is_equal(String(id))
        if WeaponSlots.RANGE_PISTOLS.has(id):
            assert_str(String(game.player.weapon.data.id)).is_equal("pistol_suppressed")
            assert_str(game.player.weapon.data.pistol_model).is_equal(String(id).to_upper())
        elif WeaponSlots.RANGE_DEAGLES.has(id):  # D-106 · same deagle, other supplied model
            assert_str(String(game.player.weapon.data.id)).is_equal("deagle")
            assert_str(game.player.weapon.data.deagle_model).is_equal("PS1")
        else:
            assert_str(String(game.player.weapon.data.id)).is_equal(String(id))
        await _settle_weapon()
        await get_tree().process_frame
        assert_bool(is_instance_valid(pickup)).is_false()
    assert_int(pending.size()).is_equal(0)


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


func test_aimbot_hud_shows_cone_timer_and_lock_only_while_active() -> void:
    var hud: AimbotHud = game.aimbot_hud
    var player := game.player
    player.health.invulnerable = true  # the arena turret must not end the ultimate by killing us
    player.global_position = Vector3(0, 0.91, 0)
    player.rotation = Vector3(0, deg_to_rad(8), 0)
    player.camera.rotation = Vector3.ZERO
    player.pitch = 0
    await get_tree().process_frame
    assert_bool(hud.visible).is_false()
    player.ultimate.set_equipped(UltimateController.AIMBOT)
    player.energy.set_energy(150.0)
    assert_bool(player.activate_ultimate()).is_true()
    for frame in range(20):
        await get_tree().physics_frame
    await get_tree().process_frame
    assert_bool(hud.visible).is_true()
    # The ring is the real 30° assist cone: tan(15°) / tan(fov / 2) of half the view height.
    var camera := player.camera
    var expected := tan(deg_to_rad(15.0)) / tan(deg_to_rad(camera.fov * 0.5)) * hud.get_viewport_rect().size.y * 0.5
    assert_float(hud.ring_radius).is_equal_approx(expected, 1.0)
    var locked := hud.markers.filter(func(m: Dictionary) -> bool: return m.locked)
    assert_int(locked.size()).is_equal(1)
    assert_bool(locked[0].inside).is_true()
    assert_int(hud.markers.size()).is_equal(player.ultimate.visible_heads.size())
    var lit := hud.lit_segments()
    assert_int(lit).is_between(1, AimbotHud.TIMER_SEGMENTS)
    player.ultimate.time_left = player.ultimate.duration * 0.5
    await get_tree().process_frame
    assert_int(hud.lit_segments()).is_equal(AimbotHud.TIMER_SEGMENTS / 2)
    game.pause_menu.visible = true
    await get_tree().process_frame
    hud.sync(player.ultimate, camera, game.crosshair.visible)
    assert_bool(hud.visible).is_false()
    game.pause_menu.visible = false
    hud.sync(player.ultimate, camera, game.crosshair.visible)
    assert_bool(hud.visible).is_true()
    player.ultimate.end()
    await get_tree().process_frame
    assert_bool(hud.visible).is_false()
    assert_int(hud.markers.size()).is_equal(0)


func _settle_weapon() -> void:
    for frame in range(120):
        if not game.player.weapon_slots.is_busy():
            return
        await get_tree().process_frame


func test_b3_sector_three_archetypes_patrol_on_baked_navigation() -> void:
    assert_object(game.sector).is_not_null()
    var ids := {}
    for enemy in game.sector.enemies:
        ids[enemy.archetype.id] = true
        assert_int(enemy.state()).is_equal(EnemyBrain.State.PATROL)
    assert_int(game.sector.enemies.size()).is_equal(4)
    assert_bool(ids.has(&"squishy") and ids.has(&"ranged") and ids.has(&"tank")).is_true()
    assert_int(game.navigation.navigation_mesh.get_polygon_count()).is_greater(0)
    var starts: Array[Vector3] = []
    for enemy in game.sector.enemies:
        starts.append(enemy.global_position)
    var moved := 0
    for frame in range(300):
        await get_tree().physics_frame
        moved = 0
        for i in range(starts.size()):
            if game.sector.enemies[i].global_position.distance_to(starts[i]) > 0.75:
                moved += 1
        if moved == starts.size():
            break
    assert_int(moved).is_equal(starts.size())
    for enemy in game.sector.enemies:
        assert_bool(enemy.route_failed_flag).is_false()
        assert_float(enemy.global_position.z).is_less(-20.0)  # still inside the sector


func test_b3_security_layout_and_alarm_does_not_persist_across_retry() -> void:
    var network: SecurityNetwork = game.sector.network
    assert_int(network.cameras.size()).is_equal(3)
    assert_int(network.panels.size()).is_equal(2)
    assert_int(network.enemies.size()).is_equal(4)
    for camera in network.cameras:
        assert_object(network.camera_links.get(camera)).is_not_null()
    assert_str(game.stealth_text()).is_equal("STEALTH · HIDDEN")
    var panel: AlarmPanel = network.panels[0]
    panel.config = panel.config.duplicate()
    panel.config.alarm_arm_s = 0.05
    assert_bool(panel.arm(null)).is_true()
    for frame in range(10):
        await get_tree().physics_frame
    assert_bool(network.general_alarm).is_true()
    assert_str(game.stealth_text()).contains("LOST")
    for enemy in network.enemies:
        assert_bool(enemy.brain.general_alarm).is_true()
    # retry = a new instance of the level scene (what the death restart reloads): clean security state
    var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
    game.queue_free()
    await get_tree().process_frame
    game = auto_free(scene.instantiate())
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    add_child(game)
    for frame in range(5):
        await get_tree().physics_frame
    var fresh: SecurityNetwork = game.sector.network
    assert_bool(fresh.general_alarm).is_false()
    assert_int(fresh.general_alarm_count).is_equal(0)
    for p in fresh.panels:
        assert_int(p.state).is_equal(AlarmPanel.State.IDLE)
    for camera in fresh.cameras:
        assert_int(camera.state).is_not_equal(SecurityCamera.State.DISABLED)
    for enemy in fresh.enemies:
        assert_bool(enemy.brain.general_alarm).is_false()
    assert_str(game.stealth_text()).is_equal("STEALTH · HIDDEN")


func test_b3_sector_cameras_see_their_area_and_panels_are_reachable() -> void:
    var network: SecurityNetwork = game.sector.network
    var map := game.get_world_3d().navigation_map
    for panel in network.panels:
        var approach := panel.approach_point()
        var path := NavigationServer3D.map_get_path(map, Vector3(0, 0, -34), approach, true)
        assert_bool(path.is_empty()).is_false()
        assert_float(Vector2(path[path.size() - 1].x - approach.x, path[path.size() - 1].z - approach.z).length()) \
                .is_less(Enemy.ROUTE_TOLERANCE)
    for camera in network.cameras:
        camera.auto_process = false
        camera.yaw_offset = 0.0
    for camera in network.cameras:
        var look := Vector3(-sin(camera.base_yaw), 0, -cos(camera.base_yaw))
        var spot := camera.global_position + look * 6.0
        game.player.global_position = Vector3(spot.x, 1.0, spot.z)
        for frame in range(2):
            await get_tree().physics_frame
        var seen := false
        for i in range(180):
            camera.yaw_offset = 0.0
            camera.step(1.0 / 60.0)
            if camera.state == SecurityCamera.State.ALERT:
                seen = true
                break
        assert_bool(seen).override_failure_message("camera at %s does not see its area" % camera.global_position) \
                .is_true()

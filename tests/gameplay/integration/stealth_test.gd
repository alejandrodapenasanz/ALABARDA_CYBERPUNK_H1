extends GdUnitTestSuite
## H11 · Stealth in a physics world: real weapon/footstep noise with limited propagation and wall
## attenuation, breaking contact behind cover (memory → search → conditioned return, no instant
## reset), reacquisition during the search and a new clue cancelling it. Enemies stepped at 60 Hz.

const World = preload("res://tests/gameplay/support/test_world.gd")
const SQUISHY := preload("res://resources/enemies/squishy.tres")
const DT := 1.0 / 60.0
const S := EnemyBrain.State

var world: World
var player: PlayerController


func before_test() -> void:
    World.release_all()
    WorldClock.reset()
    world = auto_free(World.new())
    add_child(world)
    world.add_floor()


func after_test() -> void:
    World.release_all()


func _frames(count: int) -> void:
    for i in range(count):
        await get_tree().physics_frame


func _steps(enemies: Array, seconds: float) -> void:
    for i in range(int(round(seconds / DT))):
        for enemy in enemies:
            enemy.step(DT)


func _spawn_player(pos: Vector3) -> void:
    player = world.spawn_player(pos)
    await _frames(10)


func _face(enemy: Enemy, point: Vector3) -> void:
    var to := point - enemy.global_position
    enemy.rotation.y = atan2(-to.x, -to.z)


func _fire_equipped() -> void:
    var weapon := player.weapon
    weapon.animation_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
    assert_bool(player.fire()).is_true()
    weapon.animation_player.advance(0.2)


func _equip(slot: int) -> void:
    if player.weapon_slots.equipped_slot != slot:
        player.select_slot(slot)
    for frame in range(90):
        if player.weapon != null and not player.weapon.attack_machine.is_busy():
            return
        await get_tree().process_frame


func test_suppressed_pistol_is_heard_close_but_not_far_and_revolver_carries() -> void:
    await _spawn_player(Vector3(0, 1.0, 0))
    var near := world.spawn_enemy(SQUISHY, Vector3(-4, 0, 3))
    var far := world.spawn_enemy(SQUISHY, Vector3(9, 0, 6))
    await _frames(2)
    for enemy in [near, far]:
        _face(enemy, enemy.global_position + Vector3(0, 0, 5))  # both look away: only hearing counts
    await _equip(1)
    assert_str(String(player.weapon.data.id)).is_equal("pistol_suppressed")
    var noises: Array = []
    player.noise_emitted.connect(func(_o: Vector3, radius: float, kind: StringName): noises.append([radius, kind]))
    _fire_equipped()
    assert_array(noises).is_not_empty()
    assert_str(String(noises[0][1])).is_equal("weapon")
    assert_float(noises[0][0]).is_equal(6.0)
    assert_int(near.state()).is_equal(S.INVESTIGATE)
    assert_int(far.state()).is_equal(S.PATROL)
    assert_vector(near.brain.investigate_target).is_equal_approx(player.global_position, Vector3.ONE * 0.01)
    assert_bool(player.pick_up_weapon(&"revolver")).is_true()
    await _equip(player.weapon_slots.selected_slot)
    _fire_equipped()
    assert_int(far.state()).is_equal(S.INVESTIGATE)


func test_wall_attenuates_noise_between_source_and_listener() -> void:
    await _spawn_player(Vector3(0, 1.0, 0))
    var open := world.spawn_enemy(SQUISHY, Vector3(-4.5, 0, 0))
    var walled := world.spawn_enemy(SQUISHY, Vector3(4.5, 0, 0))
    world.add_block(Vector3(2.2, 1.5, 0), Vector3(0.4, 3, 4))
    await _frames(2)
    for enemy in [open, walled]:
        _face(enemy, enemy.global_position + Vector3(0, 0, 5))
    # 6 m suppressed shot: 4.5 m away is heard in the open, through the wall the radius halves to 3 m
    assert_int(player.make_noise(6.0, NoiseEvents.WEAPON)).is_equal(2)
    assert_int(open.state()).is_equal(S.INVESTIGATE)
    assert_int(walled.state()).is_equal(S.PATROL)
    player.make_noise(12.0, NoiseEvents.WEAPON)  # louder: heard even through the wall
    assert_int(walled.state()).is_equal(S.INVESTIGATE)


func test_walking_is_quiet_and_sprinting_is_heard() -> void:
    await _spawn_player(Vector3(0, 1.0, 0))
    var enemy := world.spawn_enemy(SQUISHY, Vector3(0, 0, 5))
    await _frames(2)
    enemy.rotation.y = 0.0  # looks to -Z... toward the player, so turn it away:
    _face(enemy, Vector3(0, 0, 20))
    var kinds: Array = []
    player.noise_emitted.connect(func(_o: Vector3, radius: float, kind: StringName): kinds.append([kind, radius]))
    Input.action_press(InputActions.MOVE_LEFT)
    await _frames(40)
    Input.action_release(InputActions.MOVE_LEFT)
    await _frames(5)
    assert_bool(kinds.any(func(k): return k[0] == NoiseEvents.STEP and k[1] == 1.5)).is_true()
    assert_int(enemy.state()).is_equal(S.PATROL)  # 1.5 m steps at ~5 m are not heard
    Input.action_press(InputActions.SPRINT)
    Input.action_press(InputActions.MOVE_RIGHT)
    await _frames(30)
    World.release_all()
    assert_bool(kinds.any(func(k): return k[0] == NoiseEvents.STEP and k[1] == 8.0)).is_true()
    assert_int(enemy.state()).is_equal(S.INVESTIGATE)


func test_break_contact_behind_cover_then_search_and_conditioned_return() -> void:
    await _spawn_player(Vector3(0, 1.0, -6))
    world.add_block(Vector3(0, 1.5, -12), Vector3(10, 3, 0.6))  # cover wall far behind the player
    var enemy := world.spawn_enemy(SQUISHY, Vector3(0, 0, 0), [Vector3(0, 0, 0), Vector3(6, 0, 0)])
    await _frames(2)
    _face(enemy, player.global_position)
    _steps([enemy], 1.5)
    assert_int(enemy.state()).is_equal(S.COMBAT)
    var seen_at := enemy.brain.last_known_position
    var history_before := enemy.brain.history.size()
    player.global_position = Vector3(0, 1.0, -16)  # dash/sprint behind the wall: line of sight broken
    await get_tree().process_frame
    _steps([enemy], 0.3)
    assert_int(enemy.state()).is_equal(S.COMBAT)  # memory: still hunts, no instant reset
    assert_float(enemy.brain.last_known_position.distance_to(seen_at)).is_less(0.01)
    # it chases the last known point and, at most memory_s later, searches around it
    var searched := false
    for i in range(int((SQUISHY.memory_s + 0.2) / DT)):
        enemy.step(DT)
        if enemy.state() == S.SEARCH:
            searched = true
            break
    assert_bool(searched).is_true()
    assert_vector(enemy.brain.search_center).is_equal_approx(seen_at, Vector3.ONE * 0.01)
    _steps([enemy], SQUISHY.search_s + 0.5)
    assert_int(enemy.state()).is_not_equal(S.COMBAT)
    var returned := false
    for i in range(int(20.0 / DT)):
        enemy.step(DT)
        if enemy.state() == S.PATROL:
            returned = true
            break
    assert_bool(returned).is_true()
    assert_int(enemy.brain.alert_level).is_equal(1)
    var path := enemy.brain.history.slice(history_before)
    assert_bool(path.has(Vector2i(S.COMBAT, S.SEARCH))).is_true()
    assert_bool(path.has(Vector2i(S.SEARCH, S.RETURN))).is_true()
    assert_bool(path.has(Vector2i(S.RETURN, S.PATROL))).is_true()


func _lose_contact(enemy: Enemy) -> void:
    player.global_position = Vector3(0, 1.0, -16)
    await get_tree().process_frame
    for i in range(int((SQUISHY.memory_s + 1.0) / DT)):
        enemy.step(DT)
        if enemy.state() == S.SEARCH:
            return


func test_reacquisition_during_search_and_new_clue_cancels_it() -> void:
    await _spawn_player(Vector3(0, 1.0, -6))
    world.add_block(Vector3(0, 1.5, -12), Vector3(10, 3, 0.6))
    var enemy := world.spawn_enemy(SQUISHY, Vector3(0, 0, 0))
    await _frames(2)
    _face(enemy, player.global_position)
    _steps([enemy], 1.5)
    await _lose_contact(enemy)
    assert_int(enemy.state()).is_equal(S.SEARCH)
    _steps([enemy], 1.0)
    assert_float(enemy.brain.awareness).is_greater_equal(SQUISHY.search_awareness_floor - 0.001)
    # the player steps back into view during the search: reacquired faster than a first contact
    var offset := Vector3(3, 0.9, 3)
    player.global_position = enemy.global_position + offset
    await get_tree().process_frame
    var fresh_ticks := SQUISHY.detect_time_at(offset.length()) / DT
    var ticks := 0
    while enemy.state() != S.COMBAT and ticks < 120:
        _face(enemy, player.global_position)
        enemy.step(DT)
        ticks += 1
    assert_int(enemy.state()).is_equal(S.COMBAT)
    assert_float(float(ticks)).is_less(fresh_ticks * 0.6)
    # lose it again; a noise elsewhere cancels the new search and it walks to the new clue
    await _lose_contact(enemy)
    assert_int(enemy.state()).is_equal(S.SEARCH)
    var clue := Vector3(-9, 0.9, 4)
    assert_bool(enemy.hear_noise(clue, 30.0, NoiseEvents.WEAPON, null)).is_true()
    assert_int(enemy.state()).is_equal(S.INVESTIGATE)
    assert_vector(enemy.brain.investigate_target).is_equal_approx(clue, Vector3.ONE * 0.01)
    var start := enemy.global_position.distance_to(clue)
    _steps([enemy], 1.5)
    assert_float(enemy.global_position.distance_to(clue)).is_less(start - 1.5)


func test_dead_enemy_stops_listening() -> void:
    await _spawn_player(Vector3(0, 1.0, 0))
    var enemy := world.spawn_enemy(SQUISHY, Vector3(0, 0, 3))
    await _frames(2)
    enemy.health.apply_damage(DamageInfo.create(500.0, DamageInfo.HITSCAN, player))
    assert_bool(get_tree().get_nodes_in_group(NoiseEvents.LISTENER_GROUP).has(enemy)).is_false()
    assert_bool(enemy.hear_noise(player.global_position, 50.0, NoiseEvents.WEAPON, player)).is_false()
    assert_int(enemy.state()).is_equal(S.DEAD)

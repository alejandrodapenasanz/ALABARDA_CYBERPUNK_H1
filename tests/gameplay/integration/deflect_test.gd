extends GdUnitTestSuite
## H07 · Katana deflect stance (D-033): only while right click is held with the katana, only
## deflectable bullets from the front cone; the bullet flies toward the crosshair and its damage
## is credited to the player. Projectiles are stepped manually (no physics frame in between).

const World = preload("res://tests/gameplay/support/test_world.gd")

var world: World
var player: PlayerController


func before_test() -> void:
    World.release_all()
    world = auto_free(World.new())
    add_child(world)
    world.add_floor()
    player = world.spawn_player()
    await _frames(15)


func after_test() -> void:
    World.release_all()


func _frames(count: int) -> void:
    for i in range(count):
        await get_tree().physics_frame


func _equip_katana() -> void:
    player.select_slot(0)
    for frame in range(60):
        if not player.weapon.attack_machine.is_busy():
            break
        await get_tree().process_frame


func _shoot_at_player(from: Vector3, deflectable: bool = true) -> DamageProjectile:
    var shot := DamageProjectile.new()
    shot.deflectable = deflectable
    world.add_child(shot)
    var target := player.global_position + Vector3(0, 0.6, 0)
    shot.launch(from, target - from, DamageInfo.create(8.0, DamageInfo.PROJECTILE, null))
    return shot


func _fly(shot: DamageProjectile, steps: int = 90) -> void:
    for i in range(steps):
        if not is_instance_valid(shot) or shot.finished:
            return
        shot.step(1.0 / 60.0)


func test_katana_stance_deflects_front_bullet_toward_crosshair() -> void:
    await _equip_katana()
    var dummy := TargetDummy.new()
    dummy.max_health = 500.0
    world.add_child(dummy)
    dummy.global_position = Vector3(0, 0, -12)
    await _frames(2)
    var shot := _shoot_at_player(Vector3(0, 1.5, -6))
    var signals := []
    player.projectile_deflected.connect(func(p: DamageProjectile): signals.append(p))
    player.set_secondary_held(true)
    assert_bool(player.is_deflecting()).is_true()
    _fly(shot, 200)
    assert_float(player.health.health).is_equal(100.0)
    assert_int(signals.size()).is_equal(1)
    assert_float(dummy.health.health).is_less(500.0)
    assert_object(dummy.health.last_damage.source).is_same(player)


func test_without_stance_the_bullet_hits() -> void:
    await _equip_katana()
    var shot := _shoot_at_player(Vector3(0, 1.5, -6))
    player.set_secondary_held(false)
    _fly(shot)
    assert_float(player.health.health).is_equal(92.0)


func test_bullet_from_behind_is_not_deflected() -> void:
    await _equip_katana()
    var shot := _shoot_at_player(Vector3(0, 1.5, 6))
    player.set_secondary_held(true)
    _fly(shot)
    assert_float(player.health.health).is_equal(92.0)


func test_other_weapons_do_not_deflect() -> void:
    var shot := _shoot_at_player(Vector3(0, 1.5, -6))
    player.set_secondary_held(true)  # pistol equipped
    assert_bool(player.is_deflecting()).is_false()
    _fly(shot)
    assert_float(player.health.health).is_equal(92.0)


func test_non_deflectable_projectile_still_hits() -> void:
    await _equip_katana()
    var shot := _shoot_at_player(Vector3(0, 1.5, -6), false)
    player.set_secondary_held(true)
    _fly(shot)
    assert_float(player.health.health).is_equal(92.0)


func test_deflected_bullet_never_returns_to_player() -> void:
    await _equip_katana()
    world.add_block(Vector3(0, 1.5, -9), Vector3(6, 3, 0.3))
    await _frames(2)
    var shot := _shoot_at_player(Vector3(0, 1.5, -6))
    player.set_secondary_held(true)
    _fly(shot, 200)
    assert_float(player.health.health).is_equal(100.0)
    assert_bool(shot == null or not is_instance_valid(shot) or shot.finished).is_true()

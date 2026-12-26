extends GdUnitTestSuite
## H07 · Weapon catalog data: six approved models (D-004) plus the Uzi (D-051), facts approved in
## D-005/D-033, B1 default preserved, validation and deterministic shotgun spread.

const Data = preload("res://scripts/combat/weapon_data.gd")
const WeaponScript = preload("res://scripts/combat/weapon.gd")
const Slots = preload("res://scripts/player/weapon_slots.gd")


func test_catalog_has_seven_valid_models() -> void:
    assert_int(Slots.CATALOG.size()).is_equal(7)
    assert_int(Slots.CATALOG_ORDER.size()).is_equal(7)
    assert_str(String(Slots.CATALOG_ORDER[6])).is_equal("uzi")
    for id in Slots.CATALOG_ORDER:
        var data := Slots.data_for(id)
        assert_object(data).is_not_null()
        assert_str(String(data.id)).is_equal(String(id))
        assert_array(Array(data.validation_errors())).is_empty()
    assert_object(Slots.data_for(&"plasma_cannon")).is_null()


func test_initial_loadout_is_katana_pistol_shotgun() -> void:
    assert_bool(Slots.INITIAL_LOADOUT == [&"katana", &"pistol_suppressed", &"shotgun_double"]).is_true()
    assert_int(Slots.INITIAL_SLOT).is_equal(1)


func test_kinds_magazines_and_secondaries() -> void:
    var katana := Slots.data_for(&"katana")
    assert_bool(katana.is_firearm()).is_false()
    assert_bool(katana.uses_ammo()).is_false()
    assert_int(katana.secondary).is_equal(Data.Secondary.DEFLECT)
    var chainsword := Slots.data_for(&"chainsword")
    assert_bool(chainsword.is_firearm()).is_false()
    var shotgun := Slots.data_for(&"shotgun_double")
    assert_int(shotgun.magazine_size).is_equal(2)
    assert_int(shotgun.pellets_per_shot).is_equal(8)
    assert_int(shotgun.secondary).is_equal(Data.Secondary.DOUBLE_BARREL)
    var rifle := Slots.data_for(&"rifle_suppressed")
    assert_int(rifle.secondary).is_equal(Data.Secondary.SCOPE)
    assert_bool(rifle.suppressed).is_true()
    assert_bool(Slots.data_for(&"pistol_suppressed").suppressed).is_true()
    assert_bool(Slots.data_for(&"uzi").suppressed).is_false()
    for id in [&"pistol_suppressed", &"rifle_suppressed", &"revolver", &"shotgun_double", &"uzi"]:
        assert_bool(Slots.data_for(id).is_firearm()).is_true()
        assert_int(Slots.data_for(id).magazine_size).is_greater(0)


func test_provisional_damage_matches_balance_table() -> void:
    var expected := {&"katana": 35.0, &"pistol_suppressed": 30.0, &"rifle_suppressed": 90.0,
            &"chainsword": 60.0, &"revolver": 75.0, &"shotgun_double": 12.0, &"uzi": 16.0}
    for id in expected:
        assert_float(Slots.data_for(id).damage).is_equal(expected[id])
    assert_int(Slots.data_for(&"pistol_suppressed").magazine_size).is_equal(12)
    assert_int(Slots.data_for(&"rifle_suppressed").magazine_size).is_equal(5)
    assert_int(Slots.data_for(&"revolver").magazine_size).is_equal(6)
    assert_int(Slots.data_for(&"uzi").magazine_size).is_equal(32)


func test_default_data_is_the_approved_b1_weapon() -> void:
    var data := Data.default_data()
    assert_float(data.damage).is_equal(35.0)
    assert_int(data.magazine_size).is_equal(12)
    assert_float(data.attack_anim_s).is_equal(0.10)
    assert_float(data.hit_time_s).is_equal(0.03)
    assert_float(data.recovery_anim_s).is_equal(0.13)
    assert_float(data.reload_anim_s).is_equal(0.9)
    assert_vector(data.reload_pose).is_equal(Vector3(0, -0.25, 0.05))
    assert_int(data.parts().size()).is_equal(3)
    assert_array(Array(data.validation_errors())).is_empty()


func test_pistol_keeps_b1_viewmodel_parts() -> void:
    var pistol := Slots.data_for(&"pistol_suppressed")
    var b1 := Data.B1_PARTS
    assert_int(pistol.parts().size()).is_equal(b1.size())
    for i in range(b1.size()):
        assert_vector(pistol.parts()[i].pos).is_equal_approx(b1[i].pos, Vector3.ONE * 0.0001)
        assert_vector(pistol.parts()[i].size).is_equal_approx(b1[i].size, Vector3.ONE * 0.0001)


func test_invalid_weapon_data_is_rejected() -> void:
    var bad := Data.default_data()
    bad.hit_time_s = 0.5
    assert_bool(bad.validation_errors().is_empty()).is_false()
    bad = Data.default_data()
    bad.magazine_size = 0
    assert_bool(bad.validation_errors().is_empty()).is_false()
    bad = Data.default_data()
    bad.kind = Data.Kind.MELEE
    bad.secondary = Data.Secondary.DOUBLE_BARREL
    assert_bool(bad.validation_errors().is_empty()).is_false()
    bad = Data.default_data()
    bad.secondary = Data.Secondary.DEFLECT
    assert_bool(bad.validation_errors().is_empty()).is_false()
    bad = Data.default_data()
    bad.damage = NAN
    assert_bool(bad.validation_errors().is_empty()).is_false()
    bad = Data.default_data()
    bad.pellets_per_shot = 0
    assert_bool(bad.validation_errors().is_empty()).is_false()


func test_shotgun_spread_is_deterministic_and_bounded() -> void:
    var first := WeaponScript.pellet_offsets(16, 6.0)
    var second := WeaponScript.pellet_offsets(16, 6.0)
    assert_int(first.size()).is_equal(16)
    assert_vector(first[0]).is_equal(Vector2.ZERO)
    for i in range(first.size()):
        assert_vector(first[i]).is_equal(second[i])
        assert_float(first[i].length()).is_less_equal(deg_to_rad(6.0) + 0.00001)
    for offset in WeaponScript.pellet_offsets(5, 0.0):
        assert_vector(offset).is_equal(Vector2.ZERO)


func test_animation_tracks_have_a_supported_collision_envelope() -> void:
    for id in Slots.CATALOG_ORDER:
        var weapon: Weapon = WeaponScript.new()
        weapon.data = Slots.data_for(id)
        add_child(weapon)
        for animation_name in weapon.animation_player.get_animation_list():
            var animation := weapon.animation_player.get_animation(animation_name)
            for track in range(animation.get_track_count()):
                var kind := animation.track_get_type(track)
                var path := animation.track_get_path(track)
                if weapon.rigged_viewmodel != null and kind in [Animation.TYPE_POSITION_3D,
                        Animation.TYPE_ROTATION_3D, Animation.TYPE_SCALE_3D]:
                    # Skinned rigs animate bones; the Uzi rig (D-051) animates its own nodes.
                    var target := weapon.get_node(NodePath(path.get_concatenated_names())) as Node3D
                    assert_object(target).is_not_null()
                    assert_bool(weapon.model.is_ancestor_of(target)).is_true()
                    if path.get_subname_count() > 0:
                        assert_object(target as Skeleton3D).is_not_null()
                        assert_int((target as Skeleton3D).find_bone(path.get_subname(0))).is_greater_equal(0)
                    assert_bool(weapon.rigged_viewmodel.bounds.has_volume()).is_true()
                elif kind == Animation.TYPE_METHOD:
                    assert_bool(path in [NodePath("AttackStateMachine"), NodePath(".")]).is_true()
                elif weapon.rigged_viewmodel != null and kind == Animation.TYPE_VALUE \
                        and path.get_concatenated_subnames() == "visible":
                    # D-102: the one-handed revolver shows its support arm only while reloading.
                    var arm := weapon.get_node(NodePath(path.get_concatenated_names())) as MeshInstance3D
                    assert_object(arm).is_not_null()
                    assert_bool(arm.get_meta("viewmodel_arms", false)).is_true()
                else:
                    assert_bool(kind == Animation.TYPE_METHOD or (kind == Animation.TYPE_VALUE
                            and path == NodePath("Model:position"))).is_true()
        for required in [&"attack", &"recovery", &"draw", &"holster"]:
            assert_bool(weapon.animation_player.has_animation(required)).is_true()
        assert_bool(weapon.animation_player.has_animation(&"reload")).is_equal(weapon.data.uses_ammo())
        weapon.free()

extends GdUnitTestSuite
## H08 · EnergyComponent + ManualHeal + HealthComponent without physics: SB-08..SB-14, SB-16..SB-22,
## SB-25..SB-27 and a kill during manual heal. Rates are provisional (25 HP/s for 25 energy/s, +15 per kill).

const Health = preload("res://scripts/combat/health_component.gd")
const Energy = preload("res://scripts/combat/energy_component.gd")
const Heal = preload("res://scripts/combat/manual_heal.gd")
const Config = preload("res://scripts/combat/energy_config.gd")
const PLAYER_ENERGY = preload("res://resources/combat/player_energy.tres")

const DT := 1.0 / 60.0


func _health(hp: float = 100.0) -> HealthComponent:
    var h: HealthComponent = Health.new()
    h.auto_process = false
    h.max_health = 100.0
    h.auto_regen_enabled = true
    h.auto_regen_delay_s = 5.0
    h.auto_regen_hp_per_s = 5.0
    add_child(h)
    auto_free(h)
    if hp < 100.0:
        h.apply_damage(DamageInfo.create(100.0 - hp, DamageInfo.ENVIRONMENT))
    return h


func _energy(value: float = 0.0) -> EnergyComponent:
    var e: EnergyComponent = Energy.new()
    e.config = PLAYER_ENERGY
    add_child(e)
    auto_free(e)
    e.set_energy(value)
    return e


## Same order as one physics frame in the game: the player (parent) ticks manual heal and sets the
## regen pause first, then its HealthComponent child advances auto regen.
func _hold(heal: ManualHeal, seconds: float, holding: bool = true) -> void:
    for i in range(roundi(seconds / DT)):
        heal.tick(DT, holding)
        heal.health.advance(DT)


func test_sb08_hold_heals_continuously_and_spends_energy() -> void:
    var heal := Heal.new(_health(50.0), _energy(100.0), PLAYER_ENERGY)
    _hold(heal, 1.0)
    assert_float(heal.health.health).is_equal_approx(75.0, 0.001)
    assert_float(heal.energy.energy).is_equal_approx(75.0, 0.001)


func test_sb09_release_ends_manual_heal() -> void:
    var heal := Heal.new(_health(50.0), _energy(100.0), PLAYER_ENERGY)
    _hold(heal, 0.2)
    assert_float(heal.health.health).is_equal_approx(55.0, 0.001)
    assert_float(heal.energy.energy).is_equal_approx(95.0, 0.001)
    _hold(heal, 1.0, false)
    assert_float(heal.health.health).is_equal_approx(55.0, 0.001)
    assert_bool(heal.active).is_false()


func test_sb10_zero_energy_never_heals_even_waiting() -> void:
    var heal := Heal.new(_health(50.0), _energy(0.0), PLAYER_ENERGY)
    _hold(heal, 4.0)  # below the 5 s auto regen delay
    assert_float(heal.health.health).is_equal(50.0)
    assert_float(heal.energy.energy).is_equal(0.0)
    assert_bool(heal.active).is_false()
    assert_bool(heal.health.is_regen_paused()).is_false()


func test_sb11_sb22_full_health_costs_nothing() -> void:
    for value in [50.0, 150.0]:
        var heal := Heal.new(_health(100.0), _energy(value), PLAYER_ENERGY)
        _hold(heal, 1.0)
        assert_float(heal.energy.energy).is_equal(value)
        assert_float(heal.health.health).is_equal(100.0)
        assert_bool(heal.active).is_false()


func test_sb12_charges_only_hp_actually_recovered() -> void:
    var heal := Heal.new(_health(99.0), _energy(10.0), PLAYER_ENERGY)
    assert_float(heal.tick(1.0, true)).is_equal_approx(1.0, 0.0001)
    assert_float(heal.health.health).is_equal(100.0)
    assert_float(heal.energy.energy).is_equal_approx(9.0, 0.0001)
    heal = Heal.new(_health(50.0), _energy(2.0), PLAYER_ENERGY)
    _hold(heal, 1.0)
    assert_float(heal.health.health).is_equal_approx(52.0, 0.0001)
    assert_float(heal.energy.energy).is_equal(0.0)


func test_sb13_damage_does_not_cancel_but_death_ends_it() -> void:
    var heal := Heal.new(_health(50.0), _energy(100.0), PLAYER_ENERGY)
    _hold(heal, 0.4)
    heal.health.apply_damage(DamageInfo.create(10.0, DamageInfo.PROJECTILE))
    _hold(heal, 0.4)
    assert_float(heal.health.health).is_equal_approx(60.0, 0.001)
    assert_bool(heal.active).is_true()
    heal.health.apply_damage(DamageInfo.create(500.0, DamageInfo.PROJECTILE))
    var energy_left := heal.energy.energy
    _hold(heal, 1.0)
    assert_float(heal.health.health).is_equal(0.0)
    assert_float(heal.energy.energy).is_equal(energy_left)
    assert_bool(heal.active).is_false()


func test_sb14_manual_pauses_auto_regen_and_release_resumes() -> void:
    var heal := Heal.new(_health(20.0), _energy(150.0), PLAYER_ENERGY)
    heal.health.advance(5.0)  # auto regen now eligible
    _hold(heal, 1.0)
    assert_float(heal.health.health).is_equal_approx(45.0, 0.001)  # 20 + 25, never + 30
    _hold(heal, 1.0, false)
    assert_float(heal.health.health).is_equal_approx(50.0, 0.001)  # resumes without a new delay


func test_sb16_energy_limits_and_invalid_values() -> void:
    var e := _energy(0.0)
    for value in [-5.0, 0.0, NAN, INF]:
        assert_float(e.add(value)).is_equal(0.0)
    e.set_energy(151.0)
    assert_float(e.energy).is_equal(150.0)
    e.set_energy(-1.0)
    assert_float(e.energy).is_equal(0.0)
    e.set_energy(NAN)
    assert_float(e.energy).is_equal(0.0)
    e.set_energy(99.0)
    assert_bool(e.has_at_least(100.0)).is_false()
    e.set_energy(100.0)
    assert_bool(e.has_at_least(100.0)).is_true()
    assert_float(e.consume(500.0)).is_equal(100.0)
    assert_float(e.energy).is_equal(0.0)
    assert_float(e.consume(10.0)).is_equal(0.0)


func test_sb17_sb20_time_never_adds_energy() -> void:
    var h := _health(50.0)
    for value in [0.0, 90.0, 100.0, 110.0]:
        var e := _energy(value)
        for i in range(600):
            h.advance(DT)
        assert_float(e.energy).is_equal(value)


func test_sb18_sb19_kill_rewards_once_per_life_up_to_150() -> void:
    var victim := _health(100.0)
    var expected := [[50.0, 65.0], [95.0, 110.0], [110.0, 125.0], [145.0, 150.0]]
    for pair in expected:
        var e := _energy(pair[0])
        assert_float(e.reward_kill(victim)).is_equal(pair[1] - pair[0])
        assert_float(e.energy).is_equal(pair[1])
        assert_float(e.reward_kill(victim)).is_equal(0.0)  # same life never pays twice
    var e := _energy(0.0)
    e.reward_kill(victim)
    victim.reset_full()  # respawn = new life
    assert_float(e.reward_kill(victim)).is_equal(15.0)
    assert_float(e.energy).is_equal(30.0)


func test_sb21_spending_below_100_does_not_come_back_by_waiting() -> void:
    var heal := Heal.new(_health(80.0), _energy(110.0), PLAYER_ENERGY)
    _hold(heal, 0.8)
    assert_float(heal.energy.energy).is_equal_approx(90.0, 0.001)
    _hold(heal, 3.0, false)
    assert_float(heal.energy.energy).is_equal_approx(90.0, 0.001)
    heal.energy.reward_kill(_health(100.0))
    assert_float(heal.energy.energy).is_equal_approx(105.0, 0.001)


func test_kill_during_manual_heal_same_frame() -> void:
    var heal := Heal.new(_health(50.0), _energy(10.0), PLAYER_ENERGY)
    heal.energy.reward_kill(_health(100.0))  # event lands before this frame's heal tick
    heal.tick(DT, true)
    assert_float(heal.energy.energy).is_equal_approx(25.0 - 25.0 * DT, 0.0001)
    assert_float(heal.health.health).is_equal_approx(50.0 + 25.0 * DT, 0.0001)
    var other := Heal.new(_health(50.0), _energy(10.0), PLAYER_ENERGY)
    other.tick(DT, true)  # opposite order gives the same result
    other.energy.reward_kill(_health(100.0))
    assert_float(other.energy.energy).is_equal_approx(heal.energy.energy, 0.0001)


func test_sb25_damage_only_reduces_health() -> void:
    var h := _health(100.0)
    var e := _energy(120.0)
    h.apply_damage(DamageInfo.create(30.0, DamageInfo.HITSCAN))
    assert_float(h.health).is_equal(70.0)
    assert_float(e.energy).is_equal(120.0)


func test_sb26_dead_owner_gains_and_heals_nothing() -> void:
    var e := _energy(40.0)
    e.blocked = true
    assert_float(e.reward_kill(_health(100.0))).is_equal(0.0)
    assert_float(e.add(10.0)).is_equal(0.0)
    assert_float(e.refill_from_elevator()).is_equal(0.0)
    assert_float(e.energy).is_equal(40.0)


func test_sb27_elevator_sets_150_without_touching_health() -> void:
    for pair in [[30.0, 0.0], [100.0, 99.0], [30.0, 110.0], [100.0, 150.0]]:
        var h := _health(pair[0])
        var e := _energy(pair[1])
        e.refill_from_elevator()
        assert_float(e.energy).is_equal(150.0)
        assert_float(h.health).is_equal(pair[0])


func test_energy_config_rules_and_rates() -> void:
    assert_array(Array(PLAYER_ENERGY.validation_errors())).is_empty()
    assert_float(PLAYER_ENERGY.energy_per_kill).is_equal(15.0)
    assert_float(PLAYER_ENERGY.manual_heal_hp_per_s).is_equal(25.0)
    assert_float(PLAYER_ENERGY.manual_heal_energy_per_s).is_equal(25.0)
    var bad: EnergyConfig = Config.new()
    bad.energy_max = 200.0
    assert_bool(bad.validation_errors().is_empty()).is_false()
    bad = Config.new()
    bad.ultimate_activation_min = 90.0
    assert_bool(bad.validation_errors().is_empty()).is_false()
    bad = Config.new()
    bad.energy_per_kill = -1.0
    assert_bool(bad.validation_errors().is_empty()).is_false()


func test_unequal_rates_charge_proportionally() -> void:
    var config: EnergyConfig = Config.new()
    config.manual_heal_hp_per_s = 20.0
    config.manual_heal_energy_per_s = 40.0
    var heal := Heal.new(_health(50.0), _energy(100.0), config)
    _hold(heal, 1.0)
    assert_float(heal.health.health).is_equal_approx(70.0, 0.001)
    assert_float(heal.energy.energy).is_equal_approx(60.0, 0.001)
    heal = Heal.new(_health(50.0), _energy(10.0), config)
    _hold(heal, 1.0)
    assert_float(heal.health.health).is_equal_approx(55.0, 0.001)  # 10 energy buys 5 HP
    assert_float(heal.energy.energy).is_equal(0.0)

# TRACEABILITY — SB-01…SB-29 y CT-01…CT-10 (B7 · H22)

Generado a partir de los nombres de los tests (`test_sbNN_…`, `test_ctNN_…`) y del JUnit de [intento 01](evidence/attempt_01/). Un caso cubierto por varios tests solo cuenta como PASS si todos pasan. La sensación y legibilidad siguen siendo manuales.

## Salud y energía

| Caso | Entrada (resumen) | Tests | Resultado |
|---|---|---|---|
| SB-01 | HP inicial100; daño válido10; daño negativo/no finito; daño letal | `tests/unit/health_component_test.gd` · `test_sb01_limits_valid_invalid_and_single_death` | PASS |
| SB-02 | Vivo HP50, daño en t0; avanzar hasta antes de5 s | `tests/unit/health_component_test.gd` · `test_sb02_no_regen_before_delay` | PASS |
| SB-03 | HP50, espera5 s completada; avanzar1 s sin daño | `tests/unit/health_component_test.gd` · `test_sb03_regen_rate_after_delay_and_split_steps_match` | PASS |
| SB-04 | Regenerando, recibir daño válido; avanzar4.9 s | `tests/unit/health_component_test.gd` · `test_sb04_damage_restarts_wait_even_while_regenerating` | PASS |
| SB-05 | HP99, regeneración habilitada durante1 s/gran delta | `tests/unit/health_component_test.gd` · `test_sb05_regen_caps_at_max_with_large_delta` | PASS |
| SB-06 | HP0/muerto, avanzar espera y mantener acciones | `tests/unit/health_component_test.gd` · `test_sb06_sb26_dead_never_regenerates_heals_or_revives` | PASS |
| SB-07 | HP50, energía de fixture0/100/150, autoHP habilitada | `tests/unit/health_component_test.gd` · `test_sb07_regen_neither_costs_nor_grants_energy` | PASS |
| SB-08 | HP50/E100, mantener E1 s; autoHP aislada | `tests/unit/energy_heal_test.gd` · `test_sb08_hold_heals_continuously_and_spends_energy` | PASS |
| SB-09 | Mantener E0.2 s y soltar | `tests/unit/energy_heal_test.gd` · `test_sb09_release_ends_manual_heal` | PASS |
| SB-10 | HP50/E0, mantener E durante5 s sin bajas | `tests/unit/energy_heal_test.gd` · `test_sb10_zero_energy_never_heals_even_waiting` | PASS |
| SB-11 | HP100/E50, mantener E | `tests/unit/energy_heal_test.gd` · `test_sb11_sb22_full_health_costs_nothing` | PASS |
| SB-12 | HP99/E10 por1 s; después HP50/E2 | `tests/unit/energy_heal_test.gd` · `test_sb12_charges_only_hp_actually_recovered` | PASS |
| SB-13 | E activa, daño no letal y luego letal | `tests/unit/energy_heal_test.gd` · `test_sb13_damage_does_not_cancel_but_death_ends_it` | PASS |
| SB-14 | AutoHP elegible; manual activa y luego soltar | `tests/unit/energy_heal_test.gd` · `test_sb14_manual_pauses_auto_regen_and_release_resumes` | PASS |
| SB-15 | Cerca/lejos de interactuable, mantener E e inyectar interact | `tests/integration/energy_heal_test.gd` · `test_sb15_e_heals_next_to_object_and_never_interacts` | PASS |
| SB-16 | Energía0/99/100/150/151 y consumo/suma extremos | `tests/unit/energy_heal_test.gd` · `test_sb16_energy_limits_and_invalid_values` | PASS |
| SB-17 | E0, E90 y E110, vivo, con y sin combate durante10 s sin bajas | `tests/unit/energy_heal_test.gd` · `test_sb17_sb20_time_never_adds_energy` | PASS |
| SB-18 | Una baja confirmada con E50,95,110; repetir evento | `tests/integration/energy_heal_test.gd` · `test_sb18_player_kill_rewards_energy_once_per_life`<br>`tests/unit/energy_heal_test.gd` · `test_sb18_sb19_kill_rewards_once_per_life_up_to_150` | PASS |
| SB-19 | E145 y una baja | `tests/unit/energy_heal_test.gd` · `test_sb18_sb19_kill_rewards_once_per_life_up_to_150` | PASS |
| SB-20 | Vivo E100, esperar sin bajas | `tests/unit/energy_heal_test.gd` · `test_sb17_sb20_time_never_adds_energy` | PASS |
| SB-21 | E110, gastar hasta90 mediante E; después esperar vivo sin bajas; luego una baja | `tests/unit/energy_heal_test.gd` · `test_sb21_spending_below_100_does_not_come_back_by_waiting` | PASS |
| SB-22 | Salud100, mantener E; energía50/150 y tiempo/baja | `tests/unit/energy_heal_test.gd` · `test_sb11_sb22_full_health_costs_nothing` | PASS |
| SB-23 | Ultimate equipada, vivo, energía0/99/100 | `tests/integration/ultimates_test.gd` · `test_sb23_threshold_99_100_and_hp_independent` | PASS |
| SB-24 | Activar con100/125/150 | `tests/integration/ultimates_test.gd` · `test_sb24_consumes_all_and_duration_uses_energy_before` | PASS |
| SB-25 | Daño válido a HP100/E120, aislando fuentes; HP100/E99 y HP1/E100 para ultimate | `tests/unit/energy_heal_test.gd` · `test_sb25_damage_only_reduces_health` | PASS |
| SB-26 | Muerto; mantener E, avanzar tiempo, confirmar baja/activar ultimate | `tests/integration/energy_heal_test.gd` · `test_sb26_dead_player_gains_no_energy_and_cannot_heal`<br>`tests/integration/ultimates_test.gd` · `test_sb26_death_ends_ultimate_and_restores_clock`<br>`tests/unit/energy_heal_test.gd` · `test_sb26_dead_owner_gains_and_heals_nothing`<br>`tests/unit/health_component_test.gd` · `test_sb06_sb26_dead_never_regenerates_heals_or_revives` | PASS |
| SB-27 | HP30/100 y energía0/99/110/150; usar ascensor | `tests/integration/contract_test.gd` · `test_sb27_real_elevator_sets_energy_150_and_keeps_health`<br>`tests/integration/energy_heal_test.gd` · `test_sb27_elevator_interface_keeps_health`<br>`tests/unit/energy_heal_test.gd` · `test_sb27_elevator_sets_150_without_touching_health` | PASS |
| SB-28 | Combatir, matar, regenerar, curar y activar sin F | `tests/integration/energy_heal_test.gd` · `test_sb28_no_f_extraction_and_no_passive_energy` | PASS |
| SB-29 | Revisar Resource/tests/guías heredados al migrarlos | Revisión de herencia: casos de F de extracción marcados SUPERSEDED (D-027); `test_sb28_no_f_extraction_and_no_passive_energy` comprueba que no existen | DOCUMENTAL |

## Controles

| Caso | Entrada (resumen) | Tests | Resultado |
|---|---|---|---|
| CT-01 | WW/AA/SS/DD dentro de ventana | `tests/integration/player_movement_test.gd` · `test_ct01_each_direction_dashes_in_its_world_direction`<br>`tests/integration/player_movement_test.gd` · `test_ct01_dash_follows_body_yaw`<br>`tests/integration/player_movement_test.gd` · `test_ct01_real_key_double_tap_triggers_one_dash`<br>`tests/unit/double_tap_test.gd` · `test_ct01_each_direction_double_tap_inside_window` | PASS |
| CT-02 | Dos iguales lentas; WA/WD | `tests/integration/player_movement_test.gd` · `test_ct02_slow_or_mixed_presses_do_not_dash`<br>`tests/unit/double_tap_test.gd` · `test_ct02_slow_pair_does_not_dash`<br>`tests/unit/double_tap_test.gd` · `test_ct02_window_boundary_is_inclusive`<br>`tests/unit/double_tap_test.gd` · `test_ct02_mixed_keys_never_dash`<br>`tests/unit/double_tap_test.gd` · `test_ct02_mixed_then_same_key_counts_from_latest` | PASS |
| CT-03 | Tecla mantenida, auto-repeat, par en cooldown | `tests/integration/player_movement_test.gd` · `test_ct03_echo_and_pair_in_cooldown_do_not_dash_again`<br>`tests/unit/dash_and_config_test.gd` · `test_ct03_cooldown_blocks_second_dash_until_elapsed`<br>`tests/unit/double_tap_test.gd` · `test_ct03_echo_and_release_are_ignored`<br>`tests/unit/double_tap_test.gd` · `test_ct03_held_key_with_repeats_never_dashes`<br>`tests/unit/double_tap_test.gd` · `test_ct03_triple_tap_gives_one_dash_and_starts_new_pair` | PASS |
| CT-04 | Dash contra pared/estado incompatible | `tests/integration/player_movement_test.gd` · `test_ct04_dash_into_wall_never_passes_geometry`<br>`tests/integration/player_movement_test.gd` · `test_ct04_disabled_state_blocks_dash_movement_and_interaction`<br>`tests/unit/dash_and_config_test.gd` · `test_ct04_blocked_state_does_not_start_or_consume_cooldown` | PASS |
| CT-05 | Movimiento simple/sprint/salto/ratón | `tests/integration/player_movement_test.gd` · `test_ct05_player_rests_on_floor`<br>`tests/integration/player_movement_test.gd` · `test_ct05_w_moves_forward_with_real_input`<br>`tests/integration/player_movement_test.gd` · `test_ct05_sprint_is_faster_than_walk`<br>`tests/integration/player_movement_test.gd` · `test_ct05_jump_from_floor`<br>`tests/integration/player_movement_test.gd` · `test_ct05_mouse_look_clamps_pitch_and_turns_body` | PASS |
| CT-06 | E junto a objeto e interacción separada | `tests/integration/player_movement_test.gd` · `test_ct06_f_interacts_and_e_never_does_even_near_object`<br>`tests/integration/player_movement_test.gd` · `test_ct06_wall_and_distance_block_interaction`<br>`tests/unit/dash_and_config_test.gd` · `test_ct06_interact_and_heal_use_different_keys` | PASS |
| CT-07 | Desarmado → cada slot → mismo slot | `tests/integration/weapon_slots_test.gd` · `test_ct07_initial_loadout_and_spawn_slot`<br>`tests/integration/weapon_slots_test.gd` · `test_ct07_same_slot_holsters_then_draws` | PASS |
| CT-08 | 1→2→3 con armas asignadas cualesquiera | `tests/integration/weapon_slots_test.gd` · `test_ct08_direct_switch_has_no_unarmed_step` | PASS |
| CT-09 | Slot vacío de fixture, inputs rápidos/simultáneos | `tests/integration/weapon_slots_test.gd` · `test_ct09_presses_mid_transition_are_ignored`<br>`tests/integration/weapon_slots_test.gd` · `test_ct09_empty_slot_does_not_block` | PASS |
| CT-10 | Recarga/recuperación y cambio de slot | `tests/integration/weapon_slots_test.gd` · `test_ct10_ammo_persists_per_weapon_and_reload_is_cancelled_by_switch` | PASS |

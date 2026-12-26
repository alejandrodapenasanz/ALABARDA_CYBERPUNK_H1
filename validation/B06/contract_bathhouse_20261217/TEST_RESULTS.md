# D-089 y D-090 · Terma piso 1, barra del jefe y Hudson inicial · resultados

17 de diciembre de 2026 · Claude en `B6-B7`, cambios sin commit sobre `94571c4` (junto a D-087 parte 2 y D-088, también sin commit). Windows 11, Godot 4.7.2 (console), GdUnit4 6.2.3, OpenGL Compatibility, Intel Graphics, 1280 × 720.

| Prueba | Comando (desde la raíz) | Resultado |
|---|---|---|
| Estático | `python -X utf8 tools/pipeline/check_godot_static.py` | PASS |
| Importación, unitarias, integración y arranque | `python -X utf8 tools/run_tests.py --godot <console.exe 4.7.2> --output <dir>` | PASS · 206 unitarias, 247 de integración ([resumen](evidence/run_tests_summary.json)) |
| Sonda de las plantas | `<godot> --path . --resolution 1280x720 -s res://tools/art/contract_floors_probe.gd -- <dir>` | PASS: terma con 20 muebles del pack, oficinas 55, jefe 14, barra del jefe visible ([informe](evidence/report.json)) |

Pruebas nuevas:

- `bathhouse_test.gd`:
  - `test_the_bathhouse_is_laid_out_like_a_sento`: recepcionista tras el mostrador, 4 filas de taquillas, 4 piscinas con vapor, bañistas, 2 murales, 2 zonas de vapor, sauna, ascensor al fondo y carteles;
  - `test_nobody_sees_the_player_on_arrival`: 4 s en la entrada sin que ningún guardia salga de patrulla;
  - `test_steam_shortens_the_guards_sight`: factor 0,4 dentro del vapor y 1,0 fuera o con la planta oculta; un guardia real de los baños ve a 18 × 0,4 m;
  - `test_both_sides_lead_to_the_service_elevator`: camino en la navegación por el vestuario de hombres y por el de mujeres hasta el ascensor.
- `boss_game_test.gd › test_boss_health_bar_shows_during_the_fight_only`.
- `contract_run_test.gd › test_floor_roles_follow_the_contract_v2_route`.

Suites adaptadas al contrato de 4 plantas:

- `contract_run_test`, `contract_config_test`, `contract_test`, `contract_economy_test`, `boss_game_test`, `e2e_matrix_test`, `contract_briefing_test` y `tools/perf_probe.gd` usan las constantes de planta de `ContractRun`.
- `contract_test` cambia el caso de la alarma general: la torre empieza tranquila tras una alarma en la terma, y dentro de la torre la alarma se arrastra.
- `weapon_slots_test` parte de la Hudson como pistola inicial; la Beretta y la Heavy siguen comprobándose sin láser.

Capturas (en `evidence/`):

- Terma:
  - [entrada](evidence/b1_entrance.png)
  - [recepción](evidence/b1_reception.png)
  - [sala de espera](evidence/b1_lounge.png)
  - [vestuario de hombres](evidence/b1_men_lockers.png)
  - [sala del personal](evidence/b1_staff_room.png)
  - [baño de hombres](evidence/b1_men_bath.png)
  - [baño de mujeres](evidence/b1_women_bath.png)
  - [mural](evidence/b1_mural.png)
  - [ascensor](evidence/b1_elevator.png)
- Torre:
  - [recepción](evidence/f2_reception.png)
  - [oficina](evidence/f2_open_office.png)
  - [antesala](evidence/f4_anteroom.png)
  - [despacho del jefe](evidence/f4_boss_office.png)
  - [barra del jefe en combate](evidence/f4_boss_bar.png)

Incidencias durante el desarrollo, corregidas:

- La cortina noren de la entrada colgaba a la altura de los ojos y tapaba la vista al aparecer. Ahora cuelga entre 1,85 y 2,6 m.
- El guardia de la sala de espera veía la cabeza del jugador por encima de los zapateros de 1,5 m, en la entrada. Los zapateros miden ahora 2 m. Lo cubre una prueba.
- Un primer arrastre de alarma usaba la del contrato entero y alertaba la torre tras una alarma en la terma. Ahora usa la planta que se deja.
- Las pruebas de la Hudson la recogían de la galería y fallaban al ser ya la pistola inicial.

Pendiente del creador:

- aspecto y distribución de la terma;
- si el vapor (factor 0,4) se nota en el juego;
- barra del jefe;
- tacto de la Hudson como pistola inicial.

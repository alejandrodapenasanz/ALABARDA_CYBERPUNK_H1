# D-088 · Mobiliario del pack OFFICE en el contrato Yakuza · resultados

17 de diciembre de 2026 · Claude en `B6-B7`, cambios sin commit sobre `94571c4` (junto a la parte 2 de D-087, también sin commit). Windows 11, Godot 4.7.2 (console), GdUnit4 6.2.3, OpenGL Compatibility, Intel Graphics.

| Prueba | Comando (desde la raíz) | Resultado |
|---|---|---|
| Estático | `python -X utf8 tools/pipeline/check_godot_static.py` | PASS |
| Importación, unitarias, integración y arranque | `python -X utf8 tools/run_tests.py --godot <console.exe 4.7.2> --output <dir>` | PASS · 205 unitarias, 242 de integración ([resumen](evidence/run_tests_summary.json)) |
| Sonda de la intro | `<godot> --path . --resolution 1280x720 -s res://tools/art/briefing_probe.gd -- <dir>` | PASS ([informe](evidence/intro/report.json)) |
| Sonda de la torre | `<godot> --path . --resolution 1280x720 -s res://tools/art/contract_floors_probe.gd -- <dir>` | PASS: 55 muebles en la planta 1 y 14 en la 3 ([informe](evidence/tower/report.json)) |
| Catálogo de modelos | `<godot> --path . --resolution 1600x900 -s res://tools/art/office_props_probe.gd -- <dir>` | 34 modelos con su huella ([medidas](evidence/lineup/footprints.json), [captura](evidence/lineup/lineup.png)) |

Prueba nueva en `contract_briefing_test.gd`: `test_office_pack_furnishes_the_intro_and_the_tower`.

- La mesa de la intro es `desk2_weathered` y su altura coincide con `DESK_TOP`.
- La silla queda detrás de la figura.
- Sigue habiendo una sola luz.
- Las plantas 1 y 3 tienen más de 10 muebles del pack.
- Las colisiones de los muebles están en `WORLD` y en la navegación.
- La sala del jefe tiene la mesa de reuniones, el sillón, los sofás y las librerías.

Las suites del contrato (`contract_test`, `contract_economy_test`, `boss_game_test` y `e2e_matrix_test`) pasan sin cambios con los muebles nuevos.

Capturas:

- Intro: [línea completa](evidence/intro/c_full_line.png), [sin PSX](evidence/intro/d_full_line_no_psx.png), [apertura](evidence/intro/a_opening.png).
- Planta 1: [recepción](evidence/tower/f1_reception.png), [oficina diáfana](evidence/tower/f1_open_office.png), [despacho oeste](evidence/tower/f1_west_office.png), [vestíbulo](evidence/tower/f1_lobby.png).
- Planta 3: [antesala](evidence/tower/f3_anteroom.png), [despacho del jefe](evidence/tower/f3_boss_office.png), [lateral de la sala](evidence/tower/f3_arena_side.png).

Incidencias durante el desarrollo, corregidas:

- Las sillas del pack miran a -Z, al revés que el resto de modelos. En la primera captura el respaldo tapaba el torso del cliente.
- El reloj de pared quedaba detrás de la lámpara.
- El sofá de espera tocaba un punto de patrulla del guardia de recepción. Se movió 0,75 m.

Pendiente del creador:

- aspecto de la intro con los muebles del pack;
- distribución de las plantas 1 y 3;
- si la recepción de dos mesas sirve o prefiere otro mostrador.

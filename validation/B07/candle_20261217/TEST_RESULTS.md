# D-084 / D-085 / D-086 · Velas en la mesa de la guarida · resultados

17 de diciembre de 2026 · Claude en `B6-B7`, sobre `a54bb35`. Windows 11, Godot 4.7.2 (console), GdUnit4 6.2.3, OpenGL Compatibility, Intel Graphics, 1280 × 720.

| Prueba | Comando (desde la raíz) | Resultado |
|---|---|---|
| Estático | `python -X utf8 tools/pipeline/check_godot_static.py` | PASS |
| Importación, unitarias, integración y arranque | `python -X utf8 tools/run_tests.py --godot <console.exe 4.7.2> --output <dir>` | PASS · 205 unitarias, 238 de integración ([resumen](evidence/run_tests_summary.json)) |
| Sonda gráfica | `<godot> --path . --resolution 1280x720 -s res://tools/art/candle_probe.gd -- <dir>` | PASS ([informe](evidence/report.json)) |

Prueba nueva: `test_candle_stands_on_the_front_right_corner_of_the_desk`. Comprueba que:

- la base de la vela está en el tablero y mide 0,20 m;
- está en la mitad derecha y delantera de la mesa, sin tocar el portátil ni el CRT «Radar»;
- la animación `idle` está en marcha y en bucle;
- la luz parpadea sin apagarse.

Capturas: [vista del jugador](evidence/a_player_view.png), [de cerca](evidence/b_close.png), [muy de cerca](evidence/c_very_close.png), [muy de cerca sin PSX](evidence/d_very_close_no_psx.png).

Incidencia durante el desarrollo: medida con la caja en reposo de la malla con esqueleto, la vela salía diminuta y con la cera dentro de la mesa; solo asomaba la llama. Se corrigió midiendo los vértices deformados por el esqueleto (`skinned_bounds()`).

Pendiente del creador: tamaño (0,20 m), posición exacta, intensidad y color de la luz y ritmo del parpadeo.

## D-085 · Vela pequeña al lado

17 de diciembre de 2026, mismo entorno, sin commit sobre `a54bb35`.

| Prueba | Resultado |
|---|---|
| Estático | PASS |
| Importación, unitarias, integración y arranque | PASS · 205 unitarias, 238 de integración ([resumen](evidence_small/run_tests_summary.json)) |
| Sonda gráfica | PASS ([informe](evidence_small/report.json)) |

La prueba de la vela comprueba además que la pequeña:

- está en el tablero y mide 0,13 m, menos que la grande;
- está a menos de 0,2 m de la grande sin tocarla, y sin tocar el portátil ni el CRT «Radar»;
- tiene su animación de llama en marcha y en bucle.

Capturas: [vista del jugador](evidence_small/a_player_view.png), [de cerca](evidence_small/b_close.png), [muy de cerca](evidence_small/c_very_close.png), [muy de cerca sin PSX](evidence_small/d_very_close_no_psx.png).

Pendiente del creador: tamaño y separación de la vela pequeña.

## D-086 · Cera derretida bajo la vela pequeña

17 de diciembre de 2026, mismo entorno, sin commit sobre `a54bb35`.

| Prueba | Resultado |
|---|---|
| Estático | PASS |
| Importación, unitarias, integración y arranque | PASS · 205 unitarias, 238 de integración ([resumen](evidence_wax/run_tests_summary.json)) |
| Sonda gráfica | PASS ([informe](evidence_wax/report.json)) |

La prueba de las velas comprueba además que el charco:

- está sobre la mesa y mide menos de 6 mm de alto;
- rodea la base de la vela pequeña sin tocar la grande ni salir de la mesa;
- mira hacia arriba;
- usa la misma textura que la vela.

Captura nueva: [charco de cera](evidence_wax/e_wax_puddle.png). Resto: [vista del jugador](evidence_wax/a_player_view.png), [de cerca](evidence_wax/b_close.png), [muy de cerca](evidence_wax/c_very_close.png), [sin PSX](evidence_wax/d_very_close_no_psx.png).

Incidencias durante el desarrollo:

- el charco no se veía porque los triángulos miraban hacia abajo, ya que Godot toma como cara delantera la que va en sentido horario;
- las UV apuntaban primero a la imagen de la llama del atlas y el charco salía amarillo;
- la prueba leía el material activo de la vela, que en el juego ya es el shader PSX.

Las tres están corregidas.

Pendiente del creador: tamaño, forma y brillo de la mancha.

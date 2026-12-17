# D-087 · Contrato Yakuza v2 · parte 2: intro · resultados

17 de diciembre de 2026 · Claude en `B6-B7`, cambios sin commit sobre `94571c4`. Windows 11, Godot 4.7.2 (console), GdUnit4 6.2.3, OpenGL Compatibility, Intel Graphics, 1280 × 720.

| Prueba | Comando (desde la raíz) | Resultado |
|---|---|---|
| Estático | `python -X utf8 tools/pipeline/check_godot_static.py` | PASS |
| Importación, unitarias, integración y arranque | `python -X utf8 tools/run_tests.py --godot <console.exe 4.7.2> --output <dir>` | PASS · 205 unitarias, 241 de integración ([resumen](evidence/run_tests_summary.json)) |
| Sonda gráfica | `<godot> --path . --resolution 1280x720 -s res://tools/art/briefing_probe.gd -- <dir>` | PASS ([informe](evidence/report.json)) |

Pruebas nuevas en `contract_briefing_test.gd`:

- `test_intro_plays_before_floor_1_with_one_light_and_no_face`:
  - la cámara está dentro del despacho y enfoca a la figura y la lámpara;
  - la sala tiene una sola luz y las luces direccionales del mundo están apagadas;
  - el relleno es oscuro;
  - la cabeza queda fuera del cono y las manos y el torso dentro;
  - jugador, plantas, HUD, mira y reloj del contrato esperan;
  - Esc abre y cierra la pausa sin poner en marcha el reloj;
  - F completa la línea y luego pasa a la siguiente;
  - al terminar, el jugador está en la planta 1 con control y las luces del mundo vuelven.
- `test_space_skips_the_whole_intro`.
- `test_without_the_intro_the_attempt_starts_on_floor_1_directly`.

Suites adaptadas:

- `contract_test`, `contract_economy_test`, `boss_game_test`, `pause_menu_test` y `tools/perf_probe.gd` desactivan la intro (`Main.briefing_enabled = false`), porque prueban las plantas y no la intro.
- `e2e_matrix_test` recorre el bucle real con la intro y la salta con Espacio, como un jugador.

Capturas: [apertura](evidence/a_opening.png), [texto escribiéndose](evidence/b_typing.png), [línea completa](evidence/c_full_line.png), [sin PSX](evidence/d_full_line_no_psx.png), [planta 1 tras la intro](evidence/e_floor_1.png).

Incidencias durante el desarrollo, todas corregidas:

- La cámara se colocaba en coordenadas globales y mostraba la arena en vez del despacho. La prueba no lo detectaba porque solo comprobaba qué cámara era la actual; ahora comprueba también su posición.
- El sol del mundo atravesaba el techo del despacho e iluminaba la cara. Ahora se apaga durante la intro.
- Con el cono a 34° y el relleno al 4,5 % casi no se veía el cuerpo; quedan en 40° y 9 %.

Pendiente del creador:

- encuadre, oscuridad y color de la luz;
- forma de la figura (greybox de primitivas);
- estilo y colores del cuadro de texto;
- velocidad del texto (42 caracteres/s).

En la captura de la planta 1 se ven las instrucciones de ayuda porque la sonda las oculta después de que la intro guarde lo visible; en el juego se respeta lo que tuviera el jugador. La terma aún no existe: tras la intro se llega a la planta 1 actual (oficinas) hasta la parte 3.

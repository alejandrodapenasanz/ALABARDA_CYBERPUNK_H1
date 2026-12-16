# D-083 · HUD de la Aimbot · resultados

16 de diciembre de 2026 · Claude en `B6-B7`, cambios sin commit sobre `9ba3f7c` (incluyen D-082). Windows 11, Godot 4.7.2 (console), GdUnit4 6.2.3, OpenGL Compatibility, Intel Graphics, 1280 × 720.

| Prueba | Comando (desde la raíz) | Resultado |
|---|---|---|
| Estático | `python -X utf8 tools/pipeline/check_godot_static.py` | PASS |
| Importación, unitarias, integración y arranque | `python -X utf8 tools/run_tests.py --godot <console.exe 4.7.2> --output <dir>` | PASS · 205 unitarias, 237 de integración ([resumen](evidence/run_tests_summary.json)) |
| Sonda gráfica | `<godot> --path . --resolution 1280x720 --fixed-fps 60 -s res://tools/art/aimbot_hud_probe.gd -- <dir>` | PASS en tres ejecuciones seguidas ([informe](evidence/report.json)) |

Prueba nueva: `test_aimbot_hud_shows_cone_timer_and_lock_only_while_active`. Comprueba que el HUD está oculto sin la ult; que el radio del anillo coincide con el cono de 30° (tan 15° / tan(FOV/2)); que hay un objetivo fijado dentro del anillo y una marca por cabeza visible; que a mitad de tiempo se encienden 12 de 24 segmentos; y que se oculta con la pausa y al terminar.

Capturas: [arranque](evidence/a_boot.png), [fijado](evidence/b_locked.png), [centro ×2](evidence/b_locked_center_x2.png), [últimos segundos](evidence/c_low_time.png), [tras terminar](evidence/d_ended.png).

Incidencia durante las pruebas: la torreta de la arena mataba a veces al jugador de la sonda y la ult se cancelaba (comportamiento correcto al morir). La sonda y la prueba hacen invulnerable al jugador solo para esto.

Pendiente del creador: aspecto general, colores (magenta y ámbar), tamaño del texto, giro de los arcos y si el temporizador debe ir más pegado a la mira. El esqueleto D-038 no forma parte de esta entrega.

# D-082 · Puntero láser de la Hudson H9 · resultados

16 de diciembre de 2026 · Claude en `B6-B7`, cambios sin commit sobre `9ba3f7c`. Windows 11, Godot 4.7.2 (console), GdUnit4 6.2.3, OpenGL Compatibility, Intel Graphics, 1280 × 720.

| Prueba | Comando (desde la raíz) | Resultado |
|---|---|---|
| Estático | `python -X utf8 tools/pipeline/check_godot_static.py` | PASS |
| Importación, unitarias, integración y arranque | `python -X utf8 tools/run_tests.py --godot <console.exe 4.7.2> --output <dir>` | PASS · 205 unitarias, 236 de integración ([resumen](evidence/run_tests_summary.json)) |
| Sonda gráfica de las tres pistolas | `<godot> --path . --resolution 1280x720 --fixed-fps 60 -s res://tools/art/pistol_view_probe.gd -- <dir>` | PASS, sin fallos ([informe](evidence/report.json)) |

Prueba nueva: `test_hudson_laser_dot_lands_on_the_camera_ray_and_other_pistols_have_none`. El láser cuelga de `Kick`; el punto cae sobre el rayo de la cámara (a menos de 3 cm) en un muro a 6 m; Beretta y Heavy no lo llevan.

Capturas: [vista completa](evidence/HUDSON.png), [retroceso](evidence/HUDSON_recoil.png), [módulo ×4](evidence/HUDSON_module_x4.png), [punto sobre la mira ×3](evidence/HUDSON_dot_x3.png).

Corrección: el haz cruzaba la pantalla de lado al no mirar hacia −Z (`Basis.scaled()` escala ejes del mundo). Arreglado escalando los ejes propios del haz; la prueba recorre 0°, 90° y 45° y falla con el código anterior. [Captura a 90° tras el arreglo](evidence/HUDSON_yaw90_fixed.png).

Observación: con el filtro de píxel el haz fino se ve discontinuo a media distancia. Pendiente de valoración del creador, junto con color, grosor, tamaño del punto y si debe poder apagarse.

Aprobación visual: pendiente del creador.

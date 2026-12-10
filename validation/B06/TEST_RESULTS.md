# TEST_RESULTS — B6 (H19, H20, H21)

Resultados reales del PC Claude. No equivalen a VALIDATED (Codex) ni a APPROVED (creador).

## Intento 01 · 2026-12-10 · C `a3407e297c0ea07d2f86cd2fee593689675fcb50`

- **Candidato:** worktree limpio `C:/dev/ALABARDA_B6_a3407e2` (detached en C), sin cambios locales antes ni después.
- **Entorno:** Windows 11 (10.0.26200) · Godot 4.7.2 stable console · GL Compatibility · GdUnit4 6.2.3 · Python 3.14.
- **Comando:** `python -X utf8 tools/run_tests.py --godot <Godot_v4.7.2-stable_win64_console.exe> --output validation/B06/evidence/attempt_01` con cwd en el worktree; después `python -X utf8 tools/pipeline/check_godot_static.py`. argv, cwd, fecha y exit de cada paso en [summary.json](evidence/attempt_01/summary.json).

| ID | Inicio | Exit | Resultado | Evidencia |
|---|---|---|---|---|
| B6-STATIC | 2026-12-10 08:39:51 | 0 | **PASS** · `errors` vacío (avisos heredados: binarios de `assets/SHADER`, gdlint) | [log](evidence/attempt_01/static.stdout.log) |
| B6-IMPORT | 08:36:00 | 0 | **PASS** · sin errores de motor | [json](evidence/attempt_01/import.json), [log](evidence/attempt_01/import.stdout.log) |
| B6-UNIT | 08:36:29 | 0 | **PASS · 186/186** (0 fallos, 0 omitidos) | [JUnit](evidence/attempt_01/unit_reports/report_1/results.xml), [log](evidence/attempt_01/unit.stdout.log) |
| B6-INTEGRATION | 08:36:42 | 0 | **PASS · 214/214** (0 fallos, 0 omitidos) | [JUnit](evidence/attempt_01/integration_reports/report_1/results.xml), [log](evidence/attempt_01/integration.stdout.log) |
| B6-SMOKE | 08:39:35 | 0 | **PASS** · F5 600 frames headless sin errores | [json](evidence/attempt_01/game_smoke.json) |
| Manifest | 08:40:48 | 0 | **PASS** `validate_manifest.py --ready --candidate <worktree>` | [log](evidence/attempt_01/manifest.stdout.log) |
| M-01…M-07 | — | — | **NOT_RUN** · pendientes del creador | [checklist](CREATOR_CHECKLIST.md) |

Checkpoints intermedios en la copia de trabajo (mismo runner): H19 176 + 195 PASS; H20 180 + 210 PASS; H21 186 + 214 PASS.

## Fallos encontrados y corregidos durante el desarrollo

| Hito | Fallo | Corrección |
|---|---|---|
| H19 | `ride_elevator(0)` aceptado en la última planta | Guardia `next_floor() == 0` y aserción unitaria |
| H19 | Raycasts sin colisión en plantas congeladas (`PROCESS_MODE_DISABLED` retira los cuerpos físicos) | Los tests activan cada planta antes de comprobar paredes |
| H19 | Método `sign()` choca con la función global | Renombrado a `add_sign` |
| H19 | HUD del contrato desfasado un frame | Las pruebas esperan dos frames |
| H19 | `check_godot_static.py` se caía con `.gd/.tscn/.tres` binarios del pack `assets/SHADER` | Se registran como aviso |
| H20 | Un jefe invulnerable antes de activarse no emitía daño | Vulnerable mientras está inactivo; un impacto lo activa |
| H20 | Ventanas de tiempo de las pruebas de patrones demasiado cortas | 12 s / +11 s |
| H20 | Arrays tipados (ternario con literal sin tipo) | `append` explícito |
| H21 | Clase nueva `ContractResultPanel` no encontrada por las pruebas | Reimportar tras crear `class_name` (el runner ya importa) |

Ningún fallo abierto conocido.

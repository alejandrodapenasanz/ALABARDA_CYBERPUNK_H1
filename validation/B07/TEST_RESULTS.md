# TEST_RESULTS — B7 (H22)

**2026-12-13 · D-066**. Esc → Mira ofrece siete tipos, incluidas Barras XL y Barras. Revólver ampliado un 24,4 % con el agarre original. C `edd3972` en `B6-B7`. Análisis, importación, 194 unitarias, 232 de integración, arranque y tres pruebas gráficas PASS. [Resultados](hud_20261213/TEST_RESULTS.md).

**2026-12-13 ·** D-065. Customizable Crosshair 1.2.1 en F5. Esc → Mira ofrece vista previa y guardado. C `a08fabe` en `B6-B7`, comprobación gráfica `1bda861`. Análisis, importación, 194 unitarias, 230 de integración, arranque y tres resoluciones PASS. [Resultados](crosshair_20261213/TEST_RESULTS.md).

Resultados reales del PC Claude. No equivalen a VALIDATED (Codex) ni a APPROVED (creador).

## Intento 01 · 2026-12-10 · C `0824f2118517f50b522d798d42b674d9d7449d56`

- **Candidato:** worktree limpio `C:/dev/ALABARDA_B7_0824f21` (detached en C), sin cambios locales antes ni después.
- **Entorno:** Windows 11 (10.0.26200) · Godot 4.7.2 stable · GdUnit4 6.2.3 · Python 3.14. Probe de rendimiento: Intel Core Ultra 5 135U, **Intel(R) Graphics** (gráfica integrada), OpenGL 3 (GL Compatibility), ventana 1280×720, efecto PSX activado.
- **Comandos (cwd en el worktree):** `python -X utf8 tools/run_tests.py --godot <console.exe> --output validation/B07/evidence/attempt_01`; `python -X utf8 tools/pipeline/check_godot_static.py`; `<console.exe> --path . --resolution 1280x720 -s res://tools/perf_probe.gd -- --output=validation/B07/evidence/perf_01`. argv/cwd/fecha/exit en [summary.json](evidence/attempt_01/summary.json).

| ID | Inicio | Exit | Resultado | Evidencia |
|---|---|---|---|---|
| B7-IMPORT | 09:02:41 | 0 | **PASS** · sin errores de motor | [json](evidence/attempt_01/import.json) |
| B7-UNIT | 09:03:02 | 0 | **PASS · 193/193** | [JUnit](evidence/attempt_01/unit_reports/report_1/results.xml) |
| B7-INTEGRATION | 09:03:12 | 0 | **PASS · 223/223** | [JUnit](evidence/attempt_01/integration_reports/report_1/results.xml) |
| B7-SMOKE | 09:06:20 | 0 | **PASS** · F5 600 frames headless | [json](evidence/attempt_01/game_smoke.json) |
| B7-STATIC | 09:06:35 | 0 | **PASS** · `errors` vacío (avisos heredados) | [log](evidence/attempt_01/static.stdout.log) |
| B7-PERF | 09:06:39 | 0 | **Informe generado** (sin umbral) | [perf_report.json](evidence/perf_01/perf_report.json) |
| Manifest | — | 0 | **PASS** `validate_manifest.py --ready --candidate <worktree>` | [log](evidence/attempt_01/manifest.stdout.log) |
| SB-01…SB-29 · CT-01…CT-10 | — | — | 38 PASS por tests con nombre del caso + SB-29 documental | [TRACEABILITY](TRACEABILITY.md) |
| M-01…M-07 | — | — | **NOT_RUN** · creador | [checklist](CREATOR_CHECKLIST.md) |

Invocación abortada antes de este intento (misma mañana, mismo C): creé yo la carpeta de salida antes de llamar al runner, que exige una carpeta nueva, así que **no se ejecutó ningún test**; el probe de rendimiento falló al cargar porque el worktree aún no estaba importado. Sin resultados de prueba; la carpeta se borró y se repitió todo arriba.

### Rendimiento (300 frames por escena, vsync desactivado, sin límite de FPS)

| Escena | Media | p95 | Máx | FPS medio | Draw calls | Objetos |
|---|---|---|---|---|---|---|
| Arena (inicio F5) | 1,74 ms | 2,50 ms | 3,35 ms | 574 | 252 | 930 |
| Guarida | 1,70 ms | 2,74 ms | 6,01 ms | 589 | 174 | 852 |
| Contrato · planta 1 | 1,69 ms | 2,88 ms | 5,42 ms | 593 | 136 | 962 |
| Contrato · planta 2 | 1,67 ms | 2,82 ms | 5,65 ms | 598 | 135 | 970 |
| Contrato · planta 3 (jefe activo) | 1,37 ms | 2,40 ms | 6,28 ms | 728 | 47 | 852 |

Una sola máquina, gráfica integrada, escenas greybox; no sustituye a la medición de H23/H24 con arte final ni a un export Windows.

### Comprobación documental

`tools/pipeline/check_docs.py` informa FAIL solo por «Changed since transfer baseline» (48 archivos, deriva heredada ya presente en `main` antes de B6); ningún otro error.

## Fallos encontrados y corregidos durante el desarrollo

| Fallo | Corrección |
|---|---|
| La bienvenida guardaba `settings.cfg` al abrir el juego y rompía `test_opening_the_game_does_not_create_a_save_file` (regla B4: abrir no escribe) | Abrir no escribe nada; la bienvenida se muestra mientras no hay archivo de opciones y desaparece al guardar cualquier opción |
| Error de sintaxis por un `\n` convertido en salto de línea real al editar con un heredoc | Corregido con edición directa |
| La matriz E2E contaba 3 recargas en vez de 6: aceptar el contrato recarga tras 1 s (`restart_left`) | El test deja correr ese temporizador |

Ningún fallo abierto conocido.

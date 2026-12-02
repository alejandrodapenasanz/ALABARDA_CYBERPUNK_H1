# TEST_RESULTS — B3 (H10, H11, H12)

Lote B3 · rama de desarrollo `B3`, integrada en main · C original `3d7885ab1323c0f7711bc75dd320828260747da9`, P recibido `1fb74c17d4b393300403988054bec6ec24327707` · C2 vigente `a57f41d394afdb37c8279821a14e799ed0c12e75` (solo reloj del runner). Resultados separados por SHA e intento.

## Línea base · main antes de B3 · 2026-12-02

Antes de editar, en `main` `2cf0829` (B2 aprobado), el runner de entonces (`tools/gameplay/run_tests.py`) dio PASS en todo: importación, 68 unitarias, 106 de integración, arranque y regresión H1/H03/H04. Evidencia en [baseline_main_2cf0829](evidence/baseline_main_2cf0829/summary.json).

## Intento 01 · PC Claude · 2026-12-02 · con Godot

- **Entorno real:** Windows 11 Enterprise 10.0.26200, **Godot 4.7.2.stable.official.ed1daf0bf** (console, GL Compatibility, headless), GdUnit4 6.2.3 vendorizado, Python 3.14.7 (venv con `tools/pipeline/requirements.txt`).
- **Candidato:** worktree limpio de C `3d7885ab1323c0f7711bc75dd320828260747da9` creado con `git -c core.longpaths=true worktree add --detach`; HEAD = C y `git -c core.longpaths=true status --porcelain` vacío antes y después. (Sin `core.longpaths`, Git en Windows marca como modificados los ficheros de evidencia con rutas de más de 260 caracteres; no es un cambio real.)
- **Evidencia:** escrita fuera del candidato y copiada después a [evidence/attempt_01](evidence/attempt_01/summary.json).
- **Comando:** `python -X utf8 tools/run_tests.py --godot <GODOT_BIN> --output <EVIDENCE_DIR>`, con cwd en la raíz de C (16:36–16:39 CET).

| ID | Commit probado | Exit | Estado | Evidencia / recuentos |
|---|---|---|---|---|
| B3-STATIC | 3d7885ab… | 0 | PASS | [log](evidence/attempt_01/godot_static.stdout.log): sin errores; avisos gdlint de estilo |
| B3-IMPORT | 3d7885ab… | 0 | PASS | [log](evidence/attempt_01/import.stdout.log), sin errores de motor |
| B3-UNIT | 3d7885ab… | 0 | PASS | **92/92**, 0 fallos/errores/omitidos · [JUnit](evidence/attempt_01/unit_reports/report_1/results.xml) |
| B3-INTEGRATION | 3d7885ab… | 0 | PASS | **136/136**, 0 fallos/errores/omitidos · [JUnit](evidence/attempt_01/integration_reports/report_1/results.xml) |
| B3-SMOKE | 3d7885ab… | 0 | PASS | F5 600 frames headless · [log](evidence/attempt_01/game_smoke.stdout.log) |
| M-01…M-05 | No probado | — | NOT_RUN | Las realiza el creador ([CREATOR_CHECKLIST](CREATOR_CHECKLIST.md)) |

**Comprobaciones de pipeline sobre C:**
- `run_checks.py` PASS: esquema, tests de manifest, documentos/verify_checkout, estático, espacios. [Evidencia](evidence/attempt_01/pipeline_checks/summary.json).
- `validate_manifest.py validation/B03/TEST_MANIFEST.json --ready --candidate <worktree C>` PASS.

**Rutas redactadas:** en los logs copiados, las rutas de este PC se sustituyeron por `<CANDIDATE_C>`, `<EVIDENCE_DIR>`, `<GODOT_BIN>`, `<GODOT_DIR>`, `<REPO>`, `<SCRATCH>`, `<USER_HOME>` y `<USER>`, para no publicar el usuario del equipo. Ningún otro contenido se alteró.

**Candidato anterior y limpieza D-040:** un primer paquete (P `2bce83e`) probó C `0a0433b` con el mismo resultado (92/92, 136/136, smoke) más la regresión H1/H03/H04 en PASS (H1 `passed=34 failed=0 not_run=1`, control negativo exit 100 detectado). Esa evidencia queda en el historial de la rama. Después, a petición del creador (D-040), se retiraron del árbol las pruebas y herramientas H1–H04 y `validation/B02` y se unificaron las suites en `tests/`; el juego no cambió. Por eso esta tabla ya no tiene B3-REGRESSION y todo se repitió sobre el nuevo C.

**Durante el desarrollo** (sobre los commits de checkpoint, no sobre C):
- Las suites revelaron fallos que se corrigieron antes de C: rutas vacías por la sincronización asíncrona del mapa de navegación; balas desviadas que no dañaban a su tirador; muestreos incorrectos en tests H10; dos tests H11 que medían algo distinto de lo especificado.
- Una primera ejecución completa sobre `853200c` dio FAIL solo en la integridad portable. La causa fue que `checkout_manifest.json` no estaba regenerado tras cambiar el runtime; se regeneró.
- Tres comprobaciones por mutación (cámara que da energía, sin grupo de cadáveres, alarma general reversible) fueron detectadas por las suites y revertidas.

## Veredicto técnico (intento 01)

Todas las automáticas críticas dieron PASS sobre C exacto en el PC Claude. **No equivale a VALIDATED**: falta la confirmación independiente de Codex (intento 02) y las manuales del creador. Estado del lote: `INTEGRATION_READY`.

## Intento 02 · PC Codex · 2026-12-02 · PASS

C **`3d7885ab1323c0f7711bc75dd320828260747da9`**, paquete recibido P **`1fb74c17d4b393300403988054bec6ec24327707`**. Cwd `C:/dev/ALABARDA_B3_C_3d7885a`; HEAD exacto y árbol limpio antes/después. Windows 11 10.0.26300, Godot **4.7.2.stable.official.ed1daf0bf**, GdUnit4 6.2.3, Python **3.13.15**. Sin cambios de código; runtime/tests del paquete coinciden con C.

Comando: `python -X utf8 tools/run_tests.py --godot <GODOT_BIN real> --output C:/dev/ALABARDA_B3_CLOSE_20261202/attempt_02`, exit **0**. [Argv/cwd/fechas/entorno y auditoría](evidence/attempt_02/codex_audit.json), [summary](evidence/attempt_02/summary.json). Solo se redactó la ruta personal del usuario como `<USER_HOME>` en la copia de logs; resultados y comandos restantes intactos.

| ID | Commit probado | Exit | Estado | Evidencia |
|---|---|---|---|---|
| B3-STATIC | 3d7885ab… | 0 | PASS | [Estático](evidence/attempt_02/pipeline_checks/godot_static.stdout.log) |
| B3-IMPORT | 3d7885ab… | 0 | PASS | [Importación](evidence/attempt_02/import.json), sin errores de motor |
| B3-UNIT | 3d7885ab… | 0 | PASS | **92/92**, 0 fallos/errores/omitidos; [JUnit](evidence/attempt_02/unit_reports/report_1/results.xml) |
| B3-INTEGRATION | 3d7885ab… | 0 | PASS | **136/136**, 0 fallos/errores/omitidos; [JUnit](evidence/attempt_02/integration_reports/report_1/results.xml) |
| B3-SMOKE | 3d7885ab… | 0 | PASS | [F5 600 frames headless](evidence/attempt_02/game_smoke.json) |

`run_checks.py --output C:/dev/ALABARDA_B3_CLOSE_20261202/candidate_checks`, con Python del venv documentado y cwd en C: **PASS, exit 0** ([pipeline](evidence/attempt_02/pipeline_checks/summary.json)). Manifest desde P contra C limpio: **PASS, exit 0** ([log](evidence/attempt_02/manifest.stdout.log)). No se reejecutan H1–H04 retirados por D-040. Blender/export/gráficos nuevos NOT_RUN: fuera del alcance de este cierre; headless no valida estética/rendimiento.

## Validación del creador y cierre

**APPROVED · D-041 · 2026-12-02.** M-01 enemigos, M-02 sigilo, M-03 seguridad, M-04 rutas y M-05 reintento: **PASS manual declarado (OK)**. [Fuente completa y alcance](APPROVAL.md). SHA manual no aportado, asociado por contexto a la entrega P/C indicada. Los NOT_RUN manuales del intento 01 describen su momento; no se reescriben.

Sin bugs abiertos ni correcciones sobre C. La aceptación funcional no fija balance/arte finales. Merge y retirada de B3 autorizados; B4 NOT_STARTED, prompt preparado.

## Primer merge y corrección del reloj de tests · 2026-12-02

La primera repetición sobre main **`5eba36f397bc037cc3ceafa4016c0a82c04c5200`** dio FAIL en integración: **135 casos registrados, 1 fallo**, exit 100, sin errores/omitidos; faltó ejecutar el último caso de stealth por fail-fast. Unitarias 92/92, importación y smoke PASS. [Evidencia fallida conservada](evidence/closure_20261202/main_attempt_01/summary.json). No se publicó main ni se retiró B3 en ese estado.

[BUG-B3-01](bugs/BUG-B3-01.md) aisló una diferencia entre el paso lógico de 60 Hz de los tests y el delta variable que `move_and_slide` toma fuera de física. La misma aserción falla forzando 240 Hz y pasa con 60 Hz. Se fijó `--fixed-fps 60` en el runner; ninguna aserción ni código del juego cambió.

Nuevo candidato **C2 `a57f41d394afdb37c8279821a14e799ed0c12e75`**, limpio antes/después, rama B3: runner normal **PASS, exit 0**, 92/92 unitarias, 136/136 integración, importación y F5 600 frames. [Summary/JUnit](evidence/closure_20261202/clock_fix_c/summary.json), [SHA/cwd/comando](evidence/closure_20261202/clock_fix_audit.json). Mismas versiones del intento 02. La aprobación del creador cubre el gameplay idéntico; no hay una nueva manual atribuida.

El manifest vigente apunta a C2 y sus comandos incluyen el reloj fijo; los intentos 01/02 anteriores siguen referidos al C original. El intento fallido del merge queda como VALIDATION_FAILED histórico, resuelto técnicamente por C2. Verificación final de main pendiente en este punto del registro.

## Integración final en main · 2026-12-02 · PASS

Primer merge `5eba36f`, seguido de fast-forward con el fix y su paquete a **`ae7dbad27c5b83985db9a05c8d69c74d90463aff`**. Main limpio antes/después, runtime y runner idénticos al C2 validado **`a57f41d394afdb37c8279821a14e799ed0c12e75`**. [Auditoría por SHA](evidence/closure_20261202/main_audit.json).

Comando, desde la raíz: `python -X utf8 tools/run_tests.py --godot <GODOT_BIN real> --output C:/dev/ALABARDA_B3_CLOSE_20261202/main_verification_02`. **Exit 0, PASS: importación, 92/92 unitarias, 136/136 integración, F5 headless 600 frames**; 0 fallos/errores/omitidos. [Summary, argv/cwd, logs y JUnit](evidence/closure_20261202/main_attempt_02/summary.json). Mismas versiones del intento 02. La copia de evidencia redacta únicamente la ruta personal como `<USER_HOME>`; logs/HTML conservan su whitespace original.

BUG-B3-01 cerrado técnicamente. Se conserva el FAIL del primer merge y el control diagnóstico a 240 Hz. La documentación y evidencia posteriores no cambian gameplay ni requieren nuevas manuales. APPROVED por D-041; B4 NOT_STARTED, prompt preparado.

Incidencias documentales conservadas: `--ready` rechazó el estado APPROVED por estar reservado a transferencias INTEGRATION_READY; se conserva ese estado de entrega y se registra aprobación en documentos de cierre ([diagnóstico](evidence/closure_20261202/manifest_lifecycle/explanation.json)). El primer pipeline del paquete C2 falló por hashes documentales aún no actualizados; tras revisar los cambios autorizados y actualizar la referencia, pasó ([FAIL](evidence/closure_20261202/package_checks_01/summary.json), [PASS](evidence/closure_20261202/package_checks_02/summary.json)). Ninguno cambió gameplay ni aserciones.

# TEST_RESULTS — B3 (H10, H11, H12)

Lote B3 · rama `B3` · SHA esperado C `0a0433b9a1785777bfe9ff28a161ca2a201a26f0` · SHA paquete P: comunicado en la entrega.

## Línea base · main antes de B3 · 2026-12-02

Antes de editar, en `main` `2cf0829` (B2 aprobado), el mismo runner dio PASS en todo: importación, 68 unitarias, 106 de integración, arranque y regresión H1/H03/H04. Evidencia en [baseline_main_2cf0829](evidence/baseline_main_2cf0829/summary.json).

## Intento 01 · PC Claude · 2026-12-02 · con Godot

- **Entorno real:** Windows 11 Enterprise 10.0.26200, **Godot 4.7.2.stable.official.ed1daf0bf** (console, GL Compatibility, headless), GdUnit4 6.2.3 vendorizado, Python 3.14.7 (venv con `tools/pipeline/requirements.txt`).
- **Candidato:** worktree limpio de C creado con `git -c core.longpaths=true worktree add --detach`; HEAD = C y `git status --porcelain` vacío antes y después.
- **Evidencia:** escrita fuera del candidato y copiada después a [evidence/attempt_01](evidence/attempt_01/summary.json).
- **Comando:** `python -X utf8 tools/gameplay/run_tests.py --godot <GODOT_BIN> --output <EVIDENCE_DIR>`, con cwd en la raíz de C (15:05–15:10 CET).

| ID | Commit probado | Exit | Estado | Evidencia / recuentos |
|---|---|---|---|---|
| B3-STATIC | 0a0433b9… | 0 | PASS | [log](evidence/attempt_01/godot_static.stdout.log): sin errores; avisos gdlint de estilo |
| B3-IMPORT | 0a0433b9… | 0 | PASS | [log](evidence/attempt_01/import.stdout.log), sin errores de motor |
| B3-UNIT | 0a0433b9… | 0 | PASS | **92/92**, 0 fallos/errores/omitidos · [JUnit](evidence/attempt_01/gameplay_unit_reports/report_1/results.xml) |
| B3-INTEGRATION | 0a0433b9… | 0 | PASS | **136/136**, 0 fallos/errores/omitidos · [JUnit](evidence/attempt_01/gameplay_integration_reports/report_1/results.xml) |
| B3-SMOKE | 0a0433b9… | 0 | PASS | F5 600 frames headless · [log](evidence/attempt_01/game_smoke.stdout.log) |
| B3-REGRESSION | 0a0433b9… | 0 | PASS | `tools/h04/run_tests.py`: H03 unitarias/integración, control negativo (exit 100 esperado y detectado), H1 `RESULT passed=34 failed=0 not_run=1`, integración H04, integridad del kit y referencia portable · [resumen](evidence/attempt_01/regression/summary.json) |
| M-01…M-05 | No probado | — | NOT_RUN | Las realiza el creador ([CREATOR_CHECKLIST](CREATOR_CHECKLIST.md)) |

**Comprobaciones de pipeline sobre C:**
- `run_checks.py` PASS: esquema, tests de manifest, documentos/verify_checkout, estático, espacios. [Evidencia](evidence/attempt_01/pipeline_checks/summary.json).
- `validate_manifest.py validation/B03/TEST_MANIFEST.json --ready --candidate <worktree C>` PASS.

**Rutas redactadas:** en los logs copiados, las rutas de este PC se sustituyeron por `<CANDIDATE_C>`, `<EVIDENCE_DIR>`, `<GODOT_BIN>`, `<GODOT_DIR>`, `<REPO>`, `<SCRATCH>`, `<USER_HOME>` y `<USER>`, para no publicar el usuario del equipo. Ningún otro contenido se alteró.

**Durante el desarrollo** (sobre los commits de checkpoint, no sobre C):
- Las suites revelaron fallos que se corrigieron antes de C: rutas vacías por la sincronización asíncrona del mapa de navegación; balas desviadas que no dañaban a su tirador; muestreos incorrectos en tests H10; dos tests H11 que medían algo distinto de lo especificado.
- Una primera ejecución completa sobre `853200c` dio FAIL solo en la integridad portable. La causa fue que `checkout_manifest.json` no estaba regenerado tras cambiar el runtime; C lo regenera.
- Tres comprobaciones por mutación (cámara que da energía, sin grupo de cadáveres, alarma general reversible) fueron detectadas por las suites y revertidas.

## Veredicto técnico (intento 01)

Todas las automáticas críticas dieron PASS sobre C exacto en el PC Claude. **No equivale a VALIDATED**: falta la confirmación independiente de Codex (intento 02) y las manuales del creador. Estado del lote: `INTEGRATION_READY`.

## Intento 02 · PC Codex (por completar)

Registrar el SHA realmente probado (si no es C: BLOCKED), árbol limpio, versiones reales, comando/cwd/exit/recuentos por ID y evidencia en `evidence/attempt_02/`. No modificar el intento 01.

| ID | Commit | Comando + cwd | Exit | Estado | Evidencia |
|---|---|---|---|---|---|
| B3-IMPORT | | | | NOT_RUN | |
| B3-UNIT | | | | NOT_RUN | |
| B3-INTEGRATION | | | | NOT_RUN | |
| B3-SMOKE | | | | NOT_RUN | |
| B3-REGRESSION | | | | NOT_RUN | |

## Correcciones y repetición

Ninguna sobre C.

## Validación del creador

PENDING_APPROVAL. M-01…M-05 según CREATOR_CHECKLIST; respuesta expresa con fecha y SHA.

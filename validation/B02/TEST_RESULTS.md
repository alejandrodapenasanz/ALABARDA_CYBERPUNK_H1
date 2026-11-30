# TEST_RESULTS — B2 (H07, H08, H09)

Lote B2 · rama `B2` · SHA esperado C `a3622161121e21018c5904c32ec6669526000f79` · SHA paquete P: comunicado en la entrega.

## Intento 01 · PC Claude · 2026-11-30 · con Godot

Entorno real: Windows 11 Enterprise 10.0.26200, **Godot 4.7.2.stable.official.ed1daf0bf** (console, GL Compatibility, headless), GdUnit4 6.2.3 vendorizado, Python 3.14 (venv con `tools/pipeline/requirements.txt`). Candidato: worktree limpio de C creado con `git -c core.longpaths=true worktree add --detach` (HEAD = C, `git status --porcelain` vacío antes y después). Evidencia escrita fuera del candidato y copiada después a [evidence/attempt_01](evidence/attempt_01/summary.json).

Comando: `python -X utf8 tools/gameplay/run_tests.py --godot <GODOT_BIN> --output <EVIDENCE_DIR>`, cwd = raíz de C.

| ID | Commit probado | Exit | Estado | Evidencia / recuentos |
|---|---|---|---|---|
| B2-STATIC | a3622161… | 0 | PASS | [log](evidence/attempt_01/godot_static.stdout.log): sin errores; avisos gdlint de estilo |
| B2-IMPORT | a3622161… | 0 | PASS | [log](evidence/attempt_01/import.stdout.log), sin errores de motor |
| B2-UNIT | a3622161… | 0 | PASS | **68/68**, 0 fallos/errores/omitidos · [JUnit](evidence/attempt_01/gameplay_unit_reports/report_1/results.xml) |
| B2-INTEGRATION | a3622161… | 0 | PASS | **93/93**, 0 fallos/errores/omitidos · [JUnit](evidence/attempt_01/gameplay_integration_reports/report_1/results.xml) |
| B2-SMOKE | a3622161… | 0 | PASS | F5 600 frames headless · [log](evidence/attempt_01/game_smoke.stdout.log) |
| B2-REGRESSION | a3622161… | 0 | PASS | `tools/h04/run_tests.py`: H03 unitarias/integración, control negativo (exit 100 esperado y detectado), H1 `RESULT passed=34 failed=0 not_run=1`, integración H04, integridad del kit y portable · [resumen](evidence/attempt_01/regression/summary.json) |
| M-01…M-05 | No probado | — | NOT_RUN | Las realiza el creador ([CREATOR_CHECKLIST](CREATOR_CHECKLIST.md)) |

Comprobaciones de pipeline sobre la rama: `run_checks.py` PASS (esquema, 16 tests de manifest, documentos/verify_checkout, estático, espacios), `verify_integrity.py` PASS, `validate_manifest.py validation/B02/TEST_MANIFEST.json --ready --candidate <worktree C>` PASS.

**Rutas redactadas:** en los logs copiados, las rutas de este PC se sustituyeron por `<CANDIDATE_C>`, `<EVIDENCE_DIR>`, `<GODOT_BIN>`, `<SCRATCH>`/`<SESSION>` y `<USER>`, para no publicar el usuario del equipo. Ningún otro contenido se alteró.

Durante el desarrollo (sobre los commits de checkpoint, no sobre C) las suites revelaron dos fallos que se corrigieron antes de C: orden de fotograma invertido en un helper de test (H08) y punto de mira de Aimbot en el origen del hitbox (H09). Tres comprobaciones por mutación (guardia katana desactivada, recompensa por vida sin protección, Aimbot sin oclusión) fueron detectadas por las suites y revertidas.

## Veredicto técnico (intento 01)

Todas las automáticas críticas PASS sobre C exacto en el PC Claude. **No equivale a VALIDATED**: falta la confirmación independiente de Codex (intento 02) y las manuales del creador. Estado del lote: `INTEGRATION_READY`.

## Intento 02 · PC Codex (por completar)

SHA realmente probado (si no es C: BLOCKED), árbol limpio, versiones reales, comando/cwd/exit/recuentos por ID y evidencia en `evidence/attempt_02/`. No modificar el intento 01.

| ID | Commit | Comando + cwd | Exit | Estado | Evidencia |
|---|---|---|---|---|---|
| B2-IMPORT | | | | NOT_RUN | |
| B2-UNIT | | | | NOT_RUN | |
| B2-INTEGRATION | | | | NOT_RUN | |
| B2-SMOKE | | | | NOT_RUN | |
| B2-REGRESSION | | | | NOT_RUN | |

## Correcciones y repetición

Ninguna sobre C.

## Validación del creador

PENDING_APPROVAL. M-01…M-05 según CREATOR_CHECKLIST; respuesta expresa con fecha y SHA.

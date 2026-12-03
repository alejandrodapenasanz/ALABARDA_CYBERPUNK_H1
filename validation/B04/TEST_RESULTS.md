# TEST_RESULTS — B4 (H13, H14, H15)

Lote B4 · rama `B4-B5` desde main `ba72feac72b5b43945a54c9e1482f0ebcdbed6a9` · candidato **C `6e436031876145a82ab5b36b11cdba4d4d694338`** (runtime idéntico al checkpoint H15 `be33d0aa058910e54de3c2918ebf635062b65c3c`; C solo añade documentación y la referencia portable). Resultados separados por SHA e intento.

## Línea base · main antes de B4 · 2026-12-03

Antes de editar, en `main` `ba72fea` (B3 aprobado), el runner `tools/run_tests.py` dio PASS en este PC: importación, **92 unitarias**, **136 de integración** y arranque F5 600 frames.

## Checkpoints de desarrollo · árbol de trabajo de la rama

Mismo comando que el intento 01, ejecutado en el árbol de trabajo (no en un worktree limpio) y precedido de `check_godot_static.py` PASS. No sustituyen al intento 01.

| Checkpoint | Commit | Unitarias | Integración | Importación · arranque |
|---|---|---|---|---|
| H13 | `c2eef9f8ca1d40b9fa5c80c243377e2d24b32aca` | 125/125 | 141/141 | PASS |
| H14 | `a95eaa0` | 136/136 | 149/149 | PASS |
| H15 | `be33d0aa058910e54de3c2918ebf635062b65c3c` | 147/147 | 153/153 | PASS |

**Fallos encontrados y corregidos antes de cada checkpoint:**
- **H14:** con 136/136 y 149/149 tests en verde, el runner dio FAIL por errores de Godot al salir: `187 ObjectDB instances were leaked`, `130 resources still in use at exit` y `Pages in use exist at exit in PagedAllocator`. Ninguna suite fallaba por separado; solo al ejecutar el directorio completo. La causa era un ciclo de referencias entre scripts: `ProgressEffects` → `WeaponSlots` → … → `PlayerController`, que tenía una variable de tipo `ProgressEffects`, y lo mismo en `InfiltrationSector`. Se corrigió declarándolas `RefCounted`, con su comentario en el código.
- **H15:** el mismo síntoma apareció al acceder primero a `GameState` (bisección test a test con suites temporales, ya borradas). La causa era `const SHOP_CATALOG := preload(...)`. Se sustituyó por `load()` en la instancia.
- **H15:** `shop_test` corría 1 de 11 casos porque una aserción de tipo erróneo (`assert_int` sobre un valor float) aborta la suite en GdUnit4. Se corrigió la aserción.

## Intento 01 · PC Claude · 2026-12-03 · con Godot

- **Entorno real:** Windows 11 Enterprise 10.0.26200 (`Windows-11-10.0.26200-SP0`), **Godot 4.7.2.stable.official.ed1daf0bf** (console, GL Compatibility, headless), GdUnit4 6.2.3 vendorizado, **Python 3.14.7** (venv aislado con `tools/pipeline/requirements.txt`); sin Blender.
- **Candidato:** worktree limpio de C creado con `git -c core.longpaths=true worktree add --detach <CANDIDATE_C> 6e436031876145a82ab5b36b11cdba4d4d694338`. HEAD = C, y `git -c core.longpaths=true status --porcelain` vacío antes y después.
- **Evidencia:** escrita fuera del candidato y copiada después a [evidence/attempt_01](evidence/attempt_01/summary.json).
- **Comandos** (cwd = raíz de C, 11:06–11:10 CET):
  - `python -X utf8 tools/run_tests.py --godot <GODOT_BIN> --output <EVIDENCE_DIR>`, exit 0.
  - `<venv>/python -X utf8 tools/pipeline/run_checks.py --output <EVIDENCE_DIR>/pipeline_checks --godot-version-only <GODOT_BIN>`, exit 0.

| ID | Commit probado | Exit | Estado | Evidencia / recuentos |
|---|---|---|---|---|
| B4-STATIC | 6e436031… | 0 | PASS | [log](evidence/attempt_01/pipeline_checks/godot_static.stdout.log): sin errores; avisos gdlint de estilo heredados |
| B4-IMPORT | 6e436031… | 0 | PASS | [log](evidence/attempt_01/import.stdout.log), sin errores de motor |
| B4-UNIT | 6e436031… | 0 | PASS | **147/147**, 0 fallos/errores/omitidos, sin errores de motor al salir · [JUnit](evidence/attempt_01/unit_reports/report_1/results.xml) |
| B4-INTEGRATION | 6e436031… | 0 | PASS | **153/153**, 0 fallos/errores/omitidos, sin errores de motor al salir · [JUnit](evidence/attempt_01/integration_reports/report_1/results.xml) |
| B4-SMOKE | 6e436031… | 0 | PASS | F5 600 frames headless · [log](evidence/attempt_01/game_smoke.stdout.log) |
| M-01…M-06 | No probado | — | NOT_RUN | Las realiza el creador ([CREATOR_CHECKLIST](CREATOR_CHECKLIST.md)) |

**Comprobaciones de pipeline sobre C:**
- `run_checks.py` PASS: esquema, tests de manifest, documentos y referencia portable (`verify_checkout`, 3499 ficheros y 718 enlaces), estático y espacios. [Evidencia](evidence/attempt_01/pipeline_checks/summary.json).
- `validate_manifest.py validation/B04/TEST_MANIFEST.json --ready --candidate <CANDIDATE_C>` PASS, exit 0 ([log](evidence/attempt_01/manifest.stdout.log)).

**Recuentos frente a la base:** +55 unitarias (`save_data` 7, `save_store` 9, `game_state` 10, `progress_effects` 7, `firmware` 11, `shop` 11) y +17 de integración (`progress` 5, `firmware_game` 8, `shop_game` 4). Ninguna prueba heredada se retiró ni se relajó; `main_scene_test` solo pasa a usar un guardado aislado.

**Guardado real intacto:** los tests escriben en `user://test_saves/<etiqueta>_<usec>_<aleatorio>`, que se borra al terminar. Tras las ejecuciones no existe `user://saves` en este PC.

**Rutas redactadas:** en los logs copiados, las rutas de este PC se sustituyeron por `<CANDIDATE_C>`, `<EVIDENCE_DIR>`, `<GODOT_BIN>`, `<SCRATCH>` y `<USER>`, para no publicar el usuario del equipo. Ningún otro contenido se alteró.

## Veredicto técnico (intento 01)

Todas las automáticas críticas dieron PASS sobre C exacto en el PC Claude. **No equivale a VALIDATED**: faltan la repetición independiente de Codex (intento 02) y las manuales del creador. Estado del lote: `INTEGRATION_READY`.

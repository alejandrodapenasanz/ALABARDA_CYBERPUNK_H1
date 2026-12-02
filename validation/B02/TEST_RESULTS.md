# TEST_RESULTS — B2 (H07, H08, H09)

Lote B2 · rama `B2` · SHA esperado C `a3622161121e21018c5904c32ec6669526000f79` · SHA paquete P recibido `87b0bfedcfd2ac679548e5c0fed5c00dd4f468bb`.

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

## Intento 02 · PC Codex · 2026-11-30 · PASS automático

Probado **C = `a3622161121e21018c5904c32ec6669526000f79`** en `C:/dev/ALABARDA_B2_C_a362216`, worktree separado, limpio antes y después. Paquete leído desde **P = `87b0bfedcfd2ac679548e5c0fed5c00dd4f468bb`**, rama B2 del directorio habitual. `validate_manifest.py --ready --candidate` PASS antes de ejecutar; copia registrada del chequeo en [manifest_ready.json](evidence/attempt_02/manifest_ready.json). El código, escenas, recursos, tests y runners de juego/regresión son idénticos entre C y P ([diff vacío](evidence/attempt_02/runtime_diff_c_to_package.stdout.log)).

Entorno real: **Windows 11 Home 10.0.26300**, **Godot 4.7.2.stable.official.ed1daf0bf**, proyecto GL Compatibility, ejecución headless, **GdUnit4 6.2.3**, **Python 3.13.15**, gdtoolkit 4.5.0 y jsonschema 4.23.0. Python del entorno externo `C:/dev/tools/alabarda-pipeline-v21-venv/Scripts/python.exe`; Godot console localizado en la instalación existente. Sin instalación de dependencias ni cambios del candidato.

Comando principal, cwd = raíz de C: `python -X utf8 tools/gameplay/run_tests.py --godot <GODOT_BIN> --output C:/dev/ALABARDA_B2_EVIDENCE_20261130/attempt_02` → **exit 0**. El estático se ejecutó por separado con `python -X utf8 tools/pipeline/check_godot_static.py` → **exit 0**. Los JSON enlazados conservan argv, cwd, fecha y exit de cada comando, con sustitución de rutas locales descrita abajo.

| ID | Commit | Comando (cwd = C) | Exit | Estado | Evidencia / recuentos |
|---|---|---|---|---|---|
| B2-STATIC | a3622161… | `python -X utf8 tools/pipeline/check_godot_static.py` | 0 | PASS | [log](evidence/attempt_02/godot_static.stdout.log): 61 scripts, 19 recursos, 0 errores; 20 hallazgos legados aceptados y 9 avisos de estilo |
| B2-IMPORT | a3622161… | Godot `--headless --path C --editor --import --quit` | 0 | PASS | [comando/log](evidence/attempt_02/import.json), sin errores de motor |
| B2-UNIT | a3622161… | GdUnit CLI, `-a res://tests/gameplay/unit --ignoreHeadlessMode` | 0 | PASS | **68/68**, 0 fallos/errores/omitidos · [JUnit](evidence/attempt_02/gameplay_unit_reports/report_1/results.xml), [comando](evidence/attempt_02/gameplay_unit.json) |
| B2-INTEGRATION | a3622161… | GdUnit CLI, `-a res://tests/gameplay/integration --ignoreHeadlessMode` | 0 | PASS | **93/93**, 0 fallos/errores/omitidos · [JUnit](evidence/attempt_02/gameplay_integration_reports/report_1/results.xml), [comando](evidence/attempt_02/gameplay_integration.json) |
| B2-SMOKE | a3622161… | Godot `--headless --path C --fixed-fps 60 --quit-after 600` | 0 | PASS | F5, 600 frames · [comando/log](evidence/attempt_02/game_smoke.json) |
| B2-REGRESSION | a3622161… | `python -X utf8 tools/h04/run_tests.py --godot <GODOT_BIN> --output <EVIDENCE_DIR>/regression` | 0 | PASS | [resumen](evidence/attempt_02/regression/summary.json): H03 **8+8**, H04 **4**, H1 **34 PASS / 0 FAIL / 1 NOT_RUN**; control negativo detectado (exit 100 esperado); integridad portable y del kit PASS |
| M-01…M-05 | No probado | Las realiza el creador | — | NOT_RUN | [CREATOR_CHECKLIST](CREATOR_CHECKLIST.md) |

Auditoría de los JUnit y del SHA posterior: [codex_audit.json](evidence/attempt_02/codex_audit.json), PASS. Pipeline sobre C: [pipeline_candidate/summary.json](evidence/attempt_02/pipeline_candidate/summary.json), PASS/exit 0 (schema, 16 tests del manifest, documentos/integridad portable, estático, whitespace y dependencias). El runner usa timeout de 300 s para integración aunque el manifest admite 600 s; terminó dentro del límite, sin modificar ninguno.

Los originales completos permanecen en `C:/dev/ALABARDA_B2_EVIDENCE_20261130/attempt_02`. La copia versionada sustituye únicamente rutas de máquina por `<CANDIDATE_C>`, `<PACKAGE_P>`, `<EVIDENCE_DIR>`, `<GODOT_BIN>`, `<PYTHON_BIN>` y `<USERPROFILE>`; los XML siguen siendo válidos. [Inventario de hashes originales/publicados](evidence/attempt_02/evidence_inventory.json). Se conservan logs completos, JSON y JUnit; no se copian los informes HTML generados. El intento 01 queda intacto.

Entrega documental: `run_checks.py --output C:/dev/ALABARDA_B2_EVIDENCE_20261130/delivery_checks` PASS/exit 0; integridad portable 3.098 archivos y 691 enlaces. El `git diff --cached --check` completo detectó únicamente una línea final vacía emitida por Godot en `game_smoke.stdout.log` y `regression/regression/startup.stdout.log`. Se conservan ambos logs sin recortarlos; la comprobación de whitespace excluye expresamente esos dos archivos de evidencia y usa `core.whitespace=cr-at-eol` para los finales CRLF del repositorio.

**Veredicto:** automáticas de Codex PASS, sin bugs detectados ni correcciones. Por la instrucción específica de `next_prompt.md`, B2 permanece `INTEGRATION_READY`, con revisión humana pendiente; no se declara `VALIDATED` ni `APPROVED`. No se ejecutaron manuales, gráficos, Blender ni export Windows. El clic físico histórico H1 permanece NOT_RUN en headless. Siguiente paso: creador prueba M-01…M-05 en F5 sobre B2 y comunica OK/KO y SHA.

## Correcciones y repetición

Ninguna sobre C.

## Validación del creador

PENDING_APPROVAL. M-01…M-05 según CREATOR_CHECKLIST; respuesta expresa con fecha y SHA.


## Revisión del creador y corrección · 2026-11-30 / 2026-12-01

[Comunicación original y aclaraciones](evidence/manual_review_20261130/CREATOR_RESULTS.md): M-01 incidencia de acceso, M-02 incompleta, M-03 desvío OK, M-04 solo autoHP confirmado, M-05 requiere liberar/cambiar objetivo y mayor claridad. No aprobación B2. Se registran [BUG-B2-01](bugs/BUG-B2-01.md) y [BUG-B2-02](bugs/BUG-B2-02.md); D-034 autoriza los cambios locales y D-035 anota recordatorios. Los intentos 01/02 anteriores quedan intactos.

## Intento 03 · PC Codex · PASS automático sobre corrección

**C `66f784b5d5a25b7142e27bb8ec2c61f10d44af95`**, worktree `C:/dev/ALABARDA_B2_C_66f784b`, limpio antes y después; [identidad](evidence/attempt_03/identity.json). Manifest externo actualizado a 100 casos pasó --ready antes del runner. Godot 4.7.2.stable.official.ed1daf0bf, GdUnit4 6.2.3, Python 3.13.15, Windows 11 Home 10.0.26300, headless/Compatibility. Runner ejecutado 2026-11-30; estático/pipeline y entrega completados 2026-12-01. Fechas reales de cada proceso conservadas.

Comando, cwd raíz de C: `python -X utf8 tools/gameplay/run_tests.py --godot <console real> --output C:/dev/ALABARDA_B2_REVIEW_20261130/attempt_03`, exit 0. [Argv/cwd/fechas/exit exactos](evidence/attempt_03/preflight/runner.json); [resultados](evidence/attempt_03/summary.json).

| ID | Exit | Resultado |
|---|---:|---|
| B2-STATIC | 0 | PASS, 62 scripts/19 recursos; hallazgos legados/avisos de estilo documentados en [log](evidence/attempt_03/preflight/static.stdout.log) |
| B2-IMPORT | 0 | PASS, sin errores de motor |
| B2-UNIT | 0 | PASS 68/68, cero fallos/errores/omitidos |
| B2-INTEGRATION | 0 | PASS 100/100, cero fallos/errores/omitidos; siete regresiones nuevas |
| B2-SMOKE | 0 | PASS, F5 600 frames |
| B2-REGRESSION | 0 | PASS, H03 8+8, H04 4, H1 34/0/1 NOT_RUN headless; control negativo esperado exit 100 |
| M-01…M-05 en C nuevo | — | NOT_RUN por Codex; retest del creador pendiente |

Pipeline de C PASS ([summary](evidence/attempt_03/pipeline/summary.json)). Logs/JSON/JUnit originales copiados sin HTML/CSS redundantes ni alteración de rutas. No nuevas ejecuciones visuales, manuales, Blender ni export Windows. Estado INTEGRATION_READY, no VALIDATED/APPROVED. La corrección no cambia posición/modelo del arma en mano; no inicia B3 ni fusiona main.

Empaquetado documental: [primera comprobacion](evidence/attempt_03/delivery_checks_01/summary.json) fallo solo por lineas vacias nuevas al final de dos documentos; corregidas sin tocar evidencia previa ni runtime. [Repeticion](evidence/attempt_03/delivery_checks_02/summary.json) PASS en todos los controles.


## Intento 04 · D-036 · 2026-12-02 · PASS automático

Encargo del creador: permitir que las armas atraviesen enemigos conservando paredes, revisable si no le gusta. No comunica nuevos OK/KO ni aprueba B2. C **`e48fad52742c923535ed1c54700f5399d5f01507`**, paquete previo a666708, worktree `C:/dev/ALABARDA_B2_C_e48fad5` limpio antes/después. No cambios de modelo/transform/material/animación ni daño. Los intentos 01–03 se conservan completos.

Preparación sobre árbol en edición: focused_01 exit 105 (el test nuevo usaba un nombre de catálogo inexistente; corregido a CATALOG_ORDER); focused_02 exit 100, 13 casos/5 aserciones fallidas (dos de paredes, comparación de yaw equivalente +PI/-PI y dos del test nuevo que cambiaba arma aún ocupada). focused_03 exit 100, solo dos fallos de pared; los probes mostraron tolerancia de contacto durante deslizamiento. Separación de 0,005 m en el movimiento resuelve esas penetraciones; focused_04 exit 0, 13/13, sin fallos/errores/skips/orphans. No se eliminan ni relajan aserciones previas. Estos ensayos preparatorios no se atribuyen al SHA C limpio.

Validación de C: manifest --ready PASS antes del runner. Godot 4.7.2.stable.official.ed1daf0bf, GdUnit4 6.2.3, Python 3.13.15, Windows 11 Home 10.0.26300; headless/Compatibility. `python -X utf8 tools/gameplay/run_tests.py --godot <console real> --output C:/dev/ALABARDA_B2_COLLISION_20261202/attempt_04`, cwd C, exit 0. [Argv y fechas exactos](evidence/attempt_04/preflight/runner.json), [summary](evidence/attempt_04/summary.json), [estático](evidence/attempt_04/preflight/static.stdout.log).

| ID | Exit | Resultado |
|---|---:|---|
| B2-STATIC | 0 | PASS, 63 scripts/19 recursos, avisos heredados registrados |
| B2-IMPORT | 0 | PASS |
| B2-UNIT | 0 | PASS, 68 tests, 0 fallos/errores/omitidos |
| B2-INTEGRATION | 0 | PASS, 104 tests, 0 fallos/errores/omitidos |
| B2-SMOKE | 0 | PASS, 600 frames |
| B2-REGRESSION | 0 | PASS, H03 8+8, H04 4, H1 34/0/1 NOT_RUN headless, control negativo esperado exit 100 |
| M-01…M-06 | — | NOT_RUN por Codex; las realiza el creador |

Resultado técnico PASS. Sin manuales, aprobación visual, Blender ni export nuevos. Estado INTEGRATION_READY; revisión funcional y diseño visual pendientes del creador. No merge a main ni otro lote. D-036 puede revertirse por petición del creador con nuevo candidato y pruebas.


## Revisión manual posterior · 2026-12-02

[Respuesta literal y aclaración](evidence/manual_review_20261202/CREATOR_RESULTS.md): M-01, M-02, M-03, M-04 y M-05 **PASS comunicados por el creador**; M-06 **FAIL** por bloqueo de giro contra pared. Asociado por contexto a C e48fad5/P7743a88; el creador no escribió SHA ni aportó captura/log. No aprobación global B2. D-037 autoriza recoger/inclinar temporalmente el arma y restaurarla al separarse. BUG-B2-01/02 cerrados por sus retests; BUG-B2-03 abierto y corregido a continuación.

## Intento 05 · D-037 · 2026-12-02 · PASS automático

C **`31d788a96488f9f314e3c40c609255d17261f91b`**, worktree `C:/dev/ALABARDA_B2_C_31d788a`, limpio antes/después. Manifest --ready PASS antes del runner. Godot 4.7.2.stable.official.ed1daf0bf, GdUnit4 6.2.3, Python 3.13.15, Windows 11 Home 10.0.26300, headless/Compatibility. Preparación en árbol en edición: focused_01 exit 105 (tipo float no inferido en un test nuevo); corregido explícitamente. focused_02 exit 0: 15 casos, cero fallos/errores/skips/orphans. Antes de C se añadió rechazo rápido de destinos ocupados con hull cacheado; la ejecución completa siguiente valida ese código final. Ensayos preparatorios no atribuidos a C.

Comando en C: `python -X utf8 tools/gameplay/run_tests.py --godot <console real> --output C:/dev/ALABARDA_B2_FREELOOK_20261202/attempt_05`, exit 0. [Argv/cwd/fechas](evidence/attempt_05/preflight/runner.json), [summary](evidence/attempt_05/summary.json), [estático](evidence/attempt_05/preflight/static.stdout.log).

| ID | Exit | Resultado |
|---|---:|---|
| B2-STATIC | 0 | PASS, 63 scripts/19 recursos; avisos heredados registrados |
| B2-IMPORT | 0 | PASS |
| B2-UNIT | 0 | PASS 68, 0 fallos/errores/omitidos |
| B2-INTEGRATION | 0 | PASS 106, 0 fallos/errores/omitidos |
| B2-SMOKE | 0 | PASS 600 frames |
| B2-REGRESSION | 0 | PASS H03 8+8, H04 4, H1 34/0/1 NOT_RUN headless; negativo esperado exit 100 |
| Retest M-06 en C nuevo | — | NOT_RUN; lo realiza el creador |

Dos tests cambian su expectativa angular por decisión D-037: cámara libre en vez de bloqueada, conservando las aserciones de geometría/poses fuera de paredes. Dos casos nuevos: 360° para seis armas en ambos sentidos, ratón/asistencia, jugador inmóvil y adaptación real; restauración exacta del mount y poses de animación. Sin manuales/Blender/export nuevos. INTEGRATION_READY; comodidad/presentación y aprobación B2 pendientes. Los OK M-01…M-05 permanecen en su candidato y no se atribuyen como ejecución nueva. No merge ni inicio de otro lote.

Comprobaciones del paquete: [pipeline documental](evidence/attempt_05/pipeline/summary.json) PASS (esquema, 16 tests del manifest, documentos, estático y whitespace); [checkout portable](evidence/attempt_05/delivery_verify/checkout.stdout.log) PASS, 3105 archivos y 699 enlaces; [manifest ready](evidence/attempt_05/delivery_verify/manifest_ready.stdout.log) PASS sobre C limpio. Los logs previos se conservan byte a byte.

## Aprobación del creador — D-039 · 2026-12-02

**APPROVED** por encargo expreso de cierre/integración/publicación/retirada de B2. [Fuente y alcance](APPROVAL.md). Entrega 86e478a, runtime C 31d788a con 68+106 y regresiones PASS (Intento 05). Aceptación global de la corrección D-037; no se añade un PASS manual desglosado ni se reescriben los NOT_RUN/KO históricos. BUG-B2-03 cerrado. La integración en main se verificará y registrará aparte. Presentación D-029/D-035/D-038 futura; B3 no iniciado.

Preparación del cierre: el validador --ready rechazó poner APPROVED en el manifest (exit 1: «Ready transfer must declare INTEGRATION_READY»). Se conserva el manifest de transferencia original y se registra APPROVED en APPROVAL/HANDOFF/ROADMAP, sin modificar el validador ni el código. Evidencia en evidence/closure_20261202/preflight/ready_approved_state.stdout.log.

## Integración en main · 2026-12-02 · PASS

SHA probado **`0065bba9d64177d38cccb14cf18fbb5f934da49d`**, merge de B2 aprobado sobre main. Árbol limpio antes/después, runtime idéntico a C 31d788a; no se atribuye esta ejecución al paquete documental posterior. Godot 4.7.2.stable.official.ed1daf0bf, GdUnit4 6.2.3, Python 3.13.15, Windows 11 10.0.26300, headless/Compatibility.

Cwd `C:/dev/ALABARDA_CYBERPUNK_H1`; `python -X utf8 tools/gameplay/run_tests.py --godot <console real> --output C:/dev/ALABARDA_B2_CLOSE_20261202/main_verification`, exit 0. [Argv y fechas exactas](evidence/closure_20261202/main_checks/runner.json), [summary](evidence/closure_20261202/main/summary.json), [JUnit integración](evidence/closure_20261202/main/gameplay_integration_reports/report_1/results.xml).

| Comprobación | Exit | Resultado |
|---|---:|---|
| Estático y pipeline documental | 0 | PASS, 63 scripts/19 recursos; 16 tests del manifest |
| Importación | 0 | PASS |
| Unitarias | 0 | PASS 68, 0 fallos/errores/omitidos |
| Integración | 0 | PASS 106, 0 fallos/errores/omitidos |
| Arranque F5 headless | 0 | PASS 600 frames |
| Regresión H1/H03/H04 | 0 | PASS; H1 34/0/1 NOT_RUN headless, H03 8+8, H04 4, control negativo esperado exit 100 |
| Checkout portable | 0 | PASS, 3106 archivos/705 enlaces |

[Pipeline](evidence/closure_20261202/postmerge_checks/summary.json), [checkout](evidence/closure_20261202/main_checks/checkout.stdout.log), [identidad](evidence/closure_20261202/identity.json). Sin nuevas manuales/Blender/export; aprobación expresa D-039 registrada aparte. Se conservan todos los intentos previos y el rechazo preparatorio del estado APPROVED en el manifest (resuelto manteniendo su contrato INTEGRATION_READY). Evidencia copiada sin alterar bytes.

# TEST_RESULTS — B5 (H16, H17, H18)

## Revisión vigente · escritorio D-044 · Codex · 2026-12-04

**C `a84fd346298b93e162d14fdfb8a17a6a73f82ec0`**, rama `B4-B5`, base recibida `3c7b301` (paquete anterior para C `2fca678`). Worktree `C:/dev/ALABARDA_WSC_a84fd34`, limpio antes y después; [auditoría](evidence/workstation_20261204/candidate_audit.json). Esta revisión no se atribuye al C anterior ni repite su aprobación humana. Encargo y elección del panel grande: D-044.

| Comprobación | Resultado | Evidencia |
|---|---|---|
| Importación | PASS, exit 0 | [log](evidence/workstation_20261204/import.stdout.log) |
| Unitarias | PASS, 170/170, 0 errores/fallos/omitidos | [JUnit](evidence/workstation_20261204/unit_reports/report_1/results.xml) |
| Integración | PASS, 182/182, 0 errores/fallos/omitidos | [JUnit](evidence/workstation_20261204/integration_reports/report_1/results.xml) |
| F5 headless 600 frames | PASS, exit 0 | [log](evidence/workstation_20261204/game_smoke.stdout.log) |
| Estático | PASS, 104 scripts / 29 recursos, avisos heredados | [log](evidence/workstation_20261204/static.stdout.log) |
| Ventana real / cinco feeds | PASS, exit 0; cambio de píxeles entre 0 y 3 s | [datos](evidence/workstation_20261204/graphics/graphics.json), [log](evidence/workstation_20261204/graphics.stdout.log) |
| Aprobación visual y M-01…M-07 | NOT_RUN por el creador | No inferir aceptación desde las capturas |

Entorno real: Windows 11 `10.0.26300`, Godot `4.7.2.stable.official.ed1daf0bf`, Compatibility/OpenGL 3.3, NVIDIA RTX 4050 Laptop, driver 621.24, ventana 1280×720, GdUnit4 6.2.3. Python 3.13.15 para runner/estático. Blender 4.5.3 detectado; solo se consultó su versión, no fue necesario modificar modelos.

Comandos exactos, cwd, fechas, exits y logs en [summary.json](evidence/workstation_20261204/summary.json), [graphics.json de ejecución](evidence/workstation_20261204/graphics.json) y [static.json](evidence/workstation_20261204/static.json). Runner: `python -X utf8 tools/run_tests.py --godot <console.exe> --output <directorio nuevo>`; gráfico: `<console.exe> --path . --resolution 1280x720 -s res://tools/art/workstation_probe.gd -- --output=<directorio nuevo>`.

Caso añadido: los cuatro monitores secundarios no abren la tienda con F; el central sí, muestra sesión activa y la limpia al cerrar. Las doce pruebas previas de guarida siguen pasando, sin relajar aserciones. No hay nuevas compras ni cambios en los guardados del jugador: suites/probe usan `SaveFixture`; el smoke normal solo carga la partida.

Durante el desarrollo, antes de C, Godot detectó dos errores de inferencia de `Vector2` en el dibujo de mano/radar; se corrigieron con tipos explícitos y se repitieron importación, probe y pruebas. El primer `git diff --check` señaló CRLF como whitespace; el chequeo oficial usa `core.whitespace=cr-at-eol`, preservando los bytes históricos. No fueron fallos del candidato final. Se conserva el aviso heredado de navegación al crear varias escenas en el test de reaparición; sin errores ni fallos JUnit.

Límites: capturas con cámara de inspección y jugador oculto (HUD oculto salvo captura del panel), no prueba de sensaciones ni certificación de rendimiento. El panel grande B5 permanece por elección del creador; su captura muestra el texto/HUD heredados que aún requieren pulido de legibilidad. Sin export Windows, nuevos modelos de armas, cambios de balance, merge ni publicación. B5 sigue pendiente de aprobación manual.

## Resultados anteriores conservados · C 2fca678 · 2026-12-03

- **Lote:** B5.
- **Rama:** `B4-B5`, sobre B4 aprobado `7ca6a09194c394d6a2a7045064c93578b131b25e`.
- **Candidato C:** `2fca6785d70a008ecc2e34c4a2b193a48de04eeb`. Su runtime es idéntico al del checkpoint H18 `a720b38`; C solo añade documentación y la referencia portable.

Resultados separados por SHA e intento.

## Línea base · B4 aprobado · 2026-12-03

En `7ca6a09`, antes de editar, el runner `tools/run_tests.py` dio PASS en este PC: importación, **147 unitarias**, **153 de integración** y arranque F5 600 frames.

## Checkpoints de desarrollo · árbol de trabajo de la rama

Mismo comando que el intento 01, ejecutado en el árbol de trabajo (no en un worktree limpio) y precedido de `check_godot_static.py` PASS. No sustituyen al intento 01.

| Checkpoint | Commit | Unitarias | Integración | Importación · arranque |
|---|---|---|---|---|
| H16 guarida y ordenador | `bb0c40e` | 147/147 | 165/165 | PASS |
| H17 entregas, montaje y USB | `2145813` | 160/160 | 172/172 | PASS |
| H18 arsenal, ultimate y vitrina | `a720b38` | 170/170 | 181/181 | PASS |

**Fallos encontrados y corregidos antes de cada checkpoint:**
- **H16, clic en pestañas:** el test fallaba porque la fila de pestañas aún no estaba colocada cuando se leía su posición. El test espera ahora un fotograma.
- **H16, objetos liberados:** `Main.prompt_of` recibía objetos ya liberados. El parámetro pasa a `Variant` y se comprueba con `is_instance_valid`.
- **H17, aviso de instalación:** `main` tapaba el aviso de instalación de mejora o firmware. Ahora el aviso lo da solo la bahía e incluye «reiniciando intento».
- **H17, texto de B4:** `shop_game_test` (B4) esperaba «PENDIENTE DE ENTREGA». La terminal muestra ahora la etapa de la entrega («EN CAMINO»); se cambió la expectativa y se dejó un comentario.
- **H17, expectativas de `delivery_test`:** dos eran erróneas y se corrigieron:
  - El caso de puerta llena devuelve `DOOR_FULL`.
  - Tras un fallo simulado después de la copia `.bak`, el temporal completo se recupera al reabrir, como en B4. Esa aserción se retiró y el reintento comprueba un solo paso.
- **H17, nombre de variable:** una variable `position` ocultaba `Control.position`; se renombró.
- **H18, tipos:** un error de inferencia de tipos abortaba `arsenal_game_test` al cargar; se pusieron tipos explícitos.
- **gdlint:** los avisos de orden de declaraciones y de argumento sin usar se corrigieron.

## Intento 01 · PC Claude · 2026-12-03 · con Godot

- **Entorno real:**
  - Windows 11 Enterprise 10.0.26200 (`Windows-11-10.0.26200-SP0`).
  - **Godot 4.7.2.stable.official.ed1daf0bf** (console, GL Compatibility, headless).
  - GdUnit4 6.2.3 vendorizado.
  - **Python 3.14.7** (venv aislado con `tools/pipeline/requirements.txt`).
  - Sin Blender.
- **Candidato:** worktree limpio de C creado con `git worktree add --detach <CANDIDATE_C> 2fca6785d70a008ecc2e34c4a2b193a48de04eeb`. HEAD = C, y `git status --porcelain` vacío antes y después.
  - Un primer intento de crear el worktree dentro de la carpeta temporal falló por la longitud de la ruta.
  - Esa ejecución corrió en el árbol de trabajo (también en C y limpio) y se descartó; no forma parte de esta evidencia.
- **Evidencia:** escrita fuera del candidato y copiada después a [evidence/attempt_01](evidence/attempt_01/summary.json).
- **Comandos** (cwd = raíz de C, 13:58–14:05 CET):
  - `python -X utf8 tools/run_tests.py --godot <GODOT_BIN> --output <EVIDENCE_DIR>`, exit 0.
  - `<venv>/python -X utf8 tools/pipeline/run_checks.py --output <EVIDENCE_DIR>/pipeline_checks --godot-version-only <GODOT_BIN>`, exit 0.

| ID | Commit probado | Exit | Estado | Evidencia / recuentos |
|---|---|---|---|---|
| B5-STATIC | 2fca6785… | 0 | PASS | [log](evidence/attempt_01/pipeline_checks/godot_static.stdout.log): sin errores; avisos gdlint de estilo heredados |
| B5-IMPORT | 2fca6785… | 0 | PASS | [log](evidence/attempt_01/import.stdout.log), sin errores de motor |
| B5-UNIT | 2fca6785… | 0 | PASS | **170/170**, 0 fallos/errores/omitidos, sin errores de motor al salir · [JUnit](evidence/attempt_01/unit_reports/report_1/results.xml) |
| B5-INTEGRATION | 2fca6785… | 0 | PASS | **181/181**, 0 fallos/errores/omitidos, sin errores de motor al salir · [JUnit](evidence/attempt_01/integration_reports/report_1/results.xml) |
| B5-SMOKE | 2fca6785… | 0 | PASS | F5 600 frames headless · [log](evidence/attempt_01/game_smoke.stdout.log) |
| M-01…M-07 | No probado | — | NOT_RUN | Las realiza el creador ([CREATOR_CHECKLIST](CREATOR_CHECKLIST.md)) |

**Comprobaciones de pipeline sobre C:**
- `run_checks.py` PASS ([evidencia](evidence/attempt_01/pipeline_checks/summary.json)):
  - esquema y tests de manifest;
  - documentos y referencia portable: 3024 ficheros y 699 enlaces;
  - estático y espacios;
  - versión de Python, dependencias y versión de Godot.
- `validate_manifest.py validation/B05/TEST_MANIFEST.json --ready --candidate <CANDIDATE_C>` PASS, exit 0 ([log](evidence/attempt_01/manifest.stdout.log)).
  - Una primera ejecución dio FAIL porque el validador toma la palabra «Completar» de dos pasos manuales por un campo de plantilla sin rellenar.
  - Se cambió por «Terminar» y se repitió: PASS.

**Recuentos frente a la base:**
- **+23 unitarias:** `delivery` 13 y `loadout` 10.
- **+28 de integración:** `hideout` 12, `delivery_game` 7 y `arsenal_game` 9.
- **Pruebas heredadas adaptadas, sin relajar lo que comprueban:**
  - `firmware_game_test`: la estación USB de la arena pasa al flujo PC → entrega → mesa.
  - `shop_game_test`: usa el PC de la guarida y espera «EN CAMINO».

**Guardado real:** los tests escriben en `user://test_saves/<etiqueta>_<usec>_<aleatorio>`, que se borra al terminar; tras las ejecuciones, `test_saves` está vacío.
- En `user://saves/` hay un `progress.json` con esquema 2, fechado a las 13:03, durante el desarrollo de H17.
- Las tres ejecuciones completas posteriores (H17 13:27, H18 13:41 e intento 01 13:58) no lo modificaron: las suites actuales no escriben ahí.
- No se ha confirmado si lo creó una partida manual o una versión temprana de un test. No se ha tocado.
- El creador debería copiarlo o moverlo antes de las pruebas manuales ([CREATOR_CHECKLIST](CREATOR_CHECKLIST.md) 0.3).

**Rutas redactadas:** en los logs copiados, las rutas de este PC se sustituyeron por `<CANDIDATE_C>`, `<EVIDENCE_DIR>`, `<GODOT_BIN>`, `<SCRATCH>` y `<USER>`. Ningún otro contenido se alteró.

## Veredicto técnico (intento 01)

Todas las automáticas críticas dieron PASS sobre C exacto en el PC Claude. **No equivale a VALIDATED**: faltan la repetición independiente de Codex (intento 02) y las manuales del creador. Estado del lote: `INTEGRATION_READY`.

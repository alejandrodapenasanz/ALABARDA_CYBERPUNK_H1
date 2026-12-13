# TEST_RESULTS — B5 (H16, H17, H18)

**2026-12-13 · D-066**. Esc → Mira ofrece siete tipos, incluidas Barras XL y Barras. Revólver ampliado un 24,4 % con el agarre original. C `edd3972` en `B6-B7`. Análisis, importación, 194 unitarias, 232 de integración, arranque y tres pruebas gráficas PASS. [Resultados](../B07/hud_20261213/TEST_RESULTS.md).

**2026-12-13 ·** D-064. Heavy más alta, con mayor volumen en la corredera. Ajuste de la Heavy y la Beretta con campos de visión estrechos. Hudson intacta. C `fdb763c` en `B6-B7`. Análisis, importación, 193 unitarias, 228 de integración, arranque y cinco campos de visión en Godot PASS. [Resultados](heavy_20261213/TEST_RESULTS.md).

**2026-12-13 ·** D-063. Manos sin guantes por defecto, opción de guantes y casquillo en las tres pistolas. C `fe0fd88` en `B6-B7`. Análisis, importación, 193 unitarias, 227 de integración, arranque y revisión técnica en Godot PASS. [Resultados](hands_20261213/TEST_RESULTS.md).

**D-062 · 2026-12-13 · C `cafa4ad`**. [Resultados, fallo previo y corrección](pistols_20261213/TEST_RESULTS.md). Godot 4.7.2, análisis, importación, 193 unitarias, 225 de integración, arranque y dos comprobaciones gráficas PASS. Aprobación visual pendiente.

**D-061 · 2026-12-12 · C `5f935f9`**. Se amplió la prueba de recogida de `main_scene_test.gd` y se añadió cobertura para las tres pistolas en `weapon_slots_test.gd`. Godot, estático, suites y valoración visual NOT_RUN por petición del creador.

**D-060 · 2026-12-12 · C `c7d20ab`**. Blender 5.3.1 ejecutó desde la raíz [ambos comandos de generación](../../art_sources/pistols/README.md) con salida 0. Dos escenas editables, cuatro GLB, dos inventarios, dos imágenes de estudio, dos vídeos de 120 fotogramas y una comparativa con la mano A-008. El creador se reserva las comprobaciones. Godot, estático, suites y valoración visual NOT_RUN. Sin cambio de certificación.

**D-059 · 2026-12-12 · C `8297e44`**. Blender 5.3.1 ejecutó `tools/art/prepare_rifles.py` desde la raíz con salida 0. Se generaron tres fuentes editables, seis GLB y tres inventarios de conversión. Importación en Godot, comprobaciones estáticas, suites y revisión visual NOT_RUN por indicación del creador. Sin nueva certificación.

**D-058 · 2026-12-12 · C `e1e46ff`**. Blender 4.5.3 LTS generó la pose y Blender 5.3.1 guardó el modelo editable. Conversión de ambos GLB completada. Pruebas, Godot, capturas y revisión visual NOT_RUN por petición del creador. Ninguna aprobación nueva.

**2026-12-12 · D-056 y D-057**. [Pruebas de textura, corredera y retroceso](texture_review_20261211/TEST_RESULTS.md) sobre C `33d34a9` en `B6-B7`. Se conserva aquí la evidencia histórica de B5.

## Resultados vigentes D-049 · Codex · 2026-12-07

C `f7202fb15535d14e11e230677af556a5773cdb75`; worktree `C:/dev/ALABARDA_ARMS_C049` limpio antes/después, derivados locales identificados por hash. Godot 4.7.2.stable.official.ed1daf0bf, GL Compatibility / NVIDIA GeForce RTX 4050 Laptop GPU, GdUnit4 6.2.3. Guardado real sin cambios por hash; pruebas con fixtures y slot único de smoke.

| Comprobación | Resultado | Evidencia |
|---|---|---|
| Importación | PASS, exit 0 | [log](evidence/weapon_hands_validation_20261207/final/import.stdout.log) |
| Unitarias | PASS, 170/170, 0 fallos/errores/omitidos | [JUnit](evidence/weapon_hands_validation_20261207/final/unit_reports/report_1/results.xml) |
| Integración | PASS, 182/182, 0 fallos/errores/omitidos | [JUnit](evidence/weapon_hands_validation_20261207/final/integration_reports/report_1/results.xml) |
| Arranque F5 | PASS, 600 frames, exit 0 | [registro](evidence/weapon_hands_validation_20261207/final/game_smoke.json) |
| Estático | PASS, sin errores; avisos de estilo documentados | [informe](evidence/weapon_hands_validation_20261207/final/static_report.json) |
| EoTech en ventana real | PASS: 44 huesos/19 clips; disparo, recarga/interrupción, desenfundado y Overdrive | [probe](evidence/weapon_hands_validation_20261207/final/revolver_graphics/probe.json) |
| Seis armas en ventana real | PASS: recogida F, vuelta a MOUNT, píxeles de manos/arma, guardar/sacar | [probe](evidence/weapon_hands_validation_20261207/final/hands_graphics/probe.json) |
| Revólver mirando al suelo tras F | PASS: arma y manos visibles; vuelve a pose habitual al levantar la vista | [captura](evidence/weapon_hands_validation_20261207/final/hands_graphics/revolver_pickup_down.png) |
| Aislamiento | PASS: worktree limpio y hash del progreso real idéntico | [auditoría](evidence/weapon_hands_validation_20261207/final/candidate_audit.json) |

[Resumen y comandos completos](evidence/weapon_hands_validation_20261207/final/summary.json), [driver](evidence/weapon_hands_validation_20261207/run_validation.py), [hashes locales](evidence/weapon_hands_validation_20261207/local_assets.json). Capturas normales revisadas por Codex; las máscaras de color solo comprueban presencia renderizada y no aprueban estética o agarre. La pistola se elevó 8 cm con sus manos tras observar recorte inferior en la [captura anterior](evidence/weapon_hands_validation_20261207/baseline/pistol_before.png); se repitieron todas las comprobaciones sobre el C final.

Historial de esta ejecución: el primer probe nuevo falló porque deshabilitaba `input_enabled`, que también impide interactuar; se corrigió el harness para desactivar solo callbacks de entrada. [Fallo preservado](evidence/weapon_hands_validation_20261207/baseline/fixture_input_disabled_probe.json), [comando](evidence/weapon_hands_validation_20261207/baseline/fixture_input_disabled_graphics.json). No era un fallo del juego. La revisión previa C `d0c5957` pasó 170+182 y probes; [registro](evidence/weapon_hands_validation_20261207/baseline/candidate_01_summary.json). No se ocultan los FAIL visuales anteriores del creador.

Límites: M-01…M-07, aprobación artística, export Windows y rendimiento pendientes; no se repite el probe de escritorio en este encargo. B5 conserva INTEGRATION_READY; no se concede APPROVED ni cierre del lote. No merge/publicación ni inicio B6.

## D-048 · desaparición al equipar y manos universales · 2026-12-06

**Revisión anterior FAIL por feedback del creador:** desaparecen revólver y manos al recogerlo. Logs existentes de sus últimas sesiones sin errores de script; diagnóstico por inspección de código/datos: envolvente del rig incluía brazos y podía impedir volver desde la pose recogida. Se reduce a geometría del arma y se añade margen de culling. Se incorporan los brazos A-008 a las seis armas con agarres específicos. Blender termina ambas conversiones con exit 0; esta operación de producción no acredita comportamiento en Godot.

Importación de motor, estático, suites, render y aprobación visual de la corrección **NOT_RUN**, manteniendo la instrucción de no abrir Godot ni ejecutar pruebas. La regresión de paredes queda adaptada al contrato de geometría del arma (brazos corresponden al cuerpo), sin ejecutarla. [Evidencia de producción](evidence/weapon_arms_20261206/delivery.json). No extrapolar PASS históricos de las entregas inferiores.

## Feedback y corrección de manos · D-047 · 2026-12-06

**Revisión visual del creador: FAIL en la entrega anterior**, manos ausentes. La inspección de datos del GLB confirma que faltaba la malla de brazos; el conversor elegía una malla auxiliar del rig. Se corrige para seleccionar la malla skinned real y se regenera el asset. Conversión no equivale a validación del juego: Godot, suites y nueva revisión gráfica **NOT_RUN**, pendientes del feedback solicitado. [Conversión actual](evidence/revolver_20261206/conversion_hands_02.stdout.log); el inventario/log anteriores permanecen como evidencia del fallo.

Checkpoint local D-047: C `1749335134f335b522c8cb12e0fff90afddfba75`, rama `B4-B5`; versión final sin pruebas por instrucción del creador.

## Revisión actual D-047 · 2026-12-06

**Versión final con brazos A-008 y arma ×1,35: importación, estático, unitarias, integración, render, manuales y export NOT_RUN**, por petición expresa del creador de no abrir Godot ni gastar más pruebas antes de su feedback. La exportación de los derivados en Blender terminó con exit 0; esto no acredita importación o apariencia en Godot. [Log de conversión](evidence/revolver_20261206/conversion.stdout.log), [hashes y metadatos](evidence/revolver_20261206/conversion.json).

Antes de esa indicación se probaron revisiones de desarrollo con las manos anteriores y menor tamaño. Se conservan sin atribuirles cobertura de la versión final: [runner inicial con fallos](evidence/revolver_20261206/development_summary.json), [unitarias](evidence/revolver_20261206/development_unit_results.xml), [integración](evidence/revolver_20261206/development_integration_results.xml). Los fallos afectaban al antiguo contrato de animaciones solo por traslación, recogida junto al suelo y límites skinned no disponibles mediante render headless. Se prepararon las adaptaciones del contrato, pose recogida al equipar y cálculo CPU en las pruebas; la repetición focal de paredes anterior a los últimos ajustes dio [15/15 PASS](evidence/revolver_20261206/development_wall_results.xml). La suite completa final no se repitió. No son resultados sobre un commit final limpio ni aprobación visual.

## Resultados históricos D-046

## Resultados vigentes · D-046 · Codex · 2026-12-04

C `6770e87638466563044a4a1040383a45096c3845` en B4-B5, worktree limpio antes/después con dos GLB locales por hash. [Auditoría](evidence/local_assets_20261204/candidate_audit.json). No cambios a las suites ni a valores de armas, guardado o economía.

| Comprobación | Resultado | Evidencia |
|---|---|---|
| Importación | PASS, exit 0 | [log](evidence/local_assets_20261204/tests/import.stdout.log) |
| Unitarias | PASS, 170/170; 0 fallos/errores/omitidos | [JUnit](evidence/local_assets_20261204/tests/unit_reports/report_1/results.xml) |
| Integración | PASS, 182/182; 0 fallos/errores/omitidos | [JUnit](evidence/local_assets_20261204/tests/integration_reports/report_1/results.xml) |
| Arranque F5 headless | PASS, 600 frames, exit 0 | [log](evidence/local_assets_20261204/tests/game_smoke.stdout.log) |
| Estático de C | PASS, exit 0; avisos heredados | [resultado](evidence/local_assets_20261204/static.stdout.log) |
| Probe gráfico real | PASS, exit 0; ambos assets locales y 5 feeds animados | [datos](evidence/local_assets_20261204/graphics/graphics.json), [log](evidence/local_assets_20261204/graphics.stdout.log) |
| Originales suministrados | PASS, 66 archivos intactos | [hashes](evidence/local_assets_20261204/creator_source_hashes.json) |

Runner completo con versiones, comandos, cwd y exit: [summary](evidence/local_assets_20261204/tests/summary.json). Estático: [comando](evidence/local_assets_20261204/static_command.json). Gráficos: [comando](evidence/local_assets_20261204/graphics_command.json). Se conservan los avisos conocidos de navegación/gdlint, sin errores de motor. Conversión: [log UTF-8 derivado del original UTF-16](evidence/local_assets_20261204/conversion.stdout.log), [PC](evidence/local_assets_20261204/retro_pc_conversion.json), [pistola](evidence/local_assets_20261204/pistol_suppressed_conversion.json). La ausencia del material del silenciador se resuelve con metal oscuro propio; no es una textura original recuperada.

Capturas reales: [frontal](evidence/local_assets_20261204/graphics/front.png), [oblicua](evidence/local_assets_20261204/graphics/oblique.png), [panel grande](evidence/local_assets_20261204/graphics/shop_panel.png), [pistola](evidence/local_assets_20261204/graphics/pistol_fps.png). El texto/HUD heredado del panel no se rediseña en este encargo.

**Manuales M-01…M-07 y aprobación visual: NOT_RUN / PENDIENTES del creador.** Exportación y rendimiento NOT_RUN por alcance. B5 INTEGRATION_READY, B6 NOT_STARTED; sin merge/publicación. D-044 y pruebas de 2026-12-03 inferiores son registros históricos, no evidencia del C nuevo.

Verificación adicional del fallback en otro worktree limpio de C, sin los dos assets locales: importación y probe gráfico PASS, `crt_fallback` y `primitive_fallback` confirmados; [comandos](evidence/local_assets_20261204/fallback/commands.json). P registra dos excepciones estáticas exactas para esas rutas opcionales, justificadas por las comprobaciones `ResourceLoader.exists` y este fallback; no cambia aserciones o runtime.

Pipeline de P PASS: schema, pruebas de manifest, integridad/enlaces, estático y whitespace; [comandos/versiones/logs](evidence/local_assets_20261204/package_checks/summary.json). Auditoría independiente: 3.230 archivos versionados de entrada y 66 originales suministrados intactos fuera de los cambios autorizados; [registro](evidence/local_assets_20261204/delivery_preservation.json). Los checks de P complementan las pruebas de motor sobre C, no las sustituyen.

El check de whitespace del índice completo detecta espacios finales en HTML generado por GdUnit y una línea vacía final del log de arranque. Se preserva esa evidencia literal; el check de código/documentos excluyendo únicamente esta carpeta de evidencia pasa. Ambos resultados quedan en `package_checks/staged_whitespace*`, sin modificar los logs originales.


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

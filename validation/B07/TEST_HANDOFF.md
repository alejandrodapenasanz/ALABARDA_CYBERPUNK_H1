# TEST_HANDOFF — B7 (H22)

**2026-12-13 · D-066**. Esc → Mira ofrece siete tipos, incluidas Barras XL y Barras. Revólver ampliado un 24,4 % con el agarre original. C `edd3972` en `B6-B7`. [Entrega](hud_20261213/TEST_HANDOFF.md). Aprobación visual pendiente.

**2026-12-13 ·** D-065. Customizable Crosshair 1.2.1 en F5. Esc → Mira ofrece vista previa y guardado. C `a08fabe` en `B6-B7`, comprobación gráfica `1bda861`. [Entrega](crosshair_20261213/TEST_HANDOFF.md). Aprobación visual pendiente.

Documento para validar B7 en el PC Codex y para la revisión del creador. Los IDs coinciden con [TEST_MANIFEST.json](TEST_MANIFEST.json), [TEST_RESULTS.md](TEST_RESULTS.md), [TRACEABILITY.md](TRACEABILITY.md) y [CREATOR_CHECKLIST.md](CREATOR_CHECKLIST.md).

## A. Identificación

| Campo | Valor |
|---|---|
| Lote / hito | B7 · H22 integración, dificultad, UX y accesibilidad básica |
| Fecha / autor | 2026-12-10 · Claude |
| Encargo | D-055: «Crea una nueva rama (B6-B7) y haz sobre esa rama b6 y b7». Pausa con Esc y su menú elegidos por el creador en la misma decisión |
| Rama | `B6-B7`. **Nada fusionado en `main`; nada enviado al remoto** |
| Base | B6 `a3407e2` (INTEGRATION_READY, sin aprobar). B7 se apoya en un lote anterior aún no aprobado: el workflow lo permite dentro del mismo encargo, pero la aprobación de B7 depende de la de B6 |
| **Candidato C** | `0824f21` (checkpoint H22) |
| Paquete P | Commit posterior a C con esta carpeta y la documentación; P no cambia código |
| Estado | **INTEGRATION_READY** (automáticas PASS en el PC Claude sobre un worktree limpio de C). Pendientes: Codex (VALIDATED) y creador (APPROVED) |
| Entorno | Windows 11 · Godot 4.7.2 stable · GL Compatibility · GdUnit4 6.2.3 · Python 3 · probe de rendimiento en Intel Core Ultra 5 135U con gráfica integrada Intel |

## B. Funcionalidad entregada

- **Pausa (D-055):** Esc congela el mundo y abre un menú con tres pestañas; Esc de nuevo reanuda. El reloj del contrato no cuenta la pausa. Con el ORDENADOR o el ARSENAL abiertos, Esc los cierra como antes.
  - **MENÚ:** CONTINUAR, ABANDONAR CONTRATO (solo dentro de un contrato; sin pago; vuelve a la guarida), SALIR DEL JUEGO. Abandonar y salir piden una segunda pulsación.
  - **OPCIONES:** sensibilidad del ratón, volumen, campo de visión, ventana/pantalla completa, resolución, efecto PSX, ayuda en pantalla, subtítulos de sonido y restablecer. Se aplican al momento y se guardan.
  - **CONTROLES:** remapeo de las 13 acciones de teclado; rechaza teclas en uso y las reservadas (Esc, F1, F10, INTRO, TAB); restablecer.
  - Teclado y ratón.
- **Opciones persistentes:** `settings.cfg` junto a la partida, separado del progreso. Valores validados; archivo dañado → valores por defecto. Abrir el juego no escribe nada.
- **Ayuda y onboarding:** F1 muestra u oculta la ayuda (se guarda). Sin archivo de opciones, la ayuda empieza con una línea de bienvenida que indica el camino al contrato.
- **Subtítulos de sonido:** el único sonido con significado es el timbre de entregas; su rótulo «♪ DING-DONG» se puede quitar (el aviso del paquete se sigue mostrando). No hay diálogos.
- **F10** y la opción EFECTO PSX comparten el valor guardado.
- **Dificultad:** sin cambios de cifras (no hay playtest; P-001). Se comprueba con datos que todo escala en orden Fácil < Normal < Difícil (vida y daño de enemigos, vida del jefe, pago base y máximo). Tabla en [BALANCE_PROVISIONAL](../../docs/BALANCE_PROVISIONAL.md).
- **Matriz E2E:** bucle completo automatizado en las tres dificultades con recargas reales de escena (ver E).
- **Rendimiento:** `tools/perf_probe.gd` mide el tiempo de frame en ventana real en la arena, la guarida y las tres plantas.

## C. Archivos

- **Nuevos:** `scripts/progress/game_settings.gd`, `scripts/ui/pause_menu.gd`, `tools/perf_probe.gd`; tests `tests/unit/game_settings_test.gd`, `tests/integration/{pause_menu,e2e_matrix}_test.gd`; sus `.uid`.
- **Modificados:**
  - `scripts/main.gd`: carga y aplica opciones, menú de pausa, F1, onboarding, `quit_hook` para tests.
  - `scripts/player/player_controller.gd`: `base_fov` y `sensitivity_scale` (sustituyen el FOV fijo); **Esc ya no libera el ratón** (lo hace el menú).
  - `scripts/progress/contract_run.gd`: reloj sin el tiempo en pausa.
  - `scripts/world/psx_look.gd`: F10 guarda el valor.
  - `scripts/world/delivery_bay.gd`: rótulo del timbre según la opción.
  - `scripts/player/input_actions.gd`: comentario de teclas.
- **Documentación:** CONTROLS (pausa, opciones, remapeo), DECISIONS (P-005), ARCHITECTURE, BALANCE_PROVISIONAL, ROADMAP, VALIDATION, HANDOFF, AGENTS, next_prompt.
- **Assets:** ninguno.

## D. Dependencias

- B6 (contrato, jefe, economía) y todo lo anterior.
- `InputActions` (acciones del jugador), `PsxLook`, `SaveStore` (ruta de la partida), `AudioServer` bus 0, `DisplayServer` (ventana; se omite sin pantalla).

## E. Pruebas automáticas

En un worktree limpio de C:

`python -X utf8 tools/run_tests.py --godot <Godot_v4.7.2-stable_win64_console.exe> --output <carpeta nueva fuera del candidato>`

| ID | Tipo · crítico | Qué cubre | PASS |
|---|---|---|---|
| B7-STATIC | static · no | `check_godot_static.py` | exit 0, `errors` vacío |
| B7-IMPORT | import · sí | importación headless | exit 0 sin errores de motor |
| B7-UNIT | unit · sí | **193** (186 de B6 + 7). `game_settings_test`: defaults sin archivo, ida y vuelta, límites, archivo dañado/manipulado, pasos, remapeo sin duplicados/reservadas, InputMap | 193/193 |
| B7-INTEGRATION | integration · sí | **223** (214 de B6 + 9). `pause_menu_test` (7): pausa y reanudación sin entrada al mundo, Esc del terminal, opciones aplicadas y persistentes, remapeo en partida, abandonar sin pago, salir con confirmación, F1 y reloj del contrato. `e2e_matrix_test` (2): bucle completo en las tres dificultades (loadout y ultimate distintas, tablón, plantas, ascensor a 150, planta 2 limpia, jefe, pago según datos, vuelta, reapertura, sin bloqueos) y orden de datos por dificultad | 223/223 |
| B7-SMOKE | integration · sí | F5 600 frames headless | exit 0 sin errores |
| B7-PERF | performance · no | `Godot --path . --resolution 1280x720 -s res://tools/perf_probe.gd -- --output=<carpeta>` en ventana real | exit 0 y `perf_report.json`; es un informe, sin umbral de aprobación |

SB-01…SB-29 y CT-01…CT-10: trazabilidad a tests concretos en [TRACEABILITY.md](TRACEABILITY.md).

## F. Pruebas manuales (creador)

Hoja paso a paso en [CREATOR_CHECKLIST.md](CREATOR_CHECKLIST.md):

- M-01 pausa y reanudar.
- M-02 opciones: sensibilidad, FOV, volumen, ventana/resolución, PSX.
- M-03 remapeo.
- M-04 ayuda, onboarding y subtítulos.
- M-05 abandonar contrato y salir.
- M-06 partida completa en una dificultad (sensación y legibilidad).
- M-07 legibilidad del HUD y del menú a 1280×720 y a 1920×1080 / pantalla completa.

## G. Regresiones

Los 186 + 214 tests de B6 siguen dentro de los 193 + 223, sin cambios. Cambio de comportamiento heredado: **Esc ya no libera el ratón en el FPS**; ahora abre la pausa (D-055), que muestra el cursor. Los tests que pulsan Esc lo hacen con el terminal o el arsenal abiertos, que siguen cerrándose con Esc.

## H. Problemas conocidos y límites

- **Corregidos durante el desarrollo:** ver [TEST_RESULTS](TEST_RESULTS.md).
- **Interpretaciones de Claude, revisables:**
  - ←/→ cambian de pestaña en filas sin valor.
  - Opciones en `settings.cfg` junto a la partida (no en otra carpeta).
  - El onboarding es una línea en la ayuda, no un tutorial.
  - «Subtítulos» = rótulo del único sonido con significado; no hay diálogos.
- **Límites:**
  - Ventana y resolución no se pueden probar sin pantalla: los tests comprueban que se guardan; aplicarlas queda para M-02/M-07.
  - Escala de interfaz no incluida (no estaba en la lista de D-055).
  - Las teclas del ordenador y el arsenal (W/S/A/D/F/R/Esc/TAB) no siguen el remapeo.
  - Mando no soportado.
  - El informe de rendimiento es de una sola máquina (gráfica integrada Intel); no hay export Windows (H24).
  - Balance sin playtest (P-001, P-003).

## I. Checklist del creador

Pendiente: [CREATOR_CHECKLIST.md](CREATOR_CHECKLIST.md).

## J. Aceptación

- **VALIDATED (Codex):** sobre C `0824f21` limpio: B7-IMPORT PASS, B7-UNIT 193/193, B7-INTEGRATION 223/223, B7-SMOKE PASS; `validate_manifest.py` PASS.
- **APPROVED (creador):** M-01…M-07 aceptados expresamente y B6 aprobado.
- **Si algo falla:** `VALIDATION_FAILED` con BUG_REPORT en `validation/B07/bugs/`.
- **Después:** solo tras APPROVED de B6 y B7, el creador decide la fusión de `B6-B7` en `main`.

## K. Recuperación

- **Volver a B6:** `git worktree add --detach <carpeta> a3407e2`.
- **Opciones:** borrar o mover `settings.cfg` de la carpeta de la partida devuelve todo a los valores por defecto (incluidas las teclas). No toca el progreso.
- **Partida:** B7 no cambia el formato (esquema 3 de B6).
- **Prohibido:** `reset --hard`, `clean` y force-push.

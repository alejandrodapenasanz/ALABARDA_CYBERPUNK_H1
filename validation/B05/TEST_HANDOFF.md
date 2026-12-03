# TEST_HANDOFF — B5 (H16, H17, H18)

Documento autónomo para validar B5 en el PC Codex y para la revisión del creador. Los IDs coinciden con [TEST_MANIFEST.json](TEST_MANIFEST.json), [TEST_RESULTS.md](TEST_RESULTS.md) y [CREATOR_CHECKLIST.md](CREATOR_CHECKLIST.md).

## A. Identificación

| Campo | Valor |
|---|---|
| Lote / hitos | B5 · H16 guarida y ordenador/terminal · H17 entregas físicas, montaje y USB · H18 arsenal, selección de 3 armas y vitrina |
| Fecha / autor | 2026-12-03 · Claude |
| Rama | `B4-B5`. Contiene B4 aprobado (D-043) y B5 encima. **Nada está fusionado en `main`** (local y remoto en `ba72fea`) |
| Base (B4 aprobado, D-043) | `7ca6a09194c394d6a2a7045064c93578b131b25e` |
| **Candidato C** | `2fca6785d70a008ecc2e34c4a2b193a48de04eeb`: código, datos y tests idénticos al checkpoint H18 `a720b38`, más documentación y referencia portable |
| Paquete P | Commit posterior a C que añade esta carpeta. P no cambia código |
| Checkpoints | `bb0c40e` H16 · `2145813` H17 · `a720b38` H18 · `2fca678` documentación (= C) |
| Estado | **INTEGRATION_READY** (automáticas PASS en el PC Claude sobre C limpio). Pendientes: Codex (VALIDATED) y creador (APPROVED) |
| Entorno | Windows 11 · Godot 4.7.2.stable.official.ed1daf0bf console · GL Compatibility · Python ≥ 3.11 (probado con 3.14.7) · GdUnit4 6.2.3 · sin Blender |
| Herramientas reales en el PC Claude | Godot 4.7.2 disponible: automáticas ejecutadas aquí sobre un worktree limpio de C (intento 01) |

## B. Funcionalidad entregada

Todo en F5 (`scenes/main.tscn`), con el mismo `PlayerController`. No cambian los precios, los perks ni el balance de B4 (D-042).

- **H16 · Guarida.**
  - **Acceso:** una sala nueva al oeste de la arena, con puerta en la pared oeste (cartel GUARIDA ←). Está fuera del alcance de la torreta de pruebas.
  - **Estaciones:** ORDENADOR, ARSENAL (pared de armas), VITRINA DE TROFEOS y MESA DE MONTAJE, cada una con su aviso F; carteles ENTREGAS/PUERTA y SALIDA.
  - **Arte:** kit H04 y samples ya registrados; sin assets nuevos. La IA no entra.
  - **Ordenador:** la terminal de B4, con pestañas FIRMWARE, ARMAS, MEJORAS, ENTREGAS y CONTRATOS (aviso hasta B6). Teclado como en B4 y, además, **ratón**: el cursor aparece al abrir; clic en una pestaña la abre; clic en una fila la elige y otro clic la confirma; la rueda desplaza. Al cerrar vuelve el control FPS. Mientras está abierto, el jugador no recibe entrada (el mundo no se pausa).
  - **Retirada:** la terminal de compras y la estación USB de la arena desaparecen (resuelve la limitación de D-043). La consola DIFICULTAD sigue en la arena.
  - **Reaparición:** reiniciar el intento dentro de la guarida reaparece en su entrada.
- **H17 · Entregas.**
  - **Compra → paquete:** comprar un arma, una mejora o un firmware crea un paquete persistente en la misma transacción que cobra (esquema de guardado 2; los guardados de B4 se migran solos).
  - **Llegada:** cada paquete llega a la puerta con timbre (tono generado en código) y aviso ♪ DING-DONG. Caben 3 en la puerta.
  - **Transporte:** F recoge el paquete. Mientras se lleva no se ataca, recarga, cambia de slot ni usa la ultimate; E cura. F lo deja en la MESA si se la mira; si no, lo suelta delante.
  - **Montaje:** F en la mesa empieza el paso siguiente: arma 4 pasos, mejora 3, USB 1 (con barra de progreso). Alejarse más de 3 m, abrir una terminal o morir cancela solo el paso en curso; los pasos completados se guardan.
  - **Bloqueos:** una mejora cuya arma no está montada, o un USB sin sus prerrequisitos instalados, no se monta; se retira de la mesa con F.
  - **Aplicación:** un arma montada queda en propiedad. Una mejora o un firmware instalados reinician el intento al momento para aplicar el efecto, como en B4.
  - **Reconciliación:** al abrir la partida, la cola se repara si el guardado está incoherente (aviso ENTREGAS REPARADAS), sin mover créditos.
- **H18 · Arsenal y vitrina.**
  - **Slots:** SLOT 1/2/3 aceptan cualquier arma montada en cualquier slot, o vacío. Sin duplicados (D-033); las armas pendientes de entrega o de montaje y las no compradas se rechazan. El cambio se aplica al momento y se guarda.
  - **Ultimate:** se elige una y queda guardada.
  - **Firmware:** la pestaña FIRMWARE solo consulta lo instalado.
  - **Vitrina:** lee los trofeos desde `resources/progress/trophies.tres` (sello del contrato Yakuza, trofeo del jefe Yakuza, que desbloqueará los shurikens). Todos aparecen BLOQUEADOS hasta B6; no hay shuriken jugable.

Provisional: tiempos de entrega y montaje (P-021), la distribución y el aspecto de la sala, y los textos.

## C. Archivos

- **Nuevos:**
  - Guarida y entregas: `scripts/world/{hideout,delivery_bay}.gd` y `scripts/interaction/{hideout_station,delivery_package}.gd`.
  - Arsenal: `scripts/ui/arsenal_panel.gd`.
  - Trofeos: `scripts/progress/{trophy_item,trophy_catalog}.gd` y `resources/progress/trophies.tres`.
  - Tests: `tests/unit/{delivery,loadout}_test.gd` y `tests/integration/{hideout,delivery_game,arsenal_game}_test.gd`.
  - Los `.uid` de todos ellos.
- **Modificados:**
  - `scripts/progress/save_data.gd`: esquema 2, cola de entregas y migración.
  - `scripts/progress/game_state.gd`: API de entregas, montaje, USB, loadout y ultimate.
  - `scripts/ui/shop_terminal.gd`: ratón, pestañas ENTREGAS/CONTRATOS; se retira el modo USB.
  - `scripts/main.gd`: puerta y guarida; se retiran las consolas de compras y USB; loadout guardado; reaparición.
  - `scripts/player/player_controller.gd`: llevar paquetes; loadout y ultimate iniciales.
  - `scripts/player/weapon_slots.gd`: `start_slot_for` y `replace_loadout`.
  - `tests/integration/firmware_game_test.gd` (flujo USB por la mesa) y `shop_game_test.gd` (PC de la guarida, «EN CAMINO»).
- **Documentación:** ARCHITECTURE, DECISIONS (P-011, P-018…P-021), CONTROLS, BALANCE_PROVISIONAL, ROADMAP, VALIDATION, HANDOFF, ASSET_REGISTRY, THIRD_PARTY_NOTICES, AGENTS, README, next_prompt, BATCH_PROMPTS, DEVELOPMENT_WORKFLOW y `tools/pipeline/checkout_manifest.json`.
- **Assets:** ninguno nuevo. Se reutilizan A-001, A-003, A-004 (CC BY 4.0, ya acreditado), A-006 y A-013.
- **Eliminados:** ningún archivo. Se retiran del juego la terminal de compras y la estación USB de la arena.

## D. Dependencias

Base B4 aprobada (`7ca6a09`). Contratos que se usan:

- `GameState.transact` (idempotente, guardado atómico, rollback) y `SaveStore`.
- `ProgressEffects` / `RunState`: efectos congelados por intento.
- `WeaponSlots.CATALOG` y `data_for`; `UltimateController.ORDER` y `NAMES`.
- Interacción F (`interactable`), `ShopTerminal`.

Interfaces para B6 (no deducir de este texto: leer el código entregado):

- `SaveData.trophies` y `flags`: la vitrina solo los lee.
- `GameState.saved_loadout()`: puede tener slots vacíos (P-011).
- La pestaña CONTRATOS del ordenador es un marcador de posición.

Decisiones aplicadas:

- **D-027:** F interactúa, E solo cura.
- **D-033:** sin duplicados.
- **D-042:** valores B4 intactos.
- **D-043:** la guarida sustituye a las consolas de la arena.

Propuestas de Claude pendientes de aprobación:

- **P-018:** política de recuperación de entregas.
- **P-019:** llevar y soltar con F.
- **P-020:** el mundo no se pausa con el ordenador abierto.
- **P-021:** tiempos.

**P-011 sigue abierta:** si se puede salir al contrato con menos de tres armas.

**B6 no se ha empezado:** necesita su propio encargo y prompt.

## E. Pruebas automáticas

Un comando, en un worktree limpio de C:

`python -X utf8 tools/run_tests.py --godot <Godot_v4.7.2-stable_win64_console.exe> --output <carpeta nueva fuera del candidato>`

| ID | Tipo · crítico | Qué cubre | PASS |
|---|---|---|---|
| B5-STATIC | static · no | `check_godot_static.py` | exit 0, sin errores |
| B5-IMPORT | import · sí | importación headless | exit 0 sin errores de motor |
| B5-UNIT | unit · sí | **170**. **Entregas** (`delivery_test`, 13): orden de compra, capacidad de la puerta, una sola mesa, pasos por tipo, USB, bloqueos, retirar de la mesa, migración 1→2, reconciliación de guardados manipulados, guardado fallido sin cambios, sin doble cobro. **Loadout** (`loadout_test`, 10): valores por defecto, cualquier orden, rechazos sin cambios, slots vacíos, saneado al cargar, asignar un slot, ultimate válida, firmware instalado, datos de la vitrina. Base B1–B4 | 170/170 |
| B5-INTEGRATION | integration · sí | **181**. **Guarida** (`hideout_test`, 12): puerta, sala, estaciones, fuera del alcance de la torreta, sin navegación de IA, ordenador con teclado y ratón, entrada bloqueada. **Entregas en el juego** (`delivery_game_test`, 7): compra, timbre, paquete, mesa, montaje, cancelación al alejarse, reaparición en la guarida. **Arsenal** (`arsenal_game_test`, 9): asignar, rechazar, aplicar al jugador, ultimate, firmware, vitrina. `firmware_game_test` y `shop_game_test` adaptados. Base B1–B4 | 181/181 |
| B5-SMOKE | integration · sí | F5 600 frames headless | exit 0 sin errores |

El runner exige que el recuento JUnit iguale los `func test_` declarados y marca FAIL ante cualquier `ERROR:` del motor, incluidos los de salida. Los tests nunca escriben en `user://saves`.

## F. Pruebas manuales (creador)

La hoja con pasos, OK/KO y bloque de respuesta está en [CREATOR_CHECKLIST.md](CREATOR_CHECKLIST.md). Casos:

- M-01 recorrido y legibilidad de la guarida.
- M-02 ordenador: entrar, teclado y ratón, salir y comprar.
- M-03 timbre, transporte y montaje de un arma, con cancelación y cierre a mitad.
- M-04 montar mejora e instalar USB.
- M-05 interrupciones: morir con el paquete, cerrar y reabrir.
- M-06 arsenal: tres armas, ultimate y firmware.
- M-07 vitrina y vuelta al juego.

## G. Regresiones

Los 147 tests unitarios y los 153 de integración de B4 siguen dentro de los 170 + 181 actuales. Cambios en pruebas heredadas, ambos justificados por la sustitución prevista en D-043:

- **`firmware_game_test`:** la prueba de la estación USB de la arena pasa a ser `test_pc_buys_then_delivered_usb_installs_on_the_bench_and_restart_applies`.
- **`shop_game_test`:** usa el PC de la guarida y espera «EN CAMINO», la etapa concreta, en lugar de «PENDIENTE DE ENTREGA».

Ninguna otra aserción heredada se retiró ni se relajó.

- **Guardado:** un guardado de B4 (esquema 1) se migra al 2. Las compras pendientes de B4 se encolan como paquetes y llegan a la puerta.
- **Arena:** sin terminal ni estación USB. DIFICULTAD, ULTIMATES, armas del suelo y sector funcionan igual.

## H. Problemas conocidos y límites

- **Encontrados y corregidos durante el desarrollo:** se detallan en [TEST_RESULTS](TEST_RESULTS.md).
- **Interpretaciones de Claude, revisables por el creador:**
  - P-018…P-021.
  - El ordenador se abre en FIRMWARE.
  - Un paquete que se lleva al morir vuelve a la puerta.
  - El arsenal permite slots vacíos sin decidir P-011.
  - La vitrina es un aviso de texto con pedestales, sin modelos de trofeo.
- **Límites:**
  - No hay ingresos de créditos (H21).
  - No hay contrato ni trofeos reales (B6).
  - El timbre es un tono sintético provisional.
  - El montaje es una espera por pasos, sin animación de manos.
  - La guarida usa samples provisionales.
- **Avisos de estilo de gdlint heredados:** no son errores.

## I. Checklist del creador

Pendiente: [CREATOR_CHECKLIST.md](CREATOR_CHECKLIST.md). Codex registra la respuesta del creador; no la sustituye.

## J. Aceptación

- **VALIDATED (Codex):** sobre C `2fca678…` limpio:
  - B5-IMPORT PASS;
  - B5-UNIT 170/170;
  - B5-INTEGRATION 181/181;
  - B5-SMOKE PASS;
  - `run_checks.py` y `validate_manifest.py --ready` PASS.
- **APPROVED (creador):** M-01…M-07 aceptados expresamente y decisión sobre P-018…P-021.
- **Si algo falla:** `VALIDATION_FAILED` con BUG_REPORT en `validation/B05/bugs/`. Los fallos pequeños los corrige Codex en `B4-B5` con un SHA nuevo; los estructurales vuelven a Claude.
- **Después:** solo tras APPROVED, el creador decide la fusión de `B4-B5` en main y la publicación.

## K. Recuperación

- **Base aprobada anterior:** B4 `7ca6a09`. Para compararla: `git -c core.longpaths=true worktree add --detach <carpeta> 7ca6a09194c394d6a2a7045064c93578b131b25e`.
- **Datos persistentes:**
  - La partida vive en `%APPDATA%\Godot\app_userdata\ALABARDA -- Cyberpunk\saves\`. B5 la reescribe con el esquema 2, y B4 no puede leer el esquema 2 (lo trata como una versión futura y no escribe). **Antes de probar, copia la carpeta** si quieres volver a B4 con esa partida.
  - Para empezar de cero, cierra el juego y mueve fuera `progress.json` o `manual_b5.json` con sus `.bak`, `.tmp` y `.corrupt-N`.
- **Tras un fix:** commit nuevo en `B4-B5`, evidencia en una carpeta nueva, repetir el test del fallo y las suites completas.
- **Prohibido:** `reset --hard`, `clean` y force-push.

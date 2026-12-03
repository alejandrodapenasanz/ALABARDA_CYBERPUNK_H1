# TEST_HANDOFF — B4 (H13, H14, H15)

Documento autónomo para validar B4 en el PC Codex y para la revisión del creador. Los IDs coinciden con [TEST_MANIFEST.json](TEST_MANIFEST.json), [TEST_RESULTS.md](TEST_RESULTS.md) y [CREATOR_CHECKLIST.md](CREATOR_CHECKLIST.md).

## A. Identificación

| Campo | Valor |
|---|---|
| Lote / hitos | B4 · H13 persistencia, inventario, créditos y dificultades · H14 firmware: árbol de perks, USB y respec · H15 mejoras físicas y catálogo comercial |
| Fecha / autor | 2026-12-03 · Claude |
| Rama | `B4-B5` (nombre pedido por el creador), creada desde `main`. Solo contiene B4: **B5 no se implementó** (BLOCKED, ver D) |
| Base (`main`, B3 aprobado D-041) | `ba72feac72b5b43945a54c9e1482f0ebcdbed6a9` |
| **Candidato C** | `6e436031876145a82ab5b36b11cdba4d4d694338`: código, datos y tests idénticos al checkpoint H15 `be33d0a`, más documentación y referencia portable |
| Paquete P | Commit posterior a C que añade esta carpeta; su SHA se comunica al entregar. P no cambia código |
| Checkpoints | `c2eef9f` H13 · `a95eaa0` H14 · `be33d0a` H15 · `6e43603` documentación y referencia portable (= C) |
| Estado | **INTEGRATION_READY** (automáticas PASS en el PC Claude sobre C limpio); pendientes Codex (VALIDATED) y creador (APPROVED) |
| Entorno | Windows 11 · Godot 4.7.2.stable.official.ed1daf0bf console · GL Compatibility · Python ≥ 3.11 (probado con 3.14.7) · GdUnit4 6.2.3 · sin Blender |
| Herramientas reales en el PC Claude | Godot 4.7.2 disponible: automáticas ejecutadas aquí sobre un worktree limpio de C (intento 01) |

## B. Funcionalidad entregada

Todo en F5 (`scenes/main.tscn`), con el mismo `PlayerController`. En la arena hay tres consolas nuevas y el HUD muestra `CRÉDITOS · DIFICULTAD`. Los valores son los aprobados por el creador como datos provisionales (D-042, [BALANCE_PROVISIONAL](../../docs/BALANCE_PROVISIONAL.md)).

- **H13 · Persistencia.**
  - **Partida nueva:** 2000 créditos; katana, pistola silenciada y escopeta doble en propiedad; NORMAL; Dead Eye.
  - **Guardado:** versionado (esquema 1) y atómico en `user://saves/progress.json`, en tres pasos (temporal verificado → copia `.bak` → principal), tras cada compra, instalación, respec o cambio de dificultad.
  - **Recuperación:** si el principal falta o está dañado, se usa el temporal o el `.bak` válido; si no hay ninguno, partida nueva. Los archivos dañados nunca se borran: se conservan como `*.corrupt-N` y el HUD lo avisa.
  - **Versiones:** un formato antiguo se migra; una versión futura no se toca y se juega en memoria sin escribir.
  - **Transacciones:** idempotentes por id (repetir no cobra); los créditos nunca son negativos; si el guardado falla, no cambia nada.
  - **Dificultad:** FÁCIL/NORMAL/DIFÍCIL por Resource (vida y daño enemigos, tiempos de detección de enemigos y cámaras); NORMAL = B3 exacto. Se cambia con la consola DIFICULTAD, que reinicia el intento.
  - **Progreso e intento separados:** morir recarga la escena y conserva compras, firmware y créditos; daño, cadáveres, alarmas y sigilo se reinician.
- **H14 · Firmware.**
  - **Árbol:** 12 perks en REFLEX/ASSAULT/SYSTEM con dependencias (DAG validado) y sin límite de compras.
  - **Comprar:** exige los prerrequisitos comprados y saldo, y no activa nada.
  - **Instalar:** la ESTACIÓN USB provisional instala una vez, con los prerrequisitos ya instalados. El efecto se aplica desde el siguiente intento: al cerrar la estación se reinicia.
  - **Respec:** completo (R dos veces) con reembolso exacto de lo pagado.
  - **Sin buffs huérfanos:** los efectos se reconstruyen desde el guardado sobre copias de los datos.
  - **Efectos:** ruido, daño cuerpo a cuerpo, cono de la katana, detección, recarga, dispersión, daño a armadura, recarga táctica, cámaras, panel, radios de aviso y anulación de la primera alarma general.
- **H15 · Catálogo.**
  - **Armas:** rifle silenciado, espada-sierra y revólver.
  - **Mejoras:** 12 físicas, dos por arma, separadas del firmware.
  - **Terminal:** pestañas ARMAS y MEJORAS con precio, propiedad y disponibilidad.
  - **Comprar:** cobra una vez y deja el producto **PENDIENTE DE ENTREGA** (H17); no se entrega ni se equipa.
  - **Reglas:** las mejoras requieren el arma comprada y no se duplican. Solo las mejoras INSTALLED (montaje H17) tienen efecto.
  - **Sin bloqueo económico:** las armas iniciales nunca se venden y siempre se puede jugar con ellas.
  - **Arena:** las armas del suelo siguen libres (D-034).

Provisional: la terminal de compras y la estación USB de la arena (no son la guarida H16 ni el USB físico H17), su aspecto (texto HomeVideo sobre panel) y todas las cifras.

## C. Archivos

- **Nuevos:**
  - Progreso: `scripts/progress/{save_data,save_store,game_state,run_state,difficulty_profile,progress_effects,firmware_node,firmware_tree,shop_item,shop_catalog}.gd` y `scripts/ui/shop_terminal.gd`.
  - Recursos: `resources/difficulty/{easy,normal,hard}.tres` y `resources/progress/{firmware_tree,shop_catalog}.tres`.
  - Tests: `tests/unit/{save_data,save_store,game_state,progress_effects,firmware,shop}_test.gd`, `tests/integration/{progress,firmware_game,shop_game}_test.gd` y `tests/support/save_fixture.gd`.
  - Los `.uid` de todos ellos.
- **Modificados:**
  - `scripts/main.gd`: carga del progreso, consolas, terminal y HUD.
  - `scripts/player/player_controller.gd` y `weapon_slots.gd`: efectos y recarga táctica.
  - `scripts/world/infiltration_sector.gd`: configuraciones escaladas.
  - `scripts/combat/{weapon_data,damage_info,weapon,health_component}.gd`: `armor_damage_scale`.
  - `scripts/ai/{alarm_panel,security_network}.gd`: fantasma de red.
  - `tests/integration/main_scene_test.gd`: solo el guardado aislado.
- **Documentación:** ARCHITECTURE, DECISIONS (D-042, P-002, P-005), BALANCE_PROVISIONAL, CONTROLS, ROADMAP, VALIDATION, HANDOFF, AGENTS, README, next_prompt, BATCH_PROMPTS y `tools/pipeline/checkout_manifest.json`.
- **Assets:** ninguno nuevo; la terminal usa la fuente HomeVideo ya registrada (A-003).
- **Eliminados:** ninguno.

## D. Dependencias

Base B3 aprobada (`ba72fea`). Contratos que se usan:

- `WeaponSlots.CATALOG`, `INITIAL_LOADOUT` y `data_for`.
- `WeaponData`, `EnemyArchetype`, `SecurityConfig` y `StealthConfig`.
- `HealthComponent` (armadura), `SecurityNetwork` / `AlarmPanel`.
- `ActionConsole` e interacción F; reinicio de escena al morir.

Interfaces para B5 (no deducir de este texto: leer el código entregado):

- `GameState`: `transact`, `buy_weapon`, `buy_upgrade`, `buy_firmware`, `install_firmware`, `respec_firmware`, `weapon_shop_status`, `upgrade_status` y `playable_weapon_ids`.
- Estados `SaveData` PENDING_DELIVERY → OWNED/INSTALLED para las entregas y el montaje de H17.
- `SaveData.loadout` y `equipped_ultimate`, reservados para H18.
- La interfaz de la terminal se sustituirá en H16.

Decisiones aplicadas:

- **D-042:** respuestas del creador al empezar B4 (firmware, economía, guardado y armas del suelo libres).
- **D-006:** firmware solo tras instalar el USB.
- **D-027:** F interactúa.
- **D-034.**

**B5 BLOCKED:** su prompt exige B4 VALIDATED + APPROVED e integrado en main, así que no se implementó nada de H16–H18. Pendientes:

- P-001: balance.
- Recuperación de compras entregadas y no montadas (H17).
- Economía de contratos (H21).

## E. Pruebas automáticas

Un comando, en un worktree limpio de C:

`python -X utf8 tools/run_tests.py --godot <Godot_v4.7.2-stable_win64_console.exe> --output <carpeta nueva fuera del candidato>`

| ID | Tipo · crítico | Qué cubre | PASS |
|---|---|---|---|
| B4-STATIC | static · no | `check_godot_static.py` | exit 0, sin errores |
| B4-IMPORT | import · sí | importación headless | exit 0 sin errores de motor |
| B4-UNIT | unit · sí | **147**. **Guardado:** roundtrip, solo claves permanentes, migración, versión futura rechazada, datos mal formados, archivo ausente, principal corrupto con `.bak`, todo corrupto, escritura interrumpida en dos puntos, temporal parcial ignorado. **Progreso:** transacciones idempotentes, créditos no negativos, rollback al fallar el guardado, guardado bloqueado, tres dificultades sin tocar el progreso, iniciales siempre en propiedad, intento congelado; efectos `set`/`mul` una vez por fuente sobre copias. **Firmware:** lista D-042, sin salud/energía/dash, DAG, comprar sin activar, saldo insuficiente, instalación única, respec exacto y repetible, reembolso por lo pagado, sin huérfanos tras guardar/cargar. **Catálogo:** lista D-042, validación, compra única, iniciales no vendibles, saldo, dependencia de propiedad y sin duplicados, roundtrip, rollback, pendiente sin efecto/instalada con efecto, mejoras + firmware y respec, iniciales jugables. Base B1–B3 | 147/147 |
| B4-INTEGRATION | integration · sí | **153**: IA/sigilo/recompensa en los tres perfiles, daño enemigo escalado, sector con la dificultad guardada y reintento que conserva el progreso, consola de dificultad, abrir el juego no crea guardado, perks instalados en armas/ruido y respec, comprado sin efecto, recarga táctica, perforante contra el tanque, fantasma de red una vez por intento, escalado de seguridad, terminal (compra ≠ instalación, reinicio al aplicar, teclas tragadas, respec con dos R), pestañas ARMAS/MEJORAS, mejora instalada en el siguiente intento, mejora bloqueada sin cobro, armas del suelo libres; base B1–B3 | 153/153 |
| B4-SMOKE | integration · sí | F5 600 frames headless | exit 0 sin errores |

El runner exige que el recuento JUnit iguale los `func test_` declarados y marca FAIL ante cualquier `ERROR:` del motor, incluidos los de salida. Los tests nunca escriben en `user://saves`: cada uno usa una carpeta propia bajo `user://test_saves/` que borra al terminar.

## F. Pruebas manuales (creador)

La hoja con pasos, OK/KO y bloque de respuesta está en [CREATOR_CHECKLIST.md](CREATOR_CHECKLIST.md). Casos:

- M-01 comprar.
- M-02 instalación USB.
- M-03 respec.
- M-04 cerrar/reabrir y guardado dañado.
- M-05 dificultad.
- M-06 morir/reintentar.

Se lanzan con la ranura `-- --save-slot=manual_b4`, que no toca el guardado normal.

## G. Regresiones

Las 92 unitarias y las 136 de integración de B3 siguen dentro de las 147 + 153 actuales, sin retirar ni relajar ninguna aserción heredada. Cambios en código heredado:

- **Dificultad NORMAL:** reproduce B3 exacto. Lo comprueban `normal_profile_keeps_b3_values` y las suites B3 sin cambios.
- **`HealthComponent`:** la armadura usa `DamageInfo.armor_multiplier`, 1 por defecto. Sin firmware A3, el resultado es idéntico al de B3.
- **`main.gd`:** el juego lee el guardado al arrancar. Sin archivo, empieza una partida nueva en memoria y no escribe nada hasta la primera transacción.
- **`main_scene_test`:** usa un guardado aislado para que los tests no dependan de la partida del PC.

## H. Problemas conocidos y límites

- **Encontrados y corregidos durante el desarrollo:**
  - Fugas al salir por ciclos de scripts (H14 y H15). Todos los tests pasaban, pero el runner fallaba por los errores de salida de Godot. Diagnóstico y corrección en [TEST_RESULTS](TEST_RESULTS.md).
  - Una aserción de tipo erróneo abortaba `shop_test`.
- **Interpretaciones de Claude, revisables por el creador:**
  - «Poseer el arma» para comprar mejoras = arma comprada, aunque esté pendiente de entrega.
  - La pestaña FIRMWARE va primero en la terminal.
  - Cambiar la dificultad, instalar o hacer respec reinicia el intento (punto único de aplicación de efectos).
  - La anulación S4 cuenta una alarma por intento.
- **Límites:**
  - Sin entregas ni montaje (H17): las armas y mejoras compradas no se pueden usar todavía. En los tests, la instalación de mejoras se simula con un fixture.
  - La terminal y la estación USB son provisionales: texto sobre un panel y solo teclado.
  - No hay ingresos de créditos en el juego (H21): solo los 2000 iniciales y los reembolsos.
  - Sin sonido ni arte nuevos.
  - El reembolso del respec es de firmware; las mejoras físicas no se reembolsan.
- **Avisos de estilo de gdlint heredados:** no son errores.

## I. Checklist del creador

Pendiente: [CREATOR_CHECKLIST.md](CREATOR_CHECKLIST.md). Codex registra la respuesta del creador; no la sustituye.

## J. Aceptación

- **VALIDATED (Codex):** B4-IMPORT, B4-UNIT 147/147, B4-INTEGRATION 153/153 y B4-SMOKE PASS sobre C `6e43603…` limpio; `run_checks.py` y `validate_manifest.py --ready` PASS.
- **APPROVED (creador):** M-01…M-06 aceptados expresamente y decisión sobre las interpretaciones de la sección H.
- **Si algo falla:** `VALIDATION_FAILED` con BUG_REPORT en `validation/B04/bugs/`. Los fallos pequeños los corrige Codex en `B4-B5` con un SHA nuevo; los estructurales vuelven a Claude.
- **Después:** solo tras APPROVED, el creador integra B4 en main y encarga B5 con su propio prompt desde ese main.

## K. Recuperación

- **Base aprobada anterior:** `main` `ba72fea`. Para compararla: `git -c core.longpaths=true worktree add --detach <carpeta> ba72feac72b5b43945a54c9e1482f0ebcdbed6a9`.
- **Datos persistentes (nuevo en B4):**
  - La partida vive en `%APPDATA%\Godot\app_userdata\ALABARDA -- Cyberpunk\saves\`. Antes de probar, copia la carpeta si quieres conservarla.
  - Para empezar de cero, cierra el juego y mueve fuera `progress.json` o `manual_b4.json` con sus `.bak`, `.tmp` y `.corrupt-N`.
  - Volver a `ba72fea` no lee ni borra estos archivos.
- **Tras un fix:** commit nuevo en `B4-B5`, evidencia en una carpeta nueva, repetir el test del fallo y las suites completas.
- **Prohibido:** `reset --hard`, `clean` y force-push.

# TEST_HANDOFF — B6 (H19, H20, H21)

Documento para validar B6 en el PC Codex y para la revisión del creador. Los IDs coinciden con [TEST_MANIFEST.json](TEST_MANIFEST.json), [TEST_RESULTS.md](TEST_RESULTS.md) y [CREATOR_CHECKLIST.md](CREATOR_CHECKLIST.md).

## A. Identificación

| Campo | Valor |
|---|---|
| Lote / hitos | B6 · H19 contrato Yakuza de tres plantas y ascensores · H20 jefe Yakuza de dos fases y recompensa · H21 economía de contratos y objetivos secundarios |
| Fecha / autor | 2026-12-10 · Claude |
| Encargo | D-055: «Crea una nueva rama (B6-B7) y haz sobre esa rama b6 y b7» |
| Rama | `B6-B7`, creada desde `main` `1bbb68d`. **Nada fusionado en `main`; nada enviado al remoto** |
| Base | `1bbb68d6` (main local: B4-B5 con D-054) |
| **Candidato C** | `a3407e2` (checkpoint H21): todo el código, datos y tests de B6 |
| Paquete P | Commit posterior a C con esta carpeta y la documentación; P no cambia código |
| Checkpoints | `2eda145` H19 · `6574a7e` H20 · `a3407e2` H21 |
| Estado | **INTEGRATION_READY** (automáticas PASS en el PC Claude sobre un worktree limpio de C). Pendientes: Codex (VALIDATED) y creador (APPROVED) |
| Entorno | Windows 11 · Godot 4.7.2 stable console · GL Compatibility · Python 3 · GdUnit4 6.2.3 · sin Blender |

## B. Funcionalidad entregada

Todo en F5 (`scenes/main.tscn`). Valores PROVISIONAL_VALUE / PENDING_PLAYTEST en [BALANCE_PROVISIONAL](../../docs/BALANCE_PROVISIONAL.md).

- **H19 · Contrato Yakuza.**
  - **Aceptar:** ordenador de la guarida → pestaña CONTRATOS → «ACEPTAR CONTRATO · dificultad». Guarda la dificultad y reinicia el intento dentro del contrato. Con 0 armas en los slots se rechaza (P-011, D-055).
  - **Planta 1 · oficinas (infiltración):** 4 guardias, 2 paneles, 2 cámaras, mesas y archivadores.
  - **Planta 2 · servidores (combate):** 6 guardias, racks como cobertura, 1 panel, 1 cámara.
  - **Planta 3 · antesala y arena:** 2 guardias en la antesala; la puerta da a la arena del jefe con 4 pilares.
  - **Ascensores:** F en la cabina sube a la planta siguiente. **Solo suben** (P-013). Recarga la energía a 150 y no cura (D-024). La alarma general se arrastra a la siguiente planta (D-003).
  - **Morir** reinicia el contrato en la planta 1. **Abandonar** (desde el menú de pausa, B7) vuelve a la guarida sin pago.
  - **HUD:** planta, título y objetivos secundarios con su estado.
- **H20 · Jefe «OYABUN KAGE».**
  - Se activa al cruzar la puerta de la arena (entrada 1,2 s).
  - **Fase 1:** abanico de 3 shurikens y ráfaga de 3. **Fase 2** (≤ 50 % de vida, transición invulnerable de 1,5 s): abanico de 5, ráfaga de 5, embestida con tajo; más rápido.
  - **Avisos:** líneas de trayectoria, disco en el suelo y visor del jefe antes de cada ataque; la mira se congela 0,25 s antes de lanzar.
  - **Recompensa:** trofeos «contrato Yakuza» y «jefe Yakuza» en la vitrina y bandera de shurikens (arma futura, **no jugable**, D-010). No cura. Morir después de ganar no cambia la victoria.
- **H21 · Economía.**
  - Pago = base (800 / 1200 / 1700) + bonus de los objetivos conseguidos en **esa** victoria, escalados ×0,75 / ×1 / ×1,4.
  - Objetivos: fantasma en la planta 1 (+400), sin alarma general (+300), planta 2 limpia (+300), jefe sin curarte con E (+300).
  - Derrota o abandono: 0. Cada victoria nueva vuelve a pagar; la misma victoria nunca paga dos veces.
  - **Panel de resultado:** base, cada objetivo OK/X con su bonus, total, créditos, tiempo y bajas. F/ENTER vuelve a la guarida; si no, a los 8 s.
  - **Tablón:** base y máximo por dificultad, objetivos con descripción, contratos completados y último resultado.

## C. Archivos

- **Nuevos:**
  - Contrato: `scripts/progress/contract_run.gd`, `scripts/world/{contract_floor,yakuza_contract}.gd`.
  - Jefe: `scripts/ai/{boss_config,yakuza_boss}.gd`, `scripts/combat/shuriken.gd`, `resources/enemies/yakuza_boss.tres`.
  - Economía: `scripts/progress/{contract_config,contract_objective}.gd`, `resources/progress/contract_yakuza.tres`, `scripts/ui/contract_result_panel.gd`.
  - Tests: `tests/unit/{contract_run,contract_reward,contract_config}_test.gd`, `tests/integration/{contract,boss,boss_game,contract_economy}_test.gd`.
  - Los `.uid` de todos ellos.
- **Modificados:**
  - `scripts/main.gd`: sesión de contrato, construcción, redes de seguridad por planta, victoria, pago, panel y vuelta a la guarida.
  - `scripts/ui/shop_terminal.gd`: pestaña CONTRATOS real.
  - `scripts/progress/game_state.gd`: `contract_start_blocker`, `complete_contract`, historial.
  - `scripts/progress/save_data.gd`: esquema 3 con `contracts` y migración 2→3.
  - `scripts/progress/progress_effects.gd`: escalado del jefe por dificultad.
  - `resources/progress/trophies.tres`: pistas de los trofeos.
  - `tools/pipeline/check_godot_static.py`: trata como aviso los `.gd/.tscn/.tres` binarios de `assets/SHADER`.
  - `tests/integration/hideout_test.gd`: el caso del tablón «próximamente» se sustituye (ver G).
- **Documentación:** DECISIONS (D-055, P-011, P-013, P-002), ARCHITECTURE, BALANCE_PROVISIONAL, GAME_DESIGN, ROADMAP, HANDOFF, AGENTS, next_prompt.
- **Assets:** ninguno nuevo. Plantas, jefe y shurikens son greybox con primitivas y materiales propios.

## D. Dependencias

- B5 (guarida, terminal, arsenal, vitrina) y B4 (`GameState.transact`, `ProgressEffects`, dificultad).
- B3: `SecurityNetwork`, `EnemyAI`, paneles, cámaras. Cada planta tiene su red.
- B2: `DamageProjectile`, `HealthComponent`, `WorldClock` (Dead Eye ralentiza al jefe y a sus shurikens).
- Decisiones: D-003, D-010, D-024, D-027, D-055.

## E. Pruebas automáticas

En un worktree limpio de C:

`python -X utf8 tools/run_tests.py --godot <Godot_v4.7.2-stable_win64_console.exe> --output <carpeta nueva fuera del candidato>`

| ID | Tipo · crítico | Qué cubre | PASS |
|---|---|---|---|
| B6-STATIC | static · no | `check_godot_static.py` | exit 0, `errors` vacío |
| B6-IMPORT | import · sí | importación headless | exit 0 sin errores de motor |
| B6-UNIT | unit · sí | **186** (170 heredados + 16). `contract_run_test` (6): solo sube, objetivos, victoria solo en planta 3. `contract_reward_test` (4): migración 2→3, registro malformado, victoria idempotente, guardado fallido sin cambios. `contract_config_test` (6): datos D-055, cálculo por dificultad, ids desconocidos/repetidos, validación, los 4 objetivos compatibles, solo la victoria paga | 186/186 |
| B6-INTEGRATION | integration · sí | **214** (182 heredados + 32). `contract_test` (13): construcción, ascensores, energía/salud, alarma arrastrada, objetivos, muerte y reinicio, P-011. `boss_test` (11): estados, fases, patrones, avisos, Dead Eye, daño. `boss_game_test` (4): inicio en la puerta, recompensa una vez, derrota sin nada, tres dificultades. `contract_economy_test` (4): pago y panel, bonus perdidos, derrota/abandono 0, repetir paga y tablón | 214/214 |
| B6-SMOKE | integration · sí | F5 600 frames headless | exit 0 sin errores |

El runner exige que el recuento JUnit iguale los `func test_` declarados y marca FAIL ante cualquier `ERROR:` del motor. Los tests usan guardados aislados; nunca escriben en `user://saves`.

## F. Pruebas manuales (creador)

Hoja paso a paso en [CREATOR_CHECKLIST.md](CREATOR_CHECKLIST.md):

- M-01 aceptar el contrato y rechazo sin armas.
- M-02 planta 1 en sigilo.
- M-03 planta 2 en combate y ascensores.
- M-04 jefe: lectura de avisos y fase 2.
- M-05 victoria, desglose y vuelta a la guarida.
- M-06 derrota y reintento.
- M-07 repetir en otra dificultad.

## G. Regresiones

Los 170 + 182 tests de la base siguen dentro de los 186 + 214. Un cambio en una prueba heredada, previsto por B5 (la pestaña CONTRATOS era un marcador de posición hasta B6):

- `hideout_test`: el caso que comprobaba el aviso «próximamente» pasa a ser `test_contract_board_offers_the_yakuza_contract_at_three_difficulties`.

Ninguna otra aserción heredada se retiró ni se relajó. Guardado: un guardado de B5 (esquema 2) se migra solo al 3 con un historial vacío.

## H. Problemas conocidos y límites

- **Corregidos durante el desarrollo:** ver [TEST_RESULTS](TEST_RESULTS.md).
- **Interpretaciones de Claude, revisables:**
  - El contrato se construye lejos de la arena (x 140–300) y solo la planta actual está activa.
  - «Fantasma en la planta 1» se pierde si un guardia entra en combate o una cámara detecta al jugador en esa planta.
  - «Planta 2 limpia» se comprueba al tomar el ascensor de la planta 2.
  - «Jefe sin curarte» solo vigila la curación con E durante el combate.
  - El jefe se puede dañar antes de activarse, y un impacto lo activa.
- **Límites:**
  - Plantas y jefe en greybox; arte del contrato y del jefe pendiente (P-004, H23).
  - Sin sonido propio del jefe ni de los shurikens.
  - Balance sin playtest (P-001, P-003).
  - Abandonar el contrato en la partida se hace desde el menú de pausa, que entrega B7.

## I. Checklist del creador

Pendiente: [CREATOR_CHECKLIST.md](CREATOR_CHECKLIST.md). Codex registra la respuesta del creador; no la sustituye.

## J. Aceptación

- **VALIDATED (Codex):** sobre C `a3407e2` limpio: B6-IMPORT PASS, B6-UNIT 186/186, B6-INTEGRATION 214/214, B6-SMOKE PASS; `validate_manifest.py` PASS.
- **APPROVED (creador):** M-01…M-07 aceptados expresamente.
- **Si algo falla:** `VALIDATION_FAILED` con BUG_REPORT en `validation/B06/bugs/`.
- **Después:** solo tras APPROVED, el creador decide la fusión de `B6-B7` en `main` y la publicación.

## K. Recuperación

- **Base anterior:** `main` `1bbb68d`. Para compararla: `git worktree add --detach <carpeta> 1bbb68d`.
- **Datos persistentes:** B6 reescribe la partida con el esquema 3; B5 no lo lee. **Antes de probar, copia** `%APPDATA%\Godot\app_userdata\ALABARDA -- Cyberpunk\saves\`.
- **Tras un fix:** commit nuevo en `B6-B7`, evidencia en una carpeta nueva y suites completas.
- **Prohibido:** `reset --hard`, `clean` y force-push.

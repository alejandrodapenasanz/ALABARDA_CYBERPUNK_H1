# TEST_HANDOFF — B2 (H07, H08, H09)

Documento autónomo para validar B2 en el PC Codex y para la revisión del creador. Los IDs coinciden con [TEST_MANIFEST.json](TEST_MANIFEST.json), [TEST_RESULTS.md](TEST_RESULTS.md) y [CREATOR_CHECKLIST.md](CREATOR_CHECKLIST.md).

**Actualización Codex · 2026-11-30:** intento 02 automático PASS sobre C exacto: estático/importación, 68 unitarias, 93 de integración, arranque F5 y regresiones H1/H03/H04. Paquete recibido P `87b0bfedcfd2ac679548e5c0fed5c00dd4f468bb`; sin correcciones de código. [Resultados y evidencia](TEST_RESULTS.md). M-01…M-05 NOT_RUN, las realiza el creador. Por el encargo específico de `next_prompt.md`, se conserva `INTEGRATION_READY` sin declarar `VALIDATED` ni `APPROVED` hasta la revisión humana. La puerta automática descrita en J se ha satisfecho.

## A. Identificación

| Campo | Valor |
|---|---|
| Lote / hitos | B2 · H07 seis armas y loadout libre · H08 energía por bajas y curación con E · H09 tres ultimates |
| Fecha / autor | 2026-11-30 · Claude |
| Rama | `B2`, creada desde `main` |
| Base (`main`, B1 aprobado) | `823ca3634b1c08be640453ebced21e9a06befece` |
| **Candidato C** | `a3622161121e21018c5904c32ec6669526000f79` |
| Paquete P | commit siguiente en `B2` con `validation/B02/`; su SHA va en el mensaje de entrega |
| Checkpoints | `ae87171` H07 · `94a72db` H08 · `64ec17f` H09 · `a362216` documentación y referencia portable |
| Estado | `INTEGRATION_READY` (H07–H09 `CODE_READY`); nada `VALIDATED` ni `APPROVED` |
| Entorno | Windows 11 · Godot 4.7.2.stable.official.ed1daf0bf console · GL Compatibility · Python 3.11+ · GdUnit4 6.2.3 · sin Blender |
| Herramientas reales en el PC Claude | **Godot 4.7.2 disponible** (`Godot_v4.7.2-stable_win64_console.exe`): las automáticas se ejecutaron aquí (intento 01 en TEST_RESULTS). Codex debe repetirlas en su PC |

## B. Funcionalidad entregada

En F5 (`scenes/main.tscn`), sin escena ni jugador paralelos:

- **H07 · Armas.** Seis modelos con datos editables (`resources/weapons/*.tres`): katana y espada-sierra (cuerpo a cuerpo, un golpe por objetivo y ataque), pistola silenciada (aspecto del arma B1), rifle silenciado con mira, revólver y escopeta doble (8 perdigones con dispersión determinista). Tres slots libres, iniciales katana/pistola/escopeta, se empieza con la pistola. **1/2/3** sacan el arma; la misma tecla la guarda; otra tecla cambia directo, sin quedarse desarmado. Durante un ataque o mientras se saca o guarda un arma, las pulsaciones se ignoran. Un slot vacío no bloquea. No se admiten duplicados. **R** recarga (también parcial) y además recarga sola al vaciar; la reserva es infinita; cambiar de arma a mitad de recarga no suma balas. **Clic derecho:** rifle = mira al mantener; escopeta = dos cañones (uno si solo queda un cartucho); katana = guardia mientras se mantiene, que rebota las balas desviables que llegan por delante hacia la mira (D-033). Un **armero** con F cambia el arma del slot activo.
- **H08 · Energía y curación.** Barra **azul** de energía 0–150 bajo la roja de salud. Sin energía pasiva: +15 por baja atribuida al jugador (con arma o con bala desviada), una por vida del blanco, nada estando muerto. **Mantener E** cura 25 HP/s gastando 25 energía/s; solo se cobra la vida recuperada; con la salud llena no gasta; con energía 0 no cura; recibir daño no la corta; morir sí. Mientras cura, la regeneración automática se pausa. E cura también junto a objetos; F interactúa. Interfaz de ascensor `refill_from_elevator()` (energía 150 sin tocar la salud), sin ascensor físico (H19).
- **H09 · Ultimates.** **Q** activa la ultimate equipada con 100 o más de energía, independientemente de la salud. Consume toda la energía y la duración va de 6 a 10 s según la energía previa (provisional). Solo una activa a la vez. **Dead Eye:** reloj del mundo al 50 % (proyectiles, torreta, zona de daño, reaparición de blancos); jugador, cámara y armas a velocidad normal; vale con cualquier arma. **Aimbot:** marca las cabezas visibles y gira la cámara hacia la más cercana a la mira, respetando paredes y sin disparar. **Overdrive:** cadencia y daño ×1,5 solo para armas de fuego. Una **consola de ultimates** con F cambia la equipada. Todo se restablece al terminar, al morir o al salir de escena.

Fixture/provisional: modelos de cajas, consolas de arena (hasta H18), blancos y torreta, todos los números de daño, tiempos y parámetros. Futuro: IA (H10), arsenal (H18), ascensor (H19), remates P-017, cámara de muerte D-029.

## C. Archivos

- **Nuevos:** `scripts/combat/{weapon,weapon_data,energy_component,energy_config,manual_heal,ultimate_controller}.gd`, `scripts/player/weapon_slots.gd`, `scripts/core/world_clock.gd`, `scripts/interaction/action_console.gd`, `resources/weapons/*.tres` (6), `resources/combat/player_energy.tres`. Tests: `tests/gameplay/unit/{weapon_data,energy_heal,ultimate_rules}_test.gd` e `integration/{weapons,weapon_slots,deflect,energy_heal,ultimates}_test.gd`. También sus `.uid`.
- **Modificados:** `scenes/player/player.tscn` (WeaponSlots, EnergyComponent, UltimateController), `scripts/player/{player_controller,input_actions,weapon_wall_guard}.gd`, `scripts/combat/{attack_state_machine,health_component,hitbox,damage_projectile,target_dummy}.gd`, `scripts/world/environment_hazards.gd`, `scripts/main.gd`, `scripts/config/balance_profile.gd` (solo comentario de legado), tests `combat_test`, `weapon_wall_test`, `dash_and_config_test`, documentación y `tools/pipeline/checkout_manifest.json`.
- **Eliminados:** `scripts/combat/hitscan_weapon.gd` (+ `.uid`), sustituido por `weapon.gd` (sin datos equivale exactamente al arma B1).
- **Assets:** ninguno nuevo; todo con primitivas. No hay licencias que registrar.

## D. Dependencias

Base B1 aprobada (`823ca363`). Interfaces para lotes futuros: `PlayerController.register_kill(victim, info)` y `HealthComponent.killed` (IA H10), `refill_from_elevator()` (H19), `WeaponSlots.assign/next_free_id` (arsenal H18), `WorldClock.world_delta()` (la IA H10 debe usarlo para que Dead Eye la ralentice), `UltimateController.set_equipped` (H18). Decisiones aplicadas: D-025, D-027, D-030, **D-033** (Q, R, clic derecho, sin duplicados, consolas, guardia katana). Pendientes: P-006 (cono de desvío, parámetros Aimbot/Overdrive), P-011 (salir al contrato con menos de 3 armas), P-017 (remates).

## E. Pruebas automáticas

Un comando, en un worktree limpio de C:

`python -X utf8 tools/gameplay/run_tests.py --godot <Godot_v4.7.2-stable_win64_console.exe> --output <carpeta nueva fuera del candidato>`

| ID | Tipo · crítico | Qué cubre | PASS |
|---|---|---|---|
| B2-STATIC | static · no | `check_godot_static.py` | exit 0, sin errores |
| B2-IMPORT | import · sí | importación headless | exit 0 sin errores de motor |
| B2-UNIT | unit · sí | **68**: datos de las 6 armas, dispersión determinista, animaciones solo de traslación; SB-08…SB-22, SB-25…SB-27, baja durante la curación, tasas distintas; duración 6–10, reloj del mundo; base B1 | 68/68 |
| B2-INTEGRATION | integration · sí | **93**: daño de cada arma, 2 cañones / 1 cartucho, recarga parcial, reserva infinita, recarga bloquea disparo, recarga interrumpida, cuerpo a cuerpo (alcance, un golpe por objetivo), cabezas; slots CT-07…CT-10, sin duplicados, tres armas cuerpo a cuerpo, cambio bloqueado junto a pared, armero, mira; guardia katana (frontal, sin guardia, espalda, otras armas, no desviable, no vuelve); E con input real, E junto a objeto, bajas solo del jugador, una por vida, muerto, ascensor, sin F; orden de fotograma; ultimates (umbral 99/100, duración, una activa, fin, Dead Eye relojes, cuerpo a cuerpo, muerte, salida de escena, Aimbot giro/oclusión/cono/sin disparo, Overdrive solo armas de fuego, cadencia, energía compartida); paredes con las 6 armas y desarmado; base B1 | 93/93 |
| B2-SMOKE | integration · sí | F5 600 frames headless | exit 0 sin errores |
| B2-REGRESSION | regression · sí | H1 fixture, H03, control negativo, H04, integridad | `summary.json` PASS, H1 `passed=34 failed=0 not_run=1` |

Comandos individuales exactos en el manifest. El runner exige que el recuento JUnit iguale los `func test_` declarados.

## F. Pruebas manuales (creador)

Hoja con pasos, OK/KO y bloque de respuesta: [CREATOR_CHECKLIST.md](CREATOR_CHECKLIST.md). Casos: M-01 slots y armero, M-02 sensación de las 6 armas, M-03 guardia katana, M-04 energía y curación, M-05 ultimates. Todos en F5.

## G. Regresiones

B1 aprobado: las 37 + 38 suites anteriores siguen dentro de las 68 + 93 actuales. Dos cambios deliberados en tests heredados: `dash_and_config_test` ahora exige R/Q/1/2/3 y clic derecho (D-033) en lugar de su ausencia, y `combat_test` usa el tipo `Weapon` en vez de `HitscanWeapon`. No se retiró ninguna aserción. El arma de inicio (pistola) conserva el encuadre, el aspecto y la pose de recarga de B1, que comprueba `weapon_wall_test`. H1 histórico, H03 y H04 van en B2-REGRESSION.

## H. Problemas conocidos y límites

- Encontrados y corregidos durante el desarrollo (comprobado con Godot): el helper de un test de curación aplicaba el orden de fotograma al revés; Aimbot apuntaba al origen del hitbox de la cabeza y no al centro de su forma (se añadió `Hitbox.aim_point()`).
- Comprobación por mutación (rotura a propósito, después restaurada): se probó la guardia katana desactivada, la protección de "una recompensa por vida" quitada y la oclusión de Aimbot quitada. Las tres fueron detectadas por las suites.
- Propuestas de Claude, no aprobadas: salir con la pistola equipada, cono de desvío de 120°, balas de la torreta desviables, parámetros de Aimbot (30°, 60 m, 10 rad/s), Overdrive ×1,5/×1,5, FOV de mira 30, todos los daños y tiempos.
- Avisos de estilo de gdlint (orden de definiciones, más de 20 métodos públicos en `player_controller.gd`): no son errores.
- Las armas nuevas tienen colisión con paredes, porque la envolvente se reconstruye por arma. Las armas largas (rifle, katana, escopeta) obligan a quedarse más lejos de la pared y no se pueden sacar pegado a ella (aviso "SIN ESPACIO PARA SACAR EL ARMA"). Es intencionado según D-030, pero el creador debe valorar la sensación.
- Sin bugs abiertos.

## I. Checklist del creador

Ver [CREATOR_CHECKLIST.md](CREATOR_CHECKLIST.md). Ninguna IA rellena la aceptación.

## J. Aceptación

- **VALIDATED (Codex):** B2-IMPORT, B2-UNIT 68/68, B2-INTEGRATION 93/93, B2-SMOKE y B2-REGRESSION en PASS sobre `a3622161…` exacto, sin regresiones.
- **APPROVED (creador):** M-01…M-05 aceptados expresamente.
- Si algo falla: `VALIDATION_FAILED` con BUG_REPORT en `validation/B02/bugs/`. Los fallos pequeños los corrige Codex en `B2` con un SHA nuevo; los estructurales vuelven a Claude.

## K. Recuperación

Último aprobado: `main` `823ca363`. Para compararlo: `git -c core.longpaths=true worktree add --detach <carpeta> 823ca3634b1c08be640453ebced21e9a06befece`. `--skip-regression` repite solo las suites del juego. No hay datos persistentes que respaldar. Tras un fix: commit nuevo en `B2`, evidencia en una carpeta nueva, repetir el test del fallo y la regresión. Prohibido `reset --hard`, `clean` y force-push.

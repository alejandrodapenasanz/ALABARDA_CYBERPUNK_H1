# TEST_HANDOFF — B3 (H10, H11, H12)

Documento autónomo para validar B3 en el PC Codex y para la revisión del creador. Los IDs coinciden con [TEST_MANIFEST.json](TEST_MANIFEST.json), [TEST_RESULTS.md](TEST_RESULTS.md) y [CREATOR_CHECKLIST.md](CREATOR_CHECKLIST.md).

**Cierre D-041:** B3 está APPROVED. El manifest apunta al candidato C2 tras BUG-B3-01, conserva el estado de transferencia `INTEGRATION_READY` y los `initial_status` originales; la aprobación y los resultados posteriores se registran en este handoff, TEST_RESULTS y APPROVAL.

## A. Identificación

| Campo | Valor |
|---|---|
| Lote / hitos | B3 · H10 enemigos base, tres arquetipos y patrullas · H11 sigilo con memoria, búsqueda y retorno · H12 cámaras, alarmas y cadáveres |
| Fecha / autor | 2026-12-02 · Claude |
| Rama de desarrollo | `B3`, creada desde `main`; integrada y retirada al publicar el cierre. Continuación desde `main` |
| Base (`main`, B2 aprobado) | `2cf0829770f808fcd84fe6e80f8556327c40e262` |
| **Candidato C2 vigente** | `a57f41d394afdb37c8279821a14e799ed0c12e75`: corrección del reloj del runner, gameplay/tests idénticos al C original `3d7885ab1323c0f7711bc75dd320828260747da9` |
| Paquete P recibido | `1fb74c17d4b393300403988054bec6ec24327707`; cierre/evidencia posteriores no cambian C |
| Checkpoints | `4bb030d` H10 · `7ae0625` H11 · `853200c` H12 (runtime del juego final) · `0a0433b` documentación y referencia portable · `2bce83e` primer paquete · **`3d7885a` limpieza D-040 (= C)**: una sola carpeta de pruebas y herramientas, sin cambios en el juego |
| Estado | **APPROVED** (H10–H12), D-041; Codex 92+136 PASS y M-01…M-05 OK; [cierre](APPROVAL.md) |
| Entorno | Windows 11 · Godot 4.7.2.stable.official.ed1daf0bf console · GL Compatibility · Python 3.11+ · GdUnit4 6.2.3 · sin Blender |
| Herramientas reales en el PC Claude | **Godot 4.7.2 disponible**: las automáticas se ejecutaron aquí sobre un worktree limpio de C (intento 01 en TEST_RESULTS). Codex las repitió: intento 02 PASS |

## B. Funcionalidad entregada

En F5 (`scenes/main.tscn`), sin escena ni jugador paralelos. Al norte de la arena, una puerta en el muro del fondo (a la derecha, x 6..10) lleva a un **sector de infiltración** greybox: vestíbulo, muro transversal con tres huecos y tres rutas (corredor oeste, hall con pilares, ruta este) unidas por huecos laterales y que llegan a una zona META DE RUTAS. Es un banco de pruebas, no el contrato Yakuza (H19).

- **H10 · Enemigos.** Tres arquetipos con datos editables (`resources/enemies/*.tres`). **Squishy** rápido y frágil, cuerpo a cuerpo. **Tirador** a distancia, mantiene unos 9 m. **Tanque** lento con armadura cuyas placas desaparecen al romperse. Todos patrullan sobre una malla de navegación horneada al arrancar y no atraviesan paredes; si no hay ruta lo indican y siguen con su patrulla. Cada ataque avisa antes de golpear: disco rojo en los cuerpo a cuerpo y láser en el tirador, que fija la puntería 0,3 s antes del disparo, así que un dash a tiempo lo esquiva. La katana con clic derecho devuelve la bala al tirador. Las cabezas son objetivo de Aimbot y los muros siguen ocultándolas. Dead Eye ralentiza a los enemigos. Cada baja da +15 de energía, una vez por enemigo.
- **H11 · Sigilo.** Vista con cono, alcance y oclusión; oído con radio por arma (silenciadas bajas, revólver/escopeta altas), pasos (andar casi inaudible, correr se oye), dash y aterrizaje, y las paredes reducen el radio. La conciencia sube poco a poco, más rápido de cerca, y baja despacio: nunca se reinicia de golpe. Estados: patrulla, sospecha ("?"), investigación, combate ("!"), búsqueda y retorno. Al romper contacto, el enemigo persigue la última posición conocida (memoria), busca alrededor y vuelve a su ruta con más alerta, así que después detecta antes. Si vuelve a verte durante la búsqueda, te readquiere rápido. Una pista nueva cancela la búsqueda. Arriba a la derecha, el HUD muestra `SIGILO · OCULTO / SOSPECHA / INVESTIGAN / BÚSQUEDA / COMBATE`.
- **H12 · Seguridad.**
  - **Cámaras.** Tres cámaras que barren y se vuelven amarillas al verte y rojas al detectarte. Al detectarte avisan a los guardias cercanos y arman su panel. Se pueden destruir de un disparo, sin ganar energía.
  - **Paneles de alarma.** Hay dos, uno en el muro norte de la meta y otro en la ruta este. Se arman, se disparan a los 3 s y solo una vez. **F** los neutraliza antes de dispararse y apaga sus cámaras.
  - **Cadáveres.** Un guardia que ve un cadáver investiga y avisa a sus aliados; cada cadáver se descubre una sola vez.
  - **Corredor de alarma.** Tras entrar en combate o encontrar un cadáver, un guardia corre al panel; nunca un tanque, y solo uno a la vez. Matarlo evita la alarma.
  - **Alarma general.** Todos los enemigos te buscan, te detectan al instante y no vuelven a patrullar en ese intento (`SIGILO · PERDIDO`). Al reintentar (morir recarga la escena) la seguridad empieza limpia.

Fixture/provisional: todo el greybox del sector, la densidad y la disposición, y todos los números de IA, ruido y seguridad ([BALANCE_PROVISIONAL](../../docs/BALANCE_PROVISIONAL.md)). Las reglas de alcance local/global son una propuesta de Claude ([GAME_DESIGN](../../docs/GAME_DESIGN.md)). Queda para el futuro: el contrato real y los objetivos (H19), la presentación y arte final (H23), D-029, D-035 y D-038 (esqueletos en Aimbot), ninguno implementado aquí.

## C. Archivos

- **Nuevos:**
  - Scripts en `scripts/ai/`: `enemy.gd`, `enemy_brain.gd`, `enemy_archetype.gd`, `enemy_perception.gd`, `noise_events.gd`, `stealth_config.gd`, `security_config.gd`, `security_camera.gd`, `alarm_panel.gd`, `security_network.gd`. También `scripts/world/infiltration_sector.gd`.
  - Recursos: `resources/enemies/{squishy,ranged,tank}.tres` y `resources/ai/{stealth_default,security_default}.tres`.
  - Tests: `tests/unit/{enemy_ai,stealth_brain,security_rules}_test.gd` y `tests/integration/{enemy,stealth,security}_test.gd`.
  - Los `.uid` de todos ellos.
- **Modificados:**
  - Código: `scripts/main.gd` (muro norte con puerta, sector, horneado de navegación, HUD de sigilo/alarma), `scripts/player/player_controller.gd` (señal `noise_emitted` y ruido de armas, pasos, dash y aterrizaje), `scripts/combat/damage_projectile.gd` (`redirect` sustituye las exclusiones), `scripts/combat/health_component.gd` (`credits_kills`).
  - Tests: `tests/support/test_world.gd` (navegación y utilidades de enemigos/seguridad) y `tests/integration/main_scene_test.gd` (+3 casos).
  - Documentación y `tools/pipeline/checkout_manifest.json`.
- **Reorganización D-040 (encargo del creador):** las suites del juego pasan de `tests/gameplay/*` a `tests/unit`, `tests/integration` y `tests/support`; el runner pasa de `tools/gameplay/run_tests.py` a `tools/run_tests.py`; las herramientas de arte pasan a `tools/art` y la instalación de GdUnit a `tools/gdunit`.
- **Eliminados (D-040, siguen en Git `main` `2cf0829`):** `tests/h02`, `tests/h03`, `tests/h04`, `tests/fixtures/h1`, `tools/h02`, `tools/h03`, `tools/h04`, `tools/run_tests.ps1` y `validation/B02`.
- **Assets:** ninguno nuevo; todo son primitivas. No hay licencias que registrar.

## D. Dependencias

Base B2 aprobada (`2cf0829`). Contratos que se usan:

- `HealthComponent.killed` y `register_kill`: baja +15, una por vida.
- `WorldClock.world_delta`: Dead Eye.
- `Hitbox.HEAD_GROUP`: Aimbot.
- Interacción F de `InteractableSwitch`.
- `Weapon.fired`: ruido.
- `DamageProjectile` desviable: guardia de la katana.

Interfaces para lotes futuros:

- `EnemyArchetype` con `can_raise_alarm` y `comm_radius_m`.
- `EnemyBrain.notify(origin, clue)` y `set_general_alarm(origin)`.
- `NoiseEvents.broadcast(...)`: otras fuentes de ruido.
- `SecurityNetwork.register_*`: los niveles de H19 pueden montar su propia seguridad.
- Dificultad H13: parámetros por Resource.

Decisiones aplicadas: D-002 (todos patrullan), D-003 revisada (alarma general irreversible en el intento), D-027 (F interactúa) y D-038 (oclusión de cabezas en Aimbot). Pendientes: P-001 y P-003 (todos los parámetros y el alcance de alertas).

## E. Pruebas automáticas

Un comando, en un worktree limpio de C:

`python -X utf8 tools/run_tests.py --godot <Godot_v4.7.2-stable_win64_console.exe> --output <carpeta nueva fuera del candidato>`

| ID | Tipo · crítico | Qué cubre | PASS |
|---|---|---|---|
| B3-STATIC | static · no | `check_godot_static.py` | exit 0, sin errores |
| B3-IMPORT | import · sí | importación headless | exit 0 sin errores de motor |
| B3-UNIT | unit · sí | **92**: arquetipos (validación, detección por distancia), cerebro de sigilo (ciclo completo determinista con historial exacto, búsqueda temprana, readquisición rápida, nueva pista cancela, ruido redirige, memoria en combate, vistazo corto frente a sostenido, nivel de alerta acotado, fuzz con semilla sin estados imposibles), ruido/atenuación, alarma general (busca siempre, detección inmediata, muerto ignora), pista de cadáver, config de seguridad, `credits_kills`; base B1/B2 | 92/92 |
| B3-INTEGRATION | integration · sí | **136**: cuerpos/hitboxes/cabezas legibles, patrulla rodeando muros, cono y oclusión, ruta imposible, armadura del tanque, tirador con telegrafía, esquiva tras congelar puntería, esquiva cuerpo a cuerpo, desvío katana con energía una vez, baja una vez, daño por la espalda, Dead Eye, varios enemigos; ruido de pistola/revólver, pared, andar/correr, romper contacto → búsqueda → retorno condicionado, readquisición y pista nueva, muerto no oye; cámara cono/oclusión/barrido, alarma una vez con alcance local y global, F antes del disparo, cámara destruida sin energía, cadáver una vez + corredor, comunicación entre aliados, tanque no corre, matar al corredor, local reversible frente a general irreversible; escena F5 (tres arquetipos sobre navegación, cámaras ven su zona y paneles alcanzables, alarma no persiste al reintentar); base B1/B2 | 136/136 |
| B3-SMOKE | integration · sí | F5 600 frames headless | exit 0 sin errores |

La antigua regresión H1/H03/H04 (B3-REGRESSION) se retiró con D-040: sus pruebas ya no están en el árbol y pasó sobre `0a0433b` antes de retirarla (historial de TEST_RESULTS). Los comandos individuales exactos están en el manifest. El runner exige que el recuento JUnit iguale los `func test_` declarados. Los enemigos, cámaras y paneles se avanzan en los tests con `step(1/60)` (`auto_process` desactivado), así que los resultados no dependen del ritmo de fotogramas.

## F. Pruebas manuales (creador)

La hoja con pasos, OK/KO y bloque de respuesta está en [CREATOR_CHECKLIST.md](CREATOR_CHECKLIST.md). Casos: M-01 enemigos y combate, M-02 sigilo, M-03 cámaras/alarmas/cadáveres, M-04 tres rutas y M-05 reintento limpio. Todos se hacen en F5.

## G. Regresiones

B2 aprobado: las 68 unitarias y las 106 de integración anteriores siguen dentro de las 92 + 136 actuales, sin retirar ni relajar ninguna aserción heredada. Cambios en código heredado y su efecto:

- `DamageProjectile.redirect` ahora sustituye las exclusiones; antes las acumulaba. Así una bala desviada puede alcanzar al enemigo que la disparó. Los tests de desvío B2 siguen PASS.
- `HealthComponent.credits_kills` vale `true` por defecto, así que su comportamiento no cambia.
- El muro norte de la arena se partió para abrir la puerta; los tests de la arena siguen PASS.

La regresión histórica H1/H03/H04 se retiró por D-040; las regresiones útiles de B1/B2 siguen dentro de `tests/unit` y `tests/integration`.

## H. Problemas conocidos y límites

- **Encontrados y corregidos durante el desarrollo** (comprobado con Godot, antes de C):
  - El mapa de navegación de Godot 4.7 se sincroniza de forma asíncrona y las primeras consultas devolvían rutas vacías. Se añadió el estado de ruta PENDING; los tests esperan la sincronización.
  - Una bala desviada no podía dañar a su tirador. Se cambió `redirect`.
  - Varios tests muestreaban en momentos incorrectos (espera de patrulla, transformaciones de hitbox sin refrescar) y se corrigieron sin cambiar el comportamiento del juego.
  - Dos tests de sigilo esperaban comportamientos que no eran los diseñados (búsqueda temprana al alcanzar la última posición; readquisición medida tras cancelar la búsqueda) y se reescribieron para medir lo especificado.
- **Comprobación por mutación** (rotura a propósito, después restaurada): se desactivaron por separado el "sin energía al destruir cámara", el grupo de cadáveres y la regla de alarma general irreversible. Las suites detectaron las tres.
- **Propuestas originales, aceptadas funcionalmente en B3 por D-041; balance y producción final pendientes:** todos los números de [BALANCE_PROVISIONAL](../../docs/BALANCE_PROVISIONAL.md) para B3, el alcance de alertas (14 m cámara, 12 m aliados), que solo squishy y tirador den la alarma, el corredor único, los 3 s del panel, que F neutralice también un panel en espera, que destruir una cámara no avise, la disposición del sector, y que los cadáveres los descubran solo los enemigos (las cámaras no).
- **Límites:**
  - Las cámaras no detectan cadáveres.
  - Los cadáveres no se pueden mover ni esconder.
  - No hay sonido ni animaciones: los enemigos son cajas con visor de color por estado.
  - La alarma general no tiene sirena ni luces de sala, solo el panel rojo y el HUD.
  - La IA no esquiva a otros enemigos con avoidance; se apoya en las colisiones.
  - El sector no tiene objetivo ni recompensa al llegar a la meta.
- Avisos de estilo de gdlint (orden de definiciones, número de métodos públicos): no son errores.
- BUG-B3-01: intermitencia del reloj de tests corregida en C2; [diagnóstico y retest](bugs/BUG-B3-01.md). Sin cambios de gameplay ni aserciones.

## I. Checklist del creador

M-01…M-05 OK y aprobación expresa comunicados por el creador el 2026-12-02. [Fuente](APPROVAL.md). [CREATOR_CHECKLIST.md](CREATOR_CHECKLIST.md) conserva los pasos originales; Codex registra la respuesta, no la sustituye.

## J. Aceptación

- **VALIDATED (Codex):** B3-IMPORT, B3-UNIT 92/92, B3-INTEGRATION 136/136 y B3-SMOKE PASS sobre C2 `a57f41d…` limpio, tras corregir únicamente el reloj del runner; C original mantiene su intento 02 histórico.
- **APPROVED (creador):** M-01…M-05 aceptados expresamente; decisión sobre las propuestas de la sección H.
- **Si algo falla:** `VALIDATION_FAILED` con BUG_REPORT en `validation/B03/bugs/`. Los fallos pequeños los corrige Codex en `B3` con un SHA nuevo; los estructurales vuelven a Claude.

## K. Recuperación

- **Base aprobada anterior a B3:** `main` `2cf0829`. B3/C `3d7885a` también está aprobado por D-041. Para comparar la base anterior: `git -c core.longpaths=true worktree add --detach <carpeta> 2cf0829770f808fcd84fe6e80f8556327c40e262`.
- **Datos persistentes:** no hay nada que respaldar; la seguridad y la alarma viven en la escena y se pierden al recargarla.
- **Tras un fix:** commit nuevo en `B3`, evidencia en una carpeta nueva, repetir el test del fallo y las suites completas.
- **Prohibido:** `reset --hard`, `clean` y force-push.

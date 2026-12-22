# ARCHITECTURE — implementación H1–H04, núcleo aprobado, B2 aprobado (D-039), B3 aprobado (D-041), B4 aprobado (D-043), B5 INTEGRATION_READY, B6 y B7 INTEGRATION_READY (rama B6-B7) y contratos futuros

## D-087 · Muerte física · 2026-12-22

`EnemyRagdoll` se crea solo al morir desde Enemy/NinjaEnemy/YakuzaBoss. El ninja pausa AnimationPlayer y usa su Skeleton3D; los greybox crean siete huesos y distribuyen sus mallas entre los cuerpos, dividiendo las piernas en rodilla. PhysicalBoneSimulator3D aplica la simulación; codos/rodillas usan bisagra limitada y el resto articulaciones 6DOF con traslación bloqueada. Los conos del primer prototipo fueron inestables en algunas poses de ataque; no se usan en la entrega.

La mano de apoyo importada precede en índice a su padre anatómico. Tras restaurar ese padre al morir, `modification_processed` reaplica la pose física de la mano antes del skinning; la prueba compara todos los huesos físicos con la pose renderizada. La katana conserva su skin y simula por separado. `RagdollBone` integra gravedad/amortiguación según WorldClock, reescala velocidades al cambiar Dead Eye y conserva Engine.time_scale=1. La pausa del árbol detiene el sistema. Tras movimiento bajo sostenido se solicita reposo al servidor físico; no se eliminan cadáveres por tiempo.

DamageInfo incorpora dirección entrante (copia por zona); hitscan y proyectiles la rellenan al contacto sin modificar el evento original. La física usa capa 0/máscara WORLD; las cápsulas vivas y hitboxes quedan sin capas/máscaras de bloqueo al morir. `Enemy.corpse_position()` devuelve la pelvis simulada para percepción/alarma. El reinicio o cambio de escena libera el rig completo. No se modifica la configuración global de física ni el modelo de guardado.

## D-086 · Ninja de pruebas · 2026-12-21

`NinjaEnemy` extiende Enemy; adapta el modelo, la cabeza animada y la defensa. Hitscan consulta opcionalmente al deflector antes de aplicar daño; los otros objetivos conservan su ruta. La bala devuelta usa DamageProjectile y los mismos límites de paredes. `NinjaTestRange` aloja un único enemigo y su reinicio con F. Animaciones avanzadas manualmente con WorldClock; pruebas y poses en tools/art.

## D-084/D-085 · Revólver a una mano · 2026-12-18

`prepare_revolver_eotech.py` separa los brazos por pesos Left/Right, articula Right1/Right2 con offsets locales constantes en los 19 clips y retira los dos discos traseros de sightdot. `RevolverViewmodel` etiqueta ambas mallas como brazos y añade visibilidad de `PSXSupportArm` a cada clip: solo visible en recarga. El rig y la envolvente mecánica no cambian.

## Fusiles · D-059 · 2026-12-12

`WeaponData.rifle_model` selecciona la apariencia de `rifle_suppressed`. `RiggedViewmodel` obtiene las rutas del GLB de primera persona, el modelo de exposición y el manifiesto desde la misma variante. Se mantiene la representación básica si faltan derivados. Las manos van en el GLB de primera persona y quedan fuera de los límites de colisión. La animación de guardar ya está incluida en esos límites. El adaptador solo suma el desplazamiento de `Model` para los modelos con guardado procedural. [Flujo Blender](../art_sources/rifles/README.md).

## Beretta · Fuente de Blender y continuidad · D-056 y D-057 · 2026-12-12

El [proceso de arte](../art_sources/beretta_m9/README.md) genera un atlas y exporta las claves de posición e inclinación de `Kick` y de desplazamiento de `Slide` a `beretta_motion.json`. El conversor incorpora las curvas al GLB y calcula la envolvente para el movimiento completo. Godot consume el GLB y `conversion.json`. El archivo de Blender se mantiene fuera de la importación. `RiggedViewmodel` divide el disparo en ataque y recuperación. `AttackStateMachine` conserva la última pose al pasar a recuperación para evitar un fotograma de reposo. El probe de [texturas y animación](../tools/art/beretta_texture_probe.gd) mide el desplazamiento en la cámara con PSX activo.

## Ajuste y prueba gráfica · D-049 · 2026-12-07

`WeaponData.viewmodel_offset` permite ajustar juntos los hijos visuales de Model en primera persona, manteniendo las animaciones de Model y la envolvente del arma coherentes. Pistola: +0,08 m en Y para mostrar el agarre; resto: cero. No afecta pickups/vitrina. `tools/art/weapon_hands_probe.gd` reproduce F sobre las seis armas, recuperación de pose tras mirar al suelo, enfundado/desenfundado y presencia renderizada de manos/arma mediante máscaras diagnósticas, con el guardado aislado y capturas normales independientes. D-049 autoriza ahora ejecutar motor y pruebas.

## Manos compartidas y colisión del arma · D-048 · 2026-12-06

Después de crear Model, Weapon añade `FirstPersonArms` en primera persona si el modelo no aporta ya su propio rig. `first_person_arms.gd` instancia el GLB A-008 de `resources/viewmodels/arms/`, aplica el agarre de WeaponData.id (con variante para la Five-Seven local), avanza la pose y pausa su AnimationPlayer. Los 52 huesos quedan en ese agarre; las animaciones existentes de Model desplazan arma/manos juntas. El EoTech sigue usando su adaptador de 44 huesos y animaciones nativas. Pickups/vitrina permanecen sin brazos.

Los brazos se etiquetan `viewmodel_arms` y pertenecen visualmente al cuerpo, sin ampliar la colisión del arma; la cápsula del jugador sigue vigente. El manifiesto local del EoTech ahora muestrea solo la malla mecánica para WeaponWallGuard, evitando que el alcance de brazos bloquee el despliegue. Margen adicional de culling para meshes skinned. La comprobación de paredes preparada consulta superficies del arma; no se ejecuta por instrucción del creador. Esta revisión no está validada en motor.

## Revólver opcional con rig · D-047 · 2026-12-06

`revolver_viewmodel.gd` adapta el GLB local al único AnimationPlayer de Weapon: biblioteca `source/*` con 19 clips originales y copias de gameplay ajustadas a WeaponData, con un único evento de impacto. Idle, disparo, recarga y variantes de desenfundado usan huesos; enfundado conserva el desplazamiento del juego porque el paquete no aporta ese clip. Interrumpir un ataque no sobrescribe la recarga automática ya iniciada. Pickups/vitrina usan `first_person = false` y el derivado estático sin brazos; faltando assets locales se conserva el fallback.

`prepare_revolver_eotech.py` adapta brazos/guantes A-008 al esqueleto Source, amplía el arma ×1,35 y exporta límites de piel muestreados en todos los clips para WeaponWallGuard. Al equipar cerca de suelo/pared se admite la pose recogida si cabe; se conservan las colisiones del mundo. La regresión preparada calcula límites skinned por CPU en headless. Esta revisión final **no se ha importado ni probado** por instrucción expresa del creador; [entrega D-047](../validation/B05/TEST_HANDOFF.md).

## Dirección visual D-045 y configuración existente · 2026-12-04

La identidad vigente es **GoldSrc-to-Early-Source Cyberpunk** ([ART_BIBLE](ART_BIBLE.md)); no requiere cambiar renderer, arquitectura funcional ni implementar shaders de emulación. Conservar ajustes que funcionan hasta evaluación autorizada. Elegir filtro/resolución/densidad por material y categoría, sin nearest global ni un tope universal de triángulos. Los detalles de CRT, herramientas, cables y equipamiento prevalecen sobre efectos gráficos modernos.

Las descripciones inferiores de `modern_psx_lab.tscn`, nearest+mips, textura procedural 64², resolución interna y perfil D-019 documentan la implementación histórica real, intacta. No son nuevas restricciones ni prueba de cumplimiento D-045. La comparación futura podrá evaluar materiales, filtrado, luces, niebla, bloom, sombras, escalado y geometría con medidas reproducibles y revisión del creador. En esta migración no se ejecuta el motor ni se modifica recurso alguno.


## Revisión local del escritorio · 2026-12-04 · D-044

`Hideout._build_pc()` instancia `HideoutWorkstation` (`scripts/world/hideout_workstation.gd`) en la misma guarida. Cinco instancias del CRT A-001; se reemplaza únicamente el material `Screen` por un `SubViewport` de 400×400, sin modificar glTF/texturas. Mesa A-006 ampliada y colisión ajustada. Solo el central conserva `HideoutStation`; los secundarios son decoración con colisión WORLD, fuera de navegación IA.

`DiagnosticDisplay` (`scripts/ui/diagnostic_display.gd`) dibuja cinco feeds originales con HomeVideo. Ciclo de 8 s, actualización a 15 Hz cerca de la cámara (18 m, centro en frustum); `animations_enabled` permite congelarlos. Cada viewport renderiza una sola vez por actualización, sin 3D ni entrada. Los materiales de pantalla son unshaded con filtro lineal; no hay postprocesado global. Abrir/cerrar `ShopTerminal` cambia el indicador de sesión; el panel, sus transacciones, controles y foco permanecen. Prueba funcional nueva en `hideout_test.gd`; probe gráfico reproducible en `tools/art/workstation_probe.gd`, con guardado de prueba aislado.

**2026-12-02.** H1–H04 y B1 APPROVED; B2 APPROVED por el creador (D-039), automáticas 68+106 PASS; B3 (H10–H12) APPROVED por D-041, con validación Codex 92+136 PASS sobre C `3d7885a` y M-01…M-05 OK; B4 (H13–H15) APPROVED por el creador (D-043) en la rama `B4-B5`, sin fusionar en main; B5 (H16–H18) INTEGRATION_READY en la misma rama (sección siguiente); B6–B8 NOT_STARTED. Migración documental aprobada 2026-11-23 (D-028); no se han programado los contratos futuros.

## Contratos previstos (nombres conceptuales, no archivos existentes)

| Sistema | Propietario / contrato | Entrega futura |
|---|---|---|
| HealthSystem | HP0–100, daño válido, muerte única, reloj último daño, autoHP; señales de salud/muerte; curar devuelve HP efectivamente añadido | H06/B1 |
| EnergySystem | Energía0–150; sin pasiva (D-027), bajas únicas hasta150 y ascensor; consulta/consumo seguro; señal energía | H08/B2 |
| Coordinación manual E | Calcula curación posible por HP faltante/energía/tasas; aplica y descuenta coste efectivo sin negativos/redondeo gratis; pausa autoHP activa; no dependencia circular entre componentes | H08/B2 |
| InputController | Acciones distintas: movimiento/dash/slots/curación/interacción; E no contextual; interacción en F (D-027); ignora auto-repeat en doble toque | H05/B1, amplía H07/H08 |
| DashController | Ventana misma tecla y cooldown configurables, una activación por par, dirección/colisiones/estados válidos | H05/B1 |
| WeaponSlotController | ID/etiqueta/arma/restricciones separados; equipa/guarda/cambia; transición única determinista; sin imponer categorías | H07/B2 |
| UltimateController | Umbral energético100, captura energía antes de consumir toda, duración según captura; reloj mundo/jugador separado y restauración al morir/terminar | H09/B2 |

HealthSystem no necesita conocer EnergySystem: coordinador consulta ambos y confirma HP/coste en una operación coherente. H06 prueba su interfaz con dobles, no implementa energía ni E. H08 registra orden de eventos de daño, baja, regeneración de salud y curación y verifica simultaneidad; no existe pasiva energética (D-027). Evento de baja atribuido al jugador idempotente; H10 conecta IA real. Ascensor H19 repone energía150/HPintacto. Contrato detallado y parámetros: [salud/energía](HEALTH_ENERGY_CONTRACT.md), [balance](BALANCE_PROVISIONAL.md), [controles](CONTROLS.md).

El esquema1 de BalanceProfile H03 no implementa estos contratos. Campos de extracción **SUPERSEDED** para el nuevo diseño se conservan byte a byte ahora; adaptación versionada en H06/H08/H09, sin reescribir PASS históricos. No confundir nombres conceptuales futuros con recursos existentes.

## B7 (H22) · INTEGRATION_READY · 2026-12-10 · rama `B6-B7`

**Opciones.** `GameSettings` (`scripts/progress/game_settings.gd`, RefCounted) carga y guarda `settings.cfg` en la carpeta de la partida (`GameSettings.path_for_save(store.path)`), así una partida de test aislada nunca lee ni escribe las opciones reales. Setters validados, `step(option, ±1)`, `remap(action, keycode)` (códigos OK / RESERVED / IN_USE:<acción> / NOT_REMAPPABLE) y `apply_bindings/apply_audio/apply_window` (la ventana se omite con `DisplayServer` headless). `GameSettings.current` es la instancia activa (la leen `PsxLook` y `DeliveryBay`). Abrir no escribe; solo `save()`.

**Pausa.** `PauseMenu` (`scripts/ui/pause_menu.gd`) con `PROCESS_MODE_ALWAYS`, dentro de la capa del HUD. Escucha Esc en `_unhandled_input` (los paneles que consumen Esc, como el terminal, tienen prioridad) y usa `SceneTree.paused`. Señales `opened/resumed/settings_changed/abandon_requested/quit_requested`; `main.gd` conecta `apply_settings()`, el reloj del contrato (`ContractRun.pause_clock/resume_clock`), `abandon_contract()` y la salida (`quit_hook` en tests).

**Jugador.** `PlayerController.base_fov` y `sensitivity_scale` sustituyen al FOV fijo (`DEFAULT_FOV` queda como valor por defecto); la mira del rifle sigue usando `scope_fov`. El jugador ya no trata Esc.

**Rendimiento.** `tools/perf_probe.gd` (SceneTree, ventana real): tiempo de frame medio/p95/máximo, FPS, draw calls y objetos en arena, guarida y plantas 1–3, con vsync desactivado y guardado aislado.

**Pruebas.** `tests/unit/game_settings_test.gd`, `tests/integration/pause_menu_test.gd`, `tests/integration/e2e_matrix_test.gd` (bucle completo con recargas reales en las tres dificultades).

## B6 (H19/H20/H21) · INTEGRATION_READY · 2026-12-10 · rama `B6-B7`

**Sesión de contrato.** `Main.contract_session` (estática, sobrevive a la recarga de escena como `respawn_in_hideout`) indica que el siguiente intento se construye dentro del contrato. Aceptarlo en el tablón CONTRATOS del terminal (`ShopTerminal.contract_requested`) guarda la dificultad, comprueba `GameState.contract_start_blocker()` (P-011) y recarga la escena. Morir dentro reinicia en la planta 1; ganar o abandonar llama a `end_contract_session()` y el siguiente intento aparece en la guarida. Los tests sustituyen la recarga con `reload_hook`.

**Contrato.** `YakuzaContract` (`scripts/world/yakuza_contract.gd`) construye las tres plantas como `ContractFloor` (`scripts/world/contract_floor.gd`) lejos de la arena (x 140/220/300). Cada planta tiene su propia `SecurityNetwork`; solo la planta actual está activa (`PROCESS_MODE_DISABLED` y oculta en las demás, de modo que sus cuerpos físicos no existen). `ContractRun` (`scripts/progress/contract_run.gd`, RefCounted puro) lleva el estado del intento: planta, resultado (ACTIVE/WON/FAILED/ABANDONED), historial de plantas, bajas y las marcas de los cuatro objetivos. `ride_elevator` solo acepta la planta siguiente (P-013).

**Jefe.** `YakuzaBoss` (`scripts/ai/yakuza_boss.gd`) es una máquina de estados INACTIVE → INTRO → IDLE/WINDUP/ATTACK/RECOVERY → TRANSITION → … → DEAD, con `step(delta)` público y `WorldClock` (Dead Eye). Datos en `BossConfig` (`resources/enemies/yakuza_boss.tres`) escalados por `ProgressEffects.boss`. Los shurikens (`scripts/combat/shuriken.gd`) son `DamageProjectile`. Cada ataque se anuncia con líneas, disco y visor visibles antes de lanzar.

**Recompensa y economía.** `ContractConfig` + `ContractObjective` (`scripts/progress/contract_config.gd`, `resources/progress/contract_yakuza.tres`) calculan el pago sin efectos secundarios. `GameState.complete_contract(attempt_id, difficulty, breakdown, info)` es una transacción idempotente (`contract-win-<id>`) que paga, añade trofeos y la bandera `shuriken_unlocked` y guarda el historial en `SaveData.contracts` (schema 3, migración 2→3). `ContractResultPanel` (`scripts/ui/contract_result_panel.gd`) muestra el desglose tras la victoria.

**Pruebas.** `tests/unit/contract_run_test.gd`, `contract_reward_test.gd`, `contract_config_test.gd`; `tests/integration/contract_test.gd`, `boss_test.gd`, `boss_game_test.gd`, `contract_economy_test.gd`; caso de tablón en `hideout_test.gd`. `check_godot_static.py` trata como aviso los `.gd/.tscn/.tres` binarios del pack `assets/SHADER`.

## B5 (H16/H17/H18) · INTEGRATION_READY · 2026-12-03

Programado por Claude en la rama `B4-B5` sobre B4 aprobado (`7ca6a09`, D-043), con Godot 4.7.2 en este PC. Amplía el mismo juego F5: no hay escena, jugador ni runtime paralelos. La guarida es una sala nueva al oeste de la arena con puerta en la pared oeste (cartel GUARIDA). Sustituye a la terminal de compras y a la estación USB provisionales de la arena (B4), que se retiran. La consola de DIFICULTAD sigue en la arena. La guarida queda fuera del alcance de la torreta de pruebas.

| Contrato | Archivo real | Notas |
|---|---|---|
| Estación de guarida | `scripts/interaction/hideout_station.gd` | `StaticBody3D` en el grupo de interactuables (F). Texto fijo o `prompt_provider`, `action(actor)` y, para la mesa, `accepts(item)` y `accepts_carried(item)` |
| Guarida (H16) | `scripts/world/hideout.gd` | `Hideout` en `ORIGIN (-28,0,-8)`. Sala de x −36…−20,5 y z −17…1 (mundo), techo 3,6 m; entrada `ENTRY_SPAWN (-22.5,1,-8)` mirando al interior. Estaciones: `pc` (ordenador), `arsenal_wall`, `showcase` y `bench` (mesa). Arte del kit H04 (A-013), CRT (A-001), mesa de oficina (A-006), un barril y un respiradero de A-004 y carteles HomeVideo (A-003). No entra en el grupo de navegación: la IA no patrulla dentro. Reiniciar el intento estando dentro reaparece en la entrada (`Main.respawn_in_hideout`) |
| Ordenador (H16) | `scripts/ui/shop_terminal.gd` | La misma terminal B4 movida al PC. Pestañas FIRMWARE, ARMAS, MEJORAS, ENTREGAS y CONTRATOS (este último es un aviso hasta B6). Teclado igual que en B4 y ahora también ratón: el cursor se muestra mientras está abierta; clic en una pestaña la abre; clic en una fila la elige y otro clic la confirma; la rueda desplaza. Se retira el modo USB: el firmware se instala en la mesa (H17). Mientras está abierta el mundo sigue corriendo (no hay pausa) y el jugador no recibe entrada |
| Cola de entregas (H17) | `scripts/progress/save_data.gd`, `game_state.gd` | **Esquema 2:** `deliveries[{key, kind, item, stage, step, seq}]` y `delivery_seq`; la migración 1→2 crea la cola vacía y la reconcilia. Etapas QUEUED (en camino) → DELIVERED (en la puerta) → BENCH (en la mesa). Comprar arma, mejora o firmware añade un paquete en la misma transacción que cobra. `reconcile_deliveries()` al abrir: quita huérfanos y duplicados, deja un solo paquete en la mesa, limita el paso a pasos−1 y encola compras sin paquete (aviso «ENTREGAS REPARADAS»). Pasos: arma 4, mejora 3, firmware 1 (USB). API: `arrive_next_delivery` (máx. 3 en la puerta, `DOOR_CAPACITY`), `place_on_bench`, `take_from_bench`, `bench_blocker` (mejora sin arma montada, firmware sin prerrequisitos), `assembly_step`, `install_usb`. Cada paso completado es una transacción guardada; nunca se cobra de nuevo |
| Bahía de entregas (H17) | `scripts/world/delivery_bay.gd`, `scripts/interaction/delivery_package.gd` | El temporizador de llegada lleva un paquete QUEUED a la puerta, suena el timbre (tono generado por código, `doorbell_stream()`, y piloto luminoso) y aparece un `DeliveryPackage` (caja de transporte A-013 escalada; el USB es un sobre hecho con primitivas). F lo recoge; con él en las manos no se ataca, recarga, cambia de slot ni usa la ultimate (`PlayerController.can_act`), E sigue curando; F lo deja en la mesa si la acepta o en el suelo delante. En la mesa, F empieza el paso siguiente; alejarse más de 3 m, abrir una terminal, perder el control o morir cancela solo el paso en curso. Montar el último paso de un arma la deja OWNED; mejora y firmware quedan INSTALLED y reinician el intento a los 1,5 s para aplicar los efectos (punto único de aplicación, B4). Un paquete bloqueado se puede retirar de la mesa |
| Arsenal (H18) | `scripts/ui/arsenal_panel.gd`, `game_state.gd`, `weapon_slots.gd` | `ArsenalPanel` hereda de la terminal (mismo teclado y ratón). Pestañas SLOT 1/2/3 (cualquier arma montada en cualquier slot, o vacío; sin duplicados, D-033; las pendientes de entrega o montaje y las no compradas se rechazan), ULTIMATE (una equipada) y FIRMWARE (solo consulta del instalado). `set_loadout`/`assign_loadout_slot`/`set_equipped_ultimate` son transacciones sin créditos; un loadout manipulado en el guardado se sanea al cargar. El cambio se aplica al momento con `WeaponSlots.replace_loadout` y el jugador arranca con `initial_loadout`/`initial_ultimate` guardados (`start_slot_for` elige el primer slot ocupado). Salir al contrato con menos de tres armas sigue pendiente (P-011) |
| Vitrina (H18) | `scripts/progress/trophy_item.gd`, `trophy_catalog.gd`, `resources/progress/trophies.tres` | Datos de trofeos: `yakuza_contract` y `yakuza_boss`, este con `unlock_flag = shuriken_unlocked`. Un pedestal por trofeo: silueta apagada si está bloqueado y luz encendida si `SaveData.trophies` lo contiene. La vitrina solo lee; los trofeos los escribirán las recompensas de B6. No hay shuriken jugable |

**Tiempos provisionales** (exportados en `DeliveryBay`; ver BALANCE_PROVISIONAL): llegada 4 s, paso de montaje 1,2 s, instalación de USB 2,5 s, cancelación a 3 m, capacidad de la puerta 3.

Tests nuevos: unitarias `delivery_test` (13) y `loadout_test` (10); integración `hideout_test` (12), `delivery_game_test` (7) y `arsenal_game_test` (9). `firmware_game_test` cambia la prueba de la estación USB por el flujo PC → entrega → mesa → reinicio, y `shop_game_test` usa el PC de la guarida y espera «EN CAMINO». Total **170 unitarias** (antes 147) y **181 de integración** (antes 153).

## B4 (H13/H14/H15) · APPROVED · 2026-12-03

Programado por Claude en la rama `B4-B5`, creada desde `main` `ba72feac72b5b43945a54c9e1482f0ebcdbed6a9` (contiene B3 aprobado, D-041), con Godot 4.7.2 disponible en este PC. Valores aprobados como datos provisionales por D-042. Amplía el juego F5: en la arena hay tres consolas nuevas (dificultad, terminal de compras y estación USB, provisionales) y el HUD muestra `CRÉDITOS · DIFICULTAD`. No hay escena, jugador ni runtime paralelos; sin assets nuevos (la terminal usa HomeVideo, A-003).

| Contrato | Archivo real | Notas |
|---|---|---|
| SaveData (persistente) | `scripts/progress/save_data.gd` | Esquema 1: `save_counter`, créditos, dificultad, `weapons`/`upgrades`/`firmware` `{id: {state, paid}}`, loadout, ultimate equipada, trofeos, flags, libro de transacciones acotado (128) y reparaciones. Estados: armas OWNED/PENDING_DELIVERY, mejoras PENDING_DELIVERY/INSTALLED, firmware PURCHASED/INSTALLED. `parse()` valida tipos, rechaza negativos y versión futura, migra 0→1 (formato sin versión) y repara armas iniciales ausentes |
| SaveStore | `scripts/progress/save_store.gd` | `user://saves/<slot>.json` (slot `progress`; `-- --save-slot=<nombre>` para pruebas manuales). Escritura atómica: temporal verificado → el principal pasa a `.bak` → el temporal pasa a principal. Carga: principal → temporal → `.bak` → partida nueva; un archivo dañado se renombra `*.corrupt-N` (nunca se borra); una versión futura bloquea escrituras sin tocar el archivo. `fail_at` es un punto de inyección solo para tests |
| GameState | `scripts/progress/game_state.gd` (RefCounted) | Único propietario del progreso. `transact(id, kind, item, apply)` aplica el cambio a una copia, rechaza créditos negativos, registra el id (idempotente: repetir el id no cobra) y guarda; solo si el guardado tiene éxito la copia pasa a ser el estado vivo. Abrir el juego no crea archivos; un estado recuperado se reescribe. API: créditos, dificultad, firmware (comprar/instalar/respec) y catálogo (comprar arma/mejora) |
| RunState (intento) | `scripts/progress/run_state.gd` | Dificultad y efectos congelados al empezar el intento; nunca se serializa. Daño, cadáveres, alarmas y sigilo viven en la escena y se pierden al recargarla (morir = recargar; el progreso se relee del guardado) |
| Dificultad | `scripts/progress/difficulty_profile.gd`, `resources/difficulty/{easy,normal,hard}.tres` | Escalas de salud y daño enemigo y de tiempos de detección de enemigos y cámaras. NORMAL = valores B3 exactos. La consola de dificultad cambia el ajuste (transacción sin créditos) y reinicia el intento |
| ProgressEffects | `scripts/progress/progress_effects.gd` | Se reconstruye desde el guardado en cada intento. Efectos `{stat, target, op: mul/set, value}` de fuentes instaladas (una vez por fuente; primero `set`, luego `mul`), siempre sobre copias duplicadas de WeaponData/EnemyArchetype/SecurityConfig/StealthConfig, nunca sobre los Resources base. Sin estadísticas de salud, energía ni dash: el árbol no puede tocar esos límites |
| Firmware (H14) | `scripts/progress/firmware_node.gd`, `firmware_tree.gd`, `resources/progress/firmware_tree.tres` | 12 nodos D-042, DAG validado (prerrequisitos desconocidos, ciclos, costes, efectos). Comprar exige prerrequisitos comprados y saldo; instalar (USB provisional) exige compra e instalación de los prerrequisitos, una sola vez; respec retira todo y reembolsa exactamente lo pagado. Sin límite de perks |
| Catálogo (H15) | `scripts/progress/shop_item.gd`, `shop_catalog.gd`, `resources/progress/shop_catalog.tres` | 3 armas no iniciales y 12 mejoras físicas, separadas del firmware. La validación rechaza vender armas iniciales y efectos que no apunten a su propia arma. Comprar arma o mejora la deja PENDING_DELIVERY (la entrega y el montaje son H17); repetir la compra no cobra; las mejoras requieren el arma comprada; solo las INSTALLED aplican efecto. `playable_weapon_ids()`: las iniciales siempre jugables. Las armas del suelo de la arena siguen libres (D-034) |
| Terminal provisional | `scripts/ui/shop_terminal.gd`, `scripts/main.gd` | Solo teclado; mientras está abierta el jugador no recibe entrada. Pestañas FIRMWARE/ARMAS/MEJORAS con precio, propiedad y disponibilidad; modo USB para instalar firmware. Instalar o hacer respec reinicia el intento al cerrar (punto único de aplicación de efectos) |
| Efectos en juego | `player_controller.gd`, `weapon_slots.gd`, `infiltration_sector.gd`, `weapon.gd`, `damage_info.gd`, `health_component.gd`, `security_network.gd`, `alarm_panel.gd` | `PlayerController.effects` e `InfiltrationSector.effects` se asignan antes de entrar en el árbol. `WeaponSlots.data_provider` crea las armas con datos modificados; recarga táctica A4 de armas guardadas; `armor_damage_scale` (A3) solo multiplica el daño a la armadura; S4 anula la primera alarma general del intento (`alarm_ghosted`) |

**Nota técnica:** `PlayerController.effects` e `InfiltrationSector.effects` se declaran `RefCounted`, y el catálogo se carga con `load()` en lugar de `const preload`. Con el tipo `ProgressEffects` o con la constante se cerraban ciclos de scripts (ProgressEffects → WeaponSlots → … → PlayerController) que Godot no liberaba al salir, y el runner marcaba FAIL por «resources still in use at exit» aunque todos los tests pasaran.

Tests: unitarias nuevas `save_data_test` (7), `save_store_test` (9), `game_state_test` (10), `progress_effects_test` (7), `firmware_test` (11) y `shop_test` (11); integración `progress_test` (5), `firmware_game_test` (8) y `shop_game_test` (4). `main_scene_test` solo pasa a usar un guardado aislado. Total **147 unitarias** (antes 92) y **153 integración** (antes 136). Todas usan `tests/support/save_fixture.gd` (`user://test_saves/<etiqueta>_<usec>_<aleatorio>`, que se limpia al terminar): nunca tocan `user://saves`.

## B3 (H10/H11/H12) · APPROVED · 2026-12-02

Programado por Claude en la rama `B3` desde `main` `2cf0829`, con Godot 4.7.2 disponible en este PC (suites ejecutadas de verdad). Amplía el juego F5: un **sector de infiltración** greybox al norte de la arena (puerta en el muro norte, x 6..10), con tres rutas (corredor oeste, hall central, ruta este) que convergen en una zona meta. No hay escena ni jugador paralelos; primitivas sin assets nuevos.

| Contrato | Archivo real | Notas |
|---|---|---|
| EnemyArchetype | `scripts/ai/enemy_archetype.gd`, `resources/enemies/{squishy,ranged,tank}.tres` | Datos editables por arquetipo: salud/armadura, movimiento, percepción, memoria/búsqueda, ataque (MELEE/PROJECTILE/SLAM), telegrafía, alarma. `validation_errors()`. Valores PROVISIONAL |
| Enemy | `scripts/ai/enemy.gd` (CharacterBody3D, grupo `enemies`) | Un script para los tres. Hitboxes cuerpo/cabeza (cabeza en el grupo Aimbot), armadura del tanque con placas que desaparecen. Navegación con `NavigationServer3D.map_get_path` (ruta OK/PENDING/FAILED, sin atravesar paredes, aviso `route_failed`, detección de atasco). Ataques con telegrafía visible: disco rojo cuerpo a cuerpo, láser del tirador con congelación de puntería antes del disparo (esquivable). `step(delta)` público; todos los tiempos y velocidades con `WorldClock` (Dead Eye). Una baja pasa por `HealthComponent.killed → register_kill` (+15, una por vida) |
| EnemyBrain | `scripts/ai/enemy_brain.gd` (RefCounted, sin escena) | PATROL, SUSPICIOUS, INVESTIGATE, COMBAT, SEARCH, RETURN, DEAD. Conciencia 0..1 progresiva con caída lenta (sin reinicio instantáneo); memoria de la última posición; búsqueda con patrón determinista; retorno condicionado (nivel de alerta acelera detecciones posteriores); suelo de conciencia durante la búsqueda para readquirir rápido; nuevas pistas (ruido, aliado, cadáver, cámara, alarma) cancelan la búsqueda. `set_general_alarm()` hace la detección inmediata y nunca vuelve a RETURN/PATROL |
| Percepción | `scripts/ai/enemy_perception.gd` | Cono + alcance + rayo de oclusión solo contra WORLD; puntos de cabeza y pecho del jugador (cobertura parcial) |
| Ruido | `scripts/ai/noise_events.gd`, `scripts/ai/stealth_config.gd`, `resources/ai/stealth_default.tres` | Radio por arma, pasos (andar silencioso, correr audible), dash y aterrizaje; una pared entre fuente y oyente reduce el radio a la mitad. Oyentes en el grupo `noise_listeners`; el jugador emite `noise_emitted` |
| Seguridad | `scripts/ai/security_camera.gd`, `scripts/ai/alarm_panel.gd`, `scripts/ai/security_network.gd`, `scripts/ai/security_config.gd`, `resources/ai/security_default.tres` | Cámara con barrido, cono y oclusión, conciencia propia, rastreo, destruible (Hitbox, sin recompensa de energía por `HealthComponent.credits_kills = false`, fuera del grupo Aimbot). Panel de alarma (InteractableSwitch, F): IDLE → ARMING (3 s) → TRIGGERED una vez; F lo neutraliza antes y apaga sus cámaras. SecurityNetwork como nodo de escena (sin estado estático): alertas locales, un corredor de alarma a la vez (tanques nunca), alarma general |
| Cadáveres | `enemy.gd` (grupo `corpses`) | Un enemigo que no combate busca cada 0,2 s cadáveres no descubiertos en su cono (máx. 12 m, oclusión). Cada cadáver se descubre una vez: pista CORPSE (+1 nivel de alerta), aviso a aliados y posible corredor a la alarma |
| Sector F5 | `scripts/world/infiltration_sector.gd`, `scripts/main.gd` | Geometría en el grupo `navigation_geometry`; `InfiltrationSector.bake_navigation()` hornea arena + sector al arrancar. 4 enemigos (squishy oeste, tanque en bucle del hall, tirador este, squishy en la meta), 3 cámaras y 2 paneles. HUD: línea de sigilo (OCULTO/SOSPECHA/INVESTIGAN/BÚSQUEDA/COMBATE/PERDIDO) y línea de alarma |
| Proyectil enemigo | `scripts/combat/damage_projectile.gd` | `redirect()` sustituye las exclusiones: una bala desviada con la katana puede alcanzar a quien la disparó |

Tests (D-040: carpetas únicas `tests/unit`, `tests/integration`, `tests/support`; runner `tools/run_tests.py`). Nuevos: unitarias `enemy_ai_test` (9), `stealth_brain_test` (10), `security_rules_test` (5); integración `enemy_test` (13), `stealth_test` (6), `security_test` (8) y 3 casos B3 en `main_scene_test`. Total 92 unitarias (antes 68) y 136 integración (antes 106). Soporte: `tests/support/test_world.gd` añade navegación, enemigos, red, cámaras y paneles con `auto_process` desactivado.

## B2 (H07/H08/H09) · APPROVED · cierre 2026-12-02

Programado por Claude en la rama `B2` desde `main` `823ca363`. En este PC hay Godot 4.7.2 (`Godot_v4.7.2-stable_win64_console.exe`), así que las suites se ejecutaron de verdad; Codex confirmó las automáticas y aplicó D-034/D-036/D-037; el creador aprueba B2 y autoriza integrarlo en main por D-039. Amplía el núcleo integrado: no hay jugador ni escena paralelos.

| Contrato | Archivo real | Notas |
|---|---|---|
| WeaponData | `scripts/combat/weapon_data.gd`, `resources/weapons/*.tres` | Seis modelos (katana, pistola silenciada, rifle silenciado con mira, espada-sierra, revólver, escopeta doble). Arma de fuego o cuerpo a cuerpo, daño, perdigones/dispersión, cargador, tiempos de animación, secundaria (mira, doble cañón, guardia), viewmodel de cajas primitivas. Valores PROVISIONAL |
| Weapon (sustituye HitscanWeapon) | `scripts/combat/weapon.gd` | Sin datos = arma B1 aprobada. Hitscan por perdigón con dispersión determinista o abanico de 7 rayos cuerpo a cuerpo (un golpe por objetivo y ataque). Animaciones generadas que solo trasladan `Model:position` |
| Estados de ataque | `scripts/combat/attack_state_machine.gd` | READY/ATTACK/RECOVERY/RELOAD + DRAW/HOLSTER al final del enum. Coste de munición (2 cañones), `uses_ammo` para cuerpo a cuerpo, `attack_speed` (Overdrive). Recarga parcial; la reserva es infinita; recarga interrumpida no suma |
| WeaponSlotController | `scripts/player/weapon_slots.gd` (WeaponSlots) | 3 slots libres, iniciales katana/pistola/escopeta, sale con la pistola (slot 2, propuesta). 1/2/3: sacar, misma tecla guarda, otra cambia directo; pulsaciones durante ataque/sacar/guardar se ignoran; slot vacío no bloquea; sin duplicados; munición por arma |
| Colisión del arma | `scripts/player/weapon_wall_guard.gd` | La envolvente se reconstruye con las mallas y todas las poses del arma equipada; desarmado se desactiva. Un cambio de arma se rechaza si la nueva cruzaría una pared (D-030) |
| Guardia katana | `player_controller.gd` (`try_deflect`), `hitbox.gd` (`deflector`), `damage_projectile.gd` (`redirect`) | Con katana y clic derecho mantenido, una bala desviable del cono frontal rebota hacia el punto de mira; su daño y sus bajas pasan al jugador |
| EnergySystem | `scripts/combat/energy_component.gd`, `energy_config.gd`, `resources/combat/player_energy.tres` | 0..150 sin pasiva; +15 por baja atribuida, una por vida (`HealthComponent.life_id`), nada muerto; interfaz de ascensor a 150 sin tocar HP |
| Curación E | `scripts/combat/manual_heal.gd` (ManualHeal) | 25 HP/s por 25 energía/s, solo HP efectivo; pausa la autoHP solo mientras cura de verdad |
| Atribución de bajas | `health_component.gd` | Señal `killed(info)` y llamada `register_kill(victim, info)` al origen del golpe final |
| UltimateController | `scripts/combat/ultimate_controller.gd`, `scripts/core/world_clock.gd` | Q, umbral 100, consume todo, duración 6–10 s por energía previa. Dead Eye = `WorldClock` al 50 % (proyectiles, peligros, torreta, reaparición de blancos) sin tocar `Engine.time_scale`; Aimbot con oclusión y sin disparo; Overdrive solo armas de fuego. Restaura al terminar, morir o salir del árbol |
| Arena F5 | `scripts/main.gd`, `scripts/interaction/action_console.gd` | Seis armas en el suelo con WeaponPickup y F al slot seleccionado, selector ULTIMATES con F (provisional hasta H18); HUD con barra azul de energía, slots, munición, estado de ultimate y marcas de cabeza de Aimbot |

Tests: `tests/gameplay/unit` 68 (antes 37) y `tests/gameplay/integration` 106 (104 tras D-036; 100 tras D-034; 93 antes; base B1 38): `weapon_data_test`, `energy_heal_test`, `ultimate_rules_test`, `weapons_test`, `weapon_slots_test`, `deflect_test`, `energy_heal_test` (integración), `ultimates_test` y 8 casos B2 en `weapon_wall_test` (2 de H07, 4 de D-036 y 2 de D-037; otros dos se adaptan al nuevo requisito de giro libre).

## Núcleo del juego (H05/H06 aprobados) · integración 2026-11-28

Código inicial escrito por Claude; Codex ejecutó las automáticas y, por encargo directo del creador, corrigió BUG-B1-02 en `1401e05269fc4919f3658788e7de48bc5a4aa148`. Intento 05: 37 unitarias, 35 de integración y regresiones PASS en Godot 4.7.2. El creador aprobó el fix y B1. Integración normal verificada en `5a62206`: 37 unitarias y 38 de integración PASS, incluido el arranque configurado de F5. H1 se conserva como fixture en `tests/fixtures/h1` y su probe apunta allí, con 34 comprobaciones históricas. F5 usa exclusivamente `scenes/main.tscn` con el núcleo compartido. No quedan escenas ni scripts de runtime bajo carpetas de lote.

| Contrato | Archivo real | Notas |
|---|---|---|
| InputController | `scripts/player/input_actions.gd` (InputActions) | Registra acciones en runtime sin sobrescribir remapeos: WASD, Shift, Espacio, **F interact**, **E heal reservada** (sin consumidor hasta H08), clic fire. Sin binding para recarga/ultimate/pausa |
| DashController | `scripts/player/double_tap_detector.gd`, `scripts/player/dash_controller.gd` | Lógica pura con reloj explícito: misma tecla dentro de ventana, ignora echo y parejas mixtas, un dash por par; duración/cooldown; el jugador aplica la velocidad con move_and_slide y cancela si una pared lo frena |
| Jugador | `scenes/player/player.tscn` + `scripts/player/player_controller.gd` (PlayerController) | CharacterBody3D, Head/Camera3D, InteractRay, HealthComponent, Hitbox y HitscanWeapon. Estados GROUNDED/AIRBORNE/DASHING/DISABLED. Reloj inyectable para tests |
| Colisión del arma | `scripts/player/weapon_wall_guard.gd` | Envolvente convexa de las cajas y poses lineales de la fixture, CollisionShape3D hijo directo del CharacterBody3D. `move_and_slide` resuelve traslación; barrido angular conservador limita yaw/pitch antes de entrar en paredes. Sin tocar modelo, transform relativo, materiales, animaciones ni Hitbox de daño. Específico del arma provisional actual; nuevas armas/animaciones requieren adaptar y probar su volumen |
| Config movimiento | `scripts/player/player_movement_config.gd`, `resources/player/movement_default.tres` | Valores H1 + `double_tap_window_s=0.25` propuesta; todo PROVISIONAL_VALUE |
| Interacción | `scripts/interaction/interactable_switch.gd` | Contrato: grupo `interactable` + `interact(actor)`. Rayo desde cámara, la primera colisión gana (las paredes bloquean) |
| HealthSystem | `scripts/combat/health_component.gd` (HealthComponent), `scripts/combat/health_config.gd`, `resources/combat/player_health.tres` | 0..max, muerte única, armadura, vulnerabilidad/inmunidad por tipo, autoHP tras 5 s a 5 HP/s. `heal()` devuelve HP efectivo; `set_regen_paused(&"manual_heal")` es el contrato para H08. Sin energía |
| Daño | `scripts/combat/damage_info.gd`, `hitbox.gd`, `hitscan.gd`, `damage_projectile.gd` | Hitbox en capa 4 con zona/multiplicador (cabeza x2.0 provisional); hitscan y proyectil sin tunneling (raycast por segmento) |
| Estados de ataque | `scripts/combat/attack_state_machine.gd`, `scripts/combat/hitscan_weapon.gd` | READY/ATTACK/RECOVERY/RELOAD solo por AnimationPlayer (method track en el frame de impacto, `animation_finished`); sin temporizador de cadencia. Arma fixture, no H07; recarga automática al vaciar |
| Arena de entrenamiento | `scripts/combat/target_dummy.gd`, `scripts/world/environment_hazards.gd`, `scripts/main.gd`, `scenes/main.tscn` | Arena actual F5: blancos 60/80/150+armadura 100, zona de daño 10/s, torreta de proyectiles, consola interactuable, barra de salud roja. No es un nivel ni IA (H10) |

Capas físicas (`scripts/core/physics_layers.gd`): 1 mundo, 2 jugador, 3 cuerpos enemigos/blancos, 4 hitboxes. Tests: `tests/gameplay/unit` (37), `tests/gameplay/integration` (38: 28 anteriores + 7 de paredes + 3 en `main_scene_test.gd`), soporte `tests/gameplay/support/test_world.gd`; runner `tools/gameplay/run_tests.py`.

## Pipeline de documentación y validación

Claude sin Godot/Blender prepara archivos/tests; Codex importa y ejecuta; creador aprueba. [Workflow](DEVELOPMENT_WORKFLOW.md) define commits C/P, paquetes y estados. JSON Schema1.0.0 en validation/_schemas; checker documental en tools/pipeline, sin ejecutar comandos del manifest. Herramientas antiguas H02/H03/H04 siguen como referencia de sus snapshots; no son sincronizadores del nuevo workflow.

## Implementación vigente H04 · 2026-11-22

> D-040 · 2026-12-02: los tests, fixtures y runners de este apartado se retiraron del árbol (siguen en Git, `main` `2cf0829`). El laboratorio de arte sigue en `scenes/art_reference` y sus herramientas en `tools/art`; GdUnit se reinstala con `tools/gdunit/install_gdunit.py`.

H04 APPROVED por el creador (D-021), con pruebas técnicas y manuales registradas. Se conserva `scenes/art_reference/modern_psx_lab.tscn`, su API y controles H03. `project.godot`, main.tscn, tres scripts H1 y balance permanecen intactos. El laboratorio sigue sin colisiones, movimiento FPS, combate, IA ni terminal interactivo.

| Componente | Responsabilidad real |
|---|---|
| scripts/art_reference/lookdev_room.gd | Ensambla el mismo laboratorio con arquitectura, ocho instancias del kit, señales físicas, cinco muestras suministradas y silueta estática. |
| scripts/art_reference/lookdev_profile.gd + resources/art_kit/lookdev.tres | Resource de parámetros de presentación: paleta, ambiente, energía de luces, rango, posiciones/objetivos de cámaras. Cifras experimentales, separadas del balance. |
| lab_world.gd | Conserva cámara, viewmodel opcional/fallback, rig y API set_filter/set_lighting/set_shadows/set_fog. Duplica materiales antes de armonizar roughness/metallic/tintes; fuentes originales intactas. |
| modern_psx_lab.gd | Mismo layout sin solapes; L/botón recorre atmosférica, neutra y alarma estática. Reset conserva D-019 y elimina estado de alarma. X/B/F/A/M/1–4 siguen disponibles. |
| resources/art_kit/*.glb | Tres props originales, metros, eje Y-up, origen al suelo, UV, materiales incluidos; ocho instancias en sala. No binarios de Blender requeridos para abrir Godot. |
| art_sources/h04/*.blend | Fuentes editables producidas por Blender 4.5.3; art_sources/.gdignore evita que el editor intente importarlas. |
| tools/art/build_kit.py | Autoría reproducible sin plugins extra; aplica transforms, UV y triangulación al exportar; manifiesto SHA-256 de GLB y blend. Paleta hexadecimal convertida de sRGB a lineal antes del Principled BSDF. |
| tests/h04/integration/lookdev_test.gd | Cuatro casos: geometría/UV/pivote/metros; reversibilidad de tres luces; reutilización/aislamiento de materiales; separación de gameplay/UI. |
| tests/h04/lookdev_probe.gd | Ventana real, tres luces × cuatro cámaras, comparación sin sombras y repetición base; foco, hardware, muestras y PNG originales. |
| tools/h04/run_tests.py | Ejecuta suite H03/H1 y añade H04. Exige cuatro casos JUnit reales, cero failures/errors/skips, manifiesto intacto y exit de probes. |

El texto físico usa HomeVideo a 40 px en SubViewport 320×128, actualizado una vez, QuadMesh sin iluminación. Ese ViewportTexture no tiene mipmaps: usa filtro lineal para conservar trazos a distancia. Los materiales 3D restantes siguen nearest+mips por defecto. HUD y panel F siguen fuera del postprocesado. No supone aprobación global de HomeVideo para HUD.

### Pipeline Blender → GLB → Godot comprobada

Herramienta: **Blender 4.5.3 LTS portátil**, paquete Windows del [servidor oficial](https://download.blender.org/release/Blender4.5/), SHA-256 cotejado antes de ejecutar. [Registro URL/hash](evidence/h04/blender_download.json); copyright incluido identifica GPL y componentes compatibles. Ejecutable fuera del repositorio; no plugin instalado. Godot 4.7.2 / GL Compatibility y GdUnit4 6.2.3 conservados.

```powershell
# BLENDER_BIN apunta a blender.exe portátil 4.5.3; GODOT_BIN al console.exe 4.7.2.
& $env:BLENDER_BIN --background --factory-startup --python tools/art/build_kit.py
& $env:GODOT_BIN --headless --path . --editor --import --quit
python -X utf8 tools/h04/run_tests.py --godot $env:GODOT_BIN --output docs/evidence/h04/nueva_ejecucion --graphics
```

El generador sobrescribe únicamente sus tres fuentes y exports propios; desactiva copias `.blend1`. El runner exige un directorio de logs nuevo. No se necesita Blender para tests o ejecución normal, solo para regenerar el kit. El manifiesto permite comprobar que no cambió desde export. No se atribuye identidad binaria a exports de versiones distintas.

Los apartados H03 siguientes son históricos; sus parámetros antiguos no sustituyen D-019 ni el estado H04.

**H03 cerrado y aprobado; H04 también cerrado posteriormente (D-021).** Confirmadas H1, HomeVideo y animación de brazos; perfil D-019 vigente. Detalles de entregas anteriores en el archivo histórico.

**Valor vigente 2026-11-22, D-019:** DEFAULT_OPTIONS inicia y restaura iluminación atmosférica, nearest+mips, 1280×720, sombras sí, retro/niebla no. Reemplaza el reset neutro de diagnóstico de la corrección anterior. Intensidad 0.70 inactiva con retro apagado; todos los toggles se conservan. Perfil aprobado por el creador, revisable; no cambio de H1.


## Implementación H03 · 2026-11-21

> D-040 · 2026-12-02: los tests, fixtures y runners de este apartado se retiraron del árbol (siguen en Git, `main` `2cf0829`). El laboratorio de arte sigue en `scenes/art_reference` y sus herramientas en `tools/art`; GdUnit se reinstala con `tools/gdunit/install_gdunit.py`.

Controles en panel lateral, título/leyenda fuera del 3D, fuentes en panel desplegable propio. Render3D1280×720/640×360 con16:9; el tamaño de ventana no cambia esas resoluciones de prueba. Cámara general frontal FOV55°, restantes65°. B compara retro dividido, slider regula intensidad; X conmuta efecto completo.0 restaura D-019 atmosférica/nearest+mips/1280×720/sombras, sin retro/niebla/fuentes. Shader15 pasos, líneas0.10, mezcla0.70 inactiva cuando retro apagado.

`lab_world.gd` carga opcionalmente Malorian local sin preload, solo si existe el FBX importado. Asigna la textura suministrada y adapta transform de una instancia; mantiene fallback propio cuando no existe la carpeta. `.gitignore` y `package_public.py` excluyen `resources/local_experiments/`; integridad comprueba su manifiesto si está presente y declara ausencia opcional en la copia pública. La carpeta local no está aprobada para exportación; antes de futuros exports aplicar una selección explícita. No hay export presets en H03.

Integración ampliada a 8 casos: distribución de controles/fuentes, reset/A-B y carga local/fallback público, además de los cinco previos. `tests/h03/readability_probe.gd`, añadido a `-Graphics`, captura cuatro cámaras y dos tamaños de ventana, comprueba rectángulos sin solapes, efecto real sobre píxeles y ausencia de efecto a intensidad cero. Los tests gráficos no sustituyen aprobación humana.

H03 aprobado por el creador. H1 conserva entrada, project.godot, main.tscn y tres scripts productivos. Framework/assets/Resources existen separados del gameplay H1.

| Componente real | Función / dependencias |
|---|---|
| addons/gdUnit4 | Framework **6.2.3, MIT**, vendorizado sin cambios; no se activa plugin de editor. CLI probada en Godot 4.7.2 Windows. |
| tools/gdunit/gdunit.lock.json, tools/gdunit/install_gdunit.py | URL de tag y SHA-256 del ZIP; reinstalación idempotente, rechaza bytes distintos sin sobrescribir. Solo extrae addon y LICENSE. |
| tools/run_tests.ps1 → tools/h03/run_tests.py | Ejecuta versión/import, unitarias, integración, fallo controlado, arranque, regresión H1 e integridad; opcional gráfico real. Logs separados por ejecución, JUnit y summary.json. |
| scripts/config/balance_profile.gd | Resource con schema_version, diccionarios separados rules/values, validación y clamps puros de límites aprobados. No implementa energía/curación/ultimate/dificultad. |
| resources/balance/provisional.tres | Perfil legado H03, anterior al contrato v2.1. H1 **no lo consume**; daño35 no cambia a propuesta30. Migración futura de campos según BALANCE_PROVISIONAL. |
| scenes/art_reference/modern_psx_lab.tscn | Escena aislada ejecutable con F6; Control raíz. No sustituye main. |
| scripts/art_reference/modern_psx_lab.gd | SubViewport propio para 3D → TextureRect con shader → UI externa. Controles de comparación, cuatro cámaras, movimiento sinusoidal de inspección, comparación de fuentes. |
| scripts/art_reference/lab_world.gd | Geometría/materiales propios, CRT/desk, dos meshes del FBX industrial, silueta estática, arma abstracta FPS y rig de brazos sobre peana. Sin colisiones/IA/daño/interacciones. |
| resources/shaders/subtle_retro.gdshader | Cuantización/líneas, intensidad seleccionada0.70, retro apagado por defecto; solo3D. HUD/fuentes fuera del shader. |
| assets/.gdignore | Conserva el archivo original y evita importación de duplicados, blend, escenas Godot antiguas y recursos no autorizados. |
| resources/art_samples | Una selección importable licenciada; manifiesto fuente/destino/hash. Solo aquí se normaliza Textures→textures para FBX. Godot extrae texturas embebidas de glTF/GLB. |
| tests/h03/unit, tests/h03/integration | 8 tests de datos y8 de integración después de ampliación de legibilidad. Sin cobertura de mecánicas futuras. |
| tests/h03/controlled_failure | Una aserción que debe fallar, fuera de los directorios de suite normal. El ejecutor exige el nombre/caso JUnit esperado y exit 100. |
| tests/h03/graphics_probe.gd | Ventana real, capturas sin edición y wall time entre frame_post_draw, hardware/renderer/config y muestras crudas. Rechaza headless. |
| tools/art/audit_assets.py, inspect_samples.gd, verify_integrity.py | Inventario estático completo, inspección runtime y preservación por hash/referencias. No reescriben evidencia H02. |

Motor de la referencia: **4.7.2.stable.official.ed1daf0bf**, estándar x64, Windows11 build26200, Compatibility. Ejecución gráfica histórica OpenGL3.3.0/NVIDIA621.24/RTX4050Laptop. Blender4.5.3 portátil se incorporó en H04 para autoría; no es requisito para abrir Godot.

### Instalación y ejecución reproducibles

Requiere Godot estándar **4.7.2**, PowerShell y Python **3.11+** (probado 3.13.15). El addon y muestras ya se entregan. Para reconstruir addon ausente, desde raíz:

```powershell
python -X utf8 tools/gdunit/install_gdunit.py
# GODOT_BIN debe apuntar al ejecutable console de tu instalación.
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run_tests.ps1 -Godot $env:GODOT_BIN
# Añade medición/capturas en ventana real al final:
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run_tests.ps1 -Godot $env:GODOT_BIN -Graphics
```

También acepta Godot en PATH como godot/godot4. No se incluye ninguna ruta personal en el ejecutor. Sin motor resuelto devuelve 2; test/import/error de recurso devuelve 1; éxito global devuelve 0. Cada proceso conserva su exit real; el fallo esperado devuelve 100 y solo se acepta si JUnit confirma exactamente ese fallo. Un error de parseo o ausencia de tests no puede sustituirlo. Timeout 180 s (import 240 s), resultado 124. Carpetas de salida nuevas, sin sobrescribir logs. Detalle: [TEST_STRATEGY](TEST_STRATEGY.md).

Upstream v6.2.3 declara Godot 4.5+ y enumera 4.7/4.7.1; no se atribuye certificación upstream específica de 4.7.2. Antes de integrar se verificó import + test positivo en proyecto temporal con el ejecutable real. [Compatibilidad](https://github.com/godot-gdunit-labs/gdUnit4/tree/v6.2.3), [CLI Windows](https://godot-gdunit-labs.github.io/gdUnit4/latest/advanced_testing/cmd/), evidencia preflight en VALIDATION. SHA-256 ZIP: 8fb1a298af110be6d73067af66132bf036049deb6d5929d4a16756e18d2228bb.

### Decisiones técnicas y límites

Datos separados de presentación y de H1; no nuevo autoload ni bus global porque aún no hay sistemas que lo requieran. Señales de H1 intactas. El laboratorio tiene API apply_options/set_camera/capture_config para pruebas, sin depender de controles de gameplay. Cada material de muestra se duplica en memoria para evitar contaminar imports o escenas ajenas.

Nearest/linear con mipmaps por material; resolución 3D 1280×720 o 640×360 mediante SubViewport, UI a tamaño lógico del proyecto. Luz ambiente/direccional y dos OmniLight3D, sombras opcionales, niebla estándar (no volumétrica). Se conserva renderer; ninguna mejora requiere Forward+. La [documentación de formatos](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html) recomienda glTF, permite FBX ufbx y requiere Blender para blend: solo los formatos ejecutados se dan por comprobados.

El arte continúa EXPERIMENTAL. No hay export presets/paquete Windows ni objetivos finales de rendimiento. Registro de assets/licencias en ASSET_REGISTRY, manual y continuidad en HANDOFF.


## Motor y entrada

- Windows 11, build 26200; Godot `4.7.2.stable.official.ed1daf0bf`, editor estándar. `project.godot` declara features 4.7 y GL Compatibility, viewport 1280×720, stretch canvas_items.
- Inicio: [project.godot](../project.godot) → [scenes/main.tscn](../scenes/main.tscn) → [scripts/main.gd](../scripts/main.gd).
- Entrada jugable H1: raíz `PrototypeH1: Node3D`, con un ext_resource Script. No hay escenas independientes de jugador/enemigo, autoloads de gameplay, navegación, guardado ni export presets. El laboratorio/Resources/addon H03/H04 existen separados del gameplay.
- Los tres scripts productivos tienen sidecars `.gd.uid`; rutas y UIDs conservados. La fase correctiva H02 modifica esos tres scripts para resolver los defectos reproducidos y limpiar el feedback al reiniciar.

## Construcción y dependencias

> Describe el prototipo H1 histórico, que ya no está en el árbol (D-032/D-040).

`main.gd` precarga `player.gd` y `enemy.gd`; no hay ciclos entre ellos. Crea en `_ready`: WorldEnvironment, DirectionalLight3D, bloques de arena, Player, cinco enemigos y CanvasLayer/HUD. Geometría, materiales, arma, colisiones y UI son procedurales con clases de Godot; la escena H1 no usa assets externos; el laboratorio posterior sí usa muestras registradas.

| Componente | Responsabilidad y contrato existente |
|---|---|
| `scripts/main.gd` | Arena 32×32, cinco blancos, HUD vida/hostiles/feedback, reinicio con R solo con contador cero. Instancia scripts con `.new()`. |
| `scripts/player.gd` | CharacterBody3D; grupo player; CapsuleShape3D, Camera3D, WeaponRay y meshes de arma; movimiento en `_physics_process`, `move_and_slide`, hitscan, recoil, salud y respawn. |
| `scripts/enemy.gd` | StaticBody3D; grupo enemies; caja de colisión/mesh; `configure(player, hp, ranged)` antes de entrar al árbol; daño por distancia y temporizador en `_process`. No hay visión ni proyectiles. |
| `tests/h02/h1_probe.gd` | SceneTree de auditoría que instancia la escena real. Fixtures aíslan ataques automáticos y colocan jugador/objetivos para raycast. No se carga al ejecutar F5. |
| `tools/h02/` | Utilidades Python de inventario, captura histórica, migración y registro de comandos para H02; biblioteca estándar, sin framework instalado. |

Señales: Player `health_changed(current, maximum)` → HUD; `shot_fired(hit)` → feedback mientras queden enemigos; `died` → aviso de respawn. Enemy `eliminated(enemy)` → contador/victoria, como máximo una vez por enemigo. Respawn restaura posición, velocidad y salud; no repone blancos ni reinicia un contrato persistente.

Correcciones H02: `take_damage(amount)` rechaza valores no finitos/no positivos; jugador limita HP a [0,max_health]. Enemy limita HP a cero y activa `defeated` antes de emitir eliminación, impidiendo daño reentrante y ataques tras derrota. Main preserva feedback de victoria ante la señal del último disparo y limpia el feedback al reponer blancos. No cambian daño, velocidades, cooldowns ni bindings. [Regresión](VALIDATION.md).

## Inputs comprobados en código

No hay sección Input Map personalizada en `project.godot`. Se usan consultas directas de teclas; no existe remapeo.

| Entrada | Implementación H1 |
|---|---|
| W/S/A/D | Dirección normalizada relativa al jugador. |
| Shift | Sprint mientras se mantiene. |
| Q + dirección | Dash mientras cooldown permite; mantener Q puede repetir tras enfriamiento. |
| Espacio | Salto al estar en suelo; se consulta tecla mantenida. |
| Ratón | `_unhandled_input`, yaw y pitch limitado, solo con captura. |
| Clic izquierdo | Disparo mientras se mantiene, hay captura y cooldown cero. Con cursor visible solicita captura. |
| Escape | Libera cursor; no pausa simulación. |
| R | Repone blancos tras eliminar todos. No es recarga. |
| E/F | No implementadas en H1. |

## Datos numéricos realmente usados

Se conservan los parámetros de H1 sin migrarlos en H02. Son descripción del código, no balance definitivo. H03 añadió un Resource de datos separado de H1; su esquema requiere migración futura para las nuevas reglas.

| Dato H1 | Valor observado / ubicación |
|---|---|
| Marcha / sprint / dash / salto / gravedad | 8.5 / 12.5 / 22 / 6 / 22, exports en player. |
| Dash duración / cooldown | 0.16 / 1 s, literales en player. |
| Vida inicial/máxima | 100; max_health export. |
| Daño / recuperación / alcance de pistola | 35 / 0.23 s / 90, literales en player; no cargador ni AnimationPlayer. |
| Blancos | Dos de 35 HP y tres de 70 HP, definidos en main. |
| Corto alcance | Radio 3, daño 12, intervalo 1.5 s. |
| Distancia | Radio 17, daño 7, intervalo 2.2 s. |
| Primer ataque | Temporizador inicial 0.8 s; no comprueba línea de visión. |



## Git y herramientas

Godot probado 4.7.2.stable.official.ed1daf0bf / Compatibility; GdUnit4 6.2.3 MIT vendorizado; Blender4.5.3 solo autoría. Reinstalación fijada por hash en `tools/gdunit/install_gdunit.py`, evidencia/licencias en ASSET_REGISTRY. Comandos vigentes en [TEST_STRATEGY](TEST_STRATEGY.md).

Carpeta original `h02-audit` sin HEAD, índice histórico protegido. Tree H02 `a876fef52112f952de91a015903026e6f79cce9a`, `refs/h02/baseline`, no commit. Publicación H04 commit `48f972c6ebeac2a4c7e6ab526e7dead43ad2baba` en copia pública separada. Sincronización completa entre PC pendiente del baseline documental aprobado: no usar un tree como commit ni hacer git add . en esta carpeta. [Snapshot de migración](evidence/pipeline_v2_1/before.json).


## Interfaces de la corrección D-034

`WeaponSlots.selected_slot` conserva destino tras holster; `equipped_slot=-1` sigue indicando ausencia de arma visible. `PlayerController.pick_up_weapon(id)` aplica duplicados/estado/espacio de pared antes de asignar y sacar. `WeaponPickup` usa capa física 5 PICKUP, solo seleccionable con el rayo F (WORLD | PICKUP), para no bloquear el arma en mano ni el movimiento; las paredes siguen ocluyendo la interacción. La recogida desaparece solo con éxito.

`UltimateController.locked_head`, `manual_look(angular_delta)`, liberación y readquisición en `_aimbot_step`: ninguna energía nueva ni reinicio del temporizador. `_apply` limpia fijación/marcas al terminar; cabeza muerta/oculta no permanece fijada. El selector mantiene el aviso de nombre elegido en vez de sobrescribirlo con «INTERACCIÓN».

`TargetDummy.motion_amplitude_m/motion_period_s` dan movimiento lateral de prueba con WorldClock; no IA. Salud única para cabeza/cuerpo, mismo material de estado. Nuevos tests: 2 slots/recogidas, 3 de liberación/objetivo móvil/reloj y material, 2 de escena principal (F real sobre seis armas y selector/nombres).


## Separación de colisiones D-036 · 2026-12-02

`WeaponWallGuard` mantiene la misma envolvente de animación en un hijo `WeaponWorldBody` (CharacterBody3D, layer 0, mask WORLD); la cápsula de PlayerController mantiene WORLD | ENEMY. Los barridos de giro usan WORLD exclusivamente. `move_and_slide()` del guard conserva la resolución nativa de cápsula y, cuando el arma intercepta el desplazamiento, lo limita/desliza comprobando ambos cuerpos. Separación de contacto de traslación: 0,005 m para evitar penetración por tolerancia del solver al deslizar, sin cambiar el transform del modelo. El helper no participa en rayos de daño/interacción porque no tiene capa.

Cuatro regresiones nuevas prueban las seis armas contra enemigos con cápsula sólida, giro manual/asistido sin bloqueo, paredes con enemigo delante y daño a quemarropa con pistola/katana. Las nueve pruebas anteriores de paredes se conservan. API consultada: [CharacterBody3D](https://docs.godotengine.org/en/stable/classes/class_characterbody3d.html).

## Pose temporal D-037

`WeaponWallGuard` conserva `resting_pose` al equipar; calcula una pose recogida vertical a partir de la envolvente completa y la zona libre del cuerpo. `_turn_axis` aplica el giro solicitado y `_fit_pose` busca pose normal o recogida, usando `_pose_path_clear` para comprobar el volumen barrido entre poses. Una consulta con hull cacheado rechaza destinos ocupados antes de construir barridos. Si no hay ruta libre, conserva la última pose mundial segura del arma sin limitar la cámara. `sync_shape` reevalúa la restauración y alinea la colisión auxiliar; `would_overlap` consulta otra arma sin cambiar el estado actual. No cambia la cápsula, los rayos de daño ni la pose normal. Coste/render/legibilidad en ventana real no se certifican con headless.

Dos expectativas de tests (yaw bloqueado y pitch bloqueado por techo) quedan sustituidas por cámara libre con mallas y poses de animación fuera de geometría. Dos casos nuevos recorren 360° en ambos sentidos con las seis armas, ratón/asistencia, posición del jugador inmóvil, adaptación real y retorno exacto al mount. Esta es una revisión de requisito D-037, no eliminación de cobertura de paredes.

# BALANCE_PROVISIONAL — configuración prevista, no balance final

**v2.1 · 2026-11-22.** Reglas según D-023–D-027; valores iniciales de prueba, todavía no trasladados a Resources. Migración aprobada (D-028), B1 NOT_STARTED.

## Salud y energía

| Clave conceptual futura | Valor | Clasificación |
|---|---:|---|
| health_max | 100 | APPROVED_RULE |
| energy_max | 150 | APPROVED_RULE |
| energy_passive_cap | n/a | SUPERSEDED por D-027 (sin pasiva energética) |
| ultimate_activation_min | 100 | APPROVED_RULE |
| dead_eye_world_scale | 0.50 | APPROVED_RULE inicial, D-009 |
| health_auto_regen_delay_s | 5.0 | PROVISIONAL_VALUE / PENDING_PLAYTEST |
| health_auto_regen_hp_per_s | 5.0 | PROVISIONAL_VALUE / PENDING_PLAYTEST |
| health_manual_heal_hp_per_s | 25.0 | PROVISIONAL_VALUE / PENDING_PLAYTEST |
| health_manual_energy_cost_per_s | 25.0 | PROVISIONAL_VALUE / PENDING_PLAYTEST |
| energy_passive_regen_per_s | 0 | APPROVED_RULE (D-027: energía solo por bajas y ascensor) |
| energy_per_kill | 15.0 | PROVISIONAL_VALUE / PENDING_PLAYTEST |
| manual_heal_pauses_auto_regen | true | PROVISIONAL_VALUE / PENDING_PLAYTEST |
| ultimate_duration_at_100_s | 6.0 | PROVISIONAL_VALUE / PENDING_PLAYTEST |
| ultimate_duration_at_150_s | 10.0 | PROVISIONAL_VALUE / PENDING_PLAYTEST |
| dash_double_tap_window_s | 0.25 (propuesta H05) | PROVISIONAL_VALUE / PENDING_PLAYTEST; `resources/player/movement_default.tres` |
| head_hitzone_multiplier | 2.0 (propuesta H06) | PROVISIONAL_VALUE / PENDING_PLAYTEST; `Hitbox.HEAD_MULTIPLIER_PROVISIONAL`; igual para todas las armas en B2 |
| aimbot_cone_deg / range_m / turn_rad_per_s | 30 / 60 / 10 | PROVISIONAL_VALUE / PENDING_PLAYTEST; `UltimateController` (P-006) |
| overdrive_rate_scale / damage_scale | 1.5 / 1.5 | PROVISIONAL_VALUE / PENDING_PLAYTEST; solo armas de fuego |
| katana_deflect_cone_deg | 120 | PROVISIONAL_VALUE / PENDING_PLAYTEST; `resources/weapons/katana.tres` |
| scope_fov (rifle) / camera_fov | 30 / 75 | PROVISIONAL_VALUE / PENDING_PLAYTEST |

## Armas B2 (H07) · todos PROVISIONAL_VALUE / PENDING_PLAYTEST salvo hechos de D-004/D-005

Datos en `resources/weapons/*.tres`. Tiempos en segundos (ataque / impacto / recuperación / recarga); sacar 0,25 y guardar 0,2 en todas.

| Arma | Tipo | Daño | Cargador | Tiempos | Notas |
|---|---|---:|---:|---|---|
| Katana | Cuerpo a cuerpo | 35 | — | 0,22 / 0,10 / 0,18 / — | Alcance 2,2 m, arco 70°; guardia con clic derecho |
| Pistola silenciada | Fuego | 30 | 12 | 0,10 / 0,03 / 0,13 / 0,9 | Aspecto y tiempos del arma B1 |
| Rifle silenciado | Fuego | 90 | 5 | 0,12 / 0,04 / 0,70 / 1,8 | Alcance 150 m, mira FOV 30 |
| Espada-sierra | Cuerpo a cuerpo | 60 | — | 0,40 / 0,22 / 0,35 / — | Alcance 2,4 m, arco 60° |
| Revólver | Fuego | 75 | 6 | 0,12 / 0,04 / 0,38 / 1,6 | |
| Escopeta doble | Fuego | 12 x 8 perdigones | 2 | 0,14 / 0,04 / 0,55 / 1,2 | Dispersión 6°, alcance 30 m; 2 cañones con clic derecho |
| Uzi (D-051) | Fuego automático (mantener clic) | 16 | 32 | 0,04 / 0,01 / 0,05 / 1,6 | Cadencia ≈667 disp./min, alcance 60 m, sin silenciador, sacar 0,3. Propuesta de Claude, no del creador |

Salud 0–100 y energía 0–150 independientes. Salud automática tras **5 s sin daño** a **5 HP/s**, sin energía; daño reinicia espera, muerto no regenera. E mantenida: **25 HP/s por 25 energía/s**, solo coste de HP recuperado, sin gasto a salud llena, termina al soltar/agotar energía/morir; daño no cancela si sobrevive. Manual activa pausa automática (provisional). **Sin energía pasiva** (D-027): la energía solo sube por bajas confirmadas del jugador, **+15 hasta 150**, y por ascensor; sin curación directa de HP. **Tasas, tiempos y pausa: PROVISIONAL_VALUE / PENDING_PLAYTEST.** F extracción SUPERSEDED. Ascensor: energía 150, HP intacto. Ultimate >=100 energía, consume toda; duración según energía anterior al consumo. [Contrato detallado](HEALTH_ENERGY_CONTRACT.md).

## Enemigos, sigilo y seguridad B3 (H10–H12) · todos PROVISIONAL_VALUE / PENDING_PLAYTEST

Propuesta de Claude para que el greybox sea jugable; no es balance aprobado (P-001/P-003). Se editan en los Resources indicados.

| Parámetro | Squishy | Tirador | Tanque |
|---|---|---|---|
| Salud / armadura | 60 / 0 | 80 / 0 | 150 / 100 |
| Andar / correr (m/s) | 2,2 / 5,2 | 2,0 / 4,2 | 1,6 / 3,4 |
| Visión alcance / cono | 18 m / 100° | 22 m / 90° | 15 m / 110° |
| Detección cerca / lejos (s) | 0,35 / 2,2 | 0,4 / 2,4 | 0,5 / 2,6 |
| Caída de conciencia (/s) · oído | 0,35 · ×1,0 | 0,3 · ×0,9 | 0,3 · ×0,8 |
| Memoria / búsqueda / radio | 4 s / 10 s / 5 m | 4,5 s / 10 s / 6 m | 5 s / 12 s / 4 m |
| Ataque | cuerpo a cuerpo 15, 1,8 m, aviso 0,55 s, cada 1 s | bala 12, 20 m, aviso 0,8 s (puntería fija los últimos 0,3 s), 16 m/s, cada 1,4 s, distancia preferida 9 m | golpe 30, 2,6 m, aviso 1 s, cada 1,8 s |
| Puede dar la alarma · radio de aviso | sí · 12 m | sí · 12 m | no · 12 m |

Común: alerta +50 % de velocidad de detección por nivel (máx. 3), suelo de conciencia 0,5 durante la búsqueda, investigar tras 1,2–1,5 s de sospecha, mirar alrededor 3–3,5 s.

Ruido (`resources/ai/stealth_default.tres`, radio en m): katana 3, pistola silenciada 6, rifle silenciado 9, espada-sierra 12, revólver 35, escopeta doble 40, Uzi 30 (D-051), otra arma 20; pasos andando 1,5 (cada 0,5 s), corriendo 8 (cada 0,35 s); dash 6; aterrizaje 5 si cae a 7 m/s o más; una pared entre medias deja el radio en ×0,5.

Seguridad (`resources/ai/security_default.tres`): cámara 16 m, cono 60°, barrido 90° a 20°/s, rastreo 45°/s (hasta 30° más allá del barrido), inclinación −25°, detección 0,8–2 s, caída 0,5/s, 30 de vida; panel 3 s; aviso local 14 m; corredor solo a paneles a 40 m o menos; cadáveres a 12 m, revisión cada 0,2 s.

## Progreso B4 (H13–H15) · D-042 · todos PROVISIONAL_VALUE / PENDING_PLAYTEST

Aprobados por el creador como datos de partida (D-042), no como balance final. Se editan en los Resources indicados.

**Partida nueva:** 2000 créditos; katana, pistola silenciada y escopeta doble en propiedad; sin firmware ni mejoras; NORMAL; Dead Eye.

**Dificultad** (`resources/difficulty/*.tres`; multiplica copias de los datos B3; NORMAL = B3 exacto):

| Perfil | Salud enemiga | Daño enemigo | Tiempo de detección de enemigos | Tiempo de detección de cámaras |
|---|---|---|---|---|
| FÁCIL | ×0,75 | ×0,6 | ×1,4 | ×1,4 |
| NORMAL | ×1 | ×1 | ×1 | ×1 |
| DIFÍCIL | ×1,25 | ×1,4 | ×0,75 | ×0,75 |

**Firmware** (`resources/progress/firmware_tree.tres`):

| Rama | Nodo | Coste | Requiere | Efecto |
|---|---|---|---|---|
| REFLEX | R1 Pasos de seda | 300 | — | Ruido de pasos y aterrizajes ×0,7 |
| REFLEX | R2 Hoja templada | 500 | R1 | Daño cuerpo a cuerpo ×1,2 |
| REFLEX | R3 Guardia amplia | 700 | R2 | Cono de desvío de la katana 120° → 160° |
| REFLEX | R4 Sombra | 800 | R1 | Tiempo de detección de enemigos ×1,25 |
| ASSAULT | A1 Recarga rápida | 300 | — | Recarga de armas de fuego ×0,8 |
| ASSAULT | A2 Estabilizador | 500 | A1 | Dispersión de armas de fuego ×0,6 |
| ASSAULT | A3 Perforante | 600 | A1 | Daño de armas de fuego a la armadura ×1,5 |
| ASSAULT | A4 Recarga táctica | 900 | A2 | Un arma de fuego guardada se recarga sola tras 2 s |
| SYSTEM | S1 Firma fría | 300 | — | Tiempo de detección de cámaras ×1,3 |
| SYSTEM | S2 Retardo de pánico | 500 | S1 | Armado del panel de alarma ×1,5 (3 s → 4,5 s) |
| SYSTEM | S3 Interferencia | 600 | S1 | Radios de aviso local ×0,7 |
| SYSTEM | S4 Fantasma de red | 1000 | S2 | La primera alarma general de cada intento se anula sola |

**Catálogo** (`resources/progress/shop_catalog.tres`): rifle silenciado 1500, espada-sierra 1200, revólver 1000, Uzi 1100 (D-051, propuesta).

| Arma | Mejoras | Coste | Efecto |
|---|---|---|---|
| Katana | Filo de carbono / Empuñadura rápida | 400 / 300 | Daño ×1,15 / sacar y guardar ×0,75 |
| Pistola silenciada | Cargador ampliado / Muelle de recarga | 350 / 300 | Cargador 12 → 16 / recarga ×0,8 |
| Escopeta doble | Choke ajustado / Carga rápida | 400 / 350 | Dispersión ×0,7 / recarga ×0,8 |
| Rifle silenciado | Cerrojo pulido / Cargador ampliado | 450 / 400 | Recuperación ×0,8 / cargador 5 → 7 |
| Espada-sierra | Cadena dentada / Motor ligero | 450 / 400 | Daño ×1,15 / recuperación ×0,8 |
| Revólver | Cargador rápido / Cañón pesado | 350 / 450 | Recarga ×0,7 / daño ×1,15 |
| Uzi (D-051) | Cargador largo / Muelle de recarga | 350 / 300 | Cargador 32 → 40 / recarga ×0,8 |

Con los 2000 créditos iniciales se puede comprar una sola arma y poco más, o varios nodos de firmware; las armas iniciales siempre permiten jugar. Los ingresos por contrato llegan en H21.

## Guarida y entregas B5 (H16–H18) · todos PROVISIONAL_VALUE / PENDING_PLAYTEST

Propuestos por Claude (P-021), sin aprobar. No cambian precios, perks ni balance B4. Se editan en las propiedades exportadas de `DeliveryBay` (`scripts/world/delivery_bay.gd`) y en `GameState.DOOR_CAPACITY` / `SaveData.ASSEMBLY_STEPS`.

| Valor | Dato |
|---|---|
| Llegada de cada paquete tras comprar o liberar sitio | 4 s (`delivery_delay_s`) |
| Paquetes a la vez en la puerta | 3 (`DOOR_CAPACITY`) |
| Pasos de montaje | arma 4 · mejora 3 · firmware 1 (USB) |
| Duración de un paso de montaje | 1,2 s (`step_s`) |
| Instalación de USB | 2,5 s (`usb_install_s`) |
| Distancia que cancela el paso | 3 m (`cancel_distance_m`) |
| Reinicio del intento tras instalar mejora o firmware | 1,5 s |

## Contrato Yakuza, jefe y economía B6 (H19–H21) · todos PROVISIONAL_VALUE / PENDING_PLAYTEST

Propuestos por Claude. La economía la aceptó el creador como datos de partida (D-055), no como balance final. La dificultad escala el jefe con los mismos factores que a los enemigos (`ProgressEffects.boss`: vida × `enemy_health_scale` 0,75 / 1 / 1,25; daño × `enemy_damage_scale` 0,6 / 1 / 1,4).

| Contrato (`scripts/world/yakuza_contract.gd`) | Dato |
|---|---|
| Planta 1 · oficinas (infiltración) | 36 × 30 m · 4 guardias (2 ligeros, 1 pesado, 1 a distancia) · 2 paneles · 2 cámaras |
| Planta 2 · sala de servidores (combate) | 40 × 32 m · 6 guardias · 1 panel · 1 cámara |
| Planta 3 · antesala + arena del jefe | 2 guardias en la antesala · arena con 4 pilares · el combate empieza al cruzar la puerta (z local < 5) |
| Ascensor | solo sube (D-055); energía a 150; salud sin cambios (D-024); la alarma general persiste entre plantas (D-003) |
| Morir dentro del contrato | reinicio en la planta 1 en 1 s; el contrato sigue activo |
| Vuelta a la guarida tras ganar | 8 s (`RETURN_AFTER_WIN_S`), F/ENTER lo adelanta |

| Jefe «OYABUN KAGE» (`resources/enemies/yakuza_boss.tres`) | Fase 1 | Fase 2 (≤ 50 % de vida) |
|---|---|---|
| Vida (Normal) | 900 | — |
| Ciclo de patrones | abanico, ráfaga | abanico, embestida, ráfaga, abanico |
| Shurikens del abanico / apertura | 3 · 30° | 5 · 50° |
| Ráfaga | 3 shurikens cada 0,25 s | 5 cada 0,18 s |
| Velocidad del shuriken | 18 m/s | 22 m/s |
| Aviso previo (telegraph) / recuperación | 0,8 s / 1,4 s | 0,6 s / 0,9 s |
| Desplazamiento | 4 m/s | 5,5 m/s |
| Daño | shuriken 12 · tajo 25 (alcance 2,6 m, cono 100°, aviso 0,55 s) | igual |
| Embestida | — | aviso 0,6 s, 14 m/s |
| Otros | entrada 1,2 s; transición invulnerable 1,5 s; la mira se congela 0,25 s antes de lanzar | |

| Economía (`resources/progress/contract_yakuza.tres`) | Fácil | Normal | Difícil |
|---|---|---|---|
| Pago base | 800 | 1200 | 1700 |
| Escala de bonus | ×0,75 | ×1 | ×1,4 |
| Fantasma en la planta 1 (400) | 300 | 400 | 560 |
| Sin alarma general (300) · Planta 2 limpia (300) · Jefe sin curarte (300) | 225 c/u | 300 c/u | 420 c/u |
| Máximo posible | 1775 | 2500 | 3520 |

Los cuatro objetivos son compatibles en una misma partida (sigilo en la planta 1, combate en la 2). Solo paga la victoria; morir o abandonar paga 0; repetir el contrato vuelve a pagar.

## Matriz de dificultad y opciones B7 (H22) · sin cambios de cifras

H22 no cambia ningún valor (no hay playtest, P-001). `e2e_matrix_test` comprueba que todo escala en el mismo sentido:

| Dato | Fácil | Normal | Difícil |
|---|---|---|---|
| Vida de enemigos y jefe (`enemy_health_scale`) | ×0,75 | ×1 | ×1,25 |
| Daño de enemigos y jefe (`enemy_damage_scale`) | ×0,6 | ×1 | ×1,4 |
| Vida del jefe | 675 | 900 | 1125 |
| Pago base / máximo | 800 / 1775 | 1200 / 2500 | 1700 / 3520 |

Opciones (`GameSettings`, por defecto): sensibilidad ×1 (×0,25–×3, paso 0,25), volumen 80 % (paso 10 %), FOV 75° (60–100°, paso 5°), ventana 1280×720, efecto PSX activado, ayuda visible, subtítulos de sonido activados.

## Relaciones para los tests futuros

- Manual: `hp_real = min(hp_faltante, tasa_hp*dt, energia_disponible*tasa_hp/tasa_energia)`; coste `hp_real*tasa_energia/tasa_hp`. Tasas inválidas/no finitas se rechazan en configuración. Sin redondeo que regale salud, negativos ni consumo con HP lleno. Aislar fuentes de energía en unitarias; integrar simultaneidad en H08.
- Energía: sin pasiva (D-027); el tiempo nunca la aumenta. Bajas: sumar una vez y clamp150. 95+15=110,145+15=150.
- Ultimate: `duracion(E_pre)=6+(E_pre-100)*4/50` para100–150, fórmula **provisional**; consumir todo después de capturar valor. Solo duración escala.
- Automática: espera desde último daño válido; muerto no regenera; manual activa pausa la tasa, no inventa un nuevo retraso al soltar.
- Una acción por animación; sin doble daño por señales repetidas. Dificultad configurable no cambia créditos persistentes.

## Otros valores heredados de prueba

No son decisiones definitivas. H1 real conserva pistola35, blancos35/70 y recuperación0.23 s; no sustituirlos silenciosamente por esta tabla.

| Identificador histórico | Valor | Estado original, no definitivo |
|---|---:|---|
| walk_speed_mps | 8.5 | H1 propuesta |
| sprint_speed_mps | 12.5 | H1 propuesta |
| dash_speed_mps | 22 | H1 propuesta |
| dash_duration_seconds | 0.16 | H1 propuesta |
| dash_cooldown_seconds | 1 | H1 propuesta |
| katana_damage | 35 | Hipótesis |
| pistol_suppressed_damage | 30 | Hipótesis |
| pistol_magazine | 12 | Hipótesis |
| rifle_suppressed_damage | 90 | Hipótesis |
| rifle_magazine | 5 | Hipótesis |
| chainsword_damage | 60 | Hipótesis |
| revolver_damage | 75 | Hipótesis |
| revolver_magazine | 6 | Hipótesis |
| shotgun_pellet_damage | 12 | Hipótesis |
| shotgun_pellets_per_barrel | 8 | Hipótesis |
| shotgun_magazine_shells | 2 | Aprobado conceptualmente doble cañón; capacidad de 2 hipótesis concreta |
| enemy_squishy_hp | 60 | Hipótesis |
| enemy_ranged_hp | 80 | Hipótesis |
| enemy_tank_hp | 150 | Hipótesis |
| enemy_tank_armor | 100 | Hipótesis |

Dash futuro: ventana, velocidad, duración y cooldown configurables; no asumir aprobados los valores H1. Perks, costes, headshots, IA y boss se concretan en sus hitos; no inventar multiplicadores. Todo cambio registra fecha/motivo/playtest. PASS de fórmula no demuestra diversión.

## Resource H03: legado conservado, no contrato nuevo

[BalanceProfile](../scripts/config/balance_profile.gd) y [provisional.tres](../resources/balance/provisional.tres), esquema1, existen y no están conectados a H1. Conservan `player_max_hp`, tasas antiguas y campos `extraction_*`. Extracción temporal/protección/cap por objetivo **SUPERSEDED** como parámetros de energía; sus fórmulas se retiran de la sección vigente y quedan en el [original histórico](history/pre_pipeline_v2_1/docs/BALANCE_PROVISIONAL.md).

La migración actual no modifica esos archivos ni sus tests. H06 adaptará salud/datos; H08 energía/E; H09 ultimates, con mapeo/migración de claves y actualización explícita de tests obsoletos. No suponer que `health_max` ya existe en el Resource. Tests H03 de schema/clamps siguen evidencia del legado, nunca PASS de las nuevas mecánicas. [Arquitectura](ARCHITECTURE.md) y [pruebas](HEALTH_ENERGY_TEST_CASES.md).


## Revisión B2 — 2026-12-01

PROVISIONAL_VALUE / PENDING_PLAYTEST: `aimbot_release_angle_deg=12` (desplazamiento angular neto solicitado por el ratón desde adquirir la cabeza), `aimbot_reacquire_cone_deg=10` (cono total, ±5°). Tras liberar no se recupera instantáneamente la misma cabeza; se puede volver a ella después de apartarse del cono inicial de 30° o perder visibilidad. El giro automático nunca suma al umbral de liberación. Ratón pequeño conserva asistencia; la duración y coste de la ultimate no se reinician al cambiar de objetivo.

Blancos de prueba: amplitud lateral 2 m y periodos 4/5 s, WorldClock; no balance ni IA de enemigos. Ajustar sensación y legibilidad con el creador antes de cerrar B2.

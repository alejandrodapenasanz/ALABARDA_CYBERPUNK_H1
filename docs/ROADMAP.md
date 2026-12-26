# ROADMAP — H02–H24 y lotes B0–B8

**2026-12-22 · D-105**. Ragdoll del ninja, tres arquetipos y jefe: caída desde la pose actual, límites articulares, reacción al impacto y katana que se suelta. Pausa/Dead Eye, cadáveres, recompensa y victoria conservados. C `6be0920`; estático, importación, 147 regresiones, arranque y dos sondas gráficas PASS. Aprobación visual pendiente. Sin merge ni push; estados de lote intactos y B8 no iniciado. [Entrega](../validation/B07/ragdoll_20261222/TEST_HANDOFF.md).


**2026-12-21 · D-104**. Ninja de pruebas con rig Blender, agarre de katana, guardia, defensa que rebota balas y tres ataques. F reinicia al oponente en la consola NINJA, al fondo izquierdo de la arena. C `1706d5c`; estático, importación, 92 regresiones, arranque y sonda gráfica PASS. Aprobación visual pendiente. Sin merge ni push; B8 no iniciado. [Entrega](../validation/B07/ninja_20261221/TEST_HANDOFF.md).

**2026-12-18 · D-102/D-103**. Revólver a una mano, pulgar derecho articulado por fuera del agarre y dos discos traseros retirados. Izquierda solo en recarga. C `dfb235f` en `B6-B7`. Estático, importación, 45 regresiones, arranque y dos sondas gráficas PASS. Aprobación visual pendiente. Sin merge ni push. [Entrega](../validation/B05/revolver_20261218/TEST_HANDOFF.md). Se conservan los estados de lote; B8 no iniciado.

**2026-12-13 · D-066**. Esc → Mira ofrece siete tipos, incluidas Barras XL y Barras. Revólver ampliado un 24,4 % con el agarre original. C `edd3972` en `B6-B7`. [Revisión local](../validation/B07/hud_20261213/TEST_HANDOFF.md). Se mantienen los estados de B5, B6 y B7. B8 no iniciado.

**2026-12-13 ·** D-065. Customizable Crosshair 1.2.1 en F5. Esc → Mira ofrece vista previa y guardado. C `a08fabe` en `B6-B7`, comprobación gráfica `1bda861`. [Revisión visual local](../validation/B07/crosshair_20261213/TEST_HANDOFF.md). Se mantienen los estados de B5, B6 y B7. B8 no iniciado.

**2026-12-13 ·** D-064. Heavy más alta, con mayor volumen en la corredera. Ajuste de la Heavy y la Beretta con campos de visión estrechos. Hudson intacta. C `fdb763c` en `B6-B7`. [Revisión visual local](../validation/B05/heavy_20261213/TEST_HANDOFF.md). Se mantienen los estados de B5, B6 y B7. B8 no iniciado.

**2026-12-13 ·** D-063. Manos sin guantes por defecto, opción de guantes y casquillo en las tres pistolas. C `fe0fd88` en `B6-B7`. [Revisión visual local](../validation/B05/hands_20261213/TEST_HANDOFF.md). Se mantienen los estados de B5, B6 y B7. B8 no iniciado.

**D-062 · 2026-12-13**. Revisión de presentación de pistolas y recogida junto a superficies. [Entrega](../validation/B05/pistols_20261213/TEST_HANDOFF.md) en `B6-B7`. Sin cambio de lote.

**D-061 · 2026-12-12**. Recogida temporal de las tres pistolas en la arena. C `5f935f9`, CODE_READY. Sin cambios de catálogo ni de lote.

**D-060 · 2026-12-12**. Dos variantes animadas de la pistola en `B6-B7`, C `c7d20ab`. CODE_READY. Se conservan el catálogo y el estado de los lotes.

**D-059 · 2026-12-12**. Tres variantes visuales del fusil existente en `B6-B7`. CODE_READY, sin nuevos artículos del catálogo ni cambios de lote.

**D-058 · 2026-12-12**. Revisión artística de la Beretta en `B6-B7`, C `e1e46ff`. CODE_READY pendiente del creador. Sin cambios de lote.

**2026-12-12 · D-056 y D-057**. Revisión artística local en `B6-B7` con texturas y animación de la Beretta en Blender. C `33d34a9`, [entrega y revisión visual](../validation/B05/texture_review_20261211/TEST_HANDOFF.md). Se mantienen los estados de lote. B8 sigue NOT_STARTED.

**2026-12-10 · D-055:** el creador encarga B6 y B7 en la nueva rama `B6-B7` y resuelve P-011 (1 arma basta), P-013 (ascensores solo suben), la economía H21 y la pausa con Esc. B6 (H19 contrato de tres plantas, H20 jefe de dos fases, H21 economía) INTEGRATION_READY: [entrega](../validation/B06/TEST_HANDOFF.md). B7 (H22 pausa, opciones, remapeo, ayuda, matriz E2E y rendimiento) INTEGRATION_READY: [entrega](../validation/B07/TEST_HANDOFF.md). Sin merge a `main` ni publicación.

**D-049 · 2026-12-07:** pruebas Godot autorizadas y completadas sobre C `f7202fb`: importación, 170+182, arranque, estático y probes gráficos del revólver/seis armas PASS; guardado real intacto. Pistola/manos elevadas 8 cm para mostrar el agarre. [Entrega/capturas](../validation/B05/TEST_HANDOFF.md). B5 conserva INTEGRATION_READY y aprobación visual/manuales pendientes; sin merge/publicación ni inicio B6.

**D-048 · 2026-12-06:** manos A-008 para las seis armas y corrección de desaparición del revólver preparadas para feedback. Sin ejecución de Godot/pruebas por petición expresa. [Entrega](../validation/B05/TEST_HANDOFF.md). B5 sin nueva validación/aprobación, B6 NOT_STARTED, sin merge/publicación.

**Actualización D-047 · 2026-12-06:** revólver EoTech con rig/animaciones y brazos A-008 preparado para feedback; arma mayor y encuadre según referencia del creador. Versión final NOT_RUN por su petición expresa de no abrir Godot ni ejecutar más pruebas. [Entrega](../validation/B05/TEST_HANDOFF.md). Sin aprobación visual, cierre B5 ni inicio B6; no extrapolar los PASS anteriores.

**Actualización D-046 · 2026-12-04:** incorporación local encargada de Retro Pc central, pistola suministrada y diagnósticos neón; C `6770e87`, automáticas Codex 170+182 y gráficos PASS. [Entrega para revisión visual](../validation/B05/TEST_HANDOFF.md). B5 conserva INTEGRATION_READY y manuales pendientes, B4/B5 fuera de main, B6 NOT_STARTED; no se inicia otro lote.


## Continuidad artística · D-045 · 2026-12-04

Identidad vigente: **GoldSrc-to-Early-Source Cyberpunk** (Early-2000s Cyberpunk / Y2K Techno-Grunge), fidelidad ligeramente superior a Condition Zero e inferior a Source. [ART_BIBLE](ART_BIBLE.md) y prompts sincronizados; sin cambios de numeración, lotes, dependencias ni estados.

| Hitos / lote existente | Continuidad artística para trabajo autorizado |
|---|---|
| H03–H04 / B0 | Referencia futura según D-045, infraestructura conservada; APPROVED histórico no se reabre ni valida nuevas imágenes |
| H07–H09 / B2 | Armas/brazo low/mid-poly con detalle FPS, animación y HUD legibles; mantener mecánicas y aprobación histórica |
| H16–H18 / B5 | Taller hacker habitado, cinco CRT D-044, F/panel grande, herramientas/cables; inspección/adaptación de recursos y revisión humana pendientes |
| H19–H21 / B6 | Oficinas/instalaciones Yakuza early-2000s coherentes, sin alterar tres plantas o gameplay; B6 NOT_STARTED |
| H22–H24 / B7–B8 | Coherencia D-045, efectos opcionales, medidas reales, permisos y aprobación visual antes de cierre/publicación |

B5 permanece INTEGRATION_READY; B4/B5 no fusionados en main. No se inicia, reabre o cierra un hito mediante esta migración. Detalle y aceptación pendiente de la entrega en [informe D-045](ART_DIRECTION_MIGRATION_D045.md).


**2026-12-04 · D-044:** antes de continuar lotes, escritorio multimonitor de la guarida revisado por encargo del creador, con panel grande conservado por su elección. C `a84fd34` en `B4-B5`: 170+182, importación/arranque/estático y render real PASS Codex; aprobación visual y manuales B5 pendientes. [Entrega vigente](HANDOFF.md). B5 sigue INTEGRATION_READY; B6 NOT_STARTED. Las cifras/C de la entrega inicial inferior se conservan como antecedente.

**Actualizado 2026-12-03 · B5 (H16–H18) INTEGRATION_READY en la rama `B4-B5`, pendiente de validación Codex y pruebas del creador. B4 (H13–H15) APPROVED por el creador (D-043) en la misma rama; ninguno de los dos está fusionado en main.** **Corrección 2026-12-03 (B5):** B4 está aprobado (D-043) en la rama `B4-B5`, publicada en `origin/B4-B5`; **no está fusionado en `main`** (local y remoto siguen en `ba72fea`). Los textos anteriores que decían «integrado en main» eran incorrectos. **2026-12-02 · agrupación v2.1.** H1–H04 conservan su aprobación; B1 APPROVED e integrado en el flujo normal por D-031. B2 APPROVED por el creador (D-039): C `31d788a`, correcciones D-034/D-036/D-037, automáticas Codex 68+106 PASS. Integración en main y retirada de B2 autorizadas. **B3 (H10–H12) APPROVED** por el creador (D-041): C `3d7885a` (incluye D-040), automáticas Codex 92+136 PASS y M-01…M-05 OK; integrado en main (`ae7dbad`), con reloj del runner corregido en C2 `a57f41d` y retest 92+136 PASS; retirada de B3 autorizada. Prompts B4 y B5 preparados en next_prompt.md (encargo documental del 2026-12-03); ambos NOT_STARTED, B5 después de aprobar e integrar B4. D-035 queda anotada, no implementada. D-038 define la base visual futura de Aimbot (esqueletos visibles/HUD hacker); producción y acabado pendientes.

## Lotes y dependencias

| Lote | Hitos | Objetivo | Depende de | Estado lote |
|---|---|---|---|---|
| B0 | H03, H04 | Infraestructura y arte | H02 | APPROVED histórico H03/H04 |
| B1 | H05, H06 | Jugador, interacción, movimiento, salud y daño | B0 | APPROVED por el creador; integración F5 verificada 37+38, D-031 |
| B2 | H07, H08, H09 | Armas, energía y ultimates | B1 | APPROVED por el creador 2026-12-02, D-039; C `31d788a`, 68+106 y regresiones PASS; integrado en flujo normal |
| B3 | H10, H11, H12 | Enemigos, percepción y sigilo | B2 | APPROVED · D-041, C `3d7885a`, 92+136 PASS Codex, M-01…M-05 OK; [aprobación](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/ba72feac72b5b43945a54c9e1482f0ebcdbed6a9/validation/B03/APPROVAL.md) |
| B4 | H13, H14, H15 | Persistencia, firmware y economía | B3 | APPROVED · D-043 · 2026-12-03, C `6e43603`, 147+153 PASS sobre C limpio (Claude), M-01…M-06 OK; en la rama `B4-B5`, sin fusionar en main |
| B5 | H16, H17, H18 | Guarida y equipamiento | B4 | INTEGRATION_READY · 2026-12-03, rama `B4-B5`, C `2fca678`, 170+181 PASS sobre C limpio (Claude); falta intento Codex y M-01…M-07 del creador ([paquete](../validation/B05/TEST_HANDOFF.md)) |
| B6 | H19, H20, H21 | Contrato, boss y recompensas | B5 | INTEGRATION_READY · rama `B6-B7` (D-055) |
| B7 | H22 | Integración y UX | B6 | INTEGRATION_READY · rama `B6-B7` (D-055) |
| B8 | H23, H24 | Pulido y publicación Windows | B7 | NOT_STARTED |

H02 es auditoría previa fuera de lotes. B0 identifica infraestructura ya aprobada, no una nueva aprobación ni un paquete retroactivo. Dentro de cada lote se conserva orden y checkpoint por hito. [Workflow](DEVELOPMENT_WORKFLOW.md) define puertas, solape autorizado, SHA y roles.

D-029 registra para el futuro la cámara de muerte en tercera persona, elevada y alejada, con cuerpo tumbado. Continuidad en H19/H23; no inicia B6/B8 ni amplía la implementación B1.

## Estado individual y prompts de aceptación

| Hito | Objetivo / prompt | Lote | Estado hito | Dependencia funcional |
|---|---|---|---|---|
| H02 | [Auditoría H1 y saneamiento documental](../prompts/H02_AUDITORIA_H1_Y_SANEAMIENTO_DOCUMENTAL.md) | Fuera de lotes | APPROVED histórico | H1 |
| H03 | [Infraestructura de pruebas y balance](../prompts/H03_INFRAESTRUCTURA_DE_PRUEBAS_Y_BALANCE.md) | B0 | APPROVED histórico | H02 |
| H04 | [Vertical de arte temprano](../prompts/H04_VERTICAL_DE_ARTE_TEMPRANO.md) | B0 | APPROVED histórico | H03 |
| H05 | [Núcleo de jugador, interacción y movimiento](../prompts/H05_NUCLEO_DE_JUGADOR_INTERACCION_Y_MOVIMIENTO.md) | B1 | APPROVED | H04 |
| H06 | [Daño, salud, hitzones y estados de ataque](../prompts/H06_DANO_SALUD_HITZONES_Y_ESTADOS_DE_ATAQUE.md) | B1 | APPROVED | H05 |
| H07 | [Seis armas y loadout libre](../prompts/H07_SEIS_ARMAS_Y_LOADOUT_LIBRE.md) | B2 | APPROVED | H06 |
| H08 | [Energía por bajas y curación manual con E](../prompts/H08_ENERGIA_CURACION_Y_EXTRACCION_CYBORG.md) | B2 | APPROVED | H07 |
| H09 | [Tres ultimates independientes](../prompts/H09_TRES_ULTIMATES_INDEPENDIENTES.md) | B2 | APPROVED | H08 |
| H10 | [Enemigos base: tres arquetipos y patrullas](../prompts/H10_ENEMIGOS_BASE_TRES_ARQUETIPOS_Y_PATRULLAS.md) | B3 | APPROVED | H09 |
| H11 | [Sigilo: memoria, búsqueda y retorno](../prompts/H11_SIGILO_MEMORIA_BUSQUEDA_Y_RETORNO.md) | B3 | APPROVED | H10 |
| H12 | [Cámaras, alarmas y cadáveres](../prompts/H12_CAMARAS_ALARMAS_Y_CADAVERES.md) | B3 | APPROVED | H11 |
| H13 | [Persistencia, inventario, créditos y dificultades](../prompts/H13_PERSISTENCIA_INVENTARIO_CREDITOS_Y_DIFICULTAD.md) | B4 | APPROVED | H12 |
| H14 | [Firmware árbol de perks y respec](../prompts/H14_FIRMWARE_ARBOL_DE_PERKS_Y_RESPEC.md) | B4 | APPROVED | H13 |
| H15 | [Mejoras físicas de armas y catálogo comercial](../prompts/H15_MEJORAS_FISICAS_DE_ARMAS_Y_CATALOGO_COMERCIAL.md) | B4 | APPROVED | H14 |
| H16 | [Guarida y ordenador/terminal](../prompts/H16_GUARIDA_Y_ORDENADOR_TERMINAL.md) | B5 | INTEGRATION_READY | H15 |
| H17 | [Entregas físicas, montaje y USB](../prompts/H17_ENTREGAS_FISICAS_MONTAJE_Y_USB.md) | B5 | INTEGRATION_READY | H16 |
| H18 | [Arsenal, selección de 3 armas y vitrina](../prompts/H18_ARSENAL_SELECCION_DE_3_ARMAS_Y_VITRINA.md) | B5 | INTEGRATION_READY | H17 |
| H19 | [Contrato Yakuza: tres plantas + ascensores](../prompts/H19_CONTRATO_YAKUZA_TRES_PLANTAS_ASCENSORES.md) | B6 | INTEGRATION_READY | H18 |
| H20 | [Jefe Yakuza: dos fases y recompensa](../prompts/H20_JEFE_YAKUZA_DOS_FASES_Y_RECOMPENSA.md) | B6 | INTEGRATION_READY | H19 |
| H21 | [Economía de contratos y objetivos secundarios](../prompts/H21_ECONOMIA_DE_CONTRATOS_Y_OBJETIVOS_SECUNDARIOS.md) | B6 | INTEGRATION_READY | H20 |
| H22 | [Integración, dificultad, UX y accesibilidad básica](../prompts/H22_INTEGRACION_DIFICULTAD_UX_Y_ACCESIBILIDAD_BAS.md) | B7 | INTEGRATION_READY | H21 |
| H23 | [Pulido artístico/audio/animación y rendimiento](../prompts/H23_PULIDO_ARTISTICO_AUDIO_ANIMACION_Y_RENDIMIENT.md) | B8 | NOT_STARTED | H22 |
| H24 | [Release candidate Windows + auditoría final](../prompts/H24_RELEASE_CANDIDATE_WINDOWS_AUDITORIA_FINAL.md) | B8 | NOT_STARTED | H23 |

Cada prompt mantiene su objetivo, pruebas y aceptación. H06 prepara salud/autoHP e interfaz para manual; H08 implementa energía/E; H09 ultimates. H08 usa eventos de baja de fixtures antes de enemigos H10; H19 conecta ascensor real. H13 introduce matriz de dificultad; H05/H10 no dependen de algo inexistente. H14 usa instalación simulada por contrato antes de flujo físico H17, sin activar perks al comprar. Estas dependencias no autorizan adelantar sistemas.

## Puertas y pendientes

NOT_STARTED → IN_PROGRESS → CODE_READY → INTEGRATION_READY → VALIDATED → APPROVED; fallos VALIDATION_FAILED, impedimento BLOCKED. Tests usan PASS/FAIL/NOT_RUN/BLOCKED. Claude puede continuar dentro del lote autorizado tras checkpoint, sin aprobación humana ficticia. Codex verifica último commit, creador aprueba manualmente. Ningún lote siguiente comienza sin encargo; solape excepcional solo según workflow.

P-015 (interacción F) y P-016 (slots libres) resueltas por D-027. P-011 slots y P-006 compatibilidades afectan B2/B5; P-017 remates se revisan sin F extracción. P-002 perks/economía B4; P-003 mapa/IA/boss B3/B6; P-013 retorno B6; P-007 cierre MVP B8. No cambiar secuencia para esconder pendientes.

[Prompts de lotes](../prompts/BATCH_PROMPTS.md), [índice](PROMPTS_INDEX.md), [estado de entrega](HANDOFF.md), [validación histórica](VALIDATION.md).

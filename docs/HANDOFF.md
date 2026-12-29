# HANDOFF — B6 y B7 INTEGRATION_READY en la rama B6-B7 (B5 INTEGRATION_READY en B4-B5)

## D-108 · Botón del contrato en la sala gris · 2026-12-29

Consola `contract_console` de `main.gd` en (-8, 4), con botón rojo: F inicia o continúa el contrato (`start_contract`). 217 unitarias, suite del contrato y estático PASS; integración completa sin confirmar (detenida a petición del creador).

## D-107 · Niveles del contrato · 2026-12-29

Cinco niveles en greybox jugable (`scripts/world/levels/`, kit de nivel en `ContractFloor`, `ContractRun` por nivel) y diseño en [CONTRACT_LEVEL_DESIGN](CONTRACT_LEVEL_DESIGN.md). Morir reinicia el nivel; el progreso por nivel se guarda en `contracts.progress`. Godot 4.7.2: 217 unitarias + 313 integración, importación, arranque y estático PASS.

**Pendiente del creador:** jugar cada nivel, medir la duración (objetivo de 30 min), y aprobar el aspecto y el balance de los arquetipos nuevos (portero, escolta, ciborg, netrunner, Kage, Saitō, Ren e Ishida).

**Siguiente paso posible:** IA de civiles, aspecto propio de los tenientes, música y neón, y el epílogo.

## D-106 · Integración de los assets nuevos · 2026-12-26

Ninjas en el contrato, drug packs, USB, MP5SD, TEC-9, Desert Eagle (N64 por defecto; PS1 en la arena para elegir), MAC-10, modelo SPAS-12 y jeringuilla con E. Commits `cf058be`…`f75b238` más documentación. Godot 4.7.2: 213 unitarias + 305 integración, importación, arranque y estático PASS. Pendiente del creador: elegir Desert Eagle, decidir si la SPAS-12 pasa a corredera, aprobar agarres (sin Blender) y valores provisionales. Keypad no hecho. Detalle en DECISIONS D-106.

## Assets nuevos · 2026-12-26

Por encargo posterior del creador se añaden los 13 archivos nuevos de assets/GUNS y assets/PROPS antes pendientes. Originales intactos, hashes y procedencia en ASSET_REGISTRY; atribuciones en THIRD_PARTY_NOTICES. Solo archivo y envío a B6-B7, sin integración nueva en runtime. Godot y Blender NOT_RUN para esta subida.

## Sincronización B6-B7 · 2026-12-26

Subida solicitada por el creador. Integrados los cambios locales de revólver, ninja, ragdoll y sangre con origin/B6-B7 `e897488`. Conflictos documentales resueltos conservando ambas aportaciones; herramientas del revólver retiradas conforme a D-098. Fuentes y evidencias locales recuperables en `e6a73e6`; juego, modelos y tests conservados. No cambia la aprobación visual ni los estados de lote; main intacta. Comprobación estática PASS (172 scripts, 35 recursos, 0 errores); comprobación del diff PASS. Pruebas Godot no ejecutadas para esta sincronización. Los nuevos packs sin seguimiento de assets/GUNS y assets/PROPS quedan locales, fuera de esta subida de código.

**2026-12-22 · D-105**. Ragdoll del ninja, tres arquetipos y jefe: caída desde la pose actual, límites articulares, reacción al impacto y katana que se suelta. Pausa/Dead Eye, cadáveres, recompensa y victoria conservados. C `6be0920`; estático, importación, 147 regresiones, arranque y dos sondas gráficas PASS. Aprobación visual pendiente. Sin merge ni push; estados de lote intactos y B8 no iniciado. [Entrega](../validation/B07/ragdoll_20261222/TEST_HANDOFF.md).


**2026-12-21 · D-104**. Ninja de pruebas con rig Blender, agarre de katana, guardia, defensa que rebota balas y tres ataques. F reinicia al oponente en la consola NINJA, al fondo izquierdo de la arena. C `1706d5c`; estático, importación, 92 regresiones, arranque y sonda gráfica PASS. Aprobación visual pendiente. Sin merge ni push; B8 no iniciado. [Entrega](../validation/B07/ninja_20261221/TEST_HANDOFF.md).

**2026-12-18 · D-102/D-103**. Revólver a una mano, pulgar derecho articulado por fuera del agarre y dos discos traseros retirados. Izquierda solo en recarga. C `dfb235f` en `B6-B7`. Estático, importación, 45 regresiones, arranque y dos sondas gráficas PASS. Aprobación visual pendiente. Sin merge ni push. [Entrega](../validation/B05/revolver_20261218/TEST_HANDOFF.md). Se conservan los estados de lote; B8 no iniciado.

**2026-12-17 · D-090 y D-089**. Terma piso 1 (`Bathhouse`, `SteamZone`) como planta 1 del contrato (4 plantas, constantes de función en `ContractRun`), barra de salud del jefe (`BossHealthBar`) y Hudson por defecto. Sin commit. [Resultados](../validation/B06/contract_bathhouse_20261217/TEST_RESULTS.md). Estático, importación, 206 unitarias, 247 de integración, arranque y sonda PASS. Aprobación visual pendiente. Siguiente: parte 4 (terma piso 2: seguridad, servidores y hackeo).

**2026-12-17 · D-088**. Mobiliario del pack OFFICE (A-006) en la intro y en las plantas 1 y 3 de la torre, con `OfficeProps` (`scripts/world/office_props.gd`) y `ContractFloor.furniture()`. Sin commit. [Resultados](../validation/B06/contract_office_pack_20261217/TEST_RESULTS.md). Estático, importación, 205 unitarias, 242 de integración, arranque y sondas gráficas PASS. Aprobación visual pendiente. La terma (parte 3) debe amueblarse con el mismo ayudante.

**2026-12-17 · D-087**. Contrato Yakuza v2, parte 1 de 5: [diseño](CONTRACT_YAKUZA_DESIGN.md) APROBADO por el creador con las respuestas de §10. Parte 2 (intro) hecha: `ContractBriefing` y `BriefingDialog`, sin commit. [Resultados](../validation/B06/contract_v2_intro_20261217/TEST_RESULTS.md). Estático, importación, 205 unitarias, 241 de integración, arranque y sonda gráfica PASS. Aprobación visual pendiente. Siguiente: parte 3 (terma, piso 1).

**2026-12-17 · D-086**. Cera derretida bajo la vela pequeña (`HideoutWorkstation._wax_puddle()`). En `B6-B7`. [Resultados](../validation/B07/candle_20261217/TEST_RESULTS.md). Estático, importación, 205 unitarias, 238 de integración, arranque y sonda gráfica PASS. Aprobación visual pendiente.

**2026-12-17 · D-085**. Segunda vela, más pequeña, junto a la de D-084 (`HideoutWorkstation._place_candle()`). En `B6-B7`. [Resultados](../validation/B07/candle_20261217/TEST_RESULTS.md). Estático, importación, 205 unitarias, 238 de integración, arranque y sonda gráfica PASS. Aprobación visual pendiente.

**2026-12-17 · D-084**. Vela en la esquina delantera derecha de la mesa de la guarida (`HideoutWorkstation._candle()`, `resources/local_experiments/candle/`), con su animación de llama y una luz cálida. En `B6-B7`. [Resultados](../validation/B07/candle_20261217/TEST_RESULTS.md). Estático, importación, 205 unitarias, 238 de integración, arranque y sonda gráfica PASS. Aprobación visual pendiente.

**2026-12-16 · D-083**. HUD de la Aimbot (`scripts/ui/aimbot_hud.gd`): anillo del cono, temporizador y fijación; sustituye a los rombos de texto. Sin commit en `B6-B7`. [Resultados](../validation/B07/aimbot_hud_20261216/TEST_RESULTS.md). Estático, importación, 205 unitarias, 237 de integración, arranque y sonda gráfica PASS. Aprobación visual pendiente.

**2026-12-16 · D-082**. Puntero láser en la Hudson H9: módulo bajo el cañón, haz y punto en el rayo de la cámara. `scripts/combat/laser_sight.gd`, sin commit en `B6-B7`. [Resultados](../validation/B05/laser_20261216/TEST_RESULTS.md). Estático, importación, 205 unitarias, 236 de integración, arranque y sonda gráfica PASS. Aprobación visual pendiente.

**2026-12-13 · D-066**. Esc → Mira ofrece siete tipos, incluidas Barras XL y Barras. Revólver ampliado un 24,4 % con el agarre original. C `edd3972` en `B6-B7`. [Entrega](../validation/B07/hud_20261213/TEST_HANDOFF.md). Análisis, importación, 194 unitarias, 232 de integración, arranque y tres pruebas gráficas PASS. Aprobación visual pendiente.

**2026-12-13 ·** D-065. Customizable Crosshair 1.2.1 en F5. Esc → Mira ofrece vista previa y guardado. C `a08fabe` en `B6-B7`, comprobación gráfica `1bda861`. [Entrega](../validation/B07/crosshair_20261213/TEST_HANDOFF.md). Análisis, importación, 194 unitarias, 230 de integración, arranque y tres resoluciones PASS. Aprobación visual pendiente.

**2026-12-13 ·** D-064. Heavy más alta, con mayor volumen en la corredera. Ajuste de la Heavy y la Beretta con campos de visión estrechos. Hudson intacta. C `fdb763c` en `B6-B7`. [Entrega](../validation/B05/heavy_20261213/TEST_HANDOFF.md). Análisis, importación, 193 unitarias, 228 de integración, arranque y cinco campos de visión en Godot PASS. Aprobación visual pendiente.

**2026-12-13 ·** D-063. Manos sin guantes por defecto, opción de guantes y casquillo en las tres pistolas. C `fe0fd88` en `B6-B7`. [Entrega](../validation/B05/hands_20261213/TEST_HANDOFF.md). Análisis, importación, 193 unitarias, 227 de integración, arranque y revisión técnica en Godot PASS. Aprobación visual pendiente.

**D-062 · 2026-12-13**. [Comparativa y entrega](../validation/B05/pistols_20261213/TEST_HANDOFF.md) de las tres pistolas en Godot. Heavy ampliada en primera persona, Beretta más cerca y encuadre de Hudson intacto. A-008 con muñeca y dedos ajustados por modelo. C `cafa4ad` en `B6-B7`. Aprobación artística del creador pendiente.

**D-061 · 2026-12-12**. [Prueba directa de las tres pistolas](../art_sources/pistols/README.md) con F en la arena. C `5f935f9` en `B6-B7`. Claves temporales para los dos modelos adicionales. CODE_READY pendiente del creador.

**D-060 · 2026-12-12**. [Heavy Pistol y Hudson H9](../art_sources/pistols/README.md), C `c7d20ab` en `B6-B7`. Selección mediante **Pistol Model** en [pistol_suppressed.tres](../resources/weapons/pistol_suppressed.tres). La Beretta sigue como opción inicial. [Comparativa en Blender](../validation/B05/pistols_20261212/comparativa.png). CODE_READY, pruebas y revisión pendientes del creador.

**D-059 · 2026-12-12**. [Fusiles en Blender](../art_sources/rifles/README.md) con cinco clips y manos propias para AS_VAL, VIHR_SR3 y VS_VIN. Cambiar **Rifle Model** en [rifle_suppressed.tres](../resources/weapons/rifle_suppressed.tres) y guardar antes de F5. [Entrega](../validation/B05/TEST_HANDOFF.md) sobre C `8297e44`. CODE_READY pendiente de las pruebas del creador.

**D-058 · 2026-12-12**. [Revisión del silenciador y agarre](../validation/B05/TEST_HANDOFF.md), C `e1e46ff`. El creador se encarga de probar el acabado y la pose en Godot. Las capturas, el vídeo y las pruebas D-057 corresponden a la versión anterior.

## Beretta · D-056 y D-057 · 2026-12-12

En `B6-B7`, C `33d34a9` integra el atlas reconstruido, la corredera con recorrido ampliado y el retroceso visual animado en Blender. Corregido el salto de un fotograma al entrar en recuperación. Godot 4.7.2, 193 + 224 PASS, arranque y captura PSX correctos. [Vídeo](../validation/B05/texture_review_20261211/Beretta_M9.mp4), [comparador](../validation/B05/texture_review_20261211/comparar.html), [fuente y proceso](../art_sources/beretta_m9/README.md) y [entrega](../validation/B05/texture_review_20261211/TEST_HANDOFF.md). Pendiente la valoración visual del creador. Sin inicio de B8, merge ni push.

## Entrega B7 · D-055 · 2026-12-10

H22: Esc pausa el mundo con MENÚ / OPCIONES / CONTROLES (abandonar contrato sin pago, salir), opciones persistentes en `settings.cfg` junto a la partida, remapeo de teclado, ayuda F1 con bienvenida, rótulo del timbre, matriz E2E en las tres dificultades e informe de rendimiento. C `0824f21`: estático, importación, 193 + 223, arranque y manifest PASS en worktree limpio. [Entrega](../validation/B07/TEST_HANDOFF.md), [pruebas del creador](../validation/B07/CREATOR_CHECKLIST.md). Sin merge ni push.

## Entrega B6 · D-055 · 2026-12-10

Rama `B6-B7` desde `main` `1bbb68d`. Contrato Yakuza de tres plantas con ascensores que solo suben (H19), jefe «OYABUN KAGE» de dos fases con shurikens y recompensa única (H20), y pago base + bonus de objetivos secundarios con panel de resultado (H21). C `a3407e2`: estático, importación, 186 + 214, arranque y manifest PASS en worktree limpio. [Entrega](../validation/B06/TEST_HANDOFF.md), [pruebas del creador](../validation/B06/CREATOR_CHECKLIST.md). Sin merge ni push.

## Entrega D-053 · aspecto PSX y pistola a una mano · 2026-12-09

Efecto PSX en todo el juego (F10 activa/desactiva), Beretta más grande y a una mano. Godot 4.7.2: importación, 170 + 182, arranque, estático y probe PASS. [Capturas](../validation/B05/evidence/psx_onehand_20261209/). Pendiente: el creador vuelve a descargar «PSX - Godot Shader» (faltan sus shaders en `assets/SHADER`) y revisa en F5 el aspecto y la pistola. Sin merge ni B6.


## Entrega D-052 · Beretta M9 · 2026-12-09

Pistola silenciada = Beretta M9 del PSX Pistol Pack con corredera animada (ciclo en cada disparo, bloqueo con el último cartucho y liberación en la recarga en vacío); carpetas `assets/GUNS` y `assets/PROPS`. Godot 4.7.2: importación, 170 unitarias + 182 integración, arranque y `tools/art/rig_weapons_probe.gd` PASS. [Capturas](../validation/B05/evidence/beretta_20261209/), [decisión](DECISIONS.md), [registro](ASSET_REGISTRY.md). Siguiente paso: el creador revisa en F5 (tecla 2) el encuadre y el agarre, dispara 12 veces y deja que recargue. Licencia del pack UNVERIFIED. B5 INTEGRATION_READY, sin merge ni B6.


## Subida completa solicitada · 2026-12-08

El creador reitera el encargo de subir todo a GitHub en `B4-B5`, incluidos todos los assets presentes. Se añaden los packs de NPC, SHADER, CANDLE, televisores y cuatro packs de armas descritos en [ASSET_REGISTRY](ASSET_REGISTRY.md), junto con los 12 cambios existentes de importación de texturas A3000/Uzi. Los originales se archivan íntegros, sin nueva integración en el juego. Pruebas NOT_RUN para esta subida; no cambia la validación ni la aprobación de B5. El commit de esta nota identifica la entrega; se mantiene `main` sin cambios.

## Envío de rama con assets · D-050 · 2026-12-07

El creador autoriza commit/push de todos los cambios y assets presentes a `origin/B4-B5`. Se levantan las exclusiones Git de originales Retro Pc, pistola y revólver, y de `resources/local_experiments/`; también se archivan Tactical A3000, attrezzo y guns sin integración nueva. Se incluye el ajuste existente `project.godot: import/blender/enabled=false`. No se repiten pruebas para esta subida; D-049 conserva su evidencia exacta. Las indicaciones inferiores de assets solo locales o sin publicación son antecedentes sustituidos por D-050. No merge a main, aprobación artística/cierre B5 ni inicio B6.

## Entrega vigente D-049 · probada en Godot · 2026-12-07

C `f7202fb15535d14e11e230677af556a5773cdb75`, B4-B5. El creador autorizó Godot; se sustituye la restricción de pruebas anterior. Recogida con F de las seis armas, revólver visible mirando al suelo y tras levantar la vista, manos visibles en las seis y guardar/sacar **PASS en ventana real**. Los 19 clips del revólver, disparos, munición, recarga interrumpida y Overdrive pasan el probe específico. Pistola/manos elevadas juntas 8 cm para mostrar mejor el agarre; no se modifican originales o balance.

Importación, **170 unitarias + 182 integración**, arranque 600 frames, estático y ambos probes gráficos PASS sobre C en worktree limpio antes/después. Guardado real idéntico por hash. [Resultados](../validation/B05/TEST_RESULTS.md), [capturas y reproducción](../validation/B05/TEST_HANDOFF.md). Derivados locales presentes con hashes registrados; clon sin ellos usa fallbacks y no reproduce la revisión EoTech.

Siguiente paso: feedback visual del creador sobre encuadre/agarres/animaciones. Los otros cinco modelos conservan movimientos de Model y agarres posados; no se certifican nuevas recargas articuladas ni acabado cyborg. B5 INTEGRATION_READY, M-01…M-07 y aprobación artística pendientes; B6 NOT_STARTED. Sin merge/publicación. `project.godot` mantiene el cambio ajeno `import/blender/enabled=false`, fuera del checkpoint. Las entradas inferiores describen estados anteriores.

## Entrega vigente D-048 · todas las armas con manos · 2026-12-06

C actual `ce40cccc6ef2e13e9203bcb3276f3eb561d45c9d`, rama `B4-B5`; versión preparada para feedback, sin pruebas.

Feedback: revólver y manos desaparecen al recogerlo; se requieren manos con todas las armas. Añadidos brazos/guantes A-008 a pistola, rifle, escopeta, katana, espada-sierra y fallback del revólver, con agarres específicos y rig de 52 huesos. EoTech conserva su propio rig/animaciones. Los brazos acompañan los movimientos actuales de cada arma. Pickups y vitrinas sin brazos.

Corregida la envolvente del revólver: solo arma animada, evitando que los brazos bloqueen el despliegue y dejen el conjunto recogido; margen de render para mallas skinned. Conversión terminada, sin abrir Godot ni ejecutar pruebas. No se certifica que el fallo visual esté resuelto hasta nuevo feedback. [Entrega actual y evidencia](../validation/B05/TEST_HANDOFF.md), [licencias](ASSET_REGISTRY.md). Las secciones inferiores son antecedentes. B5 sin nueva aprobación, B6 NOT_STARTED, sin merge/publicación; `project.godot` conservado fuera del checkpoint.

## Corrección de feedback D-047 · manos ausentes · 2026-12-06

C actual `959800a2e2225bbe545e2b64d61bf5e25424de1d`; conversión exit 0, GLB con `PSXArmsGloves` y `RevolverEotech` vinculados al mismo skin. Sin pruebas de motor.

El creador informa que no se ven las manos sosteniendo el arma. La inspección del GLB anterior confirma que solo se exportaba la malla del arma. Causa: la selección de la primera malla importada podía elegir el auxiliar de visualización de huesos de Blender y eliminar `ArmsMesh`; ese auxiliar se excluye del exportador glTF. El conversor ahora desactiva esos auxiliares y selecciona expresamente la malla con modificador Armature vinculado al rig de brazos. Se regenera el derivado con brazos/guantes A-008, manteniendo escala del arma y 19 clips. [Registro actualizado](ASSET_REGISTRY.md). Sin abrir Godot ni ejecutar pruebas; resultado visual pendiente de nuevo feedback. Los checkpoints inferiores describen la revisión anterior.

Checkpoint local D-047: C `1749335134f335b522c8cb12e0fff90afddfba75`, rama `B4-B5`; versión final sin pruebas por instrucción del creador.

## Entrega vigente · D-047 · 2026-12-06 · preparada para feedback

Revólver EoTech local con esqueleto de 44 huesos y 19 clips; brazos/guantes del pack A-008 adaptados al rig. Arma un 35 % mayor respecto a las manos, encuadre más cercano inspirado en las referencias del creador. Derivados preparados en este PC y excluidos de Git; [hashes y permisos](ASSET_REGISTRY.md), [reproducción y límites](../validation/B05/TEST_HANDOFF.md).

El creador pide expresamente no abrir Godot ni ejecutar más pruebas antes de su feedback. **Importación, pruebas y render de la versión final: NOT_RUN**. Los PASS anteriores describen revisiones anteriores. Siguiente paso: feedback visual del creador abriendo el proyecto, dejando importar el GLB actualizado y equipando el revólver en F5; no modificar su guardado. Preparación local terminada, aprobación técnica/visual pendiente. B5 conserva su estado histórico INTEGRATION_READY, sin nueva validación de esta revisión; B6 NOT_STARTED, sin merge/publicación.

Se conserva el cambio observado en `project.godot` (`import/blender/enabled=false`), fuera del checkpoint de este encargo.

## Entrega anterior · D-046 · 2026-12-04 · Codex

Retro Pc colocado como ordenador central (incluidos teclado y ratón), pistola suministrada colocada en primera persona y cinco diagnósticos animados con cian, magenta, violeta, ámbar y turquesa. C `6770e87638466563044a4a1040383a45096c3845` en B4-B5. La tienda mantiene F y el panel grande. El pack de pistola no incluía la textura del silenciador: metal oscuro propio; se conserva la animación actual del juego.

Abrir este proyecto y pulsar F5 → puerta GUARIDA de la pared izquierda → observar el escritorio 8 s → F central / ESC. La pistola ocupa el slot 2 de una partida nueva; un guardado con loadout personalizado puede tener otro slot. [Captura del escritorio](../validation/B05/evidence/local_assets_20261204/graphics/front.png), [pistola FPS](../validation/B05/evidence/local_assets_20261204/graphics/pistol_fps.png), [reproducción y límites](../validation/B05/TEST_HANDOFF.md).

Pruebas sobre C limpio con los dos GLB locales identificados por hash: **170 unitarias + 182 integración PASS**, importación, arranque 600 frames, estático y probe gráfico en ventana real PASS. [Resultados y auditoría](../validation/B05/TEST_RESULTS.md). Originales del creador intactos; declaración de licencia y adaptación en [ASSET_REGISTRY](ASSET_REGISTRY.md). Los derivados ya están preparados en este PC, excluidos de Git; un clon sin ellos usa los modelos anteriores. No se certifica exportación/rendimiento.

Implementación terminada para revisión visual del creador; no se concede aprobación visual ni cierre B5. B5 sigue INTEGRATION_READY; M-01…M-07 pendientes, B4/B5 sin merge en main, B6 NOT_STARTED. Los apartados D-045/D-044 siguientes son antecedentes con su propio alcance y SHA.


## Entrega documental D-045 · 2026-12-04

Migración a **GoldSrc-to-Early-Source Cyberpunk**, familia Early-2000s Cyberpunk / Y2K Techno-Grunge: fidelidad ligeramente superior a Condition Zero e inferior a Source. Dirección aprobada por encargo; **aceptación de esta entrega PENDING_APPROVAL del creador**. [Informe A–J, archivos y comprobaciones](ART_DIRECTION_MIGRATION_D045.md), [biblia vigente](ART_BIBLE.md), [registro provisional](ASSET_REGISTRY.md). D-018/D-019 ya existían, por eso se usa D-045; D-017 queda sustituida solo en identidad/fidelidad.

Solo documentación y metadatos de integridad; no ejecución Godot/Blender, cambios de código/escenas/materiales/shaders/assets ni nuevas pruebas gráficas. C runtime sigue `a84fd346298b93e162d14fdfb8a17a6a73f82ec0`; sus 170+182 PASS y capturas previas conservan su alcance y no validan D-045. Base documental de entrada `4f4bdf5846e613d55745f223e15180cb7408eb8d`. Rama B4-B5, sin merge ni publicación de esta migración.

B5 conserva INTEGRATION_READY y pruebas manuales/visual del creador pendientes; B4 aprobado, ambos fuera de main; B6 NOT_STARTED. Mantener cinco CRT, central F/panel grande elegido y diagnósticos secundarios originales. No ejecutar el prompt B5 de nuevo ni iniciar B6 por esta edición. Futuro encargo visual debe partir de D-045, inspeccionar recursos, confirmar permisos y preparar revisión real en Godot.

Verificación documental PASS: preservación independiente de 3.178 archivos protegidos y 46 archivos Retro Pc, reglas/roles/estados, 23 hitos/nueve lotes y enlaces/anclas; pipeline schema/manifiesto/integridad/estático/whitespace PASS, comandos exit 0. [Evidencia](evidence/art_direction_d045_20261204/checks/summary.json). No aprobación visual ni nuevas pruebas de motor. El metadato portable antiguo que decía B4 integrado en main se corrige a B4-B5 sin merge conforme a D-043/AGENTS; no cambia estado APPROVED.

Inventario estático: CRT/HomeVideo candidatos KEEP; industria/oficina/brazos ADAPT; preview/escenas antiguas/Malorian REFERENCE_ONLY; Electronics/AmmoBoxes ausentes UNVERIFIED. `assets/Retro Pc/` aportado durante la revisión queda sin tocar ni incorporar: declaración de uso libre del creador registrada, URL/autor/licencia exacta pendientes. Todas las clasificaciones son provisionales; no equivalen a aprobación final.


## Vigente · escritorio multimonitor D-044 · 2026-12-04 · Codex

El creador pidió empezar el arte de la guarida antes de continuar lotes. Se implementó un escritorio con cinco CRT: central interactivo con F, cuatro secundarios con diagnósticos originales en bucle (cráneo, mano, radar de prueba y comunicaciones), mesa desgastada, teclado, soportes y cables. **Elección expresa del creador: conservar el panel grande actual al usar el central.** Reutilizados A-001/A-003/A-006; autoría A-015, referencias del chat sin copiar archivos.

Código **C `a84fd346298b93e162d14fdfb8a17a6a73f82ec0`**, sobre P recibido `3c7b301`, en `B4-B5`; no merge ni publicación. Worktree limpio antes/después: importación, **170 unitarias + 182 integración**, F5 600 frames, estático y probe gráfico real PASS. [Paquete vigente](../validation/B05/TEST_HANDOFF.md), [resultados](../validation/B05/TEST_RESULTS.md), [captura frontal](../validation/B05/evidence/workstation_20261204/graphics/front.png), [oblicua](../validation/B05/evidence/workstation_20261204/graphics/oblique.png). Una prueba nueva comprueba que solo el central interactúa y que cerrar restaura el jugador. B5 conserva INTEGRATION_READY; **aprobación del aspecto y M-01…M-07 pendientes**.

Continuar: abrir este proyecto con F5, entrar por la puerta GUARIDA de la pared izquierda de la arena, revisar el escritorio durante al menos 8 s, F central / ESC. Ajustar según el creador antes de seleccionar otros assets de guarida o modelos de armas. No se inicia B6. El panel grande B5 sigue mostrando texto/HUD heredados que requieren pulido de legibilidad; no se ha rediseñado su UI. No se certifica rendimiento ni exportación Windows.

## Estado anterior · entrega inicial de B5

**2026-12-03 · Claude · B5 (H16/H17/H18).** Por encargo del creador («Antes de poner la rama B4-B5 en main quiero que hagas esto: [prompt B5]») se implementó B5 en la rama `B4-B5`, sobre B4 aprobado (`7ca6a09`, D-043). **Nada está fusionado en main** (local y `origin/main` siguen en `ba72fea`). La rama remota `origin/B4-B5` no tiene aún los commits B5: publicar requiere confirmación del creador. El creador dijo que la rama tendrá «avances de B5 y de B6», pero B6 no se ha empezado: necesita su propio encargo y prompt.

- **Corrección:** los textos de D-043 que decían que B4 estaba «integrado en main» o «fusionado en main local» eran incorrectos. B4 está aprobado en la rama `B4-B5`.
- **H16:** guarida al oeste de la arena (puerta en la pared oeste, cartel GUARIDA) con ORDENADOR, ARSENAL, VITRINA y MESA. La terminal y la estación USB de la arena (B4) se retiran: la limitación de D-043 (al alcance de la torreta) queda resuelta. El PC usa teclado y ratón.
- **H17:** cada compra genera un paquete persistente (esquema de guardado 2). Llega a la puerta con timbre; se lleva con F a la mesa; el montaje es por pasos (arma 4, mejora 3, USB 1) y se cancela al alejarse. Las mejoras y el firmware se aplican reiniciando el intento. La cola se reconcilia al abrir la partida.
- **H18:** el arsenal asigna cualquier arma montada a cualquier slot (o lo deja vacío; sin duplicados), guarda la ultimate y muestra el firmware instalado. La vitrina lee los trofeos desde datos; los trofeos llegan con B6.
- **Pruebas:** checkpoints H16 `bb0c40e` (147+165), H17 `2145813` (160+172) y H18 `a720b38` (170+181), todos PASS. Candidato **C `2fca6785d70a008ecc2e34c4a2b193a48de04eeb`**: intento 01 sobre un worktree limpio de C con importación, 170 unitarias, 181 de integración, F5, pipeline y `validate_manifest --ready` PASS. Detalle en [validation/B05](../validation/B05/TEST_RESULTS.md); los pasos del creador, en [CREATOR_CHECKLIST](../validation/B05/CREATOR_CHECKLIST.md).
- **Propuestas pendientes de aprobación:** P-018 (recuperación de entregas), P-019 (llevar y soltar con F), P-020 (el mundo no se pausa con el PC abierto) y P-021 (tiempos). P-011 sigue abierta: salir al contrato con menos de tres armas.
- **Siguiente paso:** Codex repite las automáticas sobre C exacto (intento 02) y el creador hace M-01…M-07. Si lo aprueba, el creador decide la fusión de `B4-B5` en main y la publicación.

## Estado anterior · B4 aprobado (D-043)

**2026-12-03 · Claude · D-043.** El creador comunica «B4 funciona todo» y aprueba B4/H13–H15. No hubo intento 02 de Codex: la validación automática registrada es el intento 01 sobre C `6e436031876145a82ab5b36b11cdba4d4d694338` limpio (147 unitarias, 153 de integración, importación, F5, pipeline y manifest PASS). [Paquete en Git](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/c864395d05e1d20d49a6914910ee437e1ab2c4d2/validation/B04/TEST_HANDOFF.md).

- **Integración:** el código B4 vive en las rutas compartidas del juego (`scripts/progress/`, `scripts/ui/`, `resources/progress/`, `resources/difficulty/`, cambios en `main.gd`, jugador, armas, IA y sector), con tests en `tests/unit`, `tests/integration` y `tests/support`. No hay escenas, runtimes ni carpetas por lote. La rama `B4-B5` se fusionó en `main` local (fast-forward); el runner completo pasa en el resultado.
- **Limpieza:** se retiraron del árbol `validation/B03` y `validation/B04` (quedan `validation/_schemas` y `_templates`, que usan las herramientas). Siguen en Git: B03 en `ba72fea` y B04 en `c864395`.
- **Siguiente:** [next_prompt.md](../next_prompt.md) contiene solo el prompt B5 (H16–H18), que requiere su propio encargo.
- **Limitación aceptada:** la terminal y la estación USB provisionales de la arena están al alcance de la torreta de pruebas; la guarida H16 las sustituye.

## Estado anterior · B4 INTEGRATION_READY en la rama B4-B5


**2026-12-03 · Claude · B4 (H13/H14/H15).** Por encargo del creador se creó la rama `B4-B5` desde main `ba72feac72b5b43945a54c9e1482f0ebcdbed6a9` (contiene B3 aprobado, D-041) y se implementó B4. El creador aprobó al empezar la lista de firmware, la economía, la política de guardado y mantener libres las armas del suelo (D-042). **B5 queda BLOCKED sin implementar:** su prompt exige B4 VALIDATED + APPROVED e integrado en main. No se ha fusionado nada en main ni publicado la rama.

- **H13:** guardado versionado y atómico en `user://saves/progress.json` con recuperación sin borrar (`*.corrupt-N`), migración y bloqueo de versiones futuras; créditos e inventario con transacciones idempotentes; FÁCIL/NORMAL/DIFÍCIL por Resource (consola de dificultad en la arena); progreso permanente separado del intento (morir conserva compras).
- **H14:** 12 perks en tres ramas con dependencias; comprar no activa; la estación USB provisional instala y el efecto se aplica desde el siguiente intento; respec completo con reembolso exacto; sin buffs huérfanos.
- **H15:** catálogo de 3 armas no iniciales y 12 mejoras físicas; las compras quedan pendientes de entrega para H17, sin doble cobro ni duplicados; las iniciales siempre permiten jugar.
- **Pruebas:** candidato **C `6e436031876145a82ab5b36b11cdba4d4d694338`**. Intento 01 sobre un worktree limpio de C en este PC: 147 unitarias, 153 de integración, importación, F5 headless, pipeline y manifest PASS. [Paquete](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/c864395d05e1d20d49a6914910ee437e1ab2c4d2/validation/B04/TEST_HANDOFF.md), [resultados](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/c864395d05e1d20d49a6914910ee437e1ab2c4d2/validation/B04/TEST_RESULTS.md), [pruebas del creador](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/c864395d05e1d20d49a6914910ee437e1ab2c4d2/validation/B04/CREATOR_CHECKLIST.md). [Arquitectura](ARCHITECTURE.md#b4-h13h14h15--approved--2026-12-03), [balance](BALANCE_PROVISIONAL.md), [controles](CONTROLS.md), [validación](VALIDATION.md).
- **Siguiente paso:** Codex repite las automáticas sobre C exacto (intento 02) y el creador hace M-01…M-06. Después, si se aprueba, el creador integra B4 en main y encarga B5 desde ese main con su propio prompt.

## Estado anterior · B3 publicado; prompts B4 y B5 preparados

**2026-12-02 · Codex · D-041.** El creador comunica M-01…M-05 OK y aprueba B3/H10–H12. B3 está integrado y verificado en `main`; retirada de B3 y prompt B4 autorizados por el mismo encargo. [Aprobación y alcance](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/ba72feac72b5b43945a54c9e1482f0ebcdbed6a9/validation/B03/APPROVAL.md).

Candidato **C `3d7885ab1323c0f7711bc75dd320828260747da9`**, paquete recibido **P `1fb74c17d4b393300403988054bec6ec24327707`**. Validación independiente Codex (intento 02), worktree limpio antes/después: importación, **92 unitarias + 136 integración**, F5 headless 600 frames, estático, pipeline y manifest PASS, sin correcciones de código. Godot 4.7.2.stable.official.ed1daf0bf, GdUnit4 6.2.3, Python 3.13.15. [Resultados](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/ba72feac72b5b43945a54c9e1482f0ebcdbed6a9/validation/B03/TEST_RESULTS.md), [auditoría](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/ba72feac72b5b43945a54c9e1482f0ebcdbed6a9/validation/B03/evidence/attempt_02/codex_audit.json). La primera verificación del merge detectó BUG-B3-01 (reloj variable del runner). Se corrigió exclusivamente el ejecutor en **C2 `a57f41d394afdb37c8279821a14e799ed0c12e75`**, con 92+136, importación y smoke PASS; gameplay y aserciones intactos. [Fallo y corrección](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/ba72feac72b5b43945a54c9e1482f0ebcdbed6a9/validation/B03/bugs/BUG-B3-01.md). Verificación final en **main `ae7dbad27c5b83985db9a05c8d69c74d90463aff`**, limpio antes/después: **92+136, importación y smoke PASS**, runtime y runner idénticos a C2. [Evidencia final](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/ba72feac72b5b43945a54c9e1482f0ebcdbed6a9/validation/B03/evidence/closure_20261202/main_attempt_02/summary.json), [auditoría](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/ba72feac72b5b43945a54c9e1482f0ebcdbed6a9/validation/B03/evidence/closure_20261202/main_audit.json). Cierre publicado en main `7691e267081dda221485cf2be9ede7199e7702bc`; rama B3 retirada local y remota. Continuar desde main.

F5 conserva el jugador y combate compartidos. La puerta del muro norte, a la derecha, lleva al sector greybox: tres rutas, cuatro enemigos de tres arquetipos, tres cámaras y dos paneles; F neutraliza paneles. Sigilo local reversible y alarma general irreversible durante el intento; reintento limpio. [Arquitectura](ARCHITECTURE.md#b3-h10h11h12--approved--2026-12-02).

**Continuación actualizada 2026-12-03 por petición del creador:** [next_prompt.md](../next_prompt.md) contiene dos prompts para Claude: **B4/H13–H15** (persistencia, firmware y catálogo/mejoras) y **B5/H16–H18** (guarida, entregas físicas, montaje/USB, arsenal y vitrina). **B4 y B5 NOT_STARTED**, sin ramas ni implementación. Encargar B4 desde main actualizado; B5 requiere su propio encargo después de aprobar, integrar y verificar B4, y parte de ese nuevo main. Registrar los SHA reales; preparar estos prompts no autoriza ejecutarlos ni solaparlos. P-002 exige aprobar lista/efectos de perks, P-005 conserva decisiones de recuperación de entregas y P-011 la salida con menos de tres armas. Los números B3 son provisionales y el greybox no es H19.

Se conservan `validation/B03/` y sus evidencias; D-040 mantiene las regresiones útiles en `tests/unit`, `tests/integration`, `tests/support` y `tools/run_tests.py`. No recrear B01/B02 ni pruebas H1–H04 retiradas. D-029/D-035/D-038 y P-017 siguen futuros. Todos los documentos obligatorios para este cierre estaban presentes; no se modificaron assets, escenas, código de gameplay ni aserciones; el único cambio ejecutable es el reloj fijo del runner.

## Estado anterior · B2 aprobado

**2026-12-02 · D-039.** El creador aprueba B2 (H07/H08/H09) y ordena merge, publicación completa y eliminación de su rama. Se mantiene **main** como estable por su preferencia anterior. [Aprobación literal y alcance](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/2cf0829770f808fcd84fe6e80f8556327c40e262/validation/B02/APPROVAL.md). B1 conserva su aprobación; B3 sigue NOT_STARTED.

Entrega aprobada `86e478ab14678e3c9045a9826f0c6ccc6d0c9e22`, runtime C **`31d788a96488f9f314e3c40c609255d17261f91b`**. Automáticas previas sobre C limpio: 68 unitarias, 106 integración, importación, estático, arranque 600 frames y H1/H03/H04 PASS. [Resultados B2](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/2cf0829770f808fcd84fe6e80f8556327c40e262/validation/B02/TEST_RESULTS.md). Integración verificada sobre main `0065bba9d64177d38cccb14cf18fbb5f934da49d`: mismas 68+106, importación, arranque y regresiones PASS. [Resumen real](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/2cf0829770f808fcd84fe6e80f8556327c40e262/validation/B02/evidence/closure_20261202/main/summary.json). Runtime idéntico al candidato aprobado; documentos/evidencia de cierre posteriores no cambian gameplay.

M-01…M-05 OK y M-06 KO anteriores permanecen en su contexto. La aprobación global actual acepta la corrección D-037 y cierra BUG-B2-03; no inventa un nuevo desglose manual ni captura. BUG-B2-01/02 ya estaban cerrados. No quedan incidencias bloqueantes de B2 declaradas por el creador.

Juego normal: `scenes/main.tscn` (F5), `PlayerController` compartido, seis armas recogibles con F en el slot seleccionado incluso guardado, katana/desvío, energía por bajas, E mantenida para curar y tres ultimates. F en ULTIMATES cambia, Q activa; Aimbot permite liberar/cambiar objetivo. El arma atraviesa enemigos; cuerpo sólido; D-037 permite giro libre junto a pared mediante pose temporal y restauración. Se mantienen `tests/gameplay` y `tools/gameplay/run_tests.py`.

La aprobación funcional no convierte en arte final los modelos o clips provisionales. D-029 (cámara de muerte), D-035 (crosshair/rombo mayor) y D-038 (esqueletos visibles/HUD hacker con oclusión) siguen futuros; paleta, densidad, animaciones/audio de ultimates por concretar según [ART_BIBLE](ART_BIBLE.md). B3 requiere encargo expreso y rama propia desde main, con plantilla y H10–H12; [next_prompt](../next_prompt.md). No recrear B01/manual retirados ni iniciar otro lote por este cierre.

## Publicación y verificaciones de cierre

Merge real sin conflictos: `0065bba9d64177d38cccb14cf18fbb5f934da49d`, integra el cierre 14b854c sobre main 823ca363. Código/escenas/Resources/tests idénticos a C 31d788a; comprobado con git diff. Runner completo en main limpio: exit 0, 68+106, Godot 4.7.2.stable.official.ed1daf0bf; [argv/cwd/fechas](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/2cf0829770f808fcd84fe6e80f8556327c40e262/validation/B02/evidence/closure_20261202/main_checks/runner.json). Pipeline documental/estático y checkout portable PASS. Publicar main y retirar B2 local/remota están autorizados por D-039; siguiente lote requiere encargo propio.

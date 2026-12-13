# TEST_HANDOFF — B5 (H16, H17, H18)

**2026-12-13 · D-066**. Esc → Mira ofrece siete tipos, incluidas Barras XL y Barras. Revólver ampliado un 24,4 % con el agarre original. C `edd3972` en `B6-B7`. [Entrega](../B07/hud_20261213/TEST_HANDOFF.md). Aprobación visual pendiente.

**2026-12-13 ·** D-064. Heavy más alta, con mayor volumen en la corredera. Ajuste de la Heavy y la Beretta con campos de visión estrechos. Hudson intacta. C `fdb763c` en `B6-B7`. [Entrega](heavy_20261213/TEST_HANDOFF.md). Aprobación visual pendiente.

**2026-12-13 ·** D-063. Manos sin guantes por defecto, opción de guantes y casquillo en las tres pistolas. C `fe0fd88` en `B6-B7`. [Entrega](hands_20261213/TEST_HANDOFF.md). Aprobación visual pendiente.

## D-062 · Proporciones y manos · 2026-12-13

El creador autoriza Godot. [Capturas, comparación y comprobaciones](pistols_20261213/TEST_HANDOFF.md) sobre la revisión de las tres pistolas. C final `cafa4ad` en `B6-B7`. Queda pendiente su aprobación visual.

## D-061 · Tres pistolas en la arena · 2026-12-12 · CODE_READY

Codex en `B6-B7`, C `5f935f973dd4477327eb4d15d7287a4780bf7db3`. En la fila del suelo, entre katana y fusil, el ajuste inicial coloca Heavy Pistol, Beretta M9 y Hudson H9 de izquierda a derecha. Con la Beretta inicial en 2, usar 1 y F para la Heavy, luego 3 y F para la Hudson. Se puede alternar entre las tres. Las variantes adicionales duran la sesión y dejan intacta la selección del inspector. Comprobaciones reservadas al creador.

## D-060 · Heavy Pistol y Hudson H9 · 2026-12-12 · CODE_READY

Codex en `B6-B7`, C `c7d20ab6f8cd2fed5e97c9e5b141f8c9b56f76ea`. [Fuentes, clips y renders](../../art_sources/pistols/README.md). [Comparativa de escala y corredera con A-008](pistols_20261212/comparativa.png). La iluminación es de estudio. Las escenas FPS reciben la mano desde Godot y los modelos del mundo se importan sin ella.

El creador se reserva las comprobaciones. En [pistol_suppressed.tres](../../resources/weapons/pistol_suppressed.tres), elegir **Pistol Model** y guardar antes de F5. Opciones nuevas `HEAVY_PISTOL` y `HUDSON`. Revisar con el filtro pixelado el apoyo de la mano y el recorrido durante el disparo, el bloqueo en vacío y la vuelta al recargar. Quedan pendientes también las proporciones en vitrina y suelo. La Beretta continúa seleccionada por defecto. Sin cambios de inventario, balance o guardado.

## D-059 · Variantes del fusil · 2026-12-12 · CODE_READY

Codex en `B6-B7`, C `8297e440eb65c48f2c2a67515371e5e08112f4bf`. [Selección y fuentes](../../art_sources/rifles/README.md). La elección del modelo es visual y compartida por el inventario existente, el arsenal y los objetos del suelo. Se conservan las estadísticas de `rifle_suppressed`.

El creador se encarga de la comprobación. En el inspector de [rifle_suppressed.tres](../../resources/weapons/rifle_suppressed.tres) elegir **Rifle Model**, guardar y ejecutar F5. Para cada variante quedan pendientes la importación, el modelo en la pared y al recogerlo, el agarre de ambas manos, el movimiento con PSX activo, la mira, la recarga, guardar/sacar y el paso cerca de paredes. AS_VAL inicial. Aprobación pendiente.

## D-058 · Silenciador y agarre · 2026-12-12 · CODE_READY

Codex en `B6-B7`, C `e1e46ff88e50ba9f0a33c8055afb69ae884e9c3e`. Ambos GLB incorporan la silueta cilíndrica y el acabado negro metálico. El rig A-008 usa la pose específica de la Beretta sin el desplazamiento de la pose antigua. [Fuente y proceso](../../art_sources/beretta_m9/README.md).

Pruebas NOT_RUN por petición del creador. Pendiente revisar en F5 el contacto de la palma y dedos durante el movimiento y el acabado con F10 activado y desactivado. El vídeo y el manifest D-057 conservan su propio SHA.

**2026-12-12 · D-056 y D-057**. [Revisión local de la Beretta en Blender y Godot](texture_review_20261211/TEST_HANDOFF.md), con paquete independiente en `B6-B7` y valoración visual pendiente.

## Entrega D-051 · A3000, Uzi, CCTV y escritorio · 2026-12-07 · CODE_READY, Godot NOT_RUN

**Actualización 2026-12-07 (corrección encuadre A3000/Uzi):** Godot 4.7.2 ejecutado en este PC. `python tools/run_tests.py` PASS (versión, importación, unitarias, integración 182/182, smoke 170/170). Capturas con `Godot --path . --resolution 1280x720 -s res://tools/art/rig_weapons_probe.gd -- --output=<dir>` (idle, disparo, recarga, vista lateral/superior y mirar al suelo y volver: el montaje se restaura). Pendiente: valoración visual del creador.

Claude, PC sin Godot ni Blender. Estático `tools/pipeline/check_godot_static.py` PASS; importación, unitarias, integración y gráficos **NOT_RUN**. Conversiones comprobadas solo con renders por software propios (no son evidencia de Godot).

Qué revisar (Codex primero importación + `tools/run_tests.py`; después el creador):
1. Pistola silenciada = A3000 con manos del pack: idle, disparos (clip nativo, cadencia sin cambios), recarga con sonidos, desenfundado, guardar. Encuadre: el origen del GLB es el ojo GoldSrc colocado en la cámara.
2. Uzi (7.ª arma): suelo de la arena (x=9), tienda 1100, pared del arsenal 2×4; fuego mantenido, fogonazo, recarga con cargador y palanca, manos A-008 siguiendo el retroceso. Ajustes de encuadre: `SCALE`/`GRIP_TARGET` en `tools/art/convert_uzi.py` y `viewmodel_offset` en `resources/weapons/uzi.tres`.
3. Cámaras de seguridad con el modelo CCTV; el piloto del objetivo cambia de color por estado.
4. Escritorio: portátil vintage central (F abre el panel de siempre) y seis pantallas variadas con los GIF.

Tests actualizados: catálogo 7 armas, precios/mejoras de tienda, 7 etiquetas de pared, recogidas = catálogo, envolvente de pared para todo el catálogo, pistas de rig de nodos (Uzi) y de sonido. Regenerar derivados: `python tools/art/convert_a3000.py`, `python tools/art/convert_uzi.py`, `python tools/art/prepare_screen_displays.py` (numpy + Pillow). Riesgos conocidos: encuadre/escala de la Uzi y del A3000 sin ver en Godot; la mano izquierda de la pose de pistola puede atravesar el cargador al caer; GIF y A3000 sin licencia documentada (no publicar). [Decisión D-051](../../docs/DECISIONS.md).

**Envío D-050 · 2026-12-07:** el creador autoriza subir la rama `B4-B5` con todos los assets actuales, incluidos originales y derivados antes excluidos. Un checkout de esta entrega incluye los GLB EoTech, pistola y Retro Pc necesarios para reproducir D-049; las advertencias inferiores sobre su ausencia del repositorio son históricas. No se repiten pruebas en este envío ni se amplía la cobertura del C probado. Packs nuevos archivados sin integración y licencias documentales pendientes en [registro](../../docs/ASSET_REGISTRY.md).

## Entrega vigente D-049 · pruebas reales completadas · 2026-12-07

**C `f7202fb15535d14e11e230677af556a5773cdb75`, rama B4-B5.** D-049 autoriza ahora Godot. Importación, 170/170 unitarias, 182/182 integración, arranque 600 frames, estático y dos probes gráficos reales PASS. Worktree de validación limpio antes/después; guardado real intacto. [Auditoría](evidence/weapon_hands_validation_20261207/final/candidate_audit.json), [resumen/argv/cwd/exit](evidence/weapon_hands_validation_20261207/final/summary.json), [hashes locales](evidence/weapon_hands_validation_20261207/local_assets.json).

El revólver permanece visible al recogerlo mirando al suelo y recupera su pose habitual al levantar la vista; manos/arma visibles en las seis, guardar/sacar completado. Probe EoTech: 44 huesos, 19 clips, seis disparos, eventos de impacto, recarga/interrupción y Overdrive. Las capturas permitieron detectar el agarre de pistola cortado abajo: se elevan arma/manos juntas 8 cm en FPS. Originales, tamaño del EoTech, balance y representaciones de suelo/vitrina conservados. Capturas normales desde la cámara F5, independientes de las máscaras diagnósticas de visibilidad:

| Caso | Captura |
|---|---|
| Revólver recién recogido mirando abajo | [Recogida](evidence/weapon_hands_validation_20261207/final/hands_graphics/revolver_pickup_down.png) |
| Revólver al levantar la vista | [Revólver](evidence/weapon_hands_validation_20261207/final/hands_graphics/revolver_idle.png) |
| Pistola con agarre visible | [Pistola](evidence/weapon_hands_validation_20261207/final/hands_graphics/pistol_suppressed_idle.png) |
| Rifle / escopeta | [Rifle](evidence/weapon_hands_validation_20261207/final/hands_graphics/rifle_suppressed_idle.png), [escopeta](evidence/weapon_hands_validation_20261207/final/hands_graphics/shotgun_double_idle.png) |
| Katana / espada-sierra | [Katana](evidence/weapon_hands_validation_20261207/final/hands_graphics/katana_idle.png), [espada-sierra](evidence/weapon_hands_validation_20261207/final/hands_graphics/chainsword_idle.png) |
| Animación de recarga del EoTech | [Recarga](evidence/weapon_hands_validation_20261207/final/revolver_graphics/reload.png) |

**Reproducción:** abrir el proyecto e importar; F5, F en las armas del suelo, levantar la vista, guardar/sacar con el slot y disparar/recargar. Para automatizar sobre C limpio con los derivados locales preparados: comandos exactos en `final/*.json`; [driver usado](evidence/weapon_hands_validation_20261207/run_validation.py), variable `ALABARDA_CANDIDATE_ROOT` para cambiar el worktree y directorio de salida nuevo como argumento. Usa el runner existente para importar/contar suites y un slot único de smoke que elimina después; probes con fixtures aislados. Godot 4.7.2, GdUnit4 6.2.3, Compatibility/NVIDIA RTX 4050.

B5 conserva INTEGRATION_READY, M-01…M-07 y aprobación visual del creador pendientes. No export Windows ni medición de rendimiento. Las manos de las armas no EoTech acompañan los movimientos actuales del Model; no se añaden recargas articuladas propias. No merge/publicación ni inicio B6. Los resultados inferiores conservan su fecha y SHA; los NOT_RUN de D-047/D-048 son históricos.

## Entrega vigente D-048 · brazos en todas las armas · 2026-12-06

C actual `ce40cccc6ef2e13e9203bcb3276f3eb561d45c9d`, rama `B4-B5`; versión preparada para feedback, sin pruebas.

El creador reporta desaparición del revólver/manos al equiparlo y pide manos en todas las armas como en CS. La corrección limita la envolvente del revólver a su geometría mecánica, sin brazos, y amplía los límites de culling de las mallas skinned. Todas las armas FPS incorporan brazos/guantes A-008: agarres separados para pistola local/provisional, rifle, escopeta y las dos espadas; el EoTech conserva su rig/19 clips y sus manos propias. Los demás agarres acompañan las animaciones existentes del arma, sin nuevas recargas articuladas.

`resources/viewmodels/arms/weapon_grips.glb` está versionado (A-008 CC0); original intacto. Reproducción de producción: `blender --background --factory-startup --python-exit-code 1 --python tools/art/prepare_weapon_arms.py`. El derivado EoTech y su manifiesto local se han regenerado con el conversor existente; quedan fuera de Git según A-018. [Inventario y conversiones](evidence/weapon_arms_20261206/delivery.json), [registro de permisos](../../docs/ASSET_REGISTRY.md).

**Godot, pruebas y revisión gráfica NOT_RUN por petición del creador.** Revisar visualmente al equipar cada arma y al recoger el revólver mirando al suelo, después de que el editor importe los recursos actualizados. La corrección está preparada para feedback; no se concede PASS, VALIDATED o aprobación final. Estado de esta revisión CODE_READY; antecedentes B5 y B6 sin avance, sin merge/publicación. Las secciones inferiores conservan resultados y fallos anteriores.

## Corrección de manos ausentes · D-047 · 2026-12-06

C actual `959800a2e2225bbe545e2b64d61bf5e25424de1d`; conversión exit 0, GLB con `PSXArmsGloves` y `RevolverEotech` vinculados al mismo skin. Sin pruebas de motor.

Feedback del creador: «No se ven las manos llevando el arma». Corregida la selección de malla en el conversor: usa `ArmsMesh`, identificada por su modificador Armature, y desactiva los auxiliares de visualización que el exportador omite. Se regenera el GLB con brazos/guantes A-008 y la misma escala/animaciones. Inventario vigente en [conversion.json](evidence/revolver_20261206/conversion.json); registro anterior conservado como `conversion_1749335.json`. Godot y pruebas siguen NOT_RUN por indicación del creador. Dejar que el editor importe el GLB actualizado antes del siguiente feedback; no cambiar su guardado. Las entregas inferiores son antecedentes.

Checkpoint local D-047: C `1749335134f335b522c8cb12e0fff90afddfba75`, rama `B4-B5`; versión final sin pruebas por instrucción del creador.

## Entrega vigente D-047 · 2026-12-06 · pendiente de feedback

Revólver EoTech sustituido localmente, rig de 44 huesos y 19 clips preservados, incluidos los dos paquetes de desenfundado alternativos. Brazos y guantes de `assets/psx-first-person-arms-free-game-assets` adaptados al esqueleto original. Arma ampliada un 35 % respecto a las manos y conjunto más cercano a cámara, tomando las imágenes de Counter-Strike: Source aportadas como referencia. Las representaciones de suelo y vitrina usan el arma sin brazos. Mecánicas y tiempos existentes conservados.

**Petición vigente del creador: no abrir Godot ni ejecutar más pruebas antes de su feedback.** Conversión final terminada con Blender 4.5.3/SourceIO 6.1.0; importación, pruebas automáticas y revisión gráfica de estos ajustes finales NOT_RUN. Los resultados inferiores son históricos. B5 conserva su estado anterior INTEGRATION_READY; la revisión local queda CODE_READY sin validación ni aprobación visual. No merge, publicación o inicio B6.

Los derivados están preparados en `resources/local_experiments/revolver_eotech/`; originales y derivados del revólver excluidos de Git. [Permiso y procedencia](../../docs/ASSET_REGISTRY.md), [inventario exacto y hashes](evidence/revolver_20261206/conversion.json), [log de conversión](evidence/revolver_20261206/conversion.stdout.log). Reproducir la conversión si hiciera falta: `blender --background --factory-startup --python-exit-code 1 --python tools/art/prepare_revolver_eotech.py -- --sourceio=C:/dev/tools/sourceio-6.1.0`. No se necesita reconvertir en este PC.

Feedback del creador: abrir el proyecto y dejar importar el GLB actualizado, F5 y equipar el revólver; valorar tamaño respecto a manos, encuadre, agarre y animaciones de disparo/recarga/desenfundado. Esta revisión no se ha visto en Godot. No modificar el guardado real para obtener capturas. No ejecutar automáticamente las suites pendientes antes del feedback. Para una futura validación autorizada quedan preparados el runner existente y `tools/art/revolver_probe.gd`.

## Entrega anterior D-046

## Adenda vigente · D-046 · 2026-12-04 · Codex

**C `6770e87638466563044a4a1040383a45096c3845`**, rama B4-B5, base `2fbc33566f5b357e04fa86b44a2275992d086f69`. Reemplaza el candidato D-044 para esta revisión local. B5 INTEGRATION_READY; aprobación visual y M-01…M-07 pendientes. Documentación/evidencia en P posterior, sin nuevos cambios de runtime.

Retro Pc central con teclado/ratón, cuatro CRT existentes y cinco paletas neón. Pistola Source convertida a GLB estático y colocada en primera persona; animaciones, colisiones y valores del juego conservados. El material del silenciador faltaba en el pack: metal oscuro propio. F en el central mantiene el panel grande. Archivos: `hideout_workstation.gd`, `diagnostic_display.gd`, `weapon.gd`, probe, conversor local, `.gitignore` y registro de assets.

Godot 4.7.2.stable.official.ed1daf0bf, GL Compatibility / NVIDIA RTX 4050 Laptop GPU, Blender 4.5.3 LTS, SourceIO 6.1.0, Python 3.13.15, GdUnit4 6.2.3. C probado en worktree limpio `C:/dev/ALABARDA_VISUAL_C046`, con dos derivados locales identificados por SHA en [auditoría](evidence/local_assets_20261204/candidate_audit.json). Los 66 archivos originales suministrados permanecen intactos. [Licencia declarada, conversiones y límites](../../docs/ASSET_REGISTRY.md).

**Reproducción:** los GLB están preparados en este PC; no están en Git. En otro PC autorizado, disponer de los mismos originales y SourceIO 6.1.0; ejecutar `blender --background --factory-startup --python-exit-code 1 --python tools/art/prepare_local_visual_assets.py -- --sourceio=C:/dev/tools/sourceio-6.1.0`. El script conserva fuentes y escribe derivados/manifiestos en `resources/local_experiments/retro_pc/` y `resources/local_experiments/pistol_suppressed/`. Comparar hashes con la auditoría; importar después en Godot. Un clon sin ellos usa fallbacks y no reproduce esta revisión de assets.

Pruebas: `python -X utf8 tools/run_tests.py --godot <GODOT_CONSOLE> --output <DIRECTORIO_EXTERNO_NUEVO>`; **170+182, importación y arranque 600 frames PASS**. Estático PASS. Gráficos: `Godot --path . --resolution 1280x720 -s res://tools/art/workstation_probe.gd -- --require-local-assets --output=<DIRECTORIO_EXTERNO_NUEVO>`; exit 0, ambos modelos identificados y cinco feeds cambian píxeles. [Resultados](TEST_RESULTS.md), [manifest](TEST_MANIFEST.json), [argv/cwd/exit](evidence/local_assets_20261204/graphics_command.json).

Revisión del creador: [checklist](CREATOR_CHECKLIST.md); [escritorio](evidence/local_assets_20261204/graphics/front.png), [pistola FPS](evidence/local_assets_20261204/graphics/pistol_fps.png). Capturas reales con cámara de inspección para el escritorio y cámara FPS para pistola; no son aprobación humana. No export Windows ni medición de rendimiento. B4/B5 fuera de main, B6 NOT_STARTED; sin merge/publicación. Las adendas inferiores conservan sus SHA y resultados históricos.


## Adenda vigente · D-044 · 2026-12-04 · Codex

Esta adenda sustituye candidato, presentación del escritorio y contadores del paquete original inferior. Sus funciones B5, propuestas y manuales siguen vigentes. Los resultados del 2026-12-03 se conservan para su SHA.

**A. Identificación:** rama `B4-B5`, nuevo **C `a84fd346298b93e162d14fdfb8a17a6a73f82ec0`**, base recibida P `3c7b301` / C anterior `2fca678`. Encargo directo D-044; estado INTEGRATION_READY, aprobación humana pendiente. Código probado en worktree limpio; [auditoría](evidence/workstation_20261204/candidate_audit.json).

**B. Resultado:** escritorio de cinco CRT, el central mayor e interactivo con F; cuatro secundarios decorativos con bucles de 8 s: cabeza mecánica, mano articulada, radar ficticio y señales. Mesa desgastada, teclado, soportes, cableado y panel de servicio. El creador eligió conservar el panel grande actual de compras; ESC devuelve el FPS. No cambia la lógica de tienda, entregas o arsenal.

**C. Archivos:** nuevos `scripts/world/hideout_workstation.gd`, `scripts/ui/diagnostic_display.gd`, `tools/art/workstation_probe.gd` y sus UID; integración en `scripts/world/hideout.gd`, un caso nuevo en `tests/integration/hideout_test.gd`, registro A-015. Documentación/manifest/evidencia en el commit P posterior, sin cambios de runtime.

**D. Dependencias:** B5 existente sobre B4 aprobado, Godot 4.7.2, GdUnit4 6.2.3, Python 3.13.15. Reutiliza A-001/A-003/A-006 con originales intactos; gráficos/props auxiliares propios. Blender 4.5.3 disponible pero no necesario. No se incorporan las imágenes del chat como texturas.

**E. Automáticas:** importación PASS; 170/170 unitarias y 182/182 integración PASS; F5 headless 600 frames PASS; estático PASS. Probe gráfico en ventana real PASS: cinco feeds cambian píxeles entre fases, capturas frontal/oblicua/panel. Comandos/cwd/exit/logs por ejecución en [resultados](TEST_RESULTS.md) y [manifest actualizado](TEST_MANIFEST.json). Reproducir runner común sobre C limpio y probe con `--output` absoluto externo al candidato. La baseline documental se actualiza en P para los archivos autorizados; los checks documentales de P no se atribuyen al C histórico.

**F. Manuales:** [checklist](CREATOR_CHECKLIST.md), ahora con recorrido del escritorio; M-01…M-07 siguen pendientes. F5 → puerta GUARIDA en pared izquierda → escritorio → observar 8 s → F sobre central → ESC. Confirmar aspecto, silueta, lectura, movimiento de los bucles y circulación alrededor de la mesa.

**G. Regresiones:** conserva todas las aserciones anteriores. El caso nuevo prueba F sobre los secundarios (no abre) y central (abre), sesión y regreso al FPS. Bajas, salud/energía, armas, sigilo, guardado, compras y entregas cubiertos por las suites compartidas; guardados aislados.

**H. Límites:** dirección aprobada, acabado visual pendiente. Las capturas son de motor real con cámara de inspección, no de gameplay manual. Sin medición de rendimiento, export Windows ni modelos nuevos de armas. El panel B5 grande conserva su presentación; la captura evidencia texto/HUD heredados pendientes de pulido. Los avisos de navegación y gdlint heredados figuran en los logs. No hay fallo técnico del nuevo escritorio abierto.

**I. Creador:** revisar esta versión y comunicar ajustes visuales; no se ha recibido aprobación del resultado ni de B5.

**J. Aceptación:** los PASS corresponden solo a C `a84fd34`; no equivalen a APPROVED, merge, publicación o autorización B6. El paquete conserva INTEGRATION_READY a la espera de la revisión humana del lote.

**K. Recuperación:** comparar en un worktree separado con P anterior `3c7b301` o B4 aprobado `7ca6a09`. No resetear el proyecto ni borrar saves. La revisión no migra el guardado ni cambia compras. El candidato queda disponible en `C:/dev/ALABARDA_WSC_a84fd34`.

## Paquete original histórico · 2026-12-03 · C 2fca678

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

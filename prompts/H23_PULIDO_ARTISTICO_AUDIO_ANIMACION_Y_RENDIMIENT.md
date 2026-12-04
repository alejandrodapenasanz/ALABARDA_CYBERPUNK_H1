Lee primero `AGENTS.md` íntegro desde la raíz y cumple su orden de lectura. Después lee `docs/DEVELOPMENT_WORKFLOW.md`, `docs/ROADMAP.md`, `docs/DECISIONS.md`, `docs/GAME_DESIGN.md`, `docs/HEALTH_ENERGY_CONTRACT.md`, `docs/CONTROLS.md`, `docs/BALANCE_PROVISIONAL.md`, `docs/ARCHITECTURE.md`, `docs/TEST_STRATEGY.md`, `docs/VALIDATION.md` y `docs/HANDOFF.md`. Para visuales, ART_BIBLE y ASSET_REGISTRY íntegros. Inspecciona project.godot, escenas/scripts/tests y git status antes de editar; declara ausencias/capacidades. Este archivo solo se ejecuta con encargo expreso dentro del lote autorizado.

# H23 — Pulido artístico/audio/animación y rendimiento

**Revisión pipeline v2.1 · 2026-11-22 · B8 · NOT_STARTED.** Migración aprobada 2026-11-23 (D-028); no autoriza iniciar/reabrir este hito sin encargo expreso. Dependencia: H22 / lote anterior aprobado antes de integración; solape solo según workflow y autorización.

**Continuidad artística D-045 · 2026-12-04:** lectura de [ART_BIBLE](../docs/ART_BIBLE.md) y [ASSET_REGISTRY](../docs/ASSET_REGISTRY.md); dirección vigente, sin reapertura de hitos cerrados ni ejecución por esta edición documental. Objetivos y pruebas funcionales conservan su alcance histórico; cualquier revisión futura necesita encargo expreso.

## Objetivo funcional

Aplicar ART_BIBLE y D-045, GoldSrc-to-Early-Source Cyberpunk (Early-2000s Cyberpunk / Y2K Techno-Grunge), en los 3 pisos, hub, armas, brazo y enemigos; sustituir placeholders por assets con revisión legal/técnica y aprobación visual registradas. Efectos retro potencialmente perjudiciales configurables o desactivables, animaciones legibles, sonido licenciado y hits impactantes, VFX de ejecuciones/ultimates; profiling y degradación por perfiles preservando siluetas, peligro y HUD. No imponer emulación literal de PS1.

Feedback distinto de daño, regeneración HP, E, baja/energía y ultimate. Remates solo tras resolver P-017, nunca recrear F extracción. Conservar salud roja/energía azul y legibilidad de ambas barras.

## Continuidad futura: muerte del protagonista (D-029)

El creador pidió el 2026-11-27 que al morir se pase de primera a tercera persona, alejando y elevando un poco la cámara para mostrar el cuerpo tumbado. Incorporar esta dependencia al plan cuando se encargue el desarrollo correspondiente: cuerpo completo, transición, obstáculos y revisión visual. Distancia, duración y técnica de animación/ragdoll siguen sin decidir; no implementar por la mera lectura de este prompt ni como corrección B1. [Decisión y fuente](../docs/DECISIONS.md).

## Presentación artística D-045

Dar prioridad a CRT, herramientas, cables, equipamiento y detalle de arquitectura frente al posprocesado. Revisar viewmodels, personajes, paleta y densidad entre packs en luz neutra/ambiente/alarma; medir costes por categoría antes de presupuestar o reducir detalle. D-019–D-021 no aprueban automáticamente estas nuevas imágenes.

## Roles, checkpoint y alcance

Claude implementa solo los hitos del lote autorizado, con revisión y checkpoint por hito (interfaces, archivos, tests, dependencias, bugs y commit separado cuando sea posible). **PC Claude sin Godot ni Blender**: prepara tests/escenas/datos y ejecuta solo verificaciones disponibles sin motor; Godot queda NOT_RUN. No confundir CODE_READY con VALIDATED.

Codex comprueba el SHA exacto y valida importación, tests, regresiones y escenas; usa Blender solo si procede. Corrige fallos pequeños/locales; cambios estructurales vuelven a Claude con BUG_REPORT reproducible. Creador valida manualmente y concede APPROVED. Dentro del lote autorizado puede continuar tras checkpoint; no cerrar ni empezar otro lote por iniciativa propia.

Fuera de alcance: hitos ajenos al lote, reinterpretar propuestas como aprobadas, ampliar MVP, assets sin licencia, refactors irrelevantes, sistemas futuros para simular resultados. Conservar rutas/bindings hasta su migración autorizada. GoldSrc-to-Early-Source Cyberpunk D-045 (Early-2000s Cyberpunk / Y2K Techno-Grunge), fidelidad ligeramente superior a Condition Zero e inferior a Source, sin limitaciones artificiales PS1, nearest global ni límite universal de polígonos. Detalle ambiental, CRT, herramientas y cableado prioritarios. Perfil D-019, HomeVideo D-020 y referencia H04 D-021 conservan alcance histórico y configuración existente, sin aprobar automáticamente nuevos visuales; muestras experimentales, Malorian solo local, fallback público. H04 es laboratorio sin colisiones/IA, no nivel jugable. [Continuidad](../docs/HANDOFF.md).

## Pruebas a preparar y ejecutar en el entorno correspondiente

- Import assets y licencia 100% rastreada, sin texturas faltantes, frame-time medido en hardware real, test de escenas/hitboxes tras cambios visuales, audio y UI manual, regresión total; accesibilidad destellos.
- Cada caso del paquete: ID, propósito, fixture/datos, precondiciones, comando exacto o pasos numerados, cwd, esperado, PASS/FAIL, timeout, dependencias, entorno y evidencia. No basta enumerar nombres de tests.
- Claude: revisión estática/documental ejecutada se registra como tal; tests Godot NOT_RUN. Codex: importación headless, suites pertinentes, logs/JUnit y regresiones existentes sobre el commit pedido según TEST_STRATEGY. No atribuir PASS por haber escrito un test.
- Manual: escena exacta, cómo abrir/ejecutar, controles, estado inicial, pasos, resultado/fallo observable, evidencia y repetición. Gameplay/arte/performance requieren motor/ventana y revisión humana, no solo headless.
- Reutilizar [casos SB](../docs/HEALTH_ENERGY_TEST_CASES.md) y [CT](../docs/CONTROLS.md) aplicables; otros casos siguen NOT_RUN hasta su hito. Parámetros provisionales configurables, sin convertir tests de hipótesis en aprobación de balance.

## Archivos probables y entrega

Código/escenas/Resources/tests del sistema de este hito según [ARCHITECTURE](../docs/ARCHITECTURE.md); documentar rutas reales antes de editar, no asumir módulos futuros existentes. Actualizar arquitectura implementada, decisiones afectadas, VALIDATION, HANDOFF y ROADMAP sin alterar evidencia histórica. Registrar assets modificados antes de integrar.

Paquete: `validation/B08/` con TEST_HANDOFF.md, TEST_MANIFEST.json conforme al esquema1.0.0, TEST_RESULTS.md y evidence/. [Plantillas](../docs/PROMPTS_INDEX.md). Incluir errores conocidos, regresiones, checklist humana y recuperación al commit aprobado. H02–H04 ya cerrados conservan evidencia histórica; no fabricar un paquete retroactivo ni ejecutar sus tareas por esta actualización.

## Aceptación

Vertical slice visualmente coherente, sin bloqueadores jugables ni licencias pendientes.

Requisitos satisfechos, pruebas técnicas críticas PASS reales sobre mismo commit, sin regresiones críticas, paquete completo y validación manual expresa. Fallos → VALIDATION_FAILED; dependencia crítica ausente → BLOCKED; pendientes sin ejecutar → NOT_RUN, nunca PASS. Entrega final: qué cambió, archivos, comandos/exit/logs/resultados, bugs, decisiones, pasos manuales y siguiente paso. No autoaprobar ni autorizar otro lote.


## Recordatorios del creador — D-035

Diseñar/revisar crosshair y rombo de Aimbot más grande. Tamaño, forma, contraste, estados de fijación/liberación y animaciones/VFX/audio de cada ultimate requieren revisión del creador; el cierre funcional de H09 no los aprueba. Conservar selección libre de objetivo por ratón (D-034) y la cámara de muerte futura D-029, sin ejecutar H23 por leer este recordatorio.

## Continuidad visual de Aimbot — D-038

Dirección base del creador 2026-12-02: esqueleto sobre enemigos visibles y HUD de escaneo informático durante Aimbot. Las paredes ocultan también los segmentos tapados en cobertura parcial; nunca revelar el cuerpo entero por tener la cabeza visible. [ART_BIBLE: especificación, referencias y pendientes](../docs/ART_BIBLE.md#aimbot-esqueleto-y-hud-de-escaneo--d-038). Preservar fijación a cabeza visible, disparo manual y liberación/readquisición D-034; integrar crosshair/rombo mayor D-035. Concretar paleta, densidad, entrada/estados/salida y audio antes de producción final; usar poses reales de enemigos, sin asumir rigs en fixtures B2. Preparar pruebas de oclusión total/parcial, seguimiento de animación, varios enemigos, mira, finalización/muerte y legibilidad/rendimiento en ventana real. Las tres imágenes del chat son referencias, no recursos licenciados incorporados. Este recordatorio no inicia H23 ni convierte la dirección en arte implementado/aprobado.

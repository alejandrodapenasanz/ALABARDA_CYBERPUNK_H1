Lee primero `AGENTS.md` íntegro desde la raíz y cumple su orden de lectura. Después lee `docs/DEVELOPMENT_WORKFLOW.md`, `docs/ROADMAP.md`, `docs/DECISIONS.md`, `docs/GAME_DESIGN.md`, `docs/HEALTH_ENERGY_CONTRACT.md`, `docs/CONTROLS.md`, `docs/BALANCE_PROVISIONAL.md`, `docs/ARCHITECTURE.md`, `docs/TEST_STRATEGY.md`, `docs/VALIDATION.md` y `docs/HANDOFF.md`. Para visuales, ART_BIBLE y ASSET_REGISTRY íntegros. Inspecciona project.godot, escenas/scripts/tests y git status antes de editar; declara ausencias/capacidades. Este archivo solo se ejecuta con encargo expreso dentro del lote autorizado.

# H08 — Energía por bajas y curación manual con E

**Revisión pipeline v2.1 · 2026-11-22, actualizado 2026-11-23 con D-027 · B2 · NOT_STARTED.** Migración aprobada 2026-11-23 (D-028); no autoriza iniciar/reabrir este hito sin encargo expreso. Dependencia: H07 como checkpoint dentro del mismo lote.

**Continuidad artística D-045 · 2026-12-04:** lectura de [ART_BIBLE](../docs/ART_BIBLE.md) y [ASSET_REGISTRY](../docs/ASSET_REGISTRY.md); dirección vigente, sin reapertura de hitos cerrados ni ejecución por esta edición documental. Objetivos y pruebas funcionales conservan su alcance histórico; cualquier revisión futura necesita encargo expreso.

## Objetivo funcional

EnergySystem 0–150 independiente de HealthSystem. **Sin regeneración pasiva de energía** (D-027): la energía solo sube por bajas confirmadas del jugador, +15 por baja hasta 150 (provisional), y por ascensor (fija 150 sin tocar HP; real en H19). La única regeneración pasiva del juego es la de salud (H06). E mantenida 25 HP/s por 25 energía/s provisional, coste proporcional al HP real, límites/muerte y pausa de autoHP; con energía 0, E no cura. E exclusiva de curación incluso junto a objetos; la interacción va en **F** (D-027, binding de H05) y ambas acciones no se solapan. HUD salud roja/energía azul. Eliminar dependencia de extracción F, no implementar protección ni remates pendientes P-017. Adaptar datos/tests H03 obsoletos de forma explícita. Integrar evento único de baja; usar fixtures mientras IA H10 no exista.



## Presentación artística D-045

Brazo izquierdo y feedback de curación con lenguaje de diagnóstico industrial legible; salud roja y energía azul permanecen separadas. Textos de terminal suficientes para su escala; HomeVideo candidata, no HUD obligatorio. No producir gesto que bloquee controles ni modificar tasas por presentación.

## Roles, checkpoint y alcance

Claude implementa solo los hitos del lote autorizado, con revisión y checkpoint por hito (interfaces, archivos, tests, dependencias, bugs y commit separado cuando sea posible). **Capacidad del PC Claude**: comprobar Godot/Blender reales. Puede abrir/importar el proyecto y ejecutar tests si dispone del motor; sin Godot ni Blender, preparar tests/escenas/datos y registrar NOT_RUN para lo no ejecutable. No confundir CODE_READY con VALIDATED.

Codex comprueba el SHA exacto y valida importación, tests, regresiones y escenas; usa Blender solo si procede. Corrige fallos pequeños/locales; cambios estructurales vuelven a Claude con BUG_REPORT reproducible. Creador valida manualmente y concede APPROVED. Dentro del lote autorizado puede continuar tras checkpoint; no cerrar ni empezar otro lote por iniciativa propia.

Fuera de alcance: hitos ajenos al lote, reinterpretar propuestas como aprobadas, ampliar MVP, assets sin licencia, refactors irrelevantes, sistemas futuros para simular resultados. Conservar rutas/bindings hasta su migración autorizada. GoldSrc-to-Early-Source Cyberpunk D-045 (Early-2000s Cyberpunk / Y2K Techno-Grunge), fidelidad ligeramente superior a Condition Zero e inferior a Source, sin limitaciones artificiales PS1, nearest global ni límite universal de polígonos. Detalle ambiental, CRT, herramientas y cableado prioritarios. Perfil D-019, HomeVideo D-020 y referencia H04 D-021 conservan alcance histórico y configuración existente, sin aprobar automáticamente nuevos visuales; muestras experimentales, Malorian solo local, fallback público. H04 es laboratorio sin colisiones/IA, no nivel jugable. [Continuidad](../docs/HANDOFF.md).

## Contrato transversal (no adelanta otros hitos)

Salud 0–100 y energía 0–150 independientes. Salud automática tras **5 s sin daño** a **5 HP/s**, sin energía; daño reinicia espera, muerto no regenera. E mantenida: **25 HP/s por 25 energía/s**, solo coste de HP recuperado, sin gasto a salud llena, termina al soltar/agotar energía/morir; daño no cancela si sobrevive. Manual activa pausa automática (provisional). **Sin energía pasiva** (D-027): la energía solo sube por bajas confirmadas del jugador, **+15 hasta 150**, y por ascensor; sin curación directa de HP. **Tasas, tiempos y pausa: PROVISIONAL_VALUE / PENDING_PLAYTEST.** F extracción SUPERSEDED. Ascensor: energía 150, HP intacto. Ultimate >=100 energía, consume toda; duración según energía anterior al consumo. [Contrato detallado](../docs/HEALTH_ENERGY_CONTRACT.md).

## Pruebas a preparar y ejecutar en el entorno correspondiente

- SB-08…SB-22 y SB-25…SB-29 aplicables: E continua/liberación/energía0/HP100/coste parcial/daño/pausa auto/E frente a interacción F; energía0/99/100/150/151, ausencia de pasiva (el tiempo no sube energía), bajas 95→110/145→150, no sobrecarga, muerte, F no extrae energía. SB-27 ascensor solo contrato/doble hasta H19. Regresión armas/H06. Integrar baja durante E (ganancia y coste en el mismo frame) con orden de eventos documentado.
- Cada caso del paquete: ID, propósito, fixture/datos, precondiciones, comando exacto o pasos numerados, cwd, esperado, PASS/FAIL, timeout, dependencias, entorno y evidencia. No basta enumerar nombres de tests.
- Claude: registrar revisión estática y pruebas de motor reales; sin Godot, esos tests NOT_RUN. Codex: importación headless, suites pertinentes, logs/JUnit y regresiones existentes sobre el commit pedido según TEST_STRATEGY. No atribuir PASS por haber escrito un test.
- Manual: escena exacta, cómo abrir/ejecutar, controles, estado inicial, pasos, resultado/fallo observable, evidencia y repetición. Gameplay/arte/performance requieren motor/ventana y revisión humana, no solo headless.
- Reutilizar [casos SB](../docs/HEALTH_ENERGY_TEST_CASES.md) y [CT](../docs/CONTROLS.md) aplicables; otros casos siguen NOT_RUN hasta su hito. Parámetros provisionales configurables, sin convertir tests de hipótesis en aprobación de balance.

## Archivos probables y entrega

Código/escenas/Resources/tests del sistema de este hito según [ARCHITECTURE](../docs/ARCHITECTURE.md); documentar rutas reales antes de editar, no asumir módulos futuros existentes. Actualizar arquitectura implementada, decisiones afectadas, VALIDATION, HANDOFF y ROADMAP sin alterar evidencia histórica. Registrar assets modificados antes de integrar.

Paquete: `validation/B02/` con TEST_HANDOFF.md, TEST_MANIFEST.json conforme al esquema1.0.0, TEST_RESULTS.md y evidence/. [Plantillas](../docs/PROMPTS_INDEX.md). Incluir errores conocidos, regresiones, checklist humana y recuperación al commit aprobado. H02–H04 ya cerrados conservan evidencia histórica; no fabricar un paquete retroactivo ni ejecutar sus tareas por esta actualización.

## Aceptación

Bucle combate→bajas/energía→E/ultimate, con salud automática independiente, sin gasto ficticio ni dependencia F.

Requisitos satisfechos, pruebas técnicas críticas PASS reales sobre mismo commit, sin regresiones críticas, paquete completo y validación manual expresa. Fallos → VALIDATION_FAILED; dependencia crítica ausente → BLOCKED; pendientes sin ejecutar → NOT_RUN, nunca PASS. Entrega final: qué cambió, archivos, comandos/exit/logs/resultados, bugs, decisiones, pasos manuales y siguiente paso. No autoaprobar ni autorizar otro lote.

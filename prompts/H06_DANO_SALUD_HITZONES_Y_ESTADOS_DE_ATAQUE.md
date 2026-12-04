Lee primero `AGENTS.md` íntegro desde la raíz y cumple su orden de lectura. Después lee `docs/DEVELOPMENT_WORKFLOW.md`, `docs/ROADMAP.md`, `docs/DECISIONS.md`, `docs/GAME_DESIGN.md`, `docs/HEALTH_ENERGY_CONTRACT.md`, `docs/CONTROLS.md`, `docs/BALANCE_PROVISIONAL.md`, `docs/ARCHITECTURE.md`, `docs/TEST_STRATEGY.md`, `docs/VALIDATION.md` y `docs/HANDOFF.md`. Para visuales, ART_BIBLE y ASSET_REGISTRY íntegros. Inspecciona project.godot, escenas/scripts/tests y git status antes de editar; declara ausencias/capacidades. Este archivo solo se ejecuta con encargo expreso dentro del lote autorizado.

# H06 — Daño, salud, hitzones y estados de ataque

**Revisión pipeline v2.1 · 2026-11-22 · B1 · APPROVED por el creador (D-031, integración 2026-11-28).** Migración aprobada 2026-11-23 (D-028); no autoriza iniciar/reabrir este hito sin encargo expreso. Dependencia: H05 como checkpoint dentro del mismo lote.

**Continuidad artística D-045 · 2026-12-04:** lectura de [ART_BIBLE](../docs/ART_BIBLE.md) y [ASSET_REGISTRY](../docs/ASSET_REGISTRY.md); dirección vigente, sin reapertura de hitos cerrados ni ejecución por esta edición documental. Objetivos y pruebas funcionales conservan su alcance histórico; cualquier revisión futura necesita encargo expreso.

## Objetivo funcional

Health/DamageComponent reutilizable: salud0–100, muerte única, armadura/vulnerabilidades, hitboxes/headshot y daño hitscan/proyectil. Regeneración automática viva tras5 s sin daño a5 HP/s, cifras provisionales, hasta100 y sin energía; nuevo daño reinicia espera. Contrato para pausar regeneración al curar manualmente en H08, probado aquí mediante doble de prueba, sin implementar E ni EnergySystem. Máquina READY/ATTACK/RECOVERY/RELOAD por animación sin temporizador de cadencia independiente; arma fixture, no seis armas de H07.



## Roles, checkpoint y alcance

Claude implementa solo los hitos del lote autorizado, con revisión y checkpoint por hito (interfaces, archivos, tests, dependencias, bugs y commit separado cuando sea posible). **PC Claude sin Godot ni Blender**: prepara tests/escenas/datos y ejecuta solo verificaciones disponibles sin motor; Godot queda NOT_RUN. No confundir CODE_READY con VALIDATED.

Codex comprueba el SHA exacto y valida importación, tests, regresiones y escenas; usa Blender solo si procede. Corrige fallos pequeños/locales; cambios estructurales vuelven a Claude con BUG_REPORT reproducible. Creador valida manualmente y concede APPROVED. Dentro del lote autorizado puede continuar tras checkpoint; no cerrar ni empezar otro lote por iniciativa propia.

Fuera de alcance: hitos ajenos al lote, reinterpretar propuestas como aprobadas, ampliar MVP, assets sin licencia, refactors irrelevantes, sistemas futuros para simular resultados. Conservar rutas/bindings hasta su migración autorizada. GoldSrc-to-Early-Source Cyberpunk D-045 (Early-2000s Cyberpunk / Y2K Techno-Grunge), fidelidad ligeramente superior a Condition Zero e inferior a Source, sin limitaciones artificiales PS1, nearest global ni límite universal de polígonos. Detalle ambiental, CRT, herramientas y cableado prioritarios. Perfil D-019, HomeVideo D-020 y referencia H04 D-021 conservan alcance histórico y configuración existente, sin aprobar automáticamente nuevos visuales; muestras experimentales, Malorian solo local, fallback público. H04 es laboratorio sin colisiones/IA, no nivel jugable. [Continuidad](../docs/HANDOFF.md).

## Contrato transversal (no adelanta otros hitos)

Salud 0–100 y energía 0–150 independientes. Salud automática tras **5 s sin daño** a **5 HP/s**, sin energía; daño reinicia espera, muerto no regenera. E mantenida: **25 HP/s por 25 energía/s**, solo coste de HP recuperado, sin gasto a salud llena, termina al soltar/agotar energía/morir; daño no cancela si sobrevive. Manual activa pausa automática (provisional). **Sin energía pasiva** (D-027): la energía solo sube por bajas confirmadas del jugador, **+15 hasta 150**, y por ascensor; sin curación directa de HP. **Tasas, tiempos y pausa: PROVISIONAL_VALUE / PENDING_PLAYTEST.** F extracción SUPERSEDED. Ascensor: energía 150, HP intacto. Ultimate >=100 energía, consume toda; duración según energía anterior al consumo. [Contrato detallado](../docs/HEALTH_ENERGY_CONTRACT.md).

## Pruebas a preparar y ejecutar en el entorno correspondiente

- SB-01…SB-07 y SB-26 de salud: límites, delay/tasa, daño reinicia, cap, muerto, sin coste energético; pausa auto probada por contrato con doble, no E real. Daño crítico/armadura/múltiples impactos/inmunidad, muerte única y señales AnimationPlayer, no ataque RECOVERY; regresión H05.
- Cada caso del paquete: ID, propósito, fixture/datos, precondiciones, comando exacto o pasos numerados, cwd, esperado, PASS/FAIL, timeout, dependencias, entorno y evidencia. No basta enumerar nombres de tests.
- Claude: revisión estática/documental ejecutada se registra como tal; tests Godot NOT_RUN. Codex: importación headless, suites pertinentes, logs/JUnit y regresiones existentes sobre el commit pedido según TEST_STRATEGY. No atribuir PASS por haber escrito un test.
- Manual: escena exacta, cómo abrir/ejecutar, controles, estado inicial, pasos, resultado/fallo observable, evidencia y repetición. Gameplay/arte/performance requieren motor/ventana y revisión humana, no solo headless.
- Reutilizar [casos SB](../docs/HEALTH_ENERGY_TEST_CASES.md) y [CT](../docs/CONTROLS.md) aplicables; otros casos siguen NOT_RUN hasta su hito. Parámetros provisionales configurables, sin convertir tests de hipótesis en aprobación de balance.

## Archivos probables y entrega

Código/escenas/Resources/tests del sistema de este hito según [ARCHITECTURE](../docs/ARCHITECTURE.md); documentar rutas reales antes de editar, no asumir módulos futuros existentes. Actualizar arquitectura implementada, decisiones afectadas, VALIDATION, HANDOFF y ROADMAP sin alterar evidencia histórica. Registrar assets modificados antes de integrar.

Entrega cerrada y aprobada. El paquete original se consulta desde [VALIDATION](../docs/VALIDATION.md) en el historial Git; D-032 retiró sus archivos del árbol actual. No recrearlo ni volver a ejecutar este encargo. Conservar las regresiones comunes y las especificaciones del sistema para los lotes siguientes.

## Aceptación

Sistema de daño desacoplado reutilizable; cadencia declarada por animación. Salud automática comprobada y contrato preparado para H08 sin implementarlo antes.

Requisitos satisfechos, pruebas técnicas críticas PASS reales sobre mismo commit, sin regresiones críticas, paquete completo y validación manual expresa. Fallos → VALIDATION_FAILED; dependencia crítica ausente → BLOCKED; pendientes sin ejecutar → NOT_RUN, nunca PASS. Entrega final: qué cambió, archivos, comandos/exit/logs/resultados, bugs, decisiones, pasos manuales y siguiente paso. No autoaprobar ni autorizar otro lote.

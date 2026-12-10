**Entrega vigente D-055 · 2026-12-10 · rama `B6-B7`:** B6 (H19–H21, contrato Yakuza, jefe y economía) y B7 (H22, pausa, opciones, remapeo, ayuda y matriz E2E) INTEGRATION_READY. Siguiente paso: Codex valida [B6](validation/B06/TEST_HANDOFF.md) y [B7](validation/B07/TEST_HANDOFF.md) sobre sus C, y el creador hace sus checklists. No iniciar B8, merge a `main` ni push sin encargo expreso.

**Entrega vigente D-049 · 2026-12-07:** el creador autorizó Godot. C `f7202fb`: 170+182, importación, arranque, estático y probes gráficos PASS; revólver visible al recogerlo y manos en las seis armas. Pistola/manos elevadas 8 cm para evitar recorte. [Capturas y handoff](validation/B05/TEST_HANDOFF.md). Siguiente paso: feedback visual del creador y manuales B5 pendientes. No iniciar B6, merge o publicación. Las restricciones temporales de no ejecutar Godot en los apartados antiguos quedaron sustituidas por D-049.

**D-048 · 2026-12-06:** preparada corrección de desaparición del revólver y brazos/guantes A-008 para todas las armas. Esperar feedback del creador; no abrir Godot ni ejecutar pruebas. [Entrega vigente](validation/B05/TEST_HANDOFF.md). Sin inicio B6, merge o publicación. Las precisiones inferiores describen revisiones anteriores.

**Revisión vigente D-047 · 2026-12-06:** revólver EoTech con rig/19 clips y brazos A-008, arma un 35 % mayor y encuadre más cercano, preparado para feedback. El creador pide no abrir Godot ni ejecutar más pruebas antes de responderle; versión final NOT_RUN. [Entrega](validation/B05/TEST_HANDOFF.md). No reejecutar el prompt B5 ni iniciar B6.

**Entrega visual local D-046 · 2026-12-04:** Retro Pc central, pistola suministrada y paletas neón ya incorporados; C `6770e87`, 170+182 y gráficos PASS. [HANDOFF vigente](docs/HANDOFF.md). Siguiente paso: revisión visual del creador en F5, sin reejecutar este prompt ni iniciar B6. B5 INTEGRATION_READY; manuales pendientes. Las restricciones del encargo D-044 inferior corresponden a su estado anterior a esta selección expresa.

Lee primero `AGENTS.md` íntegro desde la raíz Godot y cumple su orden de lectura.

**Continuidad documental D-045 · 2026-12-04:** aplicar la nueva [ART_BIBLE](docs/ART_BIBLE.md), sin técnicas PSX automáticas ni nearest global. El prompt B5 inferior se conserva como referencia del encargo ya desarrollado; no ordena repetirlo. D-044 conserva cinco CRT, F y panel grande; revisión visual/manual pendiente. B5 INTEGRATION_READY, B6 NOT_STARTED; no merge/publicación ni inicio de otro lote. Aceptación de la migración documental pendiente del creador.


> **2026-12-04 · D-044:** antes de continuar lotes, el creador encarga el escritorio multimonitor de la guarida. Implementado en `B4-B5`; F en el central mantiene el panel grande por elección expresa. Consultar HANDOFF y el paquete B05 actualizado para el candidato y sus capturas. Revisión visual y aprobación de B5 pendientes; este archivo no inicia B6 ni autoriza modelos de armas sin una selección posterior.

# Próximo encargo — B5

> **Estado 2026-12-03:** este prompt ya se ejecutó en la rama `B4-B5`. B5 está INTEGRATION_READY ([paquete](validation/B05/TEST_HANDOFF.md)) y pendiente de validación Codex y aprobación del creador. Se conserva como referencia; no se ha preparado el prompt B6.

B4/H13–H15 aprobado por el creador el **2026-12-03** (D-043) en la rama `B4-B5` (no fusionado en main; ver ROADMAP); candidato funcional C `6e436031876145a82ab5b36b11cdba4d4d694338`, 147 unitarias + 153 de integración. Arquitectura en [ARCHITECTURE](docs/ARCHITECTURE.md#b4-h13h14h15--approved--2026-12-03) y estado en [HANDOFF](docs/HANDOFF.md). **B5 NOT_STARTED:** este prompt se entrega a Claude por encargo expreso del creador; guardarlo no inicia el lote. No ejecutar B6 al terminar B5.

## Prompt B5 — H16–H18: guarida, entregas y equipamiento

Usar tras el encargo expreso del creador. B4 está aprobado (D-043) en la rama `B4-B5`; resuelve sus APIs y su SHA desde el código y la documentación reales, no desde este prompt.

```text
Lee primero AGENTS.md íntegro desde la raíz Godot y cumple su orden de lectura.

Implementa B5 de ALABARDA CYBERPUNK: H16, H17 y H18, exclusivamente.

ROL, LECTURA Y BASE
Eres Claude, responsable de programación. Aplica prompts/_templates/CLAUDE_IMPLEMENT_BATCH.md; Codex validará el candidato exacto y el creador aprobará el resultado. Lee todos los documentos de AGENTS §0, ART_BIBLE y ASSET_REGISTRY íntegros, docs/HANDOFF.md, prompts/BATCH_PROMPTS.md y estos prompts completos:
- prompts/H16_GUARIDA_Y_ORDENADOR_TERMINAL.md
- prompts/H17_ENTREGAS_FISICAS_MONTAJE_Y_USB.md
- prompts/H18_ARSENAL_SELECCION_DE_3_ARMAS_Y_VITRINA.md
Lee también la aprobación de B4 (D-042, D-043), la sección B4 de docs/ARCHITECTURE.md y el código real de guardado, inventario, compras, mejoras, firmware e instalación (scripts/progress, scripts/ui/shop_terminal.gd). Su paquete de validación ya no está en el árbol: consúltalo en Git (`git show c864395:validation/B04/TEST_HANDOFF.md`) si lo necesitas. No deduzcas sus APIs desde este prompt.

Inspecciona git status, código, escenas, Resources, assets y tests reales; conserva cambios ajenos. Haz fetch y actualiza main sin sobrescribir trabajo. Verifica que main contiene B4 aprobado (D-043; el creador lo aprobó sin intento 02 de Codex); registra el SHA completo y crea B5 desde ese main. Si falta esa dependencia, registra el bloqueo sin implementar sistemas de B4 por duplicado. No crear un runtime por lote. Comprueba Godot/Blender/Python y versiones disponibles; sin motor, sus pruebas son NOT_RUN.

OBJETIVO Y ORDEN
H16: guarida explorable con PlayerController compartido, PC/terminal de compras y contratos, pared de armas, vitrina y mesa provisional. Composición industrial habitada con puntos interactuables reconocibles. Abrir/cerrar terminal y volver al FPS con foco/cursor coherentes; interacción por proximidad con F, E sigue siendo curación. Conecta la UI a las transacciones y catálogo validados de B4. Presenta la entrada al contrato mediante el flujo disponible, sin construir el contrato Yakuza H19 ni afirmar que ya existe. Documenta cómo acceder desde la entrada normal F5 y conserva la arena/sector como regresión accesible.

H17: completa compra → cola persistente → timbre → paquete en puerta → recoger/soltar/transportar → mesa → montaje de arma en 3–4 pasos o instalación USB de firmware → disponibilidad/efecto. Comprar por sí solo no equipa el arma ni activa perks. Usa los IDs y transacciones de B4 para que entregar, montar e instalar sean idempotentes, incluso tras guardar/cargar. El firmware instalado permanece activo hasta respec. Resuelve cancelación/reanudación y cierres durante la entrega sin pérdidas ni duplicados, conservando el progreso válido.

H18: arsenal para asignar tres armas cualesquiera disponibles a tres slots libres, sin categorías ni duplicados del mismo modelo (D-027/D-033). No equipar armas pendientes de montaje. Guardar loadout y una ultimate equipada; mostrar firmware realmente instalado sin activarlo desde el arsenal. Vitrina refleja trofeos persistentes y bloqueo del shuriken futuro mediante datos; no conceder la recompensa del boss ni crear shurikens jugables. Los estados de prueba deben estar aislados del progreso real.

DECISIONES Y CONTINUIDAD
Consulta las resoluciones reales de B4 para P-002/P-005. Si sigue pendiente la recuperación de compras entregadas pero no montadas, prepara una propuesta concreta antes de fijar esa política. P-011 conserva pendiente si se puede salir al contrato con menos de tres armas: no lo decidas por intuición. Los slots vacíos deben ser robustos, sin convertirlo en permiso de salida. Reutiliza F para interactuar, nunca E contextual; cualquier binding adicional sin decisión o comportamiento de pausa/foco ambiguo requiere resolver únicamente esa parte. Avanza lo independiente mientras llega la respuesta.

Mantén salud/energía independientes, curación E, energía sin pasiva, baja única, controles y combate aprobados, Aimbot con oclusión y liberación, colisión de cuerpo/paredes y adaptación temporal del arma. Conserva la separación de progreso e intento y el reinicio limpio de seguridad B3. No cambies precios, perks, límites o balance aprobados durante B4 para facilitar la UI.

ARTE Y ARCHIVOS
Reutiliza recursos compatibles del kit y laboratorio H04 tras inspección. GoldSrc-to-Early-Source Cyberpunk D-045 (Early-2000s Cyberpunk / Y2K Techno-Grunge), fidelidad ligeramente superior a Condition Zero e inferior a Source; CRT, herramientas y cableado con más protagonismo que los efectos. Perfil D-019 y HomeVideo D-020 conservan configuración y aprobación histórica limitada; verifica legibilidad en los nuevos terminales, sin asumir aprobación global de cualquier escala. El laboratorio H04 no es una guarida jugable ni sustituye sus colisiones e interacción. Registra procedencia/licencia/modificaciones y THIRD_PARTY_NOTICES antes de incorporar assets nuevos; conserva fallback y exclusiones de Malorian. No inventes aprobaciones visuales.

Integra escenas y sistemas en las rutas productivas compartidas del proyecto, reutilizando la arquitectura B4; define las rutas concretas tras inspeccionarla. Las pruebas permanecen en tests/unit, tests/integration y tests/support, runner tools/run_tests.py a 60 Hz. No recrees B01/B02 ni pruebas H1–H04 retiradas; los paquetes B03/B04 se retiraron del árbol por D-043 (siguen en Git); no los recrees.

FUERA DE ALCANCE
No implementar B6–B8: contrato Yakuza de tres plantas, ascensores, boss, economía de recompensas/objetivos finales, pulido global o release Windows. D-029/D-035/D-038 y remates P-017 siguen pendientes de sus propios encargos. Sin shurikens jugables, extracción F, perks nuevos no aprobados, refactors ajenos ni arte final declarado por iniciativa propia.

PRUEBAS Y CHECKPOINTS
Checkpoint por H16, H17 y H18 con archivos, interfaces, decisiones, tests, dependencias, bugs, estado y commit. Ejecuta check_godot_static.py antes de cada checkpoint y del paquete. Con motor, importa y ejecuta suites/regresiones/F5; usa el runner común y --fixed-fps 60 en suites individuales. Parte del total real aprobado de B4 (147 unitarias y 153 de integración en C `6e43603`), sin inventar sus contadores ni reutilizar PASS sobre código cambiado.

Casos críticos: abrir/cerrar PC, foco/cursor/escape y regreso al FPS; F separado de E; proximidad/oclusión y no compras fuera de interacción; API de compras sin doble cobro; cola y orden de entregas; recoger/soltar/transporte/mesa; montaje de 3–4 pasos, cancelación y reanudación; guardar/cargar en cada estado; instalación USB única y compra sin efecto; recuperación sin pérdida/duplicado; respec sin buffs huérfanos; tres slots libres, rechazo de duplicados/armas no instaladas, persistencia de loadout/ultimate; vitrina bloqueada/desbloqueada con fixtures; continuidad de salud/energía/combate/sigilo en tres dificultades. Usa saves de prueba aislados.

Prepara manuales del creador para recorrido y legibilidad de guarida, entrada/salida de terminal, compra/timbre/transporte/montaje o USB, interrupción y reinicio, arsenal/ultimate/vitrina y vuelta al juego. Headless no demuestra sensaciones, arte, animación ni rendimiento gráfico.

ENTREGA Y ACEPTACIÓN
Actualiza ARCHITECTURE, ASSET_REGISTRY/THIRD_PARTY_NOTICES si procede, DECISIONS, CONTROLS, ROADMAP, VALIDATION y HANDOFF con el estado real. Entrega validation/B05/TEST_HANDOFF.md A–K, TEST_MANIFEST.json, TEST_RESULTS.md, evidence/ y bugs/ cuando proceda según plantillas. C contiene código/datos/tests; P posterior apunta a su SHA completo. Valida manifest --ready contra C limpio y conserva cada intento con comandos/cwd/versiones/exit/recuentos/logs.

Aceptación: guarida y terminal estables; flujo físico compra → entrega → montaje/USB → uso persistente sin pérdidas ni duplicados; loadout libre y vitrina coherentes; críticas PASS sobre el candidato exacto y aprobación manual expresa del creador. CODE_READY no es VALIDATED; INTEGRATION_READY requiere paquete completo. No autoaprobar, mergear a main ni iniciar B6.
```

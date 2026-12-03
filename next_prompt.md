Lee primero `AGENTS.md` íntegro desde la raíz Godot y cumple su orden de lectura.

# Próximos encargos — B4 y B5

B3/H10–H12 aprobado por el creador el **2026-12-02** (D-041), con M-01…M-05 OK. Base funcional: C `3d7885ab1323c0f7711bc75dd320828260747da9`; [aprobación](validation/B03/APPROVAL.md), [validación](validation/B03/TEST_RESULTS.md). B4 partirá del `main` actualizado que contiene el cierre de B3.

**Actualizado 2026-12-03 por petición del creador.** **Estado 2026-12-03: B4 ejecutado e INTEGRATION_READY en la rama `B4-B5` ([paquete](validation/B04/TEST_HANDOFF.md)); B5 BLOCKED (no se ejecuta hasta aprobar e integrar B4).** Este archivo contiene dos prompts listos para entregar a Claude por separado. Guardarlos no inicia los lotes. Orden normal: B4 → validación Codex → aprobación del creador → integración y verificación en main → encargo B5 desde ese main. No ejecutar B5 automáticamente al terminar B4.

## Prompt B4 — H13–H15: persistencia, firmware y economía

```text
Lee primero AGENTS.md íntegro desde la raíz Godot y cumple su orden de lectura.

Implementa B4 de ALABARDA CYBERPUNK: H13, H14 y H15, exclusivamente.

ROL, LECTURA Y BASE
Eres Claude, responsable de programación. Codex validará el candidato exacto y el creador concederá la aprobación final. Aplica prompts/_templates/CLAUDE_IMPLEMENT_BATCH.md. Lee AGENTS.md íntegro y todos los documentos de su §0, docs/HANDOFF.md, docs/PROMPTS_INDEX.md, prompts/BATCH_PROMPTS.md y estos prompts completos:
- prompts/H13_PERSISTENCIA_INVENTARIO_CREDITOS_Y_DIFICULTAD.md
- prompts/H14_FIRMWARE_ARBOL_DE_PERKS_Y_RESPEC.md
- prompts/H15_MEJORAS_FISICAS_DE_ARMAS_Y_CATALOGO_COMERCIAL.md
Antes de afectar interfaces/arte, lee ART_BIBLE y ASSET_REGISTRY íntegros.

Inspecciona git status, implementación, Resources y tests reales; conserva cambios ajenos. Haz fetch, actualiza main sin sobrescribir trabajo y verifica que contiene B3 aprobado (D-041). Registra su SHA completo como base y crea B4 desde ese main; no recrees B3 ni trabajes en main. Comprueba Godot/Blender/Python y versiones reales: no asumas su presencia o ausencia por textos antiguos.

OBJETIVO Y ORDEN
H13: GameState/SaveData versionados separados de RunState; guardado atómico, migración y recuperación ante archivo ausente/corrupto, inventario con IDs estables, créditos y transacciones idempotentes. Iniciales: katana, pistola silenciada y escopeta doble. Fácil/normal/difícil mediante configuración; repetir armas/IA/sigilo en los tres perfiles. Persistir progreso permanente; daño, cadáveres, alarmas y estados de intento se reinician. Conservar compras al morir. Documentar recuperación sin borrar guardados del creador.

H14: firmware con dependencias, compra en créditos, instalación USB y respec completo con reembolso. Comprar no activa efectos; instalar los activa una sola vez y permanecen hasta respec. Sin límite total de perks adquiridas, sin buffs huérfanos al guardar/cargar o reembolsar. Para probar instalación usa fixtures o una interacción provisional integrada; el flujo físico de entregas pertenece a H17.

H15: catálogo configurable de las tres armas no iniciales (rifle silenciado, espada-sierra y revólver) y mejoras físicas por arma, separado del firmware. UI de precio/propiedad/disponibilidad y compras seguras, persistentes, sin doble cobro ni upgrades duplicados. Comprar no entrega/equipa directamente el producto: conserva el estado pendiente para H17. Las iniciales deben permitir seguir jugando sin un bloqueo económico.

DECISIONES PENDIENTES
P-002 sigue abierto: lista, efectos, dependencias y costes de perks; precios, mejoras físicas y economía. H14 exige aprobación de la lista y efectos antes de implementarlos. Doce nodos y ramas REFLEX/ASSAULT/SYSTEM son propuesta. Presenta una propuesta concreta y pide solo las decisiones necesarias; avanza H13 y la infraestructura independiente mientras llega la respuesta. No inventes perks de salud/energía/dash ni cambios de límites para rellenar el catálogo. P-005 requiere concretar estados iniciales y recuperación de guardado; P-001 conserva los números como PROVISIONAL_VALUE / PENDING_PLAYTEST. Una dependencia bloqueada detiene únicamente la funcionalidad afectada y debe quedar registrada.

CONTINUIDAD Y ARCHIVOS
Amplía scenes/main.tscn y scripts/main.gd, con PlayerController compartido. Reutiliza WeaponData/WeaponSlots, HealthComponent/EnergyComponent/ManualHeal, UltimateController, EnemyArchetype/EnemyBrain/SecurityNetwork y Resources existentes; define rutas nuevas tras inspeccionar el repo. Sin runtime, jugador ni carpetas productivas separados por lote. Tests en tests/unit, tests/integration y tests/support; runner tools/run_tests.py.

Conserva salud 0–100 y energía 0–150 independientes, sin energía pasiva; bajas +15 una sola vez, E exclusiva para curar y F interactuar. Ascensor futuro: energía 150 sin tocar HP. Q ultimate, R recarga, clic derecho secundaria, slots 1/2/3 libres con toggle y sin duplicados. Mantén D-034/D-036/D-037: recogidas al slot seleccionado, Aimbot liberable con oclusión, armas atraviesan enemigos, cápsula sólida y pose temporal junto a paredes. Seguridad B3 local reversible/general irreversible durante el intento; reintento limpio.

FUERA DE ALCANCE
No implementar B5–B8: guarida final, timbre/paquetes/montaje físico, arsenal definitivo, contrato Yakuza, ascensores, boss o recompensas finales. D-029/D-035/D-038 (muerte, crosshair/rombo, esqueletos/HUD hacker) y remates P-017 siguen futuros. No reintroducir extracción F. No recrear paquetes B01/B02 ni pruebas H1–H04 retiradas por D-032/D-040. Conserva evidencia B03 y regresiones comunes. Arte/modelos/audio finales y balance final quedan pendientes.

PRUEBAS Y CHECKPOINTS
Checkpoint por H13, H14 y H15: archivos, interfaces, datos, decisiones, tests, dependencias, bugs, estado y commit. Ejecuta tools/pipeline/check_godot_static.py antes de cada checkpoint y del paquete. Sin motor registra NOT_RUN; con motor ejecuta importación, suites y F5, con comandos/cwd/versiones/exit/recuentos/logs reales. Usa el runner actualizado, que fija las suites a 60 Hz (BUG-B3-01); para comandos Godot individuales añade --fixed-fps 60. Regresión base de B3: 92 unitarias y 136 integración; registra el total nuevo real, sin reutilizar esos PASS para código cambiado.

Casos críticos: roundtrip/migración/save ausente/corrupto/escritura interrumpida; créditos no negativos, compra/reembolso repetidos e insuficiencia de saldo; separación progreso/intento; tres dificultades sin modificar progreso; DAG/prerrequisitos de firmware, comprar sin activar, instalación única, respec repetido y reembolso exacto; save/load sin buffs huérfanos; propiedad y mejoras sin duplicados; continuidad del combate/sigilo/seguridad. Usa rutas de guardado aisladas para tests. Prepara manuales reproducibles para comprar, instalar, aplicar/respec, cerrar/reabrir, cambiar dificultad y morir/reintentar.

ENTREGA Y ACEPTACIÓN
Actualiza ARCHITECTURE, DECISIONS si procede, BALANCE_PROVISIONAL, ROADMAP, VALIDATION y HANDOFF con el estado real. Entrega validation/B04/TEST_HANDOFF.md (A–K), TEST_MANIFEST.json, TEST_RESULTS.md, evidence/ y bugs/ cuando proceda, según plantillas. C contiene código/datos/tests; P posterior apunta al SHA completo C. Valida manifest --ready contra un worktree limpio de C y conserva resultados por intento. Actualiza la referencia portable solo para cambios autorizados y revisados.

INTEGRATION_READY exige paquete completo y dependencias resueltas; CODE_READY no equivale a VALIDATED. Codex repite críticas sobre C exacto; solo el creador aprueba. Entrega SHA C/P, pruebas PASS/FAIL/NOT_RUN/BLOCKED, pendientes y pasos de validación. No autoaprobar, mergear a main ni iniciar B5.
```

## Prompt B5 — H16–H18: guarida, entregas y equipamiento

Usar tras el encargo expreso del creador y con B4 aprobado e integrado. Las APIs y el SHA de B4 se resolverán de su entrega real; este prompt no presupone que ya existan.

```text
Lee primero AGENTS.md íntegro desde la raíz Godot y cumple su orden de lectura.

Implementa B5 de ALABARDA CYBERPUNK: H16, H17 y H18, exclusivamente.

ROL, LECTURA Y BASE
Eres Claude, responsable de programación. Aplica prompts/_templates/CLAUDE_IMPLEMENT_BATCH.md; Codex validará el candidato exacto y el creador aprobará el resultado. Lee todos los documentos de AGENTS §0, ART_BIBLE y ASSET_REGISTRY íntegros, docs/HANDOFF.md, prompts/BATCH_PROMPTS.md y estos prompts completos:
- prompts/H16_GUARIDA_Y_ORDENADOR_TERMINAL.md
- prompts/H17_ENTREGAS_FISICAS_MONTAJE_Y_USB.md
- prompts/H18_ARSENAL_SELECCION_DE_3_ARMAS_Y_VITRINA.md
Lee también el paquete de B4 y su aprobación, arquitectura implementada, contratos de guardado, inventario, compras, mejoras, firmware e instalación. No deduzcas sus APIs desde este prompt.

Inspecciona git status, código, escenas, Resources, assets y tests reales; conserva cambios ajenos. Haz fetch y actualiza main sin sobrescribir trabajo. Verifica B4 VALIDATED + APPROVED e integrado; registra el SHA completo y crea B5 desde ese main. Si falta esa dependencia, registra el bloqueo sin implementar sistemas de B4 por duplicado. No crear un runtime por lote. Comprueba Godot/Blender/Python y versiones disponibles; sin motor, sus pruebas son NOT_RUN.

OBJETIVO Y ORDEN
H16: guarida explorable con PlayerController compartido, PC/terminal de compras y contratos, pared de armas, vitrina y mesa provisional. Composición industrial habitada con puntos interactuables reconocibles. Abrir/cerrar terminal y volver al FPS con foco/cursor coherentes; interacción por proximidad con F, E sigue siendo curación. Conecta la UI a las transacciones y catálogo validados de B4. Presenta la entrada al contrato mediante el flujo disponible, sin construir el contrato Yakuza H19 ni afirmar que ya existe. Documenta cómo acceder desde la entrada normal F5 y conserva la arena/sector como regresión accesible.

H17: completa compra → cola persistente → timbre → paquete en puerta → recoger/soltar/transportar → mesa → montaje de arma en 3–4 pasos o instalación USB de firmware → disponibilidad/efecto. Comprar por sí solo no equipa el arma ni activa perks. Usa los IDs y transacciones de B4 para que entregar, montar e instalar sean idempotentes, incluso tras guardar/cargar. El firmware instalado permanece activo hasta respec. Resuelve cancelación/reanudación y cierres durante la entrega sin pérdidas ni duplicados, conservando el progreso válido.

H18: arsenal para asignar tres armas cualesquiera disponibles a tres slots libres, sin categorías ni duplicados del mismo modelo (D-027/D-033). No equipar armas pendientes de montaje. Guardar loadout y una ultimate equipada; mostrar firmware realmente instalado sin activarlo desde el arsenal. Vitrina refleja trofeos persistentes y bloqueo del shuriken futuro mediante datos; no conceder la recompensa del boss ni crear shurikens jugables. Los estados de prueba deben estar aislados del progreso real.

DECISIONES Y CONTINUIDAD
Consulta las resoluciones reales de B4 para P-002/P-005. Si sigue pendiente la recuperación de compras entregadas pero no montadas, prepara una propuesta concreta antes de fijar esa política. P-011 conserva pendiente si se puede salir al contrato con menos de tres armas: no lo decidas por intuición. Los slots vacíos deben ser robustos, sin convertirlo en permiso de salida. Reutiliza F para interactuar, nunca E contextual; cualquier binding adicional sin decisión o comportamiento de pausa/foco ambiguo requiere resolver únicamente esa parte. Avanza lo independiente mientras llega la respuesta.

Mantén salud/energía independientes, curación E, energía sin pasiva, baja única, controles y combate aprobados, Aimbot con oclusión y liberación, colisión de cuerpo/paredes y adaptación temporal del arma. Conserva la separación de progreso e intento y el reinicio limpio de seguridad B3. No cambies precios, perks, límites o balance aprobados durante B4 para facilitar la UI.

ARTE Y ARCHIVOS
Reutiliza recursos compatibles del kit y laboratorio H04 tras inspección. Modern PSX / Retro Industrial Cyberpunk, perfil D-019 y HomeVideo D-020 dentro de su alcance experimental aprobado; verifica legibilidad en los nuevos terminales, sin asumir aprobación global de cualquier escala. El laboratorio H04 no es una guarida jugable ni sustituye sus colisiones e interacción. Registra procedencia/licencia/modificaciones y THIRD_PARTY_NOTICES antes de incorporar assets nuevos; conserva fallback y exclusiones de Malorian. No inventes aprobaciones visuales.

Integra escenas y sistemas en las rutas productivas compartidas del proyecto, reutilizando la arquitectura B4; define las rutas concretas tras inspeccionarla. Las pruebas permanecen en tests/unit, tests/integration y tests/support, runner tools/run_tests.py a 60 Hz. No recrees B01/B02 ni pruebas H1–H04 retiradas; conserva los paquetes/evidencias vigentes según las decisiones del creador.

FUERA DE ALCANCE
No implementar B6–B8: contrato Yakuza de tres plantas, ascensores, boss, economía de recompensas/objetivos finales, pulido global o release Windows. D-029/D-035/D-038 y remates P-017 siguen pendientes de sus propios encargos. Sin shurikens jugables, extracción F, perks nuevos no aprobados, refactors ajenos ni arte final declarado por iniciativa propia.

PRUEBAS Y CHECKPOINTS
Checkpoint por H16, H17 y H18 con archivos, interfaces, decisiones, tests, dependencias, bugs, estado y commit. Ejecuta check_godot_static.py antes de cada checkpoint y del paquete. Con motor, importa y ejecuta suites/regresiones/F5; usa el runner común y --fixed-fps 60 en suites individuales. Parte del total real aprobado de B4, sin inventar sus contadores ni reutilizar PASS sobre código cambiado.

Casos críticos: abrir/cerrar PC, foco/cursor/escape y regreso al FPS; F separado de E; proximidad/oclusión y no compras fuera de interacción; API de compras sin doble cobro; cola y orden de entregas; recoger/soltar/transporte/mesa; montaje de 3–4 pasos, cancelación y reanudación; guardar/cargar en cada estado; instalación USB única y compra sin efecto; recuperación sin pérdida/duplicado; respec sin buffs huérfanos; tres slots libres, rechazo de duplicados/armas no instaladas, persistencia de loadout/ultimate; vitrina bloqueada/desbloqueada con fixtures; continuidad de salud/energía/combate/sigilo en tres dificultades. Usa saves de prueba aislados.

Prepara manuales del creador para recorrido y legibilidad de guarida, entrada/salida de terminal, compra/timbre/transporte/montaje o USB, interrupción y reinicio, arsenal/ultimate/vitrina y vuelta al juego. Headless no demuestra sensaciones, arte, animación ni rendimiento gráfico.

ENTREGA Y ACEPTACIÓN
Actualiza ARCHITECTURE, ASSET_REGISTRY/THIRD_PARTY_NOTICES si procede, DECISIONS, CONTROLS, ROADMAP, VALIDATION y HANDOFF con el estado real. Entrega validation/B05/TEST_HANDOFF.md A–K, TEST_MANIFEST.json, TEST_RESULTS.md, evidence/ y bugs/ cuando proceda según plantillas. C contiene código/datos/tests; P posterior apunta a su SHA completo. Valida manifest --ready contra C limpio y conserva cada intento con comandos/cwd/versiones/exit/recuentos/logs.

Aceptación: guarida y terminal estables; flujo físico compra → entrega → montaje/USB → uso persistente sin pérdidas ni duplicados; loadout libre y vitrina coherentes; críticas PASS sobre el candidato exacto y aprobación manual expresa del creador. CODE_READY no es VALIDATED; INTEGRATION_READY requiere paquete completo. No autoaprobar, mergear a main ni iniciar B6.
```

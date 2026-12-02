Lee primero `AGENTS.md` íntegro desde la raíz Godot y cumple su orden de lectura.

# Siguiente encargo — B4: persistencia, firmware y economía

B3/H10–H12 aprobado por el creador el **2026-12-02** (D-041), con M-01…M-05 OK. Base funcional: C `3d7885ab1323c0f7711bc75dd320828260747da9`; [aprobación](validation/B03/APPROVAL.md), [validación](validation/B03/TEST_RESULTS.md). B4 partirá del `main` actualizado que contiene el cierre de B3.

**B4 sigue NOT_STARTED.** Guardar este prompt no inicia el lote. El creador puede entregar el siguiente texto a Claude cuando decida comenzarlo.

```text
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

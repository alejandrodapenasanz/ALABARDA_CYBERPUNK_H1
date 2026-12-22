# D-087 · Ragdoll de enemigos

## A. Identificación
2026-12-22 · Codex · C `6be092098c24a48f094df29ea948aecfe4853a31` en `B6-B7`. Revisión local autorizada; CODE_READY con pruebas técnicas PASS. Sin merge ni push ni inicio de B8; estados históricos de lote intactos.

## B. Funcionalidad
Ninja, squishy, tirador, tanque y jefe caen mediante física al morir. Transición desde la pose actual, articulaciones limitadas y reacción al impacto. Ninja: 17 cuerpos y katana que se suelta; figuras provisionales: siete cuerpos articulados. Pausa y Dead Eye respetados. Se conservan daño, recompensa única, cadáveres/alarma, victoria y reinicio con F.

## C. Archivos
`scripts/ai/enemy_ragdoll.gd`, `ragdoll_bone.gd`, adaptadores Enemy/NinjaEnemy/YakuzaBoss; DamageInfo/Hitscan/DamageProjectile conservan dirección de contacto. `tests/integration/ragdoll_test.gd`, actualización de ninja_test, `tools/art/ragdoll_probe.gd` y documentación afectada. GLB y `.blend` intactos.

## D. Dependencias
Godot 4.7.2, GdUnit4 6.2.3, API integrada PhysicalBoneSimulator3D/PhysicalBone3D. A-029 reutilizado; atribución/licencia intactas. Sin assets descargados ni cambios al motor físico global.

## E. Automáticas
Estático, importación, 147 regresiones, arranque y dos sondas gráficas PASS. [Resultados](TEST_RESULTS.md), [manifest](TEST_MANIFEST.json), [comandos reales](evidence/final_02/summary.json). Fixtures aislados; guardados preexistentes intactos.

## F. Prueba manual
Ejecutar F5. Al fondo izquierdo está el ninja con consola **NINJA // TEST ENEMY**. Matarlo por delante, detrás y un lateral, durante defensa/ataques; revisar caída, manos, suelo y katana. F reinicia. Pausar con Esc en plena caída y usar Dead Eye. Revisar también enemigos del sector/contrato y muerte del jefe con su victoria.

## G. Regresiones
Salud, combate, IA/percepción de cadáveres, alarmas, defensa, ultimates, pausa, escena principal, contrato/economía y jefe. El agarre D-086 se vuelve a medir mientras el ninja está vivo.

## H. Límites
La física no convierte los greybox en modelos finales. Colisiones solo con el escenario; sin bloqueo al jugador ni apilado entre cadáveres. No se añade daño post mortem, pickup de katana ni muerte del protagonista. Parámetros visuales provisionales. Suites globales y export Windows NOT_RUN en esta revisión.

## I. Revisión del creador
- [ ] Naturalidad/peso de caídas y reposo.
- [ ] Transición de manos/katana desde guardia y ataques.
- [ ] Contactos con escenario y comportamiento en pausa/Dead Eye.

## J. Aceptación
PASS técnico; aprobación visual y de sensaciones pendiente. No se declara APPROVED ni se cierran otros lotes.

## K. Recuperación
Comparar en un worktree de `5f43efc`, anterior a D-087. No resetear el proyecto ni borrar partidas. Los originales y derivados de Blender siguen idénticos; las modificaciones del rig de muerte solo afectan a instancias runtime.

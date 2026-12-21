# D-086 · Ninja de pruebas

## A. Identificación
2026-12-21 · Codex · C `1706d5cb588c74abeb4795da6f079d5f3b2d5f04` en `B6-B7`. Revisión local autorizada; CODE_READY con pruebas técnicas PASS. Sin merge ni push ni inicio de B8.

## B. Funcionalidad
Ninja con rig de 67 huesos preparado en Blender, dedos cerrados sobre la empuñadura y diez clips propios. Guardia, defensa, reacción al bloqueo, caminar/correr, corte descendente, barrido, estocada, impacto y muerte. Ambas manos acompañan la katana. Un enemigo al fondo izquierdo de la arena, reiniciable con F en su consola **NINJA // TEST ENEMY**.

## C. Archivos
`tools/art/prepare_ninja.py`, `art_sources/ninja/`, `resources/characters/ninja/`, `scripts/ai/ninja_enemy.gd`, `scripts/world/ninja_test_range.gd`, `scripts/main.gd`, `scripts/combat/hitscan.gd`, `tests/integration/ninja_test.gd`, `tools/art/ninja_probe.gd`, registro y atribución. Original suministrado conservado y versionado.

## D. Dependencias
Godot 4.7.2, GdUnit4 6.2.3; regeneración con Blender 4.5.3 LTS. A-029 vinrax, CC BY 4.0 según metadatos del GLB; atribución y adaptación documentadas. No se usa el soldado contiguo. [Fuente editable y regeneración](../../../art_sources/ninja/README.md).

## E. Automáticas
Importación, estático, 92 regresiones, arranque y sonda gráfica PASS. [Resultados](TEST_RESULTS.md), [manifest](TEST_MANIFEST.json), [comandos reales](evidence/final_01/summary.json). Fixtures aislados; guardados preexistentes intactos.

## F. Prueba manual
Abrir `project.godot` y ejecutar F5. Ir al fondo izquierdo de la arena. Observar el agarre en reposo y al caminar. Acercarse para provocar combate; disparar cuando levanta la katana y durante el bloqueo. La defensa activa devuelve balas frontales, visibles y esquivables. Atacar por detrás o con melee atraviesa la defensa. Esquivar los tres ataques y aprovechar su recuperación. Matarlo y pulsar F en la consola del ninja para reiniciarlo. Revisar también Esc y Dead Eye.

## G. Regresiones
Combate, armas, defensa previa de la katana del jugador, IA de enemigos, ultimates, escena principal y pausa. Una reflexión por bala; impacto único por ataque y una recompensa por muerte. La cabeza sigue la pose real.

## H. Límites
Solo enemigo de pruebas de la arena; no se añade al contrato. Valores provisionales del squishy, detección reducida a 10 m. Guardia frontal de 120°, preparación 0,16 s, bloqueo 0,85 s, descanso 1,45 s. Sin bloqueo melee/trasero ni homing de la bala. Suites globales y export Windows no ejecutados en esta revisión.

## I. Revisión del creador
- [ ] Aceptar el agarre de ambas manos y los dedos.
- [ ] Aceptar guardia, defensa y tres ataques.
- [ ] Valorar ventanas de defensa/recuperación y reinicio con F.

## J. Aceptación
Pruebas técnicas PASS. El creador conserva aprobación visual, de sensaciones y balance; no se declara APPROVED ni se cierran otros lotes.

## K. Recuperación
Comparar en un worktree de `73ee492`, anterior a D-086. No resetear el proyecto ni borrar partidas. Los originales permanecen sin modificar. El conversor sobrescribe sus derivados; conservar aparte cambios manuales del `.blend` antes de regenerar.

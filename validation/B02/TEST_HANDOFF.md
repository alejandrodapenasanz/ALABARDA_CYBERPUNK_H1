# TEST_HANDOFF — B2 aprobado, historial de transferencia

## A. Identidad y estado

2026-12-02, B2. C **`31d788a96488f9f314e3c40c609255d17261f91b`**, base main `823ca3634b1c08be640453ebced21e9a06befece`, paquete anterior 7743a88. APPROVED por el creador (D-039), entrega 86e478a con este runtime: [fuente](APPROVAL.md). Integración/publicación en main y retirada de B2 autorizadas; los apartados de reproducción inferiores conservan el handoff previo.

## B. Alcance

Conserva H07/H08/H09 y D-034/D-036. D-037 permite recoger/inclinar temporalmente el arma al contacto, liberar giro de cámara y restaurar mount normal al apartarse. No cambia modelos, materiales, escala, clips de ataque, daño ni energía. M-01…M-05 OK del creador sobre la entrega anterior; no se trasladan como ejecución del C nuevo.

## C. Archivos

`scripts/player/weapon_wall_guard.gd`, `tests/gameplay/integration/weapon_wall_test.gd`, baseline runtime. D-037 adapta dos expectativas antiguas de bloqueo angular y añade dos tests (106 integración). Paquete registra decisión, fuente manual, BUG-B2-03 y cierre humano de BUG-B2-01/02.

## D. Dependencias e interfaces

Godot 4.7.2.stable.official.ed1daf0bf, GdUnit4 6.2.3 vendorizado, Python 3.11+ con requirements pipeline. `resting_pose`, `folded_pose`, `_fit_pose` y `_pose_path_clear`: comprobación de destino y barrido de todas las poses animadas; fallback a última pose mundial segura sin frenar cámara. `would_overlap` ahora consulta sin alterar el arma actual. WORLD para arma, WORLD|ENEMY para cápsula; rayos desde cámara intactos.

## E. Automáticas

Desde P: `python -X utf8 tools/pipeline/validate_manifest.py validation/B02/TEST_MANIFEST.json --ready --candidate <worktree limpio C>`. En C: `python -X utf8 tools/gameplay/run_tests.py --godot <console real> --output <evidencia nueva externa>` y `python -X utf8 tools/pipeline/check_godot_static.py`.

PASS real: estático 63 scripts/19 recursos, importación, 68 unitarias, 106 integración, arranque 600 frames, regresiones H1/H03/H04. Todos exit 0; [Intento 05](TEST_RESULTS.md), [summary](evidence/attempt_05/summary.json), [JUnit](evidence/attempt_05/gameplay_integration_reports/report_1/results.xml). Intentos 01–04 conservados.

## F. Manuales

[Fuente](evidence/manual_review_20261202/CREATOR_RESULTS.md): M-01…M-05 OK, M-06 KO en e48fad5 por contexto, sin SHA escrito por el creador. [Retest centrado M-06](CREATOR_CHECKLIST.md): cámara libre, pose temporal/retorno, disparo/recarga/Aimbot junto a paredes, enemigos. No manuales nuevas por Codex.

## G. Regresiones

Se mantienen no penetración en paredes, techo, esquinas y poses animadas; dash/desplazamiento, enemigos/cápsula y daño. Cambia deliberadamente la expectativa de bloquear yaw/pitch por D-037. Se prueban las seis armas, 360° en ambos sentidos con ratón/asistencia y retorno exacto. H1 34/0/1 NOT_RUN headless, H03 8+8, H04 4, control negativo esperado exit 100.

## H. Bugs y límites

[BUG-B2-03](bugs/BUG-B2-03.md): corrección técnica PASS y cierre por aprobación global D-039, sin nuevo desglose manual. BUG-B2-01/02 cerrados por M-01/M-02/M-05 humanos. Headless no acredita aspecto, comodidad ni rendimiento gráfico; pose recogida provisional. Los OK previos conservan su candidato; la aceptación de esta adaptación procede de D-039.

## I. Revisión del creador

El creador concede aprobación global D-039 tras la entrega de la corrección. El checklist se conserva para reproducción/regresión; no exige reabrir el lote ni acredita nuevos pasos manuales ejecutados por Codex.

## J. Aceptación

Automáticas críticas PASS; aprobación expresa del creador D-039 y merge/publicación/retirada de rama autorizados. D-029/D-035/D-038 y presentación final de ultimates quedan futuros. B3 requiere encargo propio.

## K. Recuperación

Versión anterior C e48fad5 / P 7743a88; main 823ca363. Recuperar en worktree separado. Un revert de D-037 solo por petición del creador, con candidato y pruebas nuevos; conservar evidencia y no reset/clean/force-push.

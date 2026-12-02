# BUG-B3-01 — reloj variable en el ejecutor headless

**2026-12-02 · corregido técnicamente en `a57f41d394afdb37c8279821a14e799ed0c12e75`.** Afecta reproducibilidad de tests; gameplay y aserciones intactos. **CERRADO:** repetición final en main `ae7dbad27c5b83985db9a05c8d69c74d90463aff` PASS (92+136, importación y smoke); [evidencia](../evidence/closure_20261202/main_attempt_02/summary.json).

## Reproducción y evidencia

Primer merge `5eba36f397bc037cc3ceafa4016c0a82c04c5200`, runtime idéntico a C `3d7885ab1323c0f7711bc75dd320828260747da9`: importación, 92 unitarias y smoke PASS; integración **FAIL exit 100**, 135 casos escritos en JUnit, 1 fallo, 0 errores/omitidos; el sexto caso de stealth no llega a ejecutarse por fail-fast. No se declaran 136 ejecutados. [Intento fallido completo](../evidence/closure_20261202/main_attempt_01/summary.json).

`test_reacquisition_during_search_and_new_clue_cancels_it`, línea 207: esperaba distancia menor que 14.513357 y obtuvo 15.063582. La prueba avanza lógica con `step(1/60)` desde process_frame; `move_and_slide()` usa el delta de ese frame para desplazar. Con frame variable, lógica y desplazamiento no representan el mismo intervalo. [Implementación oficial de Godot](https://raw.githubusercontent.com/godotengine/godot/master/scene/3d/physics/character_body_3d.cpp), función move_and_slide; la referencia upstream apoya el diagnóstico, no sustituye la reproducción en Godot 4.7.2.

El mismo suite de seis tests, sin modificarlo: variable PASS al aislarlo (intermitencia), **fixed-fps 240 FAIL en la misma aserción** (12.811296 esperado, 13.158782 observado), **fixed-fps 60 PASS 6/6**. [Diagnóstico, argv y logs](../evidence/closure_20261202/stealth_clock_probe/fixed_240.json), [60 Hz](../evidence/closure_20261202/stealth_clock_probe/fixed_60.json).

## Corrección y regresión

`tools/run_tests.py` añade `--fixed-fps 60` a las suites, alineado con los pasos explícitos a 60 Hz. No modifica Enemy, física del juego, fixtures, aserciones, tolerancias ni recuentos. El smoke ya usaba ese reloj. En gameplay los enemigos se procesan desde `_physics_process`; esta corrección afecta solo al lanzamiento de tests headless.

Nuevo C2 limpio antes/después, mismo runner normal: **92/92 + 136/136 PASS**, importación y smoke PASS, exit 0. [Evidencia](../evidence/closure_20261202/clock_fix_c/summary.json), [auditoría](../evidence/closure_20261202/clock_fix_audit.json). Se conserva la aprobación humana sobre el gameplay idéntico; no se inventa una nueva prueba manual. El candidato original y todos sus resultados siguen en el historial.

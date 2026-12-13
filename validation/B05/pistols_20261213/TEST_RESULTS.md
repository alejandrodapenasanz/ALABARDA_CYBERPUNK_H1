# D-062 · Resultados técnicos

13 de diciembre de 2026 · Codex en `B6-B7`. C `cafa4adc698863871f0f01272d960ee1b5c90fd5`. Windows 11, Godot 4.7.2 estable, GdUnit4 6.2.3, OpenGL Compatibility, RTX 4050 Laptop. Proyecto principal con importaciones locales previas y paquetes originales locales. Partidas de prueba aisladas. [Manifest y comandos desde la raíz](TEST_MANIFEST.json).

## Incidencias y corrección

- En la inspección inicial la muñeca se estrechaba al torcerse y la pose común dejaba parte de los dedos dentro de la malla. Blender 4.5.3 LTS regeneró A-008 con `tools/art/prepare_weapon_arms.py` y Blender 5.3.1 regeneró la comparativa con `tools/art/render_pistol_grips.py`. Ambos salieron con código 0. La primera aproximación de cámara recortaba la Heavy durante el retroceso. Se corrigió el encuadre y se mantuvo el de la Hudson.
- Una primera captura auxiliar dejó recursos activos al cerrar. El diagnóstico definitivo libera la escena antes de salir. Los dos diagnósticos gráficos definitivos terminaron sin errores.
- En `8285901` pasaron importación, unitarias y arranque. [Integración](evidence/integration_8285901.xml) salió con código 100, un caso fallido de 225. En `test_pickup_rejects_duplicate_busy_dead_and_wall_without_losing_loadout`, al sustituir la pistola por el fusil frente a una pared se aceptaba la postura plegada. Se limita el uso de esa alternativa en la recogida y el cambio a contactos con el suelo mirando hacia abajo. Se conserva la adaptación al girar con el modelo ya equipado. [Repetición de weapon_slots_test y main_scene_test](evidence/focused.xml), 23 de 23, código 0. Las pruebas permanecen intactas.

## Repetición en cafa4ad

| Comprobación | Resultado | Evidencia |
|---|---|---|
| Análisis estático | PASS · 139 scripts y 34 recursos · salida 0 | [Análisis y avisos](evidence/static.json) |
| Godot, importación | PASS · salida 0 | [Importación](evidence/candidate/import.json) |
| Unitarias | PASS · 193 de 193 · salida 0 | [JUnit](evidence/candidate/unit.xml) |
| Integración | PASS · 225 de 225 · salida 0 | [JUnit](evidence/candidate/integration.xml) |
| Arranque | PASS · 600 fotogramas · salida 0 | [Slot de prueba](evidence/candidate/game_smoke.json) |
| Tres pistolas | PASS · 1280 × 720, 60 FPS fijos · salida 0 | [Mediciones](evidence/report.json) |
| Beretta | PASS · recuperación, bloqueo, recarga automática y cámara · salida 0 | [Informe](evidence/beretta_reload.json) |

La anchura proyectada de la malla de la corredera en reposo fue de 171,9 px en la Heavy, 114,7 px en la Beretta y 101,1 px en la Hudson. Es una medida de pantalla bajo la cámara del juego. En los 24 fotogramas de cada disparo las tres correderas permanecieron en pantalla. El guante conservó la misma escala global en los tres slots.

La [salida de integración](evidence/candidate/integration.stderr.log) conserva avisos de sincronización de aristas de navegación. Sin errores de motor detectados por el runner. El ejecutable exportado y el rendimiento no se probaron. [Aprobación visual pendiente del creador](TEST_HANDOFF.md).

# D-066 · Resultados técnicos

13 de diciembre de 2026 · Codex en `B6-B7`, C `edd39727e9cf22aea15be164921e51f49d4cb2a6`. Windows 11, Godot 4.7.2, GdUnit4 6.2.3 y OpenGL Compatibility en RTX 4050 Laptop. [Comandos desde la raíz](TEST_MANIFEST.json). Partidas temporales y arranque con slot de prueba independiente.

## Modelo y recogida

Blender 4.5.3 LTS y SourceIO 6.1.0 regeneraron los GLB con `tools/art/prepare_revolver_eotech.py`. El conversor terminó con salida 0 y avisos del exportador sobre varios nodos de imagen por textura. Se conservaron las fuentes, los hashes de movimiento, la vinculación de A-008 y la lista de 19 clips con 44 huesos. Se comprobaron los hashes de los dos archivos contra el [inventario](../../../resources/local_experiments/revolver_eotech/conversion.json).

En la primera versión ampliada la prueba de animaciones pasó. La [recogida mirando al suelo](evidence/primer_intento.json) falló al quedar el modelo plegado y fuera de pantalla. Se había aplicado la traslación de guardado a la caja de todas las animaciones. Se conserva esa caja para el movimiento completo y se traslada solo la caja del primer fotograma de `idle1` al guardar, tal como hace la pista de Godot. Las pruebas cubren la recogida a 45°, la vuelta a la posición normal, las poses junto a paredes y el ciclo de guardar y sacar.

## Pruebas

| Comprobación | Resultado | Evidencia |
|---|---|---|
| Análisis | PASS · 142 scripts y 35 recursos | [Registro](evidence/static.json) |
| Importación | PASS | [Registro](evidence/candidate/import.json) |
| Unitarias | PASS · 194 de 194 | [JUnit](evidence/candidate/unit.xml) |
| Integración | PASS · 232 de 232 | [JUnit](evidence/candidate/integration.xml) |
| Arranque | PASS · 600 fotogramas | [Registro](evidence/candidate/game_smoke.json) |
| Ajustes, pausa, paredes y slots | PASS · 52 casos previos incluidos en las suites | [JUnit](evidence/focused.xml) |
| Interacción con las siete miniaturas y el teclado | PASS · comprobación auxiliar con entradas simuladas | [Registro](evidence/controls.json) |
| Mira, pantalla de pausa y centrado | PASS · 1280 × 720, 1600 × 900 y 1920 × 1080 | [Mediciones](evidence/report.json) |
| Animaciones del revólver | PASS · 19 clips, 44 huesos, recarga y recuperación | [Registro](evidence/revolver/probe.json) |
| Recogida y visibilidad del revólver | PASS · modelo y manos visibles en ambas poses | [Registro](evidence/pickup/probe.json) · [Mirando abajo](evidence/pickup/revolver_pickup_down.png) · [Al levantar la vista](evidence/pickup/revolver_idle.png) |

Salidas 0 en las comprobaciones finales. Se conservan los [avisos de navegación](evidence/candidate/integration.stderr.log). El runner no detectó errores de motor. Sin exportación ni medición de rendimiento. [Aprobación visual pendiente del creador](TEST_HANDOFF.md).

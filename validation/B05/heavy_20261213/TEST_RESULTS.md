# D-064 · Resultados técnicos

13 de diciembre de 2026 · Codex en `B6-B7` · C `fdb763c0f26cfffe543ae098dc58d68359eb1925`. Windows 11, Godot 4.7.2, GdUnit4 6.2.3, OpenGL Compatibility, RTX 4050 Laptop. Proyecto con recursos locales y partida de prueba aislada. [Comandos desde la raíz](TEST_MANIFEST.json).

## Modelo y encuadre

Blender 5.3.1 regeneró solo la Heavy con `tools/art/prepare_pistols.py -- --heavy-only` y renderizó las poses 1 y 48 con `render_pistol_grips.render_row`. Salidas 0. La comparación con `fe0fd88` registra [las proporciones, los índices, las UV y las siete animaciones](evidence/geometry.json). En ambos GLB se conservan tres normales nulas de una cara casi sin área en la zona inferior original. Las demás normales son unitarias. La primera comprobación que exigía todas las normales unitarias detectó esta particularidad previa.

En la primera ejecución con 60° se detectó que [la Beretta sobrepasaba la pantalla](evidence/before_beretta_60.png) por 25 px durante el retroceso. [Informe previo](evidence/before_beretta_60.json). Se elevó su pose por debajo de 65°. [Corrección a 60°](evidence/fov60/BERETTA_M9_recoil.png). La prueba de alternancia de ajustes comprueba que la mano y el volumen de contacto recuperan la posición inicial al volver a los ajustes anteriores.

## Pruebas sobre el candidato

| Comprobación | Resultado | Evidencia |
|---|---|---|
| Análisis | PASS · 140 scripts y 34 recursos | [Avisos](evidence/static.json) |
| Importación | PASS | [Registro](evidence/candidate/import.json) |
| Unitarias | PASS · 193 de 193 | [JUnit](evidence/candidate/unit.xml) |
| Integración | PASS · 228 de 228 | [JUnit](evidence/candidate/integration.xml) |
| Arranque | PASS · 600 fotogramas | [Registro](evidence/candidate/game_smoke.json) |
| Tres pistolas a 1280 × 720 y 60 FPS fijos | PASS · cinco campos de visión | [60°](evidence/fov60/report.json) · [65°](evidence/fov65/report.json) · [70°](evidence/fov70/report.json) · [75°](evidence/report.json) · [100°](evidence/fov100/report.json) |

Salidas 0. En las primeras ejecuciones a 70° y 100° la ventana se cerró antes de generar el informe. La segunda dejó un aviso de recursos sin liberar. Se repitieron ambas fuera del escritorio visible hasta obtener los informes completos. Las tres correderas permanecieron en pantalla y se detectó un casquillo por disparo. A 75° de campo de visión la anchura proyectada de la corredera de la Heavy pasó de 171,9 a 188,2 px. La cámara, la Beretta y la Hudson conservaron sus medidas a 75°. La comprobación previa específica de los slots también pasó [17 de 17](evidence/focused.xml).

Blender 4.5.3 LTS compuso los vídeos a 20 FPS con las capturas del juego a 60 FPS. La [salida de integración](evidence/candidate/integration.stderr.log) conserva avisos de navegación. Sin errores de motor detectados en el conjunto final. Sin exportación ni pruebas de rendimiento. [Aprobación visual pendiente](TEST_HANDOFF.md).

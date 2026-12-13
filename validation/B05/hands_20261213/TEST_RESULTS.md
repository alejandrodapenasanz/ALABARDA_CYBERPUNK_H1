# D-063 · Resultados técnicos

13 de diciembre de 2026 · Codex en `B6-B7` · C `fe0fd88d29000b30ba3717f2c3e0103b8fa10201`. Windows 11, Godot 4.7.2, GdUnit4 6.2.3, OpenGL Compatibility, RTX 4050 Laptop. Proyecto con recursos locales y partida de prueba aislada. [Comandos desde la raíz](TEST_MANIFEST.json).

Antes del commit se corrigió la inferencia de tipo de `bare` con una declaración explícita de tipo booleano. [Las 24 pruebas específicas](evidence/focused.xml) pasaron tras la corrección.

| Comprobación | Resultado | Evidencia |
|---|---|---|
| Análisis | PASS · 140 scripts y 34 recursos | [Avisos](evidence/static.json) |
| Importación | PASS | [Registro](evidence/candidate/import.json) |
| Unitarias | PASS · 193 de 193 | [JUnit](evidence/candidate/unit.xml) |
| Integración | PASS · 227 de 227 | [JUnit](evidence/candidate/integration.xml) |
| Arranque | PASS · 600 fotogramas | [Registro](evidence/candidate/game_smoke.json) |
| Tres pistolas | PASS · 1280 × 720, 60 FPS fijos | [Mediciones](evidence/report.json) |
| Materiales | PASS · siete armas y ambos estados del filtro | [Inspección auxiliar](evidence/hands.json) |

Salidas 0. En 24 fotogramas se registró un casquillo por disparo, en el campo de visión durante 19 fotogramas en la Beretta, 20 en la Heavy y 22 en la Hudson. Se comprobó la escala de la mano y el movimiento de la corredera sin alterar la cámara. Vídeo compuesto en Blender 4.5.3 LTS a 20 FPS con pausas entre modelos.

Se conservan [avisos de navegación](evidence/candidate/integration.stderr.log). Sin errores de motor detectados por el runner. Exportación, rendimiento y aprobación artística pendientes. [Entrega](TEST_HANDOFF.md).

# D-065 · Resultados técnicos

13 de diciembre de 2026 · Codex en `B6-B7`. Código del juego `a08fabe65f249c91b4a55c8a2c2d5e52bed69e0d`. Windows 11, Godot 4.7.2, GdUnit4 6.2.3, OpenGL Compatibility, RTX 4050 Laptop. [Comandos desde la raíz](TEST_MANIFEST.json). Se usaron partidas temporales y un slot independiente para el arranque.

## Integración

Los siete archivos suministrados de [A-028](../../../docs/ASSET_REGISTRY.md) coinciden por bytes con los del ZIP local y los del addon instalado. Godot añadió identificadores de scripts. La escena heredada reemplaza la etiqueta «+» del HUD. El script de la escena restablece los trazos al detenerse porque la función del addon 1.2.1 omite los desplazamientos de valor cero.

| Comprobación | Resultado | Evidencia |
|---|---|---|
| Análisis | PASS · 142 scripts y 35 recursos | [Registro](evidence/static.json) |
| Importación | PASS | [Registro](evidence/candidate/import.json) |
| Unitarias | PASS · 194 de 194 | [JUnit](evidence/candidate/unit.xml) |
| Integración | PASS · 230 de 230 | [JUnit](evidence/candidate/integration.xml) |
| Arranque | PASS · 600 fotogramas | [Registro](evidence/candidate/game_smoke.json) |
| Ajustes y pausa, prueba previa | PASS · 18 de 18, incluidos en las suites | [JUnit](evidence/focused.xml) |
| Controles de pausa, comprobación auxiliar con entradas simuladas | PASS · ratón, Tab, flechas y Esc | [Registro](evidence/controls.json) |
| Centrado y vista previa | PASS · tres resoluciones | [Mediciones](evidence/report.json) |

Salidas 0. La integración conserva [avisos de sincronización de navegación](evidence/candidate/integration.stderr.log). El runner no detectó errores de motor.

## Capturas

En una [primera ejecución sobre el candidato](evidence/previous_size.json) se leyó una imagen de 1280 × 720 antes de completar el cambio a 1920 × 1080. Se corrigió únicamente la comprobación gráfica en `1bda861635a56e38f89eace133cebb4a8fcaed30`. [Análisis repetido](evidence/static_probe.json). La prueba espera ahora las dimensiones reales y rechaza una resolución distinta a la solicitada. Se repitió la captura con el mismo código del juego y se verificaron también las cabeceras PNG.

| Resolución | Centro en píxeles | Resultado |
|---|---|---|
| 1280 × 720 | 640, 360 | [Cian con filtro PSX](evidence/hud.png) y [verde sin filtro](evidence/custom.png) |
| 1600 × 900 | 800, 450 | [Verde](evidence/1600.png) |
| 1920 × 1080 | 960, 540 | [Verde](evidence/1920.png) |

La mira del juego desaparece al abrir los paneles. La pestaña [Mira](evidence/menu.png) tiene su propia vista previa sobre dos fondos. Sin exportación ni medición de rendimiento. [Aprobación visual pendiente del creador](TEST_HANDOFF.md).

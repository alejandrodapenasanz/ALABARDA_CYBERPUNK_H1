# Resultados D-056 y D-057 · Beretta M9

12 de diciembre de 2026 · Codex · B5, revisión de H18 en `B6-B7`. C esperado y probado `33d34a92178e5f783a92c861ddf06abe0c4e2551`. P corresponde al commit que contiene este informe. [Copia limpia antes y después](evidence/candidate/candidate_audit.json) en `C:/dev/ALABARDA_BERETTA_D057_C_33d34a9`. [Manifest](TEST_MANIFEST.json) y [entrega](TEST_HANDOFF.md).

Windows 11 10.0.26300, Godot 4.7.2.stable.official.ed1daf0bf, GdUnit4 6.2.3, Compatibility OpenGL 3.3, NVIDIA RTX 4050 Laptop 621.24, 1280 × 720, 60 FPS fijos para el probe. Python 3.13.15, Blender 5.3.1 6dba84d904e6 y Cycles. El convertidor externo usó NumPy 2.5.5 y Pillow 13.0.0. Los JSON de cada caso de Godot incluyen el comando literal, directorio y hora. Los límites de ejecución se indican en el manifest.

| Prueba | Código | Resultado | Evidencia |
|---|---:|---|---|
| B5-STATIC | 0 | PASS, 138 scripts y 34 recursos, sin errores nuevos | [Análisis](evidence/candidate/static_candidate.json) |
| B5-IMPORT | 0 | PASS, motor sin errores | [Comando](evidence/candidate/import.json) |
| B5-UNIT | 0 | PASS 193/193 en 5,121 s | [JUnit](evidence/candidate/unit_reports/report_1/results.xml) |
| B5-INTEGRATION | 0 | PASS 224/224 en 136,768 s | [JUnit](evidence/candidate/integration_reports/report_1/results.xml) |
| B5-SMOKE | 0 | PASS, 600 fotogramas con un slot aislado | [Arranque](evidence/candidate/game_smoke.json) |
| B5-PSX | 0 | PASS, cámara estable, movimiento continuo y recarga | [Medición](evidence/candidate/graphics/report.json) · [Captura](evidence/candidate/graphics/recoil.png) |
| B5-BLENDER | 0 | PASS, siete acciones y 45 poses de control sobre el archivo de C | [Informe](evidence/blender/animation_report.json) · [Render](evidence/blender/blender_final.log) |
| Metadatos | 0 | PASS, SHA de C y árbol limpio con `--ready` | [Validación](evidence/candidate/ready.json) |
| B5-VISUAL | — | NOT_RUN por el creador | [Checklist](TEST_HANDOFF.md) |

## Veredicto técnico

El probe mide 24 fotogramas en primera persona. Con D-054, la proyección del extremo trasero de la corredera se desplaza hasta 88,18 px respecto a su posición cerrada con la misma inclinación. La punta del modelo asciende 58,77 px respecto al reposo. La pose trasera dura **cinco fotogramas consecutivos** en la captura a 60 FPS. Al terminar el cargador se reproduce `reload_empty`, la corredera permanece atrás al comienzo y vuelve a reposo al terminar. El retroceso es visual. El informe de Godot registra el atlas de 2110 × 740.

La [auditoría de arte](evidence/audit.json) coteja C con D-056. Misma geometría, UV, normales, tres imágenes incrustadas, ocho nodos y modelo estático. Cambian `shoot`, `shootlast`, `idle_empty` y `reload_empty`. Las siete duraciones y los eventos de sonido coinciden. Los 50 archivos originales del pack y cuatro importaciones locales ajenas a esta revisión permanecen intactos. Se comprobó el SHA del archivo Blender renderizado contra el de C. Los renders de autoría se ejecutaron en el proyecto principal antes de crear la copia limpia.

[Vídeo](Beretta_M9.mp4) montado en Blender con recortes de los fotogramas de Godot, repetidos a velocidad real y a un cuarto de velocidad. Las pausas entre repeticiones son de montaje. El tramo lateral reproduce los 120 fotogramas de Blender a 24 FPS. PowerShell devolvió 1 al redirigir una advertencia de una propiedad obsoleta del secuenciador. El [registro](evidence/blender/video.log) llega al fotograma 660. Al reabrir el MP4 se verificaron 660 fotogramas a 60 FPS y se decodificaron los fotogramas 20, 235, 455 y 660. El [comparador](comparar.html) usa imágenes de la misma vista por pareja.

## Correcciones y repetición

- D-056, 11 de diciembre. En la primera captura de referencia el probe esperaba 40 fotogramas para comprobar el bloqueo. La recarga ya había empezado y el [caso falló](evidence/before/report.json). Se corrigió el momento de observación y se verificó la recarga por separado. [C anterior](evidence/textures_d056/candidate_audit.json) `cafc0e6`, [193 + 223 PASS](evidence/textures_d056/summary.json) y [probe PASS](evidence/textures_d056/report.json). Las primeras pruebas de alineación se corrigieron antes de C. Los renders de [antes](evidence/textures_d056/blender_before.png) y [después](evidence/textures_d056/blender_after.png) documentan la revisión de textura.
- D-057, preparación previa al commit. El recuento total ocultaba una vuelta a reposo en el [fotograma 6](evidence/transition_bug/motion_06.png). La prueba de continuidad [falló](evidence/transition_bug/report.json) con dos fotogramas consecutivos. La máquina compartida conserva ahora la pose al entrar en recuperación. Caso corregido en C, [fotograma 6 final](evidence/candidate/graphics/motion_06.png), 15/15 casos de combate en el intento enfocado y suite íntegra en la tabla. La cámara de inspección de Blender se ajustó para encuadrar todo el recorrido.
- La [primera auditoría D-056](evidence/textures_d056/asset_audit.json) coincidía con los tres archivos locales de guardado y opciones. La repetición posterior falló por un cambio en `settings.cfg` anterior a las pruebas finales de D-056. Origen sin determinar. Se preservó el archivo y se verificó que no volvió a cambiar durante D-057. El progreso y su copia coinciden con la instantánea inicial. El probe usa un fixture aislado.
- Sin fallos, errores ni omisiones de GdUnit4. Persisten los avisos de configuración de los casos negativos y de sincronización de navegación ya presentes en D-056, junto a avisos estáticos heredados. Sin pruebas de rendimiento ni exportación Windows en esta revisión.

## Validación del creador

INTEGRATION_READY. La legibilidad, el agarre y la intensidad del movimiento quedan pendientes de valoración visual. Sin aprobación, publicación, merge ni inicio de otro lote.

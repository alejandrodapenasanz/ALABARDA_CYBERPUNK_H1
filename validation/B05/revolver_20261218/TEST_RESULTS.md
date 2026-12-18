# D-084/D-085 · Resultados

18 de diciembre de 2026 · C `dfb235fbfee736ec90b15d2fd3b9e6b5a618df69` · Windows, Godot 4.7.2, Blender 4.5.3 LTS, GdUnit4 6.2.3. [Entorno/comandos reales](evidence/attempt_03/summary.json).

| Comprobación | Resultado |
|---|---|
| Conversión Blender | PASS, exit 0; brazos separados, pulgar articulado y dos discos traseros retirados (52 caras) |
| Auditoría del GLB | PASS: 44 huesos y 19 clips; claves ajenas al pulgar idénticas, fuentes/escala/encuadre/límites conservados; un solo disco sightdot en ambos GLB |
| Análisis estático | PASS: 151 scripts, 35 recursos, cero errores; avisos previos conservados |
| Importación Godot | PASS |
| Regresiones de armas/slots/paredes | PASS: 45 casos, cero fallos, errores u omisiones; detalle {'weapons': 11, 'weapon_slots': 18, 'weapon_wall': 16} |
| Sonda de revólver | PASS: 44 huesos, 19 clips, derecha al disparar y en reposo, izquierda en recarga; interrupción, munición y Overdrive |
| Sonda de recogida | PASS: F mirando al suelo, mano/arma visibles, montaje restaurado, guardar/sacar |
| Arranque | PASS: 600 fotogramas, slot de prueba |
| Guardado real | 3 archivos preexistentes idénticos por SHA-256 antes/después |
| Suites globales, export Windows | NOT_RUN; alcance local cubierto por las regresiones afectadas |
| Aprobación visual | NOT_RUN; pendiente del creador |

Se prueba el árbol versionado de C sin diferencias. Existe un GLB NPC sin seguimiento aportado por el usuario dentro de `assets/` (excluida de importación por `.gdignore`); no participa en el runtime ni se modifica. Los resultados no se atribuyen al commit posterior del paquete.

Intento 01 sobre `464f3c7`: 45 regresiones, recogida y arranque PASS; sonda de revólver FAIL en la expectativa de una sola mano tras interrumpir una recarga vacía. El jugador reinicia esa recarga automáticamente, por lo que la izquierda seguía visible correctamente. Se conserva el fallo. La sonda corregida comprueba tanto ese reinicio como la cancelación de una recarga parcial (5 cartuchos), que sí debe volver a una mano. Intento 02 sobre `648941a`: todo PASS para D-084. Intento 03 sobre C incorpora D-085: todo PASS.

La primera comparación del GLB exigía identidad binaria fuera de las dos rotaciones editadas; el exportador introduce redondeo de coma flotante en los otros canales del pulgar. La auditoría final mide ese redondeo y exige menos de 0,000001, además de identidad binaria en todos los canales ajenos al pulgar. Se conservan ambas comparaciones. La sonda de revólver hace invulnerable al jugador de prueba para que el daño de la arena no tape la mano con glitch; el juego normal no cambia.

La captura de guardados del runner en el intento 01 apuntó a una carpeta incorrecta; sus diccionarios vacíos no constituyen prueba. En los intentos 02 y 03 se usa la ruta real `ALABARDA -- Cyberpunk/saves`; los hashes finales están en `attempt_03/summary.json`, `saves_before.json` y `saves_after.json`. El slot del arranque queda separado del progreso real.

[Auditoría](evidence/asset_audit_d085.json) · [Estático](evidence/static.json) · [Agarre](evidence/attempt_03/pickup/revolver_idle.png) · [Recarga](evidence/attempt_03/revolver/gameplay_reload.png).

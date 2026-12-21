# D-086 · Resultados del ninja

2026-12-21 · C `1706d5cb588c74abeb4795da6f079d5f3b2d5f04` · `B6-B7`. CODE_READY; aprobación visual pendiente. [Comandos, entorno, cwd y códigos de salida](evidence/final_01/summary.json).

| Comprobación | Resultado |
|---|---|
| Blender 4.5.3 LTS | PASS: normalización, pesos de dedos, diez clips y vínculo de la mano de apoyo al arma; fuente editable conservada |
| Estático | PASS global (155 scripts, 35 recursos), y PASS final de los seis scripts afectados; sin errores, avisos previos de orden en main |
| Importación Godot 4.7.2 | PASS |
| Regresiones afectadas | PASS: 92 casos, cero fallos, errores u omisiones |
| Gráficos reales | PASS: 67 huesos, diez clips; agarre, defensa, rebote por impacto en cabeza y pausa |
| Arranque | PASS: 600 fotogramas, slot aislado |
| Guardados preexistentes | SHA-256 idénticos antes/después, registrados en summary.json |
| Suites globales y export Windows | NOT_RUN; revisión local con regresiones afectadas |
| Aprobación artística / balance | NOT_RUN, reservada al creador |

Desglose: ninja 8, enemy 13, combat 15, weapons 11, deflect 6, ultimates 18, main_scene 9, pause_menu 12.

La sonda muestrea 31 instantes por clip y las transiciones desde guardia. Desviación máxima respecto al agarre de referencia: izquierda 0.0007 mm, derecha 7.840 mm contando transiciones. No es una aprobación estética. Las capturas usan la escena F5 con guardado aislado y jugador invulnerable para evitar que el glitch de daño tape la pose; no cambia el juego normal.

Se conservan fallos preliminares sin atribuirles este C: tipado de una variable del test, ventana de simulación insuficiente para completar tres ataques y separación de la mano de apoyo en los cortes rápidos. Se corrigieron los dos errores de preparación de pruebas; para el agarre se añadieron pesos de dedos, se vinculó la muñeca derecha al hueso del arma y se conservaron claves a 120 Hz sin reducción. La ejecución final es independiente, sobre el árbol versionado sin diferencias.

[Guardia](evidence/final_01/graphics/guard.png) · [Agarre](evidence/final_01/graphics/grip.png) · [Defensa](evidence/final_01/graphics/defense.png) · [Rebote](evidence/final_01/graphics/parry.png).

# D-087 · Resultados del ragdoll

2026-12-22 · C `6be092098c24a48f094df29ea948aecfe4853a31` · `B6-B7`. CODE_READY; aprobación visual pendiente. [Comandos, entorno, cwd y códigos de salida](evidence/final_02/summary.json).

| Comprobación | Resultado |
|---|---|
| Estático | PASS: 11 scripts afectados, cero errores/avisos |
| Importación Godot 4.7.2 | PASS |
| Regresiones afectadas | PASS: 147 casos, cero fallos, errores u omisiones |
| Ragdoll en ventana real | PASS: tres direcciones/poses, caída acotada, suelo, reposo, pausa, tres arquetipos y jefe |
| Regresión visual técnica D-086 | PASS: agarre vivo, clips, defensa y rebote |
| Arranque | PASS: 600 fotogramas, slot aislado |
| Guardados preexistentes | SHA-256 iguales antes/después en summary.json |
| GLB y fuente Blender | Sin cambios respecto a D-086; hashes registrados |
| Suites globales/export Windows | NOT_RUN; regresiones afectadas de esta revisión local |
| Aprobación artística / balance | NOT_RUN, reservada al creador |

Desglose: health_component 17, ragdoll 9, ninja 8, enemy 13, boss 11, boss_game 4, security 8, combat 15, deflect 6, ultimates 18, main_scene 9, pause_menu 12, contract 13, contract_economy 4.

Los nueve casos nuevos usan fotogramas físicos reales: transición desde ataque, manos y arma, caída estable, impactos opuestos, plataforma/pared, Dead Eye, tres arquetipos/jefe, destrucción de cuerpos al reiniciar, ocho poses de combate y coincidencia de pose renderizada con cuerpos físicos. Conservan pruebas de combate, crédito único de baja, cadáveres/alarma, victoria y guardado. La prueba de render compara huesos durante `modification_processed`, antes de que Godot restaure las poses de animación.

Las capturas usan la escena F5 con guardado aislado, jugador invulnerable y cámara de inspección. No alteran el gameplay normal ni constituyen aprobación estética. [Ninja tras ataque](evidence/final_02/graphics/side_attack_close.png), [caída frontal](evidence/final_02/graphics/front_guard_045.png), [otros enemigos y jefe](evidence/final_02/graphics/greybox_after.png).

## Fallos preliminares conservados

El primer intento final sobre el mismo C completó todas las suites, agarre y arranque, pero su sonda de ragdoll agotó el límite de fotogramas de proceso antes de escribir el informe: se registró FAIL, no PASS por exit 0. `final_02` repite solo esa sonda sin dicho límite (watchdog de 300 s), conserva el intento anterior y reutiliza explícitamente sus comprobaciones PASS sobre el mismo commit limpio.

Los fallos de implementación siguientes son iteraciones sin commit previas al candidato, no resultados del C de entrega. `import_01.log`: inferencia de tipos en bucles, corregida. Los primeros cuerpos con conos se desestabilizaban en algunas poses/contactos; logs `probe_02`, `probe_04`, `probe_05` y `tests_03` conservan la evidencia. Se sustituyeron por 6DOF limitadas y bisagras con ejes orientados antes de crear la articulación. La matriz de ocho poses y los contactos vuelven a PASS.

`tests_05` detecta una discrepancia de hasta 0,700931 m en la mano derecha: su índice importado precede al padre anatómico restaurado. Se reaplica su pose física después del antebrazo y antes del skinning. El test original, con umbral de 5 mm sin relajar, pasa en el candidato. Los archivos históricos D-086 no se sobrescriben.

## Límites

El paquete se archiva en B07/H22 por continuidad documental, igual que D-086; incluye regresiones de IA H10 y jefe H20 sin reabrir ni aprobar esos hitos. El primer esquema de manifest mezclaba esos hitos en el lote B7 y fue rechazado; se corrigió a H22 conservando la cobertura descrita.

No se evalúa publicación/exportación ni balance. Colisión de cadáveres solo con WORLD: no bloquean al jugador ni hay autocolisión/apilado entre cuerpos. Las formas de contacto son aproximaciones; la katana soltada es visual, no se convierte en un pickup. Los greybox conservan sus siluetas provisionales. La muerte del protagonista D-029 queda fuera del encargo.

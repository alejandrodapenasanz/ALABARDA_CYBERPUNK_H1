# Retest B2 — M-06: giro libre y contacto temporal

Candidato **`31d788a96488f9f314e3c40c609255d17261f91b`**, rama B2. Abre `project.godot` y pulsa F5. Automáticas: 68 unitarias y 106 integración PASS. El creador aprobó globalmente B2 después de esta entrega (D-039, [fuente](APPROVAL.md)). Checklist conservado para reproducción/regresión; no es una nueva solicitud de retest ni un registro de pasos ejecutados.

## Resultados ya comunicados

M-01 slots/recogidas, M-02 seis armas, M-03 katana, M-04 energía/E/autoHP y M-05 ultimates/cambio de objetivo/blancos móviles: **OK del creador**, en el contexto de C e48fad5/P7743a88. [Registro literal](evidence/manual_review_20261202/CREATOR_RESULTS.md). Se conservan; no se pide repetir todo. M-06 fue KO por bloqueo al girar con la espalda contra una pared.

## M-06 · Corrección D-037

1. Con pistola, coloca la espalda junto a una pared y gira 360° en ambos sentidos. La cámara no debe frenarse por el arma; el jugador no se desplaza para hacer hueco.
2. Repite con rifle, escopeta, katana, espada-sierra y revólver. F recoge armas del suelo, 1/2/3 cambia slot; si ya tienes un modelo en otro slot, selecciónalo.
3. Al aproximarse el arma a la pared debe recogerse/inclinarse temporalmente, manteniendo las mallas fuera. Prueba también esquina y mirar arriba/abajo.
4. Apártate: debe volver exactamente al encuadre habitual, sin cambio permanente de tamaño/posición ni quedar recogida.
5. Junto a la pared, dispara y recarga; activa Aimbot y comprueba el giro asistido/cambio de objetivo. La cámara apunta normalmente y las paredes siguen bloqueando impactos. F en ULTIMATES cambia habilidad, Q activa con 100+ energía.
6. Acércate a un blanco: el arma debe seguir entrando en él, el cuerpo detenerse y el daño a quemarropa funcionar (D-036).
7. Valora comodidad y aspecto de la adaptación. No aprobar por el mero hecho de completar el giro; comunica tirones, pose extraña o retorno incorrecto si los ves.

Crosshair, rombo mayor, presentación final de ultimates y cámara de muerte futura siguen pendientes fuera de este retest.

```text
Retest B2, SHA probado:
M-06 Giro 360 junto a pared, ambas direcciones: OK/KO —
M-06 Adaptación sin atravesar paredes y retorno al encuadre: OK/KO —
M-06 Disparo/recarga/Aimbot cerca de paredes: OK/KO —
M-06 Arma atraviesa enemigos, cuerpo sólido: OK/KO —
Sensación/aspecto de la adaptación:
¿Apruebo B2?: SÍ / NO
```

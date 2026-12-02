# Revisión manual B2 — correcciones D-034/D-036

Candidato de código **`e48fad52742c923535ed1c54700f5399d5f01507`**, rama B2. Abre `project.godot` y pulsa F5. Automáticas: 68 unitarias y 104 integración PASS. Esta revisión la hace el creador; todavía no está aprobada.

Controles: WASD, doble toque dash, Shift/Espacio; clic ataca; clic derecho = zoom rifle, dos cañones escopeta o guardia katana; R recarga; E mantenida cura; 1/2/3 seleccionan/guardan; F recoge/interactúa; Q activa ultimate.

## M-01 · Slot seleccionado y recogidas

1. Hay seis armas rotuladas en el suelo, cerca del inicio. Selecciona 1, espera a sacar la katana y pulsa 1 para guardarla. El HUD debe seguir marcando slot 1, guardada.
2. Mira al revólver o espada-sierra, acércate y pulsa F: debe equiparse en slot 1. Los otros slots no cambian. Prueba también con 2 y 3.
3. Las armas recogidas desaparecen; F5 reinicia y las repone. Si ya tienes un modelo en otro slot, el HUD indica dónde: selecciónalo para probarlo. No se crean duplicados.
4. Junto a una pared, sacar/recoger un arma que no cabe debe rechazarse sin perder el arma previa. Apártate y repite.

## M-02 · Seis armas

Prueba katana, pistola silenciada, escopeta doble, rifle con mira, espada-sierra y revólver. Comprueba impactos, recarga R parcial/automática y clic derecho de rifle/escopeta. Hay un blanco fijo y dos móviles; no son IA de enemigos. Confirmar por separado las dos armas que faltaban en la revisión anterior.

## M-03 · Guardia katana

Se conserva el OK anterior comunicado por el creador. Comprueba en este candidato que mantener clic derecho desvía balas hacia la mira; sin guardia y de espaldas recibes daño. No inferimos una ejecución nueva de tu OK anterior.

## M-04 · Energía y curación

AutoHP fue comunicado OK. Falta confirmar explícitamente el conjunto: bajas +15 energía, sin pasiva al esperar, E cura gastando energía, con 0 no cura, salud llena no gasta, E junto a consola no interactúa. F sí interactúa.

## M-05 · Ultimates

1. Acércate a la consola rotulada **ULTIMATES**, a la izquierda de la consola original. **F cambia** la equipada; el HUD muestra el nombre. **Q activa** con 100+ energía. Mientras está activa no se puede cambiar de habilidad.
2. Dead Eye ralentiza proyectiles y movimiento de blancos; jugador/cámara normales. Aimbot es la asistencia de apuntado. Overdrive beneficia armas de fuego.
3. En Aimbot, sigue una cabeza móvil; aparta deliberadamente el ratón: debe liberarla sin terminar el contador. Acerca la mira a otro rombo: debe fijar el nuevo blanco sin gastar energía adicional ni disparar solo.
4. Las marcas corresponden a cabezas vivas visibles durante Aimbot. Cabeza y cuerpo comparten HP/color de estado; al derribar se vuelven grises y el rótulo dice DERRIBADO, después reaparecen.
5. Q con menos de 100 no activa; al activar con 100+ consume toda la energía. Compara una activación cerca de 100 y otra a 150: más energía aumenta solo duración. Comprueba fin por tiempo y por muerte, sin efectos residuales. El crosshair definitivo y el rombo mayor solo están anotados (D-035).

## M-06 · Armas, enemigos y paredes (nuevo)

1. Acércate a un blanco con rifle/escopeta y después katana/espada-sierra. El arma puede entrar en el blanco; tu cuerpo se detiene contra él.
2. Gira a ambos lados y ataca a quemarropa: el enemigo no frena el arma ni el giro, y los impactos siguen haciendo daño. Comprueba también un blanco móvil.
3. Avanza, haz dash y gira junto a paredes/esquinas: el arma sigue sin atravesarlas. Si coinciden enemigo y pared, la pared mantiene el bloqueo.
4. Valora si el combate cercano resulta más cómodo. El cambio puede revertirse si no te convence.

El aspecto final de ultimates, crosshair, rombo mayor y cámara de muerte futura no forman parte de esta aceptación funcional.

```text
Revisión B2, SHA probado:
M-01 Slots/recogidas: OK/KO —
M-02 Seis armas (incluidas espada-sierra y revólver): OK/KO —
M-03 Katana: OK/KO —
M-04 Energía/E/autoHP: OK/KO —
M-05 Ultimates/cambio de objetivo/blancos móviles: OK/KO —
M-06 Arma atraviesa enemigos / paredes sólidas: OK/KO —
¿Apruebo B2?: SÍ / NO
```

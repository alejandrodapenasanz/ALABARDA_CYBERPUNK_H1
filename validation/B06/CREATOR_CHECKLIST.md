# Pruebas manuales B6 — para el creador (paso a paso)

Hazlas cuando Codex confirme que las pruebas automáticas pasan. Van en orden. Marca **OK** o **KO** en cada una; si es KO, escribe una línea con lo que pasó. Duración aproximada: 40–60 minutos.

## 0. Preparación

1. Rama **`B6-B7`** (abajo a la izquierda en VS Code). Si no: `git checkout B6-B7`.
2. **Copia la carpeta de guardado** `%APPDATA%\Godot\app_userdata\ALABARDA -- Cyberpunk\saves\` a otro sitio. B6 guarda con el esquema 3, que B5 no lee.
3. Abre Godot 4.7.2, deja que importe y pulsa **F5**.
4. Si tu partida no tiene armas en los slots, equipa al menos una en el ARSENAL de la guarida.

## M-01 · Aceptar el contrato

1. Entra en la guarida y pulsa F en el ordenador. Abre la pestaña **CONTRATOS**.
2. Comprueba: tres filas «ACEPTAR CONTRATO» con base y máximo (Fácil 800/1775, Normal 1200/2500, Difícil 1700/3520), los cuatro objetivos con su descripción y el historial.
3. (Opcional) Vacía los tres slots en el ARSENAL y vuelve a aceptar: debe salir «CONTRATO RECHAZADO». Vuelve a equipar un arma.
4. Acepta **Normal**. En un segundo apareces en la planta 1.

OK / KO: ____

## M-02 · Planta 1 en sigilo

1. Lee el HUD de la derecha: planta, título y los objetivos.
2. Avanza sin que te vean: guardias patrullando, 2 cámaras y 2 paneles.
3. Toma el ascensor (F en la cabina). Valora si la planta se entiende y si el sigilo es posible.
4. Si te ven, el objetivo «FANTASMA EN LA PLANTA 1» pasa a fallado; el resto sigue.

OK / KO: ____

## M-03 · Planta 2 y ascensores

1. Al llegar, la energía está a 150 y la salud no ha cambiado.
2. Combate en la sala de servidores (6 guardias). Usa los racks como cobertura.
3. Si dejas guardias vivos y tomas el ascensor, «PLANTA 2 LIMPIA» se marca fallado.
4. Comprueba que no se puede volver a una planta anterior.

OK / KO: ____

## M-04 · Jefe

1. En la planta 3, cruza la antesala y la puerta de la arena: aparece «OYABUN KAGE».
2. Antes de cada ataque deben verse líneas de trayectoria, un disco en el suelo y el visor encendido. ¿Da tiempo a reaccionar?
3. Al bajarle a la mitad: pausa breve en la que no recibe daño y después es más rápido, lanza abanicos más abiertos y hace una embestida con tajo.
4. Prueba Dead Eye: debe ralentizar al jefe y a sus shurikens.
5. Valora dificultad, uso de los pilares y legibilidad.

OK / KO: ____

## M-05 · Victoria y pago

1. Derrota al jefe. Aparece el panel: base, cada objetivo con OK y su bonus o X, total, créditos, tiempo y bajas.
2. Comprueba que los créditos suben exactamente el total.
3. Pulsa F o espera 8 s: vuelves a la entrada de la guarida.
4. En la vitrina, los dos trofeos y el aviso de los shurikens (arma futura, no jugable).
5. En CONTRATOS, el historial muestra 1 contrato y el último resultado.
6. Cierra el juego y vuelve a abrirlo: créditos, trofeos e historial se mantienen.

OK / KO: ____

## M-06 · Derrota y reintento

1. Acepta otro contrato. Muere en cualquier planta.
2. Reapareces en la planta 1 del mismo contrato, con un jefe nuevo y sin cobrar nada.

OK / KO: ____

## M-07 · Otra dificultad

1. Completa el contrato en Fácil o Difícil.
2. El jefe aguanta menos en Fácil y más en Difícil; el pago sigue la tabla de M-01.
3. La segunda victoria vuelve a pagar; los trofeos no se duplican.

OK / KO: ____

## Respuesta

```text
B6 · M-01 __ · M-02 __ · M-03 __ · M-04 __ · M-05 __ · M-06 __ · M-07 __
Comentarios:
Decisión: APPROVED / cambios
```

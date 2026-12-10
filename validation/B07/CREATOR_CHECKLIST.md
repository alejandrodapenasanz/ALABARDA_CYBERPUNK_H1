# Pruebas manuales B7 — para el creador (paso a paso)

Hazlas después de las de B6. Marca **OK** o **KO** en cada una; si es KO, escribe una línea con lo que pasó. Duración aproximada: 30–45 minutos.

## 0. Preparación

1. Rama **`B6-B7`**. Godot 4.7.2, deja que importe y pulsa **F5**.
2. Si quieres ver el mensaje de bienvenida, cierra el juego y mueve fuera `settings.cfg` de `%APPDATA%\Godot\app_userdata\ALABARDA -- Cyberpunk\saves\` (no toques `progress.json`).

## M-01 · Pausa

1. En la arena pulsa **Esc**: el mundo se congela (la torreta y los blancos se paran), aparece el menú y el cursor.
2. Pulsa W, 1, 2, clic: el jugador no se mueve ni dispara.
3. Esc de nuevo: todo sigue como estaba y el ratón vuelve a controlar la cámara.
4. Abre el ORDENADOR de la guarida y pulsa Esc: se cierra el ordenador y **no** se abre la pausa.

OK / KO: ____

## M-02 · Opciones

1. Esc → pestaña OPCIONES (TAB o clic).
2. Sube y baja la **sensibilidad**: al volver, el ratón gira más o menos.
3. Cambia el **campo de visión** a 90°: se ve más amplio; el rifle sigue haciendo zoom con clic derecho.
4. Baja el **volumen** a 0 %: no se oyen disparos ni el timbre. Súbelo.
5. Cambia **VENTANA → PANTALLA COMPLETA** y vuelve; prueba las tres **resoluciones** en ventana.
6. Desactiva **EFECTO PSX** (o F10) y actívalo.
7. Cierra el juego y vuelve a abrirlo: todo se mantiene. **RESTABLECER OPCIONES** vuelve a los valores iniciales.

OK / KO: ____

## M-03 · Remapeo

1. Esc → CONTROLES. Elige RECARGAR y pulsa F/INTRO; pulsa **F**: se rechaza (ya es INTERACTUAR).
2. Vuelve a elegir RECARGAR y pulsa **T**. Cierra el menú, dispara y recarga con T.
3. Prueba a asignar Esc o F1: se rechaza.
4. Cambia AVANZAR a otra tecla y comprueba que el doble toque de esa tecla hace dash.
5. **RESTABLECER CONTROLES**.

OK / KO: ____

## M-04 · Ayuda, bienvenida y subtítulos

1. Con el archivo de opciones movido (paso 0.2), la ayuda empieza con «BIENVENIDO…». ¿Se entiende adónde ir?
2. F1 oculta y muestra la ayuda. Tras pulsarla, la bienvenida ya no vuelve a salir.
3. Compra algo en el ordenador: llega el aviso «♪ DING-DONG · PAQUETE…». Desactiva SUBTÍTULOS DE SONIDO y compra otra cosa: el aviso sale sin «♪ DING-DONG».

OK / KO: ____

## M-05 · Abandonar y salir

1. Acepta un contrato. En la planta 1, Esc → ABANDONAR CONTRATO: pide confirmación; vuelve a pulsar.
2. Apareces en la guarida con los mismos créditos.
3. Esc → SALIR DEL JUEGO, dos veces: el juego se cierra. Al volver a abrir, el progreso está.

OK / KO: ____

## M-06 · Partida completa

1. Desde la guarida: elige armas y ultimate en el ARSENAL, acepta un contrato en la dificultad que quieras y termínalo.
2. Pausa al menos una vez durante el jefe: el tiempo del panel final no cuenta la pausa.
3. Valora si en algún momento te quedas bloqueado, sin saber qué hacer o sin poder salir.

OK / KO: ____

## M-07 · Legibilidad

1. A 1280×720 y a 1920×1080 (o pantalla completa): ¿se leen el HUD, el menú de pausa, el ordenador y el panel de resultado?
2. ¿Hay texto que tape la acción o que sobre?

OK / KO: ____

## Respuesta

```text
B7 · M-01 __ · M-02 __ · M-03 __ · M-04 __ · M-05 __ · M-06 __ · M-07 __
Comentarios:
Decisión: APPROVED / cambios
```

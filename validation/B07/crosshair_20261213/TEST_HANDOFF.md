# D-065 · Configurar la mira

13 de diciembre de 2026 · Rama `B6-B7` · C `a08fabe65f249c91b4a55c8a2c2d5e52bed69e0d`.

## Desde el juego

1. Pulsa **F5** en Godot. Dentro de la partida, pulsa **Esc** y entra en **Mira** con el ratón o con **Tab**.
2. Elige la fila con **↑/↓** y cambia el valor con **←/→**. También puedes pulsar con el botón izquierdo para avanzar y con el derecho para retroceder.
3. Comprueba el contraste en la vista previa y pulsa **Esc** para volver al juego. Cada cambio se guarda en la sección `[crosshair]` de `settings.cfg`, junto al guardado. **Restablecer mira** borra solo las preferencias de la mira.

![Configuración de la mira](evidence/menu.png)

| Ajuste | Efecto |
|---|---|
| Color y estilo | Siete colores y tres perfiles de línea. |
| Longitud, grosor y separación | Tamaño de los trazos y hueco central. |
| Punto central | Activa o desactiva el cuadrado central. |
| Contorno y grosor del borde | Añade un borde negro para que la mira se lea sobre fondos claros. |
| Forma de T | Oculta la línea de arriba. |
| Dinámica | Se abre al moverse y vuelve a su sitio al parar. La muestra usa la mitad de la apertura máxima. Es un cambio visual. |

## Valor inicial del proyecto

Abre [res://scenes/ui/crosshair.tscn](../../../scenes/ui/crosshair.tscn), selecciona la raíz **Crosshair** y edita **Crosshair settings** y **Style settings** en el Inspector. **Thickness**, **Size** y **Gap** corresponden a grosor, longitud y separación. En **Optional settings** puedes cambiar la apertura máxima. Guarda con **Ctrl+S** y prueba la escena con **F6** o el juego con **F5**. Si ya tenías preferencias guardadas, pulsa **Restablecer mira** para ver todos los valores nuevos.

La propuesta inicial usa cian `#88F4FF`, longitud 6, grosor 2, separación 3, punto central y contorno negro de 1. La posición depende de los anclajes al centro. Deja los desplazamientos a cero.

[HUD inicial](evidence/hud.png) · [Ejemplo en pausa](evidence/preview.png) · [Ejemplo en juego](evidence/custom.png) · [Pruebas](TEST_RESULTS.md) · [Manifest](TEST_MANIFEST.json)

Revisión del aspecto y la comodidad pendiente del creador.

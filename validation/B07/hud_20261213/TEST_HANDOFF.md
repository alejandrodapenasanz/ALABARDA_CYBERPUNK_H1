# D-066 · Siete tipos de mira y revólver ampliado

13 de diciembre de 2026 · Rama `B6-B7` · C `edd39727e9cf22aea15be164921e51f49d4cb2a6`.

## Elegir una mira

En la partida abre **Esc → Mira**. Pulsa una miniatura o usa **←/→** en la fila **Tipo de mira**. La segunda miniatura, **Barras XL**, usa los valores de la captura del creador. La tercera, **Barras**, conserva la forma a menor tamaño.

![Mira de referencia en el menú](evidence/barras_xl.png)

| Tipo | Aspecto |
|---|---|
| Clásica | Valores iniciales de la [escena del proyecto](../../../scenes/ui/crosshair.tscn). |
| Barras XL | Verde lima, grosor 11, longitud 48, separación 34 y contorno 2. Sin punto ni forma de T. |
| Barras | [Versión compacta](evidence/barras.png) con grosor 3, longitud 10 y separación 7. |
| Punto | Punto blanco con contorno. |
| T | Tres trazos amarillos. |
| Flecha e Inversa | Dos orientaciones del perfil triangular. |

Usa **↑/↓** para cambiar de fila y **←/→** para ajustar valores. Con el ratón, el clic izquierdo aumenta y el derecho disminuye. Al editar una plantilla aparece **Personal**. En las barras transversales, **Auto** equivale al valor 0 de la captura. El addon usa los valores de los trazos principales para calcular la posición, el grosor y la longitud.

La selección se guarda automáticamente. Elegir otra plantilla sustituye la configuración actual. **Restablecer mira** recupera los valores del proyecto. Se mantienen las preferencias anteriores hasta que elijas otra mira.

## Revólver

En la arena, recoge el revólver con **F**. Su tamaño respecto a las manos ha aumentado un 24,4 %. Comprueba la proporción y el agarre al recogerlo y durante la recarga.

[Antes](evidence/antes.png) · [Ahora](evidence/revolver/idle.png) · [Barras XL en partida](evidence/revolver_1.png) · [Barras en partida](evidence/revolver_2.png) · [Recarga](evidence/revolver/gameplay_reload.png)

[Pruebas](TEST_RESULTS.md) · [Manifest](TEST_MANIFEST.json). Revisión visual pendiente del creador.

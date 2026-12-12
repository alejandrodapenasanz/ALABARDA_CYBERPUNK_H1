# Beretta · fuente Blender · D-056 a D-058

En D-058 se redondeó la silueta del silenciador y se creó un acabado negro metálico
con reflejos en el albedo para el filtro PSX. `convert_beretta.py` genera esa superficie
en los dos GLB. El archivo Blender de la pistola muestra el nuevo acabado.

La mano se carga por separado en Godot. Usa la pose `beretta_m9` de
`resources/viewmodels/arms/weapon_grips.glb`, generada por
`tools/art/prepare_weapon_arms.py` con Blender 4.5.3 LTS. La pose ya incluye la
posición relativa al modelo. El nodo `Kick` aplica el movimiento de la pistola.

`beretta_m9.blend` contiene el rig del juego y las texturas empaquetadas, con cámara y luces
de inspección. Blender 5.3.1. Los siete clips proceden de D-052. En D-057 se han animado
la corredera y el retroceso en Blender. La cámara y las luces son solo para inspección.

Abrir el archivo y pulsar Espacio sobre el visor. La pista
`D056_PREVIEW` muestra disparo, último cartucho, bloqueo y recarga en vacío en los fotogramas
1–120 (24 fps), con marcadores. `Slide` queda seleccionada. Las pistas individuales están
silenciadas durante esta secuencia de presentación. Los fotogramas 14 y 15 muestran el
retroceso, el 60 muestra la pose bloqueada y el 103 la vuelta de la corredera.

## Pasar las curvas de Blender al juego

Guardar el archivo tras ajustar las acciones. La exportación lee las claves lineales de
posición y giro X de `Kick` en `shoot` y `shootlast`, y el eje local Y de `Slide` en esos
dos clips, `idle_empty` y `reload_empty`. Mantener sus duraciones. Ejecutar desde la raíz
del proyecto con Blender y un Python con numpy y Pillow.

```powershell
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python-exit-code 1 --python tools/art/prepare_beretta_textures.py -- --export-motion
python tools/art/convert_beretta.py
```

El primer comando escribe `beretta_motion.json`. El segundo incorpora sus curvas al GLB y
recalcula la envolvente del modelo. Las demás pistas siguen en el conversor. Para comprobar
el archivo guardado con renders, sustituir `--export-motion` por
`--animation-preview --evidence C:/dev/BERETTA_PREVIEW_NEW`. La prueba comprueba poses
y retorno sin modificar el archivo. El juego reproduce los clips a su propia cadencia.

## Reconstrucción del atlas

`beretta_albedo.png` reconstruye el atlas original (422×148) a 2110×740 usando las imágenes
mayores del mismo paquete. Los detalles vienen de esas imágenes.
El modelo conserva sus limitaciones de geometría y proyección fotográfica originales.

Este comando regenera el archivo de trabajo desde el GLB actual. Exportar antes cualquier
edición de las curvas que se desee conservar. Usar un directorio de evidencia nuevo.

```powershell
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python-exit-code 1 --python tools/art/prepare_beretta_textures.py -- --evidence C:/dev/BERETTA_REVIEW_NEW --apply
```

El script importa la fuente jugable en Blender, reconstruye el atlas, crea materiales y
renderiza antes/después. Transfiere PNG y asignaciones a los GLB preservando por bytes los
datos de geometría y animación. El generador base `tools/art/convert_beretta.py` también
usa este atlas si existe. Con `--original-textures` utiliza la textura pequeña del pack,
manteniendo las curvas exportadas si están presentes.

Godot: mantener los dos atlas `*_Material_007.png.import` con `compress/mode=0`,
`detect_3d/compress_to=0`, mipmaps activados y sin límite de tamaño. El resto de materiales
y el efecto PSX global no cambian. F10 permite revisar el detalle sin posprocesado.

Uso local por encargo; A-024 continúa UNVERIFIED documentalmente. Registro y licencia en
`docs/ASSET_REGISTRY.md`; revisión visual del creador pendiente.

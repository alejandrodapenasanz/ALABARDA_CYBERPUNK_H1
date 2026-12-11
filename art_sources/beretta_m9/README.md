# Beretta · fuente Blender · D-056

`beretta_m9.blend` contiene el rig del juego y las texturas empaquetadas, con cámara y luces
de inspección. Blender 5.3.1. Los siete clips mecánicos proceden de D-052; no son animaciones
incluidas en el FBX original. No exportar las luces/cámara de revisión al juego.

Para ver la corredera en Blender: abrir el archivo y pulsar Espacio sobre el visor. La pista
`D056_PREVIEW` muestra disparo, último cartucho, bloqueo y recarga en vacío en los fotogramas
1–120 (24 fps), con marcadores. `Slide` queda seleccionada. Los siete clips originales están
conservados en Actions/NLA con sus fotogramas clave, editables; las pistas individuales están
silenciadas durante esta secuencia de presentación. La animación jugable conserva sus tiempos.

`beretta_albedo.png` reconstruye el atlas original (422×148) a 2110×740 usando las imágenes
mayores del mismo paquete. No es un escalado con IA: los detalles vienen de esas fuentes.
El modelo conserva sus limitaciones de geometría y proyección fotográfica originales.

Desde la raíz del proyecto, con un directorio de evidencia nuevo:

```powershell
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python-exit-code 1 --python tools/art/prepare_beretta_textures.py -- --evidence C:/dev/BERETTA_REVIEW_NEW --apply
```

Para renderizar la secuencia del archivo ya preparado, sustituir `--apply` por
`--animation-preview`. Se comprueba recorrido de 32 mm, bloqueo y retorno de la corredera.

El script importa la fuente jugable en Blender, reconstruye el atlas, crea materiales y
renderiza antes/después. Transfiere PNG y asignaciones a los GLB preservando por bytes los
datos de geometría y animación. El generador base `tools/art/convert_beretta.py` también
usa este atlas si existe (requiere numpy y Pillow); `--original-textures` reproduce la
versión previa. Si se regenera la geometría, ejecutar después la revisión Blender para
actualizar su fuente editable y el manifiesto.

Godot: mantener los dos atlas `*_Material_007.png.import` con `compress/mode=0`,
`detect_3d/compress_to=0`, mipmaps activados y sin límite de tamaño. El resto de materiales
y el efecto PSX global no cambian. F10 permite revisar el detalle sin posprocesado.

Uso local por encargo; A-024 continúa UNVERIFIED documentalmente. Registro y licencia en
`docs/ASSET_REGISTRY.md`; revisión visual del creador pendiente.

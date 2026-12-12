# Fusiles de primera persona · D-059

En Godot, seleccionar [rifle_suppressed.tres](../../resources/weapons/rifle_suppressed.tres),
elegir **Rifle Model** y guardar el recurso antes de F5. La elección se usa en el juego,
en el arsenal y al recoger el fusil. El inventario sigue usando `rifle_suppressed`.

| Inspector | Fuente editable | Procedencia |
|---|---|---|
| AS_VAL (inicial) | [as_val.blend](as_val.blend) | AS_VAL |
| VIHR_SR3 | [vihr_sr3.blend](vihr_sr3.blend) | VIHR_SR-3 |
| VS_VIN | [vs_vin.blend](vs_vin.blend) | VS_VIN |

Cada archivo de Blender 5.3.1 contiene los materiales empaquetados y una línea de tiempo
editable a 60 fps. Espacio reproduce la secuencia. Los marcadores delimitan los clips.

| Clip | Fotogramas |
|---|---|
| draw | 1–25 |
| idle | 26–146 |
| shoot | 147–201 |
| reload | 202–310 |
| holster | 311–332 |

Los brazos A-008 se posan en Blender y se hornean como dos mallas rígidas. La mano
izquierda tiene su propia trayectoria en la recarga. El conjunto sigue el nodo `Kick`.
Los clips conservan los tiempos jugables del recurso. Los GLB de exposición excluyen
los brazos y las animaciones.

Para trasladar cambios de las curvas al juego desde la raíz del proyecto, conservar
los nombres, los intervalos y las UV y ejecutar

```powershell
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --disable-autoexec --python-exit-code 1 --python tools/art/prepare_rifles.py -- --export-only
```

Sin `-- --export-only`, el script reconstruye y **sobrescribe los tres archivos editables**
a partir de los originales. Las texturas de los GLB proceden de los PNG del paquete.
Las carpetas de [salida](../../resources/local_experiments/rifles/) contienen un
`conversion.json` por variante con procedencia, clips, límites de movimiento y hashes.
Revisión local. Ver [registro](../../docs/ASSET_REGISTRY.md).

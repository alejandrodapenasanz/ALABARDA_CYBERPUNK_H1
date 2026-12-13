# Heavy Pistol y Hudson H9 · D-060

**D-064 · Heavy Pistol.** La corredera gana un 25 % de altura y un 10 % de anchura. La altura del modelo completo aumenta un 6,1 %. Se conservan las dimensiones del agarre y la longitud. El ajuste aparece en los dos GLB y en la escena editable. En Godot se eleva ligeramente la pose. [Comparación en Godot y vistas de Blender](../../validation/B05/heavy_20261213/TEST_HANDOFF.md). Para regenerar solo los GLB y la escena de la Heavy se puede sustituir `--render` por `--heavy-only` en la orden de conversión. Los renders D-060 y D-062 muestran las versiones anteriores.

**D-062 · Encuadre y mano.** La Hudson conserva su tamaño. En primera persona Godot acerca la Beretta y la Heavy y aplica a la Heavy un factor adicional ×1,10 alrededor de la empuñadura. El guante mantiene la misma escala entre modelos. El ajuste se aplica también al volumen animado que se usa junto a las paredes. Las copias del suelo y la vitrina mantienen sus dimensiones.

**D-061 · Prueba directa con F5.** Al aparecer en la arena, mira a la izquierda de la fila de armas. Con el ajuste inicial verás **Heavy Pistol · Beretta M9 · Hudson H9** entre la katana y el fusil. Elige un slot con 1, 2 o 3 y recoge con F. Puedes llevar las tres a la vez. Las dos variantes de prueba son temporales.

En [pistol_suppressed.tres](../../resources/weapons/pistol_suppressed.tres), el campo **Pistol Model** elige la variante de primera persona, suelo y vitrina. Guardar la selección antes de F5. La opción inicial es `BERETTA_M9`. Las tres conservan el inventario, el sonido y los valores de la pistola silenciada.

[Comparar las dos correderas con la mano A-008 a la misma escala](../../validation/B05/pistols_20261212/comparativa.png)

| Inspector | Blender 5.3.1 | Godot | Render en reposo | Vídeo a media velocidad |
|---|---|---|---|---|
| `HEAVY_PISTOL` | [Editable](heavy_pistol.blend) | [FPS](../../resources/local_experiments/pistols/heavy_pistol/heavy_pistol.glb) · [Mundo](../../resources/local_experiments/pistols/heavy_pistol/heavy_pistol_world.glb) | [PNG](../../validation/B05/pistols_20261212/heavy_pistol.png) | [MP4](../../validation/B05/pistols_20261212/heavy_pistol.mp4) |
| `HUDSON` | [Editable](hudson.blend) | [FPS](../../resources/local_experiments/pistols/hudson/hudson.glb) · [Mundo](../../resources/local_experiments/pistols/hudson/hudson_world.glb) | [PNG](../../validation/B05/pistols_20261212/hudson.png) | [MP4](../../validation/B05/pistols_20261212/hudson.mp4) |

En D-060 se aplicó una escala uniforme según la sección de la empuñadura en la palma de A-008. Se conserva el factor de primera persona ×1,5 de la Beretta respecto al modelo de mundo. Las dimensiones de escena y los límites animados figuran en el `conversion.json` de cada modelo.

## Animación

En Blender, Espacio reproduce la pista `D060_PREVIEW` a 24 fps. El fotograma 13 inicia el primer disparo, el 37 el último y el 73 la recarga. La corredera tiene su propia pista `Slide`, separada del retroceso general de `Kick`. Godot y la comparativa usan las poses `beretta_m9`, `heavy_pistol` o `hudson` del modelo correspondiente. El generador de A-008 es [prepare_weapon_arms.py](../../tools/art/prepare_weapon_arms.py) para Blender 4.5.3 LTS. Los vídeos D-060 muestran las piezas sin mano, con iluminación de estudio.

El GLB de primera persona tiene siete acciones independientes. Las curvas del proyecto D-057 se adaptan al nuevo pivote del gatillo, la distancia visual de la corredera y la amplitud del retroceso. `shootlast` termina con la misma posición abierta que `idle_empty` y el inicio de `reload_empty`. También se incluyen `idle`, `draw`, `shoot` y `reload`.

## Regeneración local

Desde la raíz, con Blender en el PATH, el primer comando genera los GLB desde los originales, crea las escenas editables a partir de esos GLB y renderiza los PNG y MP4. Sobrescribe los derivados, incluidos los archivos de Blender. Para renderizar cambios guardados en Blender sin regenerar las escenas ni los GLB, sustituir `--render` por `--render-only`. El segundo comando genera la comparativa.

```powershell
blender --background --factory-startup --disable-autoexec --python-exit-code 1 --python tools/art/prepare_pistols.py -- --render
blender --background --factory-startup --disable-autoexec --python-exit-code 1 --python tools/art/render_pistol_grips.py
```

[Modelos y créditos A-026 y A-027](../../docs/ASSET_REGISTRY.md) · [Atribución y modificaciones](../../THIRD_PARTY_NOTICES.md).

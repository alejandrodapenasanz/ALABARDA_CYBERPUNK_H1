# Ninja de pruebas · D-086

Fuente editable: [ninja.blend](ninja.blend), Blender 4.5.3 LTS. Se reutilizan los 67 huesos del modelo de vinrax, se normaliza la pose de enlace y se añaden pesos a los dedos: el archivo original solo vinculaba las manos a las muñecas. Malla, UV y textura conservadas. Original intacto en `assets/NPC/Modern Rebel Soldier Character/ninja_character_psx_style.glb`.

En Blender: seleccionar `NinjaRig`, entrar en Pose Mode y editar los huesos o las acciones del Action Editor. Hay diez acciones: `guard`, `defense`, `parry`, `walk`, `run`, `attack_slash`, `attack_sweep`, `attack_thrust`, `hit` y `death`. Las pistas NLA conservan los clips para exportación. La mano izquierda sostiene la katana y la derecha acompaña sobre la empuñadura; los dedos se cierran sobre el mango. La velocidad de locomoción se adapta al movimiento de la IA.

Regeneración desde la raíz del proyecto:

```powershell
& 'C:\dev\tools\blender-4.5.3-windows-x64\blender.exe' --background --python-exit-code 1 --python tools/art/prepare_ninja.py
```

El conversor sobrescribe el derivado, el `.blend` y las seis vistas de esta carpeta; guardar aparte las ediciones manuales antes de regenerar. Exporta `resources/characters/ninja/ninja.glb` con textura incrustada y claves a 120 Hz. La muñeca derecha queda vinculada al hueso de la katana; el brazo conserva el movimiento de codo calculado en Blender. Así el agarre acompaña también las transiciones entre clips. En Godot se conserva el muestreo y se desactiva la reducción de claves para este modelo. `tools/art/ninja_probe.gd` compara ambos agarres en todos los clips y sus transiciones, y guarda capturas del F5.

En F5: ninja al fondo izquierdo de la arena, junto al cartel **NINJA // TEST ENEMY**. F en su consola reinicia al oponente. Reutiliza navegación, detección, daño, muerte y recompensa de `Enemy`. Defensa frontal temporal contra balas, con recuperación vulnerable; no bloquea melee ni disparos por la espalda. La bala reflejada vuelve como proyectil visible, puede esquivarse y choca con paredes. Tres ataques alternos con aviso previo y un solo impacto cada uno. Valores de prueba, pendientes de valoración del creador.

Autor: **vinrax**, [Ninja Character PSX Style](https://sketchfab.com/3d-models/ninja-character-psx-style-160f0a294cee42979c782f63c0becb03), **CC BY 4.0** según los metadatos del GLB suministrado. [Licencia](https://creativecommons.org/licenses/by/4.0/). Adaptación y animaciones de ALABARDA, diciembre de 2026. Atribución completa en THIRD_PARTY_NOTICES; inventario y hashes en `resources/characters/ninja/conversion.json`.

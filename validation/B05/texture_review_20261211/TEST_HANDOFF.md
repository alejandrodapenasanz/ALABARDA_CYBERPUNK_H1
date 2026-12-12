# Beretta M9 · Texturas y animación de primera persona

[Vídeo de 11 s](Beretta_M9.mp4) · [Comparador de texturas](comparar.html) · [Fuente de Blender](../../../art_sources/beretta_m9/beretta_m9.blend) · [Resultados](TEST_RESULTS.md)

## A. Identificación

Codex, revisión local del 11 y 12 de diciembre de 2026. B5, H16–H18, alcance de equipamiento H18 con regresiones de combate. Rama `B6-B7`, INTEGRATION_READY. C final `33d34a92178e5f783a92c861ddf06abe0c4e2551`, D-056 previo `cafc0e61ddb99d5a9764d9498d7fcedae3f1415d`. Anterior aprobado de B5 `7ca6a09194c394d6a2a7045064c93578b131b25e`. El commit que añade este paquete es P.

## B. Funcionalidad entregada

Atlas de 2110 × 740 recuperado de tres imágenes del propio pack. La pistola y la mano retroceden juntas y la corredera alcanza antes su extremo. El último disparo mantiene la pose hasta la animación de recarga. La cámara, la cadencia y el aspecto global D-054 se conservan. Se ha eliminado el fotograma de reposo espurio al pasar a recuperación.

## C. Archivos

- [Inventario D-056](evidence/d056_files.txt) con las texturas, materiales, importaciones y fuente editable.
- [Inventario D-057](evidence/d057_files.txt) con las acciones de Blender, curvas exportadas, GLB, envolvente, corrección de transición y pruebas.
- [Flujo de arte](../../../art_sources/beretta_m9/README.md), [registro A-024](../../../docs/ASSET_REGISTRY.md) y [avisos](../../../THIRD_PARTY_NOTICES.md).

## D. Dependencias

Windows 11, Godot 4.7.2.stable.official.ed1daf0bf Compatibility, GdUnit4 6.2.3, Python 3.13.15 y Blender 5.3.1. El motor usa GLB, las manos A-008 y los eventos de sonido existentes. Blender abre el archivo con texturas empaquetadas. El conversor externo usa NumPy y Pillow. La fuente del pack permanece intacta. A-024 sigue UNVERIFIED para distribución.

## E. Pruebas automáticas

Las fichas B5-STATIC, IMPORT, UNIT, INTEGRATION, SMOKE, PSX y BLENDER del [manifest](TEST_MANIFEST.json) fijan comandos, directorio, requisitos, criterios, tiempos y evidencia. Los estados iniciales NOT_RUN sirven para cada repetición. Ver [resultados observados](TEST_RESULTS.md). Usar una copia limpia de C y una carpeta de salida nueva fuera del proyecto. El [controlador del intento](evidence/run_validation.py.txt) usa el runner de C con una partida de arranque aislada. El análisis estático y Blender se ejecutan por separado.

## F. Prueba manual B5-VISUAL

1. Abrir `project.godot` y ejecutar `scenes/main.tscn` con F5 en una partida de prueba. Seleccionar la pistola en el slot asignado, 2 en una partida nueva.
2. Con PSX activo, observar en el juego un disparo aislado y varios consecutivos. La mano sigue al modelo. El movimiento de la corredera debe distinguirse sin que la cámara salte. Comprobar la pose del último disparo y la vuelta durante la recarga automática.
3. Alternar F10 para comparar el detalle. En Blender, reproducir los fotogramas 1–120 con Espacio. Registrar capturas y valoración en `evidence/manual/revision.md`, con fecha y SHA. Repetir tras la recarga si se aprecia un salto.

## G. Regresiones

B5-INTEGRATION cubre el enlace de poses, tiempos, cambios de arma, Overdrive y paredes. B5-PSX mide el movimiento y la recarga real de la escena. El ajuste compartido de transición afecta a todos los ataques que entran en recuperación. Las nuevas curvas se limitan a esta pistola.

## H. Problemas conocidos

El modelo conserva su silueta y proyección fotográfica originales. El efecto de pantalla reduce el detalle fino. Los dos fallos detectados durante la preparación y sus correcciones se documentan en los resultados. Exportación y rendimiento fuera de este encargo.

## I. Checklist del creador

- [ ] Valorar definición, material y coherencia con el filtro.
- [ ] Valorar recorrido, intensidad del retroceso y retorno sin salto.
- [ ] Anotar aceptación o cambios con fecha y SHA.

## J. Aceptación

Las comprobaciones técnicas y la validación del manifest están completas. B5-VISUAL requiere valoración expresa. Sin cambios de aprobación de lotes, sin inicio de B8 y sin merge ni publicación.

## K. Recuperación

Para comparar con la revisión de textura previa, crear una copia aparte con `git worktree add --detach C:/dev/ALABARDA_D056_COMPARE cafc0e61ddb99d5a9764d9498d7fcedae3f1415d`. Para la base de arte anterior a ambas revisiones usar `85df8da` en otra carpeta nueva. El anterior aprobado del paquete se identifica en A. Conservar los guardados, usar el fixture del probe y repetir el caso que falle y las regresiones sobre el SHA corregido.

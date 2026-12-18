# D-084/D-085 · Revólver a una mano, pulgar y mira

## A. Identificación
18 de diciembre de 2026 · Codex · revisión local de B5 en `B6-B7` · C `dfb235fbfee736ec90b15d2fd3b9e6b5a618df69`. CODE_READY con comprobaciones técnicas PASS; aprobación visual pendiente. Sin merge ni push ni inicio de B8. Entorno y comandos en [manifest](TEST_MANIFEST.json).

## B. Funcionalidad
El revólver se sostiene y dispara con la mano derecha. La izquierda solo interviene en la recarga; al cancelar una recarga parcial se vuelve a una mano. El pulgar se articula por fuera de la empuñadura. Se retiran los dos discos traseros marcados por el creador, también en el modelo del mundo. Tamaño, encuadre, tiempos, munición y movimiento del arma conservados.

[Agarre en juego](evidence/attempt_03/pickup/revolver_idle.png) · [Disparo](evidence/attempt_03/revolver/gameplay_shoot.png) · [Recarga](evidence/attempt_03/revolver/gameplay_reload.png).

## C. Archivos
Archivos del candidato:
```
THIRD_PARTY_NOTICES.md
docs/ASSET_REGISTRY.md
docs/DECISIONS.md
resources/local_experiments/revolver_eotech/conversion.json
resources/local_experiments/revolver_eotech/revolver_eotech.glb
resources/local_experiments/revolver_eotech/revolver_eotech_world.glb
scripts/combat/revolver_viewmodel.gd
tools/art/prepare_revolver_eotech.py
tools/art/revolver_probe.gd
```
El paquete añade evidencia y actualiza AGENTS, HANDOFF, VALIDATION, ROADMAP, ARCHITECTURE y ART_BIBLE. No modifica el nuevo asset NPC sin seguimiento aportado por el creador.

## D. Dependencias
Godot 4.7.2, GdUnit4 6.2.3 y los derivados locales A-018/A-008 del candidato. Regeneración con Blender 4.5.3 LTS y SourceIO 6.1.0. El GLB mantiene 44 huesos y 19 clips. Sin nuevas fuentes externas ni cambios de licencia. Los originales se conservan.

## E. Automáticas
Análisis estático, importación, 45 casos de regresión (11 de armas, 18 de slots y 16 de paredes), arranque y dos sondas gráficas PASS. Comandos, cwd, exit y logs en [resultados](TEST_RESULTS.md), [manifest](TEST_MANIFEST.json) y `evidence/attempt_03/`. Las pruebas usan fixtures de guardado.

## F. Manual en Godot
Abrir `project.godot`, ejecutar F5 y recoger el revólver del suelo con F. Revisar pulgar y ausencia de los dos discos. Disparar con clic izquierdo, recargar con R y guardar/sacar con 1/2/3. Debe sostenerse con una mano; la izquierda solo aparece al recargar. Comparar con F10 activado y desactivado. Repetir tras cualquier cambio de pose o clips. Registrar aceptación en D085-VISUAL.

## G. Regresiones
Armas, munición, recarga interrumpida, slots, paredes, recogida mirando al suelo y Overdrive. Las claves ajenas al pulgar son idénticas a la revisión anterior. Límites de colisión, escala y encuadre idénticos. No se repiten suites globales ni export Windows para este ajuste local.

## H. Límites
Valoración artística y transiciones reservadas al creador. La variante local requiere sus derivados; el fallback genérico conserva su presentación anterior. No equivale al cierre artístico de B5 ni B7.

## I. Checklist del creador
- [ ] Aceptar el agarre derecho y el pulgar; confirmar la retirada de los discos marcados.
- [ ] Aceptar disparo, recarga y cambio de slot.
- [ ] Registrar aceptación o correcciones con referencia a C.

## J. Aceptación
Comprobaciones técnicas de esta revisión PASS. El creador aún no ha concedido APPROVED. Los estados de los lotes previos se conservan.

## K. Recuperación
Para comparar, abrir un worktree separado de `a54bb35` (versión anterior, sin aprobación visual nueva). No resetear el proyecto ni borrar partidas. Los fixtures se limpian dentro de `user://test_saves`; el arranque usa slot aislado.

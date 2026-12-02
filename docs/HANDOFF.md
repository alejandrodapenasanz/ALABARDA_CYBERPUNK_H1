# HANDOFF — B3 entregado para validación (INTEGRATION_READY)

**2026-12-02 · Claude.** B3 (H10 enemigos/arquetipos/patrullas, H11 sigilo con memoria/búsqueda/retorno, H12 cámaras/alarmas/cadáveres) está programado en la rama **`B3`**, creada desde `main` `2cf0829`. Checkpoints: `4bb030d` H10, `7ae0625` H11, `853200c` H12 `0a0433b` documentación y, tras la limpieza pedida por el creador (D-040), **C `3d7885ab1323c0f7711bc75dd320828260747da9`**: una sola carpeta `tests/` (unit, integration, support), runner `tools/run_tests.py`, herramientas de arte en `tools/art`, sin pruebas H1–H04 ni `validation/B02` (siguen en Git, `main` `2cf0829`); el juego no cambia. El paquete [validation/B03](../validation/B03/TEST_HANDOFF.md) es el commit P siguiente. Estado: H10–H12 `CODE_READY`, B3 `INTEGRATION_READY`. Nada validado ni aprobado, sin merge a main y sin inicio de B4.

Pruebas reales en el PC Claude con Godot 4.7.2 sobre un worktree limpio de C: importación, 92 unitarias, 136 de integración y arranque F5, todo PASS. [Resultados](../validation/B03/TEST_RESULTS.md).

Para jugarlo: en F5, la puerta del muro norte de la arena (a la derecha) lleva al sector de infiltración greybox.
- **Contenido:** tres rutas, cuatro enemigos de los tres arquetipos, tres cámaras y dos paneles de alarma.
- **HUD:** línea de sigilo y línea de alarma.
- **Controles:** no hay teclas nuevas; F también neutraliza paneles.

Arquitectura en [ARCHITECTURE](ARCHITECTURE.md#b3-h10h11h12--integration_ready--2026-12-02), valores provisionales en [BALANCE_PROVISIONAL](BALANCE_PROVISIONAL.md) y alcance de alertas (propuesta) en [GAME_DESIGN](GAME_DESIGN.md).

**Siguiente paso** ([next_prompt](../next_prompt.md)):
1. Codex valida de forma independiente el mismo C (intento 02).
2. El creador hace M-01…M-05 y decide sobre las propuestas (alcance de alertas, quién da la alarma, cámaras destruidas, valores).
3. Solo el creador puede aprobar B3 y autorizar su integración en main.

D-029, D-035 y D-038 siguen como presentación futura, sin implementar. No recrear B01 ni iniciar B4.

## Estado anterior · B2 aprobado

**2026-12-02 · D-039.** El creador aprueba B2 (H07/H08/H09) y ordena merge, publicación completa y eliminación de su rama. Se mantiene **main** como estable por su preferencia anterior. [Aprobación literal y alcance](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/2cf0829770f808fcd84fe6e80f8556327c40e262/validation/B02/APPROVAL.md). B1 conserva su aprobación; B3 sigue NOT_STARTED.

Entrega aprobada `86e478ab14678e3c9045a9826f0c6ccc6d0c9e22`, runtime C **`31d788a96488f9f314e3c40c609255d17261f91b`**. Automáticas previas sobre C limpio: 68 unitarias, 106 integración, importación, estático, arranque 600 frames y H1/H03/H04 PASS. [Resultados B2](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/2cf0829770f808fcd84fe6e80f8556327c40e262/validation/B02/TEST_RESULTS.md). Integración verificada sobre main `0065bba9d64177d38cccb14cf18fbb5f934da49d`: mismas 68+106, importación, arranque y regresiones PASS. [Resumen real](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/2cf0829770f808fcd84fe6e80f8556327c40e262/validation/B02/evidence/closure_20261202/main/summary.json). Runtime idéntico al candidato aprobado; documentos/evidencia de cierre posteriores no cambian gameplay.

M-01…M-05 OK y M-06 KO anteriores permanecen en su contexto. La aprobación global actual acepta la corrección D-037 y cierra BUG-B2-03; no inventa un nuevo desglose manual ni captura. BUG-B2-01/02 ya estaban cerrados. No quedan incidencias bloqueantes de B2 declaradas por el creador.

Juego normal: `scenes/main.tscn` (F5), `PlayerController` compartido, seis armas recogibles con F en el slot seleccionado incluso guardado, katana/desvío, energía por bajas, E mantenida para curar y tres ultimates. F en ULTIMATES cambia, Q activa; Aimbot permite liberar/cambiar objetivo. El arma atraviesa enemigos; cuerpo sólido; D-037 permite giro libre junto a pared mediante pose temporal y restauración. Se mantienen `tests/gameplay` y `tools/gameplay/run_tests.py`.

La aprobación funcional no convierte en arte final los modelos o clips provisionales. D-029 (cámara de muerte), D-035 (crosshair/rombo mayor) y D-038 (esqueletos visibles/HUD hacker con oclusión) siguen futuros; paleta, densidad, animaciones/audio de ultimates por concretar según [ART_BIBLE](ART_BIBLE.md). B3 requiere encargo expreso y rama propia desde main, con plantilla y H10–H12; [next_prompt](../next_prompt.md). No recrear B01/manual retirados ni iniciar otro lote por este cierre.

## Publicación y verificaciones de cierre

Merge real sin conflictos: `0065bba9d64177d38cccb14cf18fbb5f934da49d`, integra el cierre 14b854c sobre main 823ca363. Código/escenas/Resources/tests idénticos a C 31d788a; comprobado con git diff. Runner completo en main limpio: exit 0, 68+106, Godot 4.7.2.stable.official.ed1daf0bf; [argv/cwd/fechas](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/2cf0829770f808fcd84fe6e80f8556327c40e262/validation/B02/evidence/closure_20261202/main_checks/runner.json). Pipeline documental/estático y checkout portable PASS. Publicar main y retirar B2 local/remota están autorizados por D-039; siguiente lote requiere encargo propio.

# HANDOFF — B2 aprobado; integración en main

**2026-12-02 · D-039.** El creador aprueba B2 (H07/H08/H09) y ordena merge, publicación completa y eliminación de su rama. Se mantiene **main** como estable por su preferencia anterior. [Aprobación literal y alcance](../validation/B02/APPROVAL.md). B1 conserva su aprobación; B3 sigue NOT_STARTED.

Entrega aprobada `86e478ab14678e3c9045a9826f0c6ccc6d0c9e22`, runtime C **`31d788a96488f9f314e3c40c609255d17261f91b`**. Automáticas previas sobre C limpio: 68 unitarias, 106 integración, importación, estático, arranque 600 frames y H1/H03/H04 PASS. [Resultados B2](../validation/B02/TEST_RESULTS.md). La integración en main se verificará y registrará a continuación sin atribuir nuevas pruebas a código no ejecutado.

M-01…M-05 OK y M-06 KO anteriores permanecen en su contexto. La aprobación global actual acepta la corrección D-037 y cierra BUG-B2-03; no inventa un nuevo desglose manual ni captura. BUG-B2-01/02 ya estaban cerrados. No quedan incidencias bloqueantes de B2 declaradas por el creador.

Juego normal: `scenes/main.tscn` (F5), `PlayerController` compartido, seis armas recogibles con F en el slot seleccionado incluso guardado, katana/desvío, energía por bajas, E mantenida para curar y tres ultimates. F en ULTIMATES cambia, Q activa; Aimbot permite liberar/cambiar objetivo. El arma atraviesa enemigos; cuerpo sólido; D-037 permite giro libre junto a pared mediante pose temporal y restauración. Se mantienen `tests/gameplay` y `tools/gameplay/run_tests.py`.

La aprobación funcional no convierte en arte final los modelos o clips provisionales. D-029 (cámara de muerte), D-035 (crosshair/rombo mayor) y D-038 (esqueletos visibles/HUD hacker con oclusión) siguen futuros; paleta, densidad, animaciones/audio de ultimates por concretar según [ART_BIBLE](ART_BIBLE.md). B3 requiere encargo expreso y rama propia desde main, con plantilla y H10–H12; [next_prompt](../next_prompt.md). No recrear B01/manual retirados ni iniciar otro lote por este cierre.

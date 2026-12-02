# TEST_HANDOFF — revisión B2 (H07/H08/H09)

## A. Identidad y estado

2026-12-02, rama B2. C exacto **`e48fad52742c923535ed1c54700f5399d5f01507`**, base aprobada main `823ca3634b1c08be640453ebced21e9a06befece`. Paquete posterior contiene este handoff y los resultados. INTEGRATION_READY: automáticas 68+104 PASS; retest humano pendiente. No VALIDATED/APPROVED, no merge ni B3.

## B. Alcance

D-034: seis armas en el suelo con F, selecciona/guarda 1/2/3 sin perder destino, recogida equipa ahí; respeta no duplicados y colisión/estados. Aimbot mantiene objetivo móvil, permite liberarlo por ratón y adquirir otro sin cancelar duración ni pagar más energía. Dos blancos móviles y uno fijo, selector de ultimate rotulado; cabeza/cuerpo comparten salud y material de estado.

Se conservan H07 seis armas/recarga R/acciones secundarias/guardia katana, H08 energía por bajas y curación E, H09 Dead Eye/Aimbot/Overdrive. Q activa, F en consola ULTIMATES cambia equipada. D-035 (crosshair/rombo mayor) solo anotado; presentación final pendiente.

## C. Archivos

D-036 modifica `weapon_wall_guard.gd`, dos llamadas de movimiento en `player_controller.gd` y añade cuatro casos a `weapon_wall_test.gd`. La revisión D-034 anterior añadió `scripts/interaction/weapon_pickup.gd` y UID. Cambios locales en `scripts/main.gd`, `player_controller.gd`, `weapon_slots.gd`, `ultimate_controller.gd`, `target_dummy.gd`, `physics_layers.gd`; siete tests nuevos en `main_scene_test`, `weapon_slots_test`, `ultimates_test`. Modelo/posición del arma en mano intactos, sin assets externos.

D-036: arma atraviesa enemigos; cápsula sigue sólida; paredes bloquean arma. Misma envolvente visual en un cuerpo auxiliar WORLD, barrido de giro WORLD y resolución de movimiento para ambas colisiones.

## D. Dependencias e interfaces

Godot 4.7.2, GdUnit4 6.2.3 vendorizado, Python 3.11+ y tools/pipeline/requirements.txt. `selected_slot` separado de `equipped_slot=-1`; `pick_up_weapon(id)`, `manual_look(angular_delta)` y movimiento de TargetDummy de prueba. Capa 5 PICKUP solo para interacción F, paredes siguen bloqueando. D-027/D-030/D-033/D-034; pendientes P-001/P-006/P-011/P-017 y D-035.

## E. Automáticas

Crear worktree limpio de C, `validate_manifest.py validation/B02/TEST_MANIFEST.json --ready --candidate <C>` desde el paquete. En C: `python -X utf8 tools/pipeline/check_godot_static.py` y `python -X utf8 tools/gameplay/run_tests.py --godot <console real> --output <evidencia nueva fuera de C>`. No ejecutar marcadores literalmente.

PASS real: B2-STATIC 63 scripts/19 recursos; IMPORT; UNIT 68/68; INTEGRATION 104/104; SMOKE 600 frames; REGRESSION H1/H03/H04. Todos exit 0; [TEST_RESULTS intento 04](TEST_RESULTS.md), [summary](evidence/attempt_04/summary.json), [JUnit integración](evidence/attempt_04/gameplay_integration_reports/report_1/results.xml). Los intentos 01/02 y 03 prueban candidatos anteriores y se conservan.

## F. Manuales

Solo creador: [CREATOR_CHECKLIST](CREATOR_CHECKLIST.md), M-01…M-06. Las observaciones previas están en [fuente](evidence/manual_review_20261130/CREATOR_RESULTS.md); no validan por anticipado C nuevo. AutoHP y desvío comunicados OK; falta energía/E completa, seis armas y nuevas sensaciones de Aimbot.

## G. Regresiones

Se mantienen todas las aserciones anteriores. Casos nuevos: slot guardado/recogida, duplicado/ocupado/pared/muerte, ratón acumulado/liberación/readquisición, cabeza móvil/muerte, reloj de blanco y salud/color compartidos, F real en seis armas, selector/nombres. D-036 añade paso del arma a través de enemigos para los seis modelos, cápsula sólida, giro manual/asistido, pared con enemigo y daño cercano. H1 34 PASS/0 FAIL/1 NOT_RUN headless; H03 8+8, H04 4, negativo esperado exit 100.

## H. Límites y bugs

[BUG-B2-01](bugs/BUG-B2-01.md), [BUG-B2-02](bugs/BUG-B2-02.md): corrección técnica PASS, retest humano pendiente. Parámetros Aimbot 12° de viaje manual para liberar, cono total 10° al readquirir: provisionales. Marcadores actuales solo para cabezas vivas visibles durante Aimbot. No se demuestra legibilidad/estética con headless. Recogidas se consumen al recoger, F5 repone; no inventario persistente H18.

## I. Revisión del creador

En F5, comprobar todas las armas y la secuencia 1/1/F; cambiar ultimate con F y activar Q; liberar Aimbot y fijar otro blanco móvil. Añadir M-06: contacto con enemigos y paredes, giro/ataques a quemarropa. Comunicar OK/KO, SHA y aprobación o incidencias. No se asume aprobación de balance o presentación final.

## J. Aceptación

Automáticas críticas deben pasar sobre C exacto y el creador debe aceptar las manuales; solo él concede APPROVED. La revisión actual exige otro retest. D-035 no se considera implementado.

## K. Recuperación

Para deshacer D-036 por petición del creador, usar un revert revisado del commit e48fad5 y repetir regresiones; candidato anterior inmediato 66f784b, paquete a666708. Consultar C inicial `a362216` y paquete `bd2643d` en worktree separado. Base estable main `823ca363`. No reset --hard/clean/force-push. Cada fix requiere candidato nuevo, test afectado y regresiones; conservar logs previos.

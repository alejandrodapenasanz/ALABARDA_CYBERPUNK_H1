# BUG-B2-01 — acceso a armas y slot perdido al guardar

- H07, rama B2; candidato observado `a362216`, paquete `bd2643d`. Windows/Godot del informe técnico: Godot 4.7.2, Windows 11 Home 10.0.26300.
- Severidad: mayor para revisión de las seis armas; estado: CERRADO tras retest del creador 2026-12-02.
- Fuente: [revisión del creador](../evidence/manual_review_20261130/CREATOR_RESULTS.md). No captura nueva ni prueba manual de Codex.

## Reproducción y diagnóstico

En F5 el creador comunica que el armero solo cambia desde un lado y solo pudo probar cuatro armas. Además pide que tras 1/1 el slot siga siendo 1. Hecho de código: guardar pone `equipped_slot=-1`, y `cycle_equipped_weapon` rechazaba ese estado; no existía destino independiente. **HIPÓTESIS** para el acceso lateral: la envolvente del arma rechazaba un reemplazo cerca de la consola; no se ha atribuido una causa visual demostrada.

## Corrección y regresión

Por D-034 se sustituye la consola de armero por seis WeaponPickup en el suelo. `selected_slot` persiste, F equipa respetando estados/duplicados/paredes. Los pickups tienen capa de interacción propia, sin bloquear la envolvente. C `66f784b5d5a25b7142e27bb8ec2c61f10d44af95`; `main_scene_test` prueba F sobre las seis, `weapon_slots_test` prueba holster/recogida y rechazo por duplicado/estado/pared/muerte. [Intento 03](../evidence/attempt_03/summary.json) PASS. Revisión humana M-01/M-02 pendiente.

## Retest del creador · 2026-12-02

M-01/M-02 OK comunicado en el contexto de C e48fad5 / P 7743a88; [fuente y límites](../evidence/manual_review_20261202/CREATOR_RESULTS.md). Cierra esta incidencia; no aprueba B2, porque M-06 abrió BUG-B2-03. Las menciones de retest pendiente anteriores describen la entrega previa.

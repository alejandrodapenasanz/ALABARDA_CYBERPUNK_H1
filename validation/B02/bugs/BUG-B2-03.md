# BUG-B2-03 — la colisión del arma bloquea el giro junto a paredes

- B2 / H07-H09, rama B2. C observado en el contexto de entrega: `e48fad52742c923535ed1c54700f5399d5f01507`, paquete `7743a887d8202ba3439c9fbbfac36b0ea223a21a`.
- Entorno técnico: Godot 4.7.2.stable.official.ed1daf0bf, Windows 11 Home 10.0.26300. El creador no adjuntó versión/SHA/captura propios.
- Severidad: mayor de control y sensación de combate. Estado: CERRADO por aprobación expresa del creador D-039, 2026-12-02.
- Escena: `scenes/main.tscn`, F5, arma equipada, espalda junto a una pared. Frecuencia no cuantificada por el creador.
- [Fuente y aceptación de adaptación temporal](../evidence/manual_review_20261202/CREATOR_RESULTS.md).

## Reproducción

1. Acercar la espalda del jugador a una pared.
2. Intentar girar 360° con el ratón, sin apartarse.
3. La cámara deja de girar cuando la envolvente del arma toca la pared.

Observado: KO manual del creador, sin captura ni log de esa sesión. Esperado tras D-037: completar el giro; recoger/inclinar temporalmente el arma para evitar penetración y restaurar después su encuadre habitual. Paredes y daño siguen funcionando; enemigos no bloquean el arma (D-036).

## Diagnóstico

Hecho de código: `_turn_axis` limitaba yaw/pitch al máximo ángulo sin colisión. Los tests anteriores exigían ese bloqueo, conforme a D-030. No es un fallo de teclado ni pérdida de input: la regla de contacto estaba frenando la cámara. D-037 sustituye expresamente el bloqueo angular por adaptación temporal; las aserciones de no penetración se conservan y se amplían.

## Corrección y regresión

Aplicado en C `31d788a96488f9f314e3c40c609255d17261f91b`: `weapon_wall_guard.gd` adapta únicamente el transform temporal del arma, comprueba el volumen barrido con todas sus poses de animación y mantiene libre la cámara. La pose original se restituye cuando existe espacio. `would_overlap` consulta el candidato sin modificar el arma actual. Dos casos de giro/techo se actualizan por el cambio de requisito; se añaden giro completo con las seis armas y restauración del encuadre. [Intento 05](../evidence/attempt_05/summary.json): 68 unitarias y 106 integración PASS, importación, arranque, estático y regresiones PASS. Retest humano M-06 pendiente; M-01…M-05 OK del candidato anterior conservados.

## Cierre del creador — D-039

El creador aprueba B2 y solicita integrar/publicar la última entrega (86e478a, runtime 31d788a). [Fuente](../APPROVAL.md). Acepta globalmente la corrección D-037, sin un nuevo desglose de ejecución manual; no modificar el KO previo ni atribuir pasos a Codex. Las menciones de retest pendiente anteriores describen la entrega previa.

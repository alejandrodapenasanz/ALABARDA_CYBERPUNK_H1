# HANDOFF — B2 corregido; retest del creador pendiente

**2026-12-01.** B1 aprobado e integrado en main, paquete B01 retirado por D-032 y conservado en Git. B2 permanece en su rama, sin merge ni aprobación global. Base main `823ca363`; C de corrección **`66f784b5d5a25b7142e27bb8ec2c61f10d44af95`**. [Decisiones](DECISIONS.md), [paquete](../validation/B02/TEST_HANDOFF.md), [resultados](../validation/B02/TEST_RESULTS.md).

F5 sigue usando `scenes/main.tscn`/`scripts/main.gd` y PlayerController compartido. D-034: seis armas en el suelo, F equipa en selected_slot aunque esté guardado; sin duplicados y con colisión D-030. Aimbot permite liberar por ratón y adquirir otro objetivo sin terminar ni volver a pagar. Dos blancos móviles/uno fijo; cabeza y cuerpo comparten HP/color de estado. Selector ULTIMATES rotulado: F cambia, Q activa.

Automáticas de C en copia limpia: 68 unitarias, 100 integración, importación, estático, F5 600 frames y H1/H03/H04 PASS; [evidencia](../validation/B02/evidence/attempt_03/summary.json). Runner ejecutado 2026-11-30, estático/pipeline/entrega completados 2026-12-01. No manuales nuevas por Codex. Los 68+93 anteriores siguen siendo evidencia de a362216.

Revisión anterior del creador: armero con problema de acceso; probadas cuatro armas; desvío y autoHP OK comunicados; energía/E completa no confirmada; Aimbot requiere libertad de cambio de objetivo. La corrección pasa técnica y queda pendiente de [CREATOR_CHECKLIST](../validation/B02/CREATOR_CHECKLIST.md) en F5. No declarar VALIDATED/APPROVED ni empezar B3 por su existencia.

D-035 deja anotados **crosshair** y **rombo Aimbot más grande**, sin implementarlos ahora. No hay diseño final aprobado de animaciones/VFX/sonido de ultimates; H09 cierra funcionamiento, pulido posterior con el creador. Parámetros de liberación/readquisición siguen provisionales. D-029 cámara de muerte futura sigue pendiente, fuera de B2.

[next_prompt.md](../next_prompt.md) sirve para continuar tras el retest. El proyecto completo puede abrirse en otro PC con Godot disponible; no reconstruir jugadores ni escenas paralelas, ni recrear B01/manual retirados. Preservar el aspecto y posición del arma al ampliar geometría/colisiones.

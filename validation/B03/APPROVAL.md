# B3 — aprobación del creador · D-041

**2026-12-02 · APPROVED.** B3/H10–H12: enemigos, patrullas, sigilo con memoria, cámaras, alarmas y cadáveres en el juego F5.

## Fuente expresa

Respuesta del creador en el chat, transcrita sin los separadores de formato:

```text
B3 manual:
M-01 enemigos: OK
M-02 sigilo: OK
M-03 seguridad: OK
M-04 rutas: OK
M-05 reintento: OK

¿Apruebas B3?: sí

Pon en el fichero de next prompt el prompt para b4 y merge la rama b3 en main y eliminala
```

Entrega vigente P `1fb74c17d4b393300403988054bec6ec24327707`, candidato C **`3d7885ab1323c0f7711bc75dd320828260747da9`**. El creador no escribió un SHA manual: la asociación a esta entrega se registra por contexto, sin inventar versión, capturas, logs ni resultados por subpaso.

| Caso | Resultado comunicado |
|---|---|
| M-01 enemigos | PASS (OK del creador) |
| M-02 sigilo | PASS (OK del creador) |
| M-03 seguridad | PASS (OK del creador) |
| M-04 rutas | PASS (OK del creador) |
| M-05 reintento | PASS (OK del creador) |

## Alcance del cierre

Codex ejecutó independientemente importación, 92/92 unitarias, 136/136 integración, F5 headless 600 frames, estático y pipeline sobre C limpio: PASS, sin correcciones de código. [Intento 02](TEST_RESULTS.md), [auditoría C/P](evidence/attempt_02/codex_audit.json).

La aprobación acepta el funcionamiento entregado de B3 y autoriza integrarlo en `main`, retirar la rama B3 local/remota y preparar `next_prompt.md` para B4. Publicación de main dentro de la sincronización del proyecto autorizada previamente. Se conserva `validation/B03/` y la evidencia histórica; no se ha pedido borrar el paquete.

La aceptación del greybox no convierte cifras de IA/ruido/seguridad en balance final ni aprueba assets definitivos. No hay respuesta separada a la lista de propuestas: se acepta la implementación probada como parte de B3; P-001/P-003 siguen abiertos para ajuste y producción del contrato. D-029/D-035/D-038 y remates P-017 siguen futuros. **B4 permanece NOT_STARTED**: su prompt está preparado, no ejecutado.

## Corrección técnica de integración posterior

BUG-B3-01 reveló intermitencia del reloj del ejecutor headless en el primer merge. C2 `a57f41d394afdb37c8279821a14e799ed0c12e75` fija las suites a 60 Hz y pasa 92+136 con importación/smoke. Gameplay, datos y aserciones coinciden con el C aprobado por el creador. Se conserva esa aprobación funcional; no se atribuye al creador un retest adicional. [Fallo, diagnóstico y corrección](bugs/BUG-B3-01.md).

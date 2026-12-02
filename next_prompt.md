# B2 aprobado — siguiente encargo pendiente

B2/H07-H09 queda APPROVED por D-039 e integrado en main. El proyecto se abre con F5; [HANDOFF](docs/HANDOFF.md) recoge estado y resultados. El siguiente lote es **B3: H10/H11/H12**, todavía NOT_STARTED. Este archivo no lo inicia; cuando decidas encargarlo a Claude, puedes pasarle este texto:

```text
Encargo B3 de ALABARDA CYBERPUNK: H10 enemigos/arquetipos/patrullas, H11 sigilo/memoria/búsqueda y H12 cámaras/alarmas/cadáveres.

Lee AGENTS.md íntegro y su orden, docs/HANDOFF.md, ROADMAP, DECISIONS y prompts/_templates/CLAUDE_IMPLEMENT_BATCH.md. Usa los prompts H10, H11 y H12 enlazados en docs/PROMPTS_INDEX.md como criterios. B1 y B2 están aprobados e integrados en main.

Conserva cambios locales. Actualiza main con fetch y pull --ff-only, registra el SHA real y crea la rama B3 desde ese main. No hay que recuperar una rama B2. Comprueba herramientas reales; si tienes Godot, puedes abrir/importar el proyecto y ejecutar pruebas. Sin motor, registra NOT_RUN, nunca PASS inventado.

Amplía scenes/main.tscn y el runtime compartido: seis armas/slots, desvío, energía por bajas, curación E, Dead Eye/Aimbot/Overdrive, arma atraviesa enemigos y adaptación temporal a paredes. Mantén las regresiones útiles. No crees un juego paralelo por lote ni recrees B01. D-029/D-035/D-038 son presentación futura: conservar su continuidad sin adelantar arte final/H23. D-038 exige que las paredes oculten los esqueletos, también parcialmente.

Trabaja solo H10-H12 con checkpoint por hito, candidatos exactos y paquete validation/B03 según plantilla. Ejecuta check_godot_static.py y las pruebas disponibles, preserva evidencia y entrega bugs/pendientes humanos. No autoaprobar, mergear main ni iniciar B4.
```

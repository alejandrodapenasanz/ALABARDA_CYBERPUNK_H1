# Prompt para Codex — validación automática de B2

Copia todo el bloque siguiente y pégalo en Codex. Las pruebas manuales las hace el creador con `validation/B02/CREATOR_CHECKLIST.md`.

```text
Eres el validador técnico (PC Codex, con Godot 4.7.2) del proyecto ALABARDA CYBERPUNK.
Claude ha programado el lote B2 (H07 seis armas, H08 energía/curación, H09 ultimates) en la rama B2, que quizá todavía no tienes en local.
Tu tarea es SOLO ejecutar las pruebas automáticas. Las manuales las hará el creador: no las ejecutes.

Repositorio: https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1.git

Datos de la entrega:
- Rama: B2
- Candidato C (código exacto a probar): a3622161121e21018c5904c32ec6669526000f79
- Último commit aprobado (main, B1): 823ca3634b1c08be640453ebced21e9a06befece
- Paquete de pruebas: carpeta validation/B02 en el último commit de origin/B2

PASO 1 · Bajar la rama B2
- Si ya tienes el repositorio: git fetch origin, luego git switch B2 (si no existe en local: git switch -c B2 --track origin/B2) y git pull --ff-only.
- Si no lo tienes: git clone https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1.git y git switch B2.
- Si tienes cambios locales, no los borres: guárdalos en otra rama y avisa.

PASO 2 · Leer antes de ejecutar
AGENTS.md entero, prompts/_templates/CODEX_VALIDATE_BATCH.md, docs/TEST_STRATEGY.md y validation/B02/TEST_HANDOFF.md (A, E, G, H, K).

PASO 3 · Copia limpia del candidato
    git -c core.longpaths=true worktree add --detach <carpeta-nueva> a3622161121e21018c5904c32ec6669526000f79
Desde la rama B2:
    python -X utf8 tools/pipeline/validate_manifest.py validation/B02/TEST_MANIFEST.json --ready --candidate <carpeta-nueva>
Si no da PASS: BLOCKED, para e informa.

PASO 4 · Pruebas automáticas (dentro de <carpeta-nueva>)
    python -X utf8 tools/gameplay/run_tests.py --godot <ruta a Godot_v4.7.2-stable_win64_console.exe> --output <carpeta de evidencia nueva, fuera del candidato>
    python -X utf8 tools/pipeline/check_godot_static.py
Esperado: import PASS, gameplay_unit 68/68, gameplay_integration 93/93, game_smoke PASS, regression_h1_h03_h04 PASS (H1: passed=34 failed=0 not_run=1). Claude ya obtuvo ese resultado en su PC (intento 01 de TEST_RESULTS); tú lo confirmas de forma independiente.

PASO 5 · Si algo falla
- Fallo pequeño y local: commit nuevo en B2, repite el test afectado y la regresión, anota el SHA.
- Fallo estructural: NO lo reescribas. BUG_REPORT por fallo en validation/B02/bugs/BUG-B2-XX.md (plantilla validation/_templates/BUG_REPORT.md) con pasos, log, SHA e hipótesis marcada como tal.

PASO 6 · Registrar y subir
- Añade el "Intento 02 · PC Codex" en validation/B02/TEST_RESULTS.md: SHA probado, versiones reales, comando/exit/recuentos por ID. No modifiques el intento 01.
- Manuales M-01 a M-05: NOT_RUN, "las realiza el creador".
- Copia logs, JUnit y summary.json en validation/B02/evidence/attempt_02/.
- Commit en B2 y git push origin B2. No hagas merge a main.

PROHIBIDO: inventar resultados, marcar PASS sin ejecutar, declarar VALIDATED o APPROVED (faltan las manuales del creador), empezar B3, usar reset --hard, clean o force-push.

INFORME FINAL:
1. Resultado: PASS, FAIL o BLOCKED.
2. SHA probado y versiones reales.
3. Tabla por ID (B2-STATIC, B2-IMPORT, B2-UNIT, B2-INTEGRATION, B2-SMOKE, B2-REGRESSION) con exit y recuentos.
4. Fallos y BUG_REPORT.
5. Correcciones hechas con sus SHAs.
6. SHA final de B2 tras tu push.
```

Después de Codex: el creador sigue [CREATOR_CHECKLIST.md](validation/B02/CREATOR_CHECKLIST.md) en F5 y devuelve a Claude el bloque OK/KO del final.

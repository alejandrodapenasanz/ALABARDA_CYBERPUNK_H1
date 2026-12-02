# B3 entregado — validación independiente pendiente

B3/H10-H12 está `INTEGRATION_READY` en la rama `B3` (candidato C `0a0433b9a1785777bfe9ff28a161ca2a201a26f0`). Las automáticas pasaron en el PC Claude con Godot; falta la validación independiente de Codex y la revisión manual del creador. Este archivo no aprueba nada ni inicia B4. Cuando decidas encargarlo a Codex, puedes pasarle este texto:

```text
Validación B3 de ALABARDA CYBERPUNK (H10 enemigos, H11 sigilo, H12 cámaras/alarmas/cadáveres).

Lee AGENTS.md íntegro y su orden, docs/HANDOFF.md y validation/B03/TEST_HANDOFF.md (A-K), TEST_MANIFEST.json y TEST_RESULTS.md.

Haz fetch de la rama B3. Crea un worktree limpio en el C exacto 0a0433b9a1785777bfe9ff28a161ca2a201a26f0 (git -c core.longpaths=true worktree add --detach) y comprueba HEAD y git status vacío. Ejecuta en él python -X utf8 tools/gameplay/run_tests.py --godot <Godot 4.7.2 console> --output <carpeta nueva fuera del candidato>, run_checks.py y validate_manifest.py validation/B03/TEST_MANIFEST.json --ready --candidate <worktree>. Registra el intento 02 en TEST_RESULTS.md (SHA, versiones, comando/cwd/exit/recuentos 92 y 136 por ID) con evidencia en validation/B03/evidence/attempt_02, sin tocar el intento 01.

Si todo pasa: B3 queda listo para las manuales del creador (validation/B03/CREATOR_CHECKLIST.md, M-01…M-05). Si algo falla: VALIDATION_FAILED con BUG_REPORT en validation/B03/bugs/. Corrige solo fallos pequeños/locales con un commit nuevo en B3 y repite; devuelve los estructurales a Claude. No apruebes B3, no mergees a main y no inicies B4.
```

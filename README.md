# ALABARDA CYBERPUNK — proyecto Godot completo

Abre `project.godot` con **Godot 4.7.2 estándar** y pulsa **F5**. La entrada normal es `scenes/main.tscn`: jugador compartido, seis armas, slots, energía, curación, ultimates y sector de infiltración con enemigos/sigilo/seguridad. **B1, B2 y B3 están APPROVED por el creador e integrados en main** (D-031/D-039/D-041).

Controles: WASD, dash WW/AA/SS/DD, Shift, Espacio, ratón, clic atacar, clic derecho secundaria por arma, 1/2/3 slots (repetir guarda), R recargar, E mantener = curar, Q ultimate, F interactuar y Esc liberar cursor. En la arena de entrenamiento, F recoge armas del suelo en el slot seleccionado; F en ULTIMATES cambia la habilidad equipada. No es el contrato Yakuza final. El arma atraviesa enemigos, el cuerpo conserva colisión y el arma se adapta temporalmente al contacto con paredes para permitir girar.

El repositorio incluye escenas, scripts, Resources, shaders, assets redistribuibles, fuentes artísticas propias, GdUnit4, documentación y pruebas útiles. Godot regenera `.godot` al importar. [Guía para otro ordenador](docs/GITHUB_TRANSFER.md), [aprobación B2](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/2cf0829770f808fcd84fe6e80f8556327c40e262/validation/B02/APPROVAL.md), [resultados](docs/VALIDATION.md).

```powershell
python -X utf8 tools/pipeline/verify_checkout.py
python -X utf8 tools/pipeline/check_godot_static.py
python -X utf8 tools/run_tests.py --godot <ruta_console.exe> --output <directorio_nuevo_fuera_del_proyecto>
```

Resuelve los marcadores antes de ejecutar. Cobertura actual en main: 92 unitarias (`tests/unit`) y 136 de integración (`tests/integration`) y arranque de la entrada F5. El prototipo H1 y las pruebas H02–H04 se retiraron del árbol (D-040) y siguen en el historial de Git; el laboratorio visual permanece en `scenes/art_reference/modern_psx_lab.tscn` para F6.

Lee [AGENTS](AGENTS.md), [HANDOFF](docs/HANDOFF.md), [arquitectura](docs/ARCHITECTURE.md) y [roadmap](docs/ROADMAP.md). B3 aprobado ([registro](validation/B03/APPROVAL.md)); B4 INTEGRATION_READY en la rama `B4-B5` ([paquete](validation/B04/TEST_HANDOFF.md), pendiente de validación y aprobación); B5 BLOCKED hasta aprobar e integrar B4. [next_prompt](next_prompt.md) contiene ambos prompts, con B5 después de aprobar e integrar B4. La presentación futura de Aimbot (esqueletos/HUD hacker), crosshair, rombo mayor y cámara de muerte están definidos/anotados, todavía sin implementar. La evidencia B1 se conserva en Git; las suites actuales protegen el juego integrado.

# ALABARDA CYBERPUNK — proyecto Godot completo

**Dirección artística vigente · D-045:** [GoldSrc-to-Early-Source Cyberpunk](docs/ART_BIBLE.md), dentro de Early-2000s Cyberpunk / Y2K Techno-Grunge. Fidelidad ligeramente superior a Condition Zero e inferior a Source; CRT, herramientas, cables y equipamiento industrial con protagonismo. [Migración documental y revisión pendiente](docs/ART_DIRECTION_MIGRATION_D045.md). La ruta histórica `modern_psx_lab.tscn` conserva su nombre y comportamiento.


Abre `project.godot` con **Godot 4.7.2 estándar** y pulsa **F5**. La entrada normal es `scenes/main.tscn`: jugador compartido, seis armas, slots, energía, curación, ultimates y sector de infiltración con enemigos/sigilo/seguridad. **B1, B2 y B3 están APPROVED por el creador e integrados en main** (D-031/D-039/D-041).

Controles: WASD, dash WW/AA/SS/DD, Shift, Espacio, ratón, clic atacar, clic derecho secundaria por arma, 1/2/3 slots (repetir guarda), R recargar, E mantener = curar, Q ultimate, F interactuar y Esc liberar cursor. En la arena de entrenamiento, F recoge armas del suelo en el slot seleccionado; F en ULTIMATES cambia la habilidad equipada. No es el contrato Yakuza final. El arma atraviesa enemigos, el cuerpo conserva colisión y el arma se adapta temporalmente al contacto con paredes para permitir girar.

El repositorio incluye escenas, scripts, Resources, shaders, assets redistribuibles, fuentes artísticas propias, GdUnit4, documentación y pruebas útiles. Godot regenera `.godot` al importar. [Guía para otro ordenador](docs/GITHUB_TRANSFER.md), [aprobación B2](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/2cf0829770f808fcd84fe6e80f8556327c40e262/validation/B02/APPROVAL.md), [resultados](docs/VALIDATION.md).

```powershell
python -X utf8 tools/pipeline/verify_checkout.py
python -X utf8 tools/pipeline/check_godot_static.py
python -X utf8 tools/run_tests.py --godot <ruta_console.exe> --output <directorio_nuevo_fuera_del_proyecto>
```

Resuelve los marcadores antes de ejecutar. Cobertura actual en main: 92 unitarias (`tests/unit`) y 136 de integración (`tests/integration`) y arranque de la entrada F5. El prototipo H1 y las pruebas H02–H04 se retiraron del árbol (D-040) y siguen en el historial de Git; el laboratorio visual permanece en `scenes/art_reference/modern_psx_lab.tscn` para F6.

Lee [AGENTS](AGENTS.md), [HANDOFF](docs/HANDOFF.md), [arquitectura](docs/ARCHITECTURE.md) y [roadmap](docs/ROADMAP.md). B3 y B4 aprobados (D-041, D-043; sus paquetes de validación se conservan en Git). B5 INTEGRATION_READY en la rama `B4-B5` (pendiente de validación y aprobación; [paquete](validation/B05/TEST_HANDOFF.md)); B4 y B5 no están fusionados en main. La presentación futura de Aimbot (esqueletos/HUD hacker), crosshair, rombo mayor y cámara de muerte están definidos/anotados, todavía sin implementar. La evidencia B1 se conserva en Git; las suites actuales protegen el juego integrado.

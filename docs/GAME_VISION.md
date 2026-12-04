# ALABARDA STUDIOS — GAME VISION

**Nota de continuidad 2026-12-04:** la edición D-045 cambia solo arte. Las secciones inferiores de estado conservan su fotografía histórica de 2026-11-22; para estados actuales de lotes y capacidades de los PC prevalecen [HANDOFF](HANDOFF.md) y [DEVELOPMENT_WORKFLOW](DEVELOPMENT_WORKFLOW.md). No se reinician lotes aprobados.

**Versión:** 1.1 · 2026-11-22 · migración aprobada por el creador 2026-11-23 (D-028).
**Estado:** decisiones creativas aprobadas; balance y producción artística detallada pendientes.

## Fantasía
Boomer shooter FPS 3D para PC/Windows en Godot 4, estética **GoldSrc-to-Early-Source Cyberpunk** (familia Early-2000s Cyberpunk / Y2K Techno-Grunge), mercenario cyborg con brazo izquierdo robótico. Contratos de exterminio con rutas tácticas y combate contundente. Dos especializaciones emergentes sin clases: Ninja (movilidad, silencio, precisión) y Tanque (resistencia, potencia); híbridos permitidos.

## Pilares
1. El combate debe ser divertido sin escasez de munición convencional: reserva infinita, cargadores y recargas animadas.
2. Dos barras independientes: salud 0–100 con regeneración automática tras espera sin daño y curación manual E; energía 0–150 solo por bajas (y ascensor), sin pasiva, compartida entre E y ultimate. Matar no cura HP. F extracción SUPERSEDED; [contrato y cifras provisionales](HEALTH_ENERGY_CONTRACT.md).
3. Sigilo completo: infiltración, detección, combate, ruptura de contacto y búsqueda con memoria. Es reversible salvo si se activa una alarma general, que impide recuperarlo durante el resto del intento.
4. Progresión física y persistente en guarida: comprar, recibir paquete, transportar, montar/instalar, equipar. El firmware empieza a aplicar efectos al instalar el USB.
5. Estética homogénea mediante producción híbrida y progresiva: assets gratuitos legales seleccionados/adaptados, props propios, materiales/shaders y protagonistas personalizados; IA como apoyo conceptual.

## Dirección artística [APROBADA · D-045]

**GoldSrc-to-Early-Source Cyberpunk**: fidelidad ligeramente superior a Counter-Strike: Condition Zero (2004) e inferior a Counter-Strike: Source (2004), con arquitectura, proporciones, geometría y texturas de FPS PC de principios de los 2000. Un futuro industrial decadente y hacker dentro de la familia **Early-2000s Cyberpunk / Y2K Techno-Grunge**; PC/PS2 2000–2005 como marco de época.

Low/mid-poly según importancia, texturas sencillas pero legibles, materiales gastados, CRT, herramientas, cableado y equipamiento con más protagonismo que el posprocesado moderno. No imponer limitaciones PS1, modelos excesivamente simplificados, nearest global ni límites universales de polígonos. Efectos retro sutiles, configurables/desactivables; controles, lectura y animaciones modernas.

D-017 queda sustituida en identidad/fidelidad; D-019–D-021 conservan aprobaciones experimentales históricas, sin validar automáticamente esta dirección en nuevas escenas. [ART_BIBLE](ART_BIBLE.md) es la fuente detallada. La dirección está aprobada; esta entrega documental y la realización visual requieren sus revisiones respectivas. No cambia gameplay, narrativa ni alcance.

## Bucle
Guarida → PC (tienda + contratos) → entregas/workbench/árbol de firmware/loadout → contrato Yakuza de tres plantas → boss de dos fases → recompensas/trofeo → guarida. Contrato repetible.

## Estado y trabajo

H1–H04 cerrados con alcance de validación conservado en [VALIDATION](VALIDATION.md). H1 jugable y laboratorio H04 experimental; sistemas futuros no implementados. B1 NOT_STARTED. Claude programa, Codex valida, creador aprueba según [workflow](DEVELOPMENT_WORKFLOW.md).

Fuente histórica: [GDD H1](GDD_TECNICO_H1.md); PDF original ausente, no cotejado. Decisiones posteriores prevalecen. Esta migración no amplía el MVP ni aprueba balance.

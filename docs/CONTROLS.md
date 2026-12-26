# Controles — contrato futuro y estado real

**Revisado 2026-12-01 · D-025/D-026/D-027/D-031/D-033/D-034; B1 APPROVED, B2 INTEGRATION_READY, retest pendiente.** Controles del laboratorio separados del gameplay. [Curación E](HEALTH_ENERGY_CONTRACT.md).

| Acción | Decisión futura | Estado real / límite |
|---|---|---|
| Mover | WASD | APROBADA; existe en el juego actual |
| Dash | WW / AA / SS / DD | APROBADA; implementado en el juego normal F5; Q solo en la fixture histórica H1 |
| Curación | Mantener E, incluso junto a objetos | APROBADA; implementada en B2 (H08), pendiente de validación |
| Interacción | F (acción distinta de E, configurable) | APROBADA D-027; implementado y aprobado en el juego normal |
| Slot 1 | Seleccionar/guardar | APROBADA; slot libre sin categoría (D-027), sin duplicados (D-033); implementado B2 |
| Slot 2 | Seleccionar/guardar | Igual; H07 |
| Slot 3 | Seleccionar/guardar | Igual; H07 |
| Apuntar/disparar | Clic izquierdo ataca; clic derecho = secundaria por arma (D-033) | Rifle: mantener = mira. Escopeta: 2 cañones (1 si solo queda uno). Katana: mantener = guardia que rebota balas hacia la mira. Resto: sin efecto |
| Salto/sprint | Espacio/Shift actuales | Continuidad H1; remapeo futuro |
| Recargar | R (D-033) + automática al vaciar | En el juego actual R recarga (D-033); el reinicio de blancos con R pertenece solo a la fixture histórica H1 |
| Ultimate | Q (D-033) | Implementada en B2 (H09); requiere 100 de energía. Dead Eye con arma de fuego (D-091): clic izquierdo marca, Q otra vez dispara las marcas |
| Menú/pausa/cursor | **Esc = menú de pausa** (D-055) | Esc congela el mundo y abre MENÚ / OPCIONES / CONTROLES / MIRA. Esc de nuevo reanuda. |
| Mira | **Esc → Mira → Tipo de mira** | D-066. Pulsa una de las siete miniaturas o usa ←/→ en la primera fila. Barras XL reproduce la referencia del creador. Barras es la versión pequeña. ↑/↓ eligen la fila y ←/→ cambian el valor. Clic izquierdo avanza y derecho retrocede. Se guarda cada cambio. «Restablecer mira» recupera los valores de [la escena](../scenes/ui/crosshair.tscn). |
| Guantes | Esc → Opciones → Guantes | D-063. Desactivados por defecto. La selección se guarda en las opciones y se conserva al alternar F10. |
| Extracción | No existe | F mantenida para extraer SUPERSEDED; F pasa a interacción (D-027) |

## Dash

Dos eventos nuevos de la **misma tecla** dentro de una ventana configurable: WW adelante, SS atrás, AA izquierda, DD derecha. WA/WD y parejas mixtas no activan. Ignorar auto-repeat; un par como máximo un dash, sin reutilizar el segundo evento para duplicar activación. Cooldown configurable, colisiones y estados incompatibles de movimiento/animación; conservar desplazamiento normal. Ventana sin cifra aprobada: documentar una propuesta configurable al implementar y probar activaciones accidentales. Dash para todos los builds; perks futuros sujetos a aprobación.

## Slots

Desde sin arma, pulsar 1/2/3 equipa su asignación. Repetir el equipado guarda. Otro slot cambia directamente al destino respetando animación, sin desarmado artificial intermedio. Separar ID de slot y arma asignada. **Tres armas cualesquiera sigue vigente** (D-027): 1/2/3 son slots libres sin categoría, se admite cualquier combinación, incluidas tres armas cuerpo a cuerpo; duplicados prohibidos por D-033; salir con loadout incompleto sigue pendiente en P-011. Un fixture vacío debe ser robusto sin aprobar salir al contrato con menos armas. Resolver inputs rápidos/simultáneos en orden determinista documentado y un único estado final.

## Casos y cobertura

CT-01…CT-05 y separación F/E de CT-06 se probaron y aprobaron en B1; la curación E de H08 y CT-07…CT-10 siguen pendientes de B2. Ver resultados por SHA en VALIDATION.

| ID | Entrada | Resultado exigido | Hito |
|---|---|---|---|
| CT-01 | WW/AA/SS/DD dentro de ventana | Un dash en cada dirección | H05 |
| CT-02 | Dos iguales lentas; WA/WD | Movimiento sin dash | H05 |
| CT-03 | Tecla mantenida, auto-repeat, par en cooldown | Sin activación extra | H05 |
| CT-04 | Dash contra pared/estado incompatible | Sin atravesar ni estado imposible | H05 |
| CT-05 | Movimiento simple/sprint/salto/ratón | Regresión de movimiento y cámara | H05 |
| CT-06 | E junto a objeto e interacción separada | Sin doble comando; curación cuando exista H08 | H05/H08 |
| CT-07 | Desarmado → cada slot → mismo slot | Equipa y guarda correctamente | H07 |
| CT-08 | 1→2→3 con armas asignadas cualesquiera | Cambio directo sin categorías obligatorias | H07 |
| CT-09 | Slot vacío de fixture, inputs rápidos/simultáneos | Sin bloqueo ni duplicación | H07 |
| CT-10 | Recarga/recuperación y cambio de slot | Estados coherentes, sin disparo indebido | H07 |

Claude prepara tests, escenas y pasos por lote; Codex ejecuta; creador valida sensación/legibilidad. La integración conserva los casos aprobados; sus resultados no se atribuyen a mecánicas futuras.


## Recogidas y Aimbot — D-034

Tras pulsar 1 y después 1 para guardar, el slot seleccionado sigue siendo 1 (igual con 2/3). F sobre un arma del suelo la recoge y equipa en ese slot. Si ya está en otro slot, el HUD lo indica y no crea duplicados. F en la consola rotulada ULTIMATES cambia la habilidad equipada mientras no haya otra activa; Q la activa con 100+ energía.

B3 (sin teclas nuevas): **F** sobre un panel de alarma del sector lo neutraliza mientras no se haya disparado. Correr (Shift) hace pasos audibles a 8 m; andar, a 1,5 m. El dash y los aterrizajes fuertes también hacen ruido (valores en BALANCE_PROVISIONAL).

En Aimbot, apartar el ratón libera el objetivo; la ultimate continúa. Acercar la mira a otro rombo vuelve a fijarlo. Parámetros provisionales en BALANCE_PROVISIONAL. Sus pruebas nuevas pasan automáticamente; falta confirmar la sensación en ventana real.

## Consolas y terminal provisional — B4

Sin teclas nuevas en el mundo: **F** sobre las consolas de la arena. **DIFICULTAD** (oeste, junto a ULTIMATES) pasa al perfil siguiente (FÁCIL → NORMAL → DIFÍCIL), lo guarda y reinicia el intento. **TERMINAL DE COMPRAS** y **ESTACIÓN USB** (pared este) abren la terminal provisional. Dentro de la terminal, solo teclado: ↑/↓ o W/S eligen, ←/→ o A/D cambian de pestaña (FIRMWARE, ARMAS, MEJORAS), F o Intro confirman, R dos veces hace el respec completo (pestaña FIRMWARE), ESC o TAB cierran. Mientras está abierta, ni las teclas ni el ratón llegan al mundo (E no cura, 1/2/3 no cambian de arma). Todo es provisional hasta la guarida H16 y el USB físico H17.

## Guarida, ordenador, entregas y arsenal — B5

**2026-12-04 · D-044:** el escritorio tiene cinco monitores. Apuntar al **central** y pulsar F abre el panel grande existente (elección expresa del creador); los cuatro secundarios solo muestran bucles decorativos. ESC/TAB cierran y devuelven el control. Sin nuevos controles.

Sin teclas nuevas: todo usa **F** (interactuar) y **E** solo cura. La terminal de compras y la estación USB de la arena se retiran; la consola de DIFICULTAD sigue en la arena.

- **Entrar:** la puerta de la pared oeste de la arena (cartel GUARIDA) lleva a la guarida. Dentro: ORDENADOR, ARSENAL (pared de armas), VITRINA DE TROFEOS y MESA DE TRABAJO, cada uno con su aviso F.
- **Ordenador y arsenal:** F abre. Teclado como en B4 (↑/↓ o W/S eligen, ←/→ o A/D cambian de pestaña, F o Intro confirman, R dos veces = respec en FIRMWARE, ESC o TAB cierran). **Ratón:** el cursor aparece al abrir; clic en una pestaña la abre; clic en una fila la elige y un segundo clic sobre ella la confirma; la rueda desplaza. Al cerrar vuelve el control FPS. El mundo no se pausa, pero el jugador no recibe entrada.
- **Paquetes:** al llegar uno suena el timbre junto a la puerta. F sobre el paquete lo recoge. Con él en las manos no se ataca, recarga, cambia de slot ni usa la ultimate; E sí cura. F mirando la MESA lo deja en ella; F mirando a otro sitio lo suelta delante.
- **Montaje:** F en la mesa empieza el paso siguiente (arma 4 pasos, mejora 3, USB 1). Alejarse más de 3 m, abrir una terminal o morir cancela solo ese paso. Un paquete bloqueado (mejora sin su arma montada, USB sin sus prerrequisitos) se retira de la mesa con F. Instalar una mejora o un USB reinicia el intento al momento para aplicarlo.
- **Arsenal:** SLOT 1/2/3 asignan cualquier arma montada a cualquier slot o lo vacían (sin duplicados); ULTIMATE elige la equipada (Q la activa); FIRMWARE solo muestra lo instalado. El cambio se aplica al momento y se guarda.
- **Reiniciar dentro de la guarida** reaparece en su entrada.


## Pausa, opciones, ayuda y remapeo — B7 (H22, D-055)

- **Esc** abre el menú de pausa y congela el mundo (también el reloj del contrato). Con el ORDENADOR o el ARSENAL abiertos, Esc los cierra como antes y no abre la pausa.
- **Menú:** ↑/↓ o W/S eligen, ←/→ o A/D cambian un valor (o la pestaña si la fila no tiene valor), TAB pasa de pestaña, F/INTRO/ESPACIO aceptan, Esc continúa. **Ratón:** clic en una pestaña la abre; clic en una fila la acepta; en un valor, clic izquierdo sube y derecho baja.
- **MENÚ:** CONTINUAR · ABANDONAR CONTRATO (solo dentro de un contrato; sin pago, vuelve a la guarida; pide confirmación) · SALIR DEL JUEGO (pide confirmación; el progreso ya está guardado).
- **OPCIONES:** sensibilidad del ratón (×0,25–×3), volumen (0–100 %), campo de visión (60–100°), ventana / pantalla completa, resolución (1280×720, 1600×900, 1920×1080), efecto PSX, ayuda en pantalla, subtítulos de sonido (el timbre de las entregas), restablecer.
- **CONTROLES:** remapeo de las 13 acciones de teclado (mover, correr, saltar, interactuar, curar, recargar, ultimate, slots). Se rechaza una tecla ya usada por otra acción y las reservadas **Esc, F1, F10, INTRO y TAB**. Clic izquierdo/derecho quedan en el ratón. El dash sigue siendo el doble toque de la tecla de dirección que se haya asignado. Las teclas de navegación del ordenador/arsenal no cambian.
- **F1** muestra u oculta la ayuda en pantalla; **F10** activa o desactiva el efecto PSX. Ambos se guardan.
- **Primera vez:** mientras no exista el archivo de opciones, la ayuda empieza con una línea de bienvenida que indica el camino (guarida → ordenador → contrato). Desaparece al guardar cualquier opción. Abrir el juego no escribe ningún archivo.
- Las opciones se guardan en `settings.cfg`, junto a la partida (`%APPDATA%\Godot\app_userdata\ALABARDA -- Cyberpunk\saves\`), separadas del progreso. Un archivo dañado o manipulado vuelve a los valores por defecto.

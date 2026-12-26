# ART_BIBLE — GoldSrc-to-Early-Source Cyberpunk

## D-105 · Caídas de enemigos · 2026-12-22

Encargo expreso de ragdoll: transición desde la pose actual, articulaciones con límites, caída por gravedad y respuesta moderada al impacto. El ninja suelta la katana al morir; el agarre de ambas manos sigue intacto durante combate. Los tres arquetipos y el jefe conservan su aspecto provisional. Reutiliza A-029 sin alterar fuentes ni materiales. Acabado de las caídas y parámetros visuales pendientes del creador; no aprueba la futura muerte del protagonista D-029.

## D-104 · Ninja de pruebas · 2026-12-21

Por encargo expreso del creador, A-031 es un ninja experimental de la arena. Guardia y defensa agarran la katana con ambas manos y dedos cerrados; tres ataques diferenciados con recuperación visible. Rig preparado en Blender, texturas originales y acabado general D-054. La aceptación artística y el balance siguen pendientes.

## D-102/D-103 · Revólver a una mano · 2026-12-18

Por encargo del creador, el revólver se sostiene y dispara con la derecha; el pulgar apoya por fuera de la empuñadura. Se retiran los dos discos traseros marcados en su captura. La izquierda solo interviene en las recargas. Tamaño/encuadre D-066 conservados. Acabado y transiciones pendientes del creador.

**D-057 · 2026-12-12**. En la Beretta, separar visualmente el deslizamiento rápido de la corredera y el arco de recuperación del conjunto mano/pistola. Mantener el extremo visible durante varios fotogramas con D-054. La cámara permanece estable. Ajuste local pendiente de valoración visual.

**D-056 · 2026-12-11:** mejora local de definición de la Beretta con Blender: recuperar las imágenes mayores del propio pack, conservar UV/silueta/animaciones/encuadre, material oscuro propio en silenciador y gatillo. La revisión no altera el aspecto global **D-054** (PS1–PS2, F10), que prevalece sobre las restricciones históricas de posprocesado inferiores. Acabado pendiente del creador; [entrega](../validation/B05/texture_review_20261211/TEST_HANDOFF.md).

**D-049 · 2026-12-07:** el creador autoriza pruebas reales. Codex comprueba manos/arma visibles con las seis armas y ajusta pistola/manos 8 cm arriba para mostrar el agarre. [Capturas reales](../validation/B05/TEST_HANDOFF.md), sin cambios a las fuentes o licencias. PASS técnico de presencia/animaciones no aprueba el acabado, las poses ni su semejanza con las referencias del creador; esa valoración sigue pendiente.

**D-048 · 2026-12-06:** el creador extiende los brazos/guantes A-008 a todas las armas en primera persona, con su referencia de CS. Agarres específicos para las seis armas, EoTech con sus animaciones propias. Esto no aprueba los agarres ni el acabado cyborg; feedback visual pendiente sin nueva ejecución de Godot. No se sustituye la dirección D-045 ni se impone el estilo PSX al entorno.

**Prueba local D-047 · 2026-12-06:** el creador selecciona el revólver EoTech y los brazos/guantes A-008 existentes. Relación arma/brazos y encuadre toman sus imágenes de Counter-Strike: Source como referencia: arma ampliada ×1,35, conjunto más cercano. Se adaptan brazos al rig y animaciones suministrados; no impone técnicas PSX al resto del juego ni resuelve el acabado cyborg final. [Registro](ASSET_REGISTRY.md). Revisión visual pendiente del creador; por petición expresa no se abre Godot ni se prueban estos ajustes finales.

**Prueba local D-046 · 2026-12-04:** por selección expresa del creador, Retro Pc ocupa el centro del escritorio de cinco CRT; la pistola suministrada sustituye su representación provisional en este PC. Gráficos originales con paletas cian/magenta/violeta/ámbar/turquesa diferenciadas por monitor, bucles de 8 s y pantalla central que mantiene F/panel grande. Sin nuevo posprocesado ni reducción artificial de geometría/texturas. [Assets, adaptaciones y límites](ASSET_REGISTRY.md); acabado y coherencia visual pendientes del creador, sin convertir esta muestra en asset final.


**Dirección APROBADA · D-045 · 2026-12-04. Entrega de migración documental PENDING_APPROVAL del creador.** Fuente principal de arte junto a [DECISIONS](DECISIONS.md). Familia estética: **Early-2000s Cyberpunk / Y2K Techno-Grunge**. Sustituye la identidad principal Modern PSX de D-017, conservada como antecedente. No aprueba assets, imágenes finales ni cambios técnicos por sí misma.

## Identidad, fidelidad y referencias

Un futuro cyberpunk decadente imaginado desde los FPS de PC de principios de los 2000: arquitectura industrial, proporciones creíbles, tecnología reutilizada y cultura hacker. **Fidelidad visual ligeramente superior a Counter-Strike: Condition Zero (2004) e inferior a Counter-Strike: Source (2004)**, según la precisión expresa del creador. Es una referencia cualitativa de conjunto, no una exigencia de usar sus motores, recursos o límites técnicos.

PC/PS2, aproximadamente 2000–2005, es el marco de época. Postal 2 (2003), Deus Ex (2000) y Max Payne (2001) aportan atmósfera urbana, espacio vivido y lenguaje de FPS; la horquilla Condition Zero–Source concreta la fidelidad. Son referencias, no licencias para copiar personajes, mapas, marcas, sonidos o texturas. CRT, herramientas, cableado, servidores y piezas mecánicas deben aportar más identidad que el posprocesado moderno.

## Filosofía y prioridades

Combinar detalle ambiental reconocible, low/mid-poly y texturas sencillas con legibilidad moderna y animaciones fluidas. El espacio debe parecer usado, reparado y habitado. Mantener coherencia entre arquitectura, armas, brazo y personajes; reservar mayor detalle para lo que se observa de cerca. La ambientación nunca debe ocultar información necesaria para apuntar, esquivar, infiltrarse o interactuar.

Evitar PS1 horror, demake extremo, geometría de juguete, escenarios vacíos, estética limpia minimalista, vaporwave y synthwave dominados por neón rosa/azul. No emular artificialmente las limitaciones de PS1 ni imponer degradación para aparentar antigüedad.

## Modelado y geometría

Siluetas contundentes y proporciones funcionales; arquitectura modular con espesor, marcos, juntas, conducciones y equipamiento. Añadir geometría donde cambie la silueta, el volumen o la lectura cercana. Tornillos, rejillas y desgaste pueden resolverse en textura según distancia y coste. Los objetos lejanos pueden simplificarse sin arrastrar esa simplificación a terminales o viewmodels.

No hay límite universal de polígonos. Los conteos de laboratorio son observaciones, no objetivos de producción. Proponer presupuestos por categoría después de inspeccionar assets y medir una escena representativa: arma/brazo FPS, enemigo, terminal protagonista, mobiliario, decoración y arquitectura. Registrar escala, distancia, materiales y coste junto al conteo; no perseguir el mínimo de triángulos.

## Texturas y filtrado

Definición suficiente para reconocer materiales, piezas y señales. Evitar ruido fotográfico sin adaptación, pixelación extrema y densidades aparentes incoherentes. Mantener originales; cualquier reducción futura debe tener comparación y justificación.

| Categoría | Punto de partida propuesto, no límite |
|---|---|
| Props pequeños | 128×128 o 256×256 |
| Props importantes | 256×256 o 512×512 |
| Armas, manos y elementos FPS | 256×256 o 512×512; ampliable por legibilidad |
| Arquitectura | Resolución, atlas y repetición según escala, densidad texel y coste |
| Pantallas e interfaces | Resolución suficiente para leer texto a distancia y escala de uso |

Elegir nearest, linear y mipmaps **por material**, comparando estabilidad en movimiento y reducción. No forzar nearest global. La configuración nearest+mips de D-019 permanece en el laboratorio existente: su aprobación histórica no obliga a todos los materiales futuros. Estas propuestas no ordenan redimensionar los PNG actuales ni fijan máximos nuevos.

## Materiales

Metal oxidado, acero pintado, hormigón, plástico industrial amarilleado, madera deteriorada, vidrio sucio, pantallas CRT, cables y componentes electrónicos. Desgaste en bordes y zonas de uso, suciedad ligada a la función, reparaciones y etiquetas creíbles. Variar roughness y color sin convertir cada pieza en metal brillante. Mantener una escala de desgaste común entre packs. No exigir un shader específico ni mapas modernos que no aporten lectura.

## Iluminación y atmósfera

Noches urbanas, farolas, fluorescentes, luz de escritorio, CRT y luces de emergencia; interiores oscuros con fuentes localizadas y separación de planos. Cielos naranjas/grises y contaminación son referencias de ambientación para los espacios que correspondan, sin añadir escenarios al MVP. Niebla y bloom se evaluarán por su utilidad y coste; nunca velarán amenazas o rutas. La dramatización del jefe debe conservar sus señales.

## Color

Verde fósforo/terminal para tecnología; amarillo industrial, naranja contaminado, gris hormigón, marrón óxido, negro desgastado y rojo de alarma como vocabulario común. No imponer una paleta exclusivamente verde ni neones saturados en todas las superficies. Los colores exactos se validarán por contexto. **Salud roja y energía azul** conservan su significado aprobado y no se recolorean por esta dirección.

## UI, HUD y tipografías

Terminales Unix, sistemas operativos antiguos, software industrial, CCTV y diagnósticos: ventanas, cursores, barras de progreso, avisos y textos breves monoespaciados. En combate, jerarquía clara y poca decoración permanente. Los diagnósticos ambientales no revelan información de enemigos ni añaden mecánicas.

**HomeVideo 0.9** sigue como candidata prioritaria para terminales, ordenadores, instalación de firmware, contratos y pantallas decorativas. Su licencia CC0 1.0 ya verificada se conserva; D-020 y D-021 aprobaron usos concretos históricos. Cada nuevo tamaño, distancia, resolución y escalado necesita revisión de legibilidad. No imponerla a todo el HUD. Revisar tildes/ñ/¿¡, foco, contraste, solapes y movimiento en ventana real. El panel grande actual del ordenador se mantiene por elección expresa del creador (D-044).

## Armas y viewmodels

Armas industriales con siluetas elaboradas, partes mecánicas visibles, metal desgastado y detalle reconocible en primera persona. Manos y brazo izquierdo cyborg necesitan articulaciones y volumen suficientes; el rig PSX existente sirve para comparar, sin determinar fidelidad final. Modelos y animaciones no deben parecer excesivamente triangulados. Reservar detalle para recámara, cañón, empuñadura, mecanismos y unión al brazo según encuadre.

Equipar, guardar, recargar, atacar y recuperar deben leerse con fluidez; la animación respeta las reglas funcionales existentes. D-030 mantiene pose normal, D-037 permite recoger/inclinar temporalmente al contacto con paredes y restaurarla, y D-036 conserva la excepción de colisión con enemigos. Esta migración no modifica poses, rigs, colisiones, timings ni los seis tipos de armas. Malorian sigue referencia experimental local, con fallback propio y exclusión pública; no diseño final autorizado.

## Personajes

Protagonista cyborg reconocible por el brazo izquierdo y materiales industriales. Enemigos con siluetas y proporciones diferenciadas para leer función, armadura y amenaza, sin confundir detalle con ruido. Más geometría en articulaciones y zonas cercanas cuando lo justifique la animación. Mantener contraste entre cabeza, torso, extremidades y equipamiento. Los fixtures actuales no son personajes finales; cuerpo completo para la muerte futura D-029 requiere producción y revisión propias.

## Arquitectura y densidad ambiental

Espacios industriales/brutalistas creíbles a escala humana, con estructura, pasillos, zonas técnicas y elementos cotidianos propios de FPS PC early-2000s. Distribuir mobiliario, herramientas, cables, embalajes y reparaciones por función; evitar tanto salas vacías como acumulación que tape navegación. La decoración no redefine coberturas, rutas, colisiones o IA aprobadas. Mantener geometría y textura coherentes con la horquilla de fidelidad de D-045.

## Guarida

Apartamento/taller underground de un hacker mercenario: hardware antiguo reutilizado, componentes robóticos, monitores agrupados, mesa deteriorada, estanterías, herramientas, embalajes, luces de escritorio y señalización. Desorden creíble alrededor de zonas claras de PC, montaje, arsenal y vitrina. Conservar los cinco CRT y diagnósticos originales D-044 descritos abajo, cuya aprobación visual sigue pendiente.

**PSXAmmoBoxes:** mantener el destino ambiental bajo la pared de armas/banco/estantes solo cuando haya autorización legal y viabilidad técnica verificadas; nunca pickups. El pack está ausente y bloqueado legalmente en esta copia. Las cajas propias siguen disponibles. No construir ni modificar la guarida durante la migración documental.

## Contrato Yakuza

Instalación corporativa japonesa deteriorada con equipos de seguridad, servidores, terminales, ascensores, fluorescentes y señalización industrial. Reinterpretar tecnología de principios de los 2000 dentro del mismo futuro cyberpunk.

| Planta existente | Presentación propuesta |
|---|---|
| Primera: infiltración | Oficinas decadentes, vigilancia y pasillos; rutas y dispositivos legibles |
| Segunda: combate | Instalaciones técnicas e industriales, servidores y coberturas reconocibles |
| Tercera: jefe | Arquitectura memorable y luz dramática que permita leer patrones y proyectiles |

Esta presentación no altera número de plantas, rutas aprobadas, dificultad, patrones, recompensas ni alcance. No iniciar H19–H21/B6 por leerla.

## Efectos permitidos y desaconsejados

Permitir estudios de CRT en monitores físicos, ruido ligero localizado, transiciones de diagnóstico, niebla, bloom contenido y color grading sutil cuando cumplan una función concreta. Todo efecto retro potencialmente perjudicial será configurable/desactivable y comparado con una base limpia. El diseño debe funcionar con los efectos apagados.

Desaconsejados: vertex wobble/snapping, dithering fuerte, banding deliberado dominante, resolución extremadamente baja, distorsión permanente de cámara, aberración cromática agresiva y blur que perjudique puntería o texto. No son requisitos de identidad. No añadir shaders por asociarlos a PS1 o PS2. La electrónica y el detalle del espacio tienen prioridad sobre estos efectos.

## Rendimiento y evaluación técnica futura

Conservar renderer y configuraciones que ya funcionan hasta un encargo y evaluación técnica. No se prescribe otro motor ni renderer. Comparar materiales, filtros, luces, niebla, bloom, resolución/escalado, sombras y densidad con misma escena/cámara; registrar hardware, driver, versión, condiciones, tiempos de frame y límites. No extrapolar mediciones de H03/H04 a un contrato completo ni inventar FPS objetivo.

Medir primero una base sin efectos opcionales; reducir efectos que no aporten lectura, después luces/sombras según mediciones y finalmente estudiar detalle/resolución preservando siluetas, amenazas y HUD. Texturas y triángulos propuestos son revisables por categoría. Headless no acredita imagen, animación o rendimiento gráfico.

## Pipeline de assets

Inspeccionar y reutilizar recursos compatibles antes de crear o descargar. Producción híbrida D-015: assets gratuitos legales adaptados, props propios en Blender, materiales/shaders y protagonistas personalizados; IA conceptual. Cada recurso requiere autor, versión/hash, URL oficial, licencia exacta/fecha, modificación/distribución/uso comercial, atribución, exclusiones, rutas y cambios en [ASSET_REGISTRY](ASSET_REGISTRY.md) y [THIRD_PARTY_NOTICES](../THIRD_PARTY_NOTICES.md) antes de incorporar.

Separar clasificación artística provisional (KEEP/ADAPT/REFERENCE_ONLY/REPLACE/UNVERIFIED), verificación legal, validación técnica y aprobación visual. KEEP no significa final aprobado; ADAPT no autoriza modificar todavía. Licencia ambigua bloquea ese recurso, sin impedir usar placeholders propios. No alterar originales ni ampliar permisos históricos por esta migración. Claude implementa lo autorizado; Codex integra/valida y hace correcciones locales; creador aprueba. Comprobar capacidades reales de cada PC según [workflow](DEVELOPMENT_WORKFLOW.md).

## Criterios de validación y ejemplos

La revisión futura debe comprobar fidelidad entre Condition Zero y Source, coherencia de escala/materiales/detalle, espacio vivido, protagonismo del equipo, legibilidad de FPS/UI y estabilidad al moverse. Comparar luz neutra, ambiente y alarma; distancias y resoluciones de uso; efectos activados/desactivados; arma/brazo y enemigos en acción. Registrar capturas reales, configuración y limitaciones, no imágenes generadas como prueba del juego.

| Coherente | Incoherente |
|---|---|
| CRT reconocible, plástico gastado, botones y cables sobre mesa reparada | Bloque excesivamente simple cuya pantalla y mandos no se distinguen |
| Arma industrial con mecanismos y animación clara junto a brazo articulado | Arma de alta fidelidad fotográfica junto a manos excesivamente trianguladas |
| Oficina con mobiliario, equipos y suciedad a escala coherente | Sala vacía o saturada de neón y props que bloquean la lectura |
| Terminal verde legible dentro de paleta industrial variada | Toda la escena verde, HUD cubierto por ruido y diagnósticos |
| Texturas por importancia y filtrado estable al desplazarse | Reducción global forzada y wobble para simular una consola |

## Aprobaciones históricas y límites de esta edición

D-017 queda SUPERSEDED solo en identidad/fidelidad; producción híbrida, coherencia, cyberpunk industrial y legibilidad siguen compatibles. D-018 conserva muestras experimentales y restricciones; D-019 conserva configuración/aprobación histórica del laboratorio; D-020 HomeVideo y D-021 H04 conservan su alcance probado. Ninguna de ellas valida automáticamente la dirección D-045 en nuevas escenas.

La ruta `scenes/art_reference/modern_psx_lab.tscn` conserva su nombre y comportamiento por continuidad técnica, sin definir el estilo principal actual. Las tablas, mediciones, capturas y propuestas previas están en [biblia anterior íntegra, bytes conservados](evidence/art_direction_d045_20261204/previous_art_bible.txt) y [VALIDATION](VALIDATION.md). No se reabren H03/H04 ni se cambian sus resultados. Los antiguos intervalos de triángulos y texturas 64² eran pruebas; no se trasladan como presupuestos a D-045.

Esta edición es exclusivamente documental: no ejecuta Godot/Blender, no importa ni modifica modelos, materiales, shaders o escenas. La validación visual bajo D-045 queda NOT_RUN; la migración entregada espera aceptación del creador. [Informe y comprobaciones](ART_DIRECTION_MIGRATION_D045.md).

## Escritorio multimonitor de la guarida · D-044 · 2026-12-04

Encargo del creador: hardware antiguo agrupado alrededor de un monitor central interactivo. Primera versión: cinco CRT (central mayor, dos laterales inferiores y dos elevados), mesa desgastada, soportes, teclado, cables y panel de servicio oscuro. Verde de fósforo con acentos ámbar/azul; diagnósticos propios de cabeza mecánica, mano articulada, radar de prueba y comunicaciones. Animaciones decorativas de 8 s, muestreo 15 Hz; no muestran enemigos ni estadísticas reales. La sesión del central indica reposo/uso. **F conserva el panel grande de compras actual por elección expresa del creador**; ESC devuelve el control FPS.

Referencias del chat usadas como dirección, sin incorporar sus imágenes como texturas. Reutilización y autoría A-015 en ASSET_REGISTRY. Esta versión requiere revisión visual del creador; D-019–D-021 no aprueban automáticamente la nueva composición. No cambia el perfil global, las armas ni la interfaz de combate.


## Cámara de muerte futura · D-029 · 2026-11-27

Dirección expresa del creador: pasar de primera a tercera persona al morir, alejar la cámara y elevarla un poco para ver el cuerpo del protagonista tumbado. Requiere representación de cuerpo completo y revisión humana de transición, lectura y coherencia del protagonista; no se impone técnica de animación/ragdoll ni duración concreta. Es una petición futura documentada, no un asset producido, una implementación B1 o una aprobación visual. Considerarla al planificar H19/H23 con encargo expreso. [Fuente](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/1e30b5c1aa1ed8f949059ead5517e6c095c3d436/validation/B01/evidence/manual_review_20261127/CREATOR_RESULTS.md).

Restricción de la corrección B1 D-030: preservar el posicionamiento y el aspecto actuales del arma al resolver la penetración de paredes. No modificar escala/encuadre ni ocultar el mesh como sustituto de colisión. [BUG-B1-02](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/1e30b5c1aa1ed8f949059ead5517e6c095c3d436/validation/B01/bugs/BUG-B1-02.md).


## Recordatorios del creador — D-035 · 2026-12-01

Pendientes: crosshair legible y centrado; rombo de Aimbot más grande. El creador pidió anotarlos, no diseñarlos definitivamente en esta corrección. El `+` y el glifo de rombo actuales son provisionales. No hay especificación final aprobada de animaciones, VFX, audio ni tamaños de las ultimates. Concretarlos con el creador antes del pulido H23; mantener legibilidad moderna y efectos retro opcionales.


## Ultimates: decisiones visuales pendientes — 2026-12-02

El creador pide concretar qué falta definir antes de producir las animaciones/efectos. Diseño base ahora y desarrollo posterior. D-038 define la dirección base de Aimbot (esqueletos visibles y HUD hacker); la tabla recoge los detalles todavía PENDIENTES, sin iniciar H23.

| Área | Decisión que debe tomar el creador |
|---|---|
| Activación común | Activación instantánea o gesto breve del brazo izquierdo; acción concreta, duración y si permite mover/disparar/recargar. Si introduce bloqueo o retraso, es un cambio funcional a validar, no solo arte |
| Dead Eye | Tinte/desaturación/bordes, intensidad y transición; tratamiento de sonido ralentizado y señal inequívoca de tiempo lento |
| Aimbot | D-038 fija esqueleto sobre enemigos visibles y HUD hacker. Pendientes: paleta, densidad, grosor de trazos, tamaño/color del rombo disponible/fijado, transición/sonido al fijar/soltar/cambiar, crosshair y relación con mira del rifle. Las paredes ocultan esqueleto y marcadores |
| Overdrive | Señales del brazo/arma/HUD que comuniquen potencia, color, partículas y sonido; mantener encuadre/posición del arma aprobados |
| Duración y salida | Barra, contador o ambos; aviso de últimos segundos, sonido/animación al agotarse y limpieza al morir |
| Cámara y lectura | Si habrá FOV, vibración o distorsión y su intensidad; efectos retro que perjudiquen lectura configurables/desactivables según D-045 |

Para cada ultimate se necesita una descripción de activación, estado activo y salida. No hay que aprobar ahora archivos de animación, audio ni valores finales de balance. D-035 sigue pendiente (crosshair y rombo mayor). D-036 solo cambia colisión; no incorpora assets ni cambia su aspecto.

## Adaptación del arma al contacto — D-037 · 2026-12-02

El creador autoriza recoger/inclinar temporalmente el arma para evitar bloqueo de cámara frente a paredes. Excepción explícita a la restricción de pose fija D-030 durante ese contacto; posición normal, escala, geometría y materiales se conservan. Se reutilizan las mismas mallas y clips; no se ocultan ni se dibujan encima de paredes. La aprobación global posterior de B2 (D-039) acepta esta corrección en la entrega actual. No equivale a aprobación de modelos/animaciones finales ni a una nueva ejecución manual desglosada; fuente conservada en Git, `2cf0829770f808fcd84fe6e80f8556327c40e262`, `validation/B02/APPROVAL.md`.

## Aimbot: esqueleto y HUD de escaneo — D-038

**2026-12-02 · dirección base APROBADA; producción y acabado pendientes.** Fuente: petición del creador en el chat («cuando se active, se vea el esqueleto de los enemigos, y la hud se vea asi como hackery») y tres imágenes de referencia. Aclaración expresa: «Solo enemigos visibles; las paredes ocultan el esqueleto». Se define ahora para desarrollar posteriormente, siguiendo la planificación visual; no se ha implementado en B2 ni se inicia H23.

Requisitos de diseño:

- Mientras Aimbot está activa, los enemigos visibles muestran un esqueleto superpuesto y la HUD adopta lenguaje de escaneo informático. El esqueleto sigue la pose y el movimiento del enemigo.
- Las paredes ocultan el esqueleto. En cobertura parcial se ocultan también los segmentos tapados: ver una cabeza no permite dibujar el cuerpo entero a través de una pared. No dejar trazos revelando la posición cuando se pierde visibilidad.
- Al finalizar Aimbot o morir, retirar su presentación y recuperar la HUD normal. No introduce por sí mismo un gesto que bloquee controles, retraso de activación, visión adicional, disparo automático ni cambios de energía/duración. D-034 conserva libertad para soltar y cambiar objetivo; la fijación sigue exigiendo cabeza visible.
- Integrar el rombo mayor y el crosshair solicitados en D-035 al producir la interfaz. Preservar lectura del objetivo fijado frente a otros visibles, salud roja/energía azul y claridad de la mira del rifle. Tamaños y representación final aún pendientes.

Lectura de las referencias, como propuesta de aplicación y no copia literal:

| Referencia aportada | Lenguaje a explorar |
|---|---|
| Pantalla de radar, fondo oscuro, líneas y códigos multicolor | Trazos finos, identificadores breves y conexiones de seguimiento; no implica añadir radar ni información de enemigos ocultos |
| Composición gris/negra con recuadros, flechas y texto rojo | Recuadros técnicos y etiquetas de diagnóstico; reducir densidad y grano para mantener lectura durante combate |
| Personaje con esqueleto amarillo de segmentos y marco | Esqueleto esquemático de cabeza, columna, brazos y piernas alineado con su pose; no huesos anatómicos modelados, panel de trucos ni nuevas barras de salud/armadura |

**Pendiente con el creador:** paleta dominante (las referencias no fijan una), densidad y posición de datos, grosor/opacidad de huesos, diferenciación del objetivo fijado, animación/sonido de entrada, fijación y salida. Un barrido breve al activar es una propuesta para revisar, no una animación aprobada. El ruido/glitch decorativo, si se usa, será configurable o desactivable según D-045. Dead Eye y Overdrive conservan sus pendientes propios.

**2026-12-16 · D-083.** El HUD de escaneo ya está implementado (anillo del cono, temporizador y marcas de objetivo en magenta, fijado en ámbar; detalle en [DECISIONS](DECISIONS.md)). Sigue pendiente el esqueleto sobre los enemigos.

Producción futura: vincular trazos a la pose de los enemigos que realmente existan; los blancos de B2 son cajas con hitboxes, no rigs humanoides finales. No dibujar esqueletos estáticos desalineados ni declarar el arte terminado por ponerlos en esos fixtures. Preparar revisión de oclusión total/parcial, movimiento, cambio de objetivo, salida/muerte y lectura con mira/varios enemigos. Aspecto y rendimiento se revisarán en ventana real. Referencias y límites de uso documentados en [ASSET_REGISTRY](ASSET_REGISTRY.md).

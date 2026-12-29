# DECISIONS — registro maestro vigente

> **Renumeración 2026-12-26:** estas cuatro entradas se registraron en el otro PC como D-084 a D-087, números ya usados aquí (velas y contrato v2). Pasan a D-102 (revólver), D-103 (pulgar), D-104 (ninja) y D-105 (ragdoll), y el ninja de A-029 (ya era la vela) a A-031. Se conservan sus fechas originales. `weapon_data_test` admite ahora la pista de visibilidad del brazo de apoyo del revólver (D-102), que hacía fallar la batería tras la fusión. Godot 4.7.2: unit 212 y integration 297 PASS, import y smoke PASS; comprobación estática PASS.

## D-108 · Botón rojo en la sala gris para iniciar el contrato · 2026-12-29 · APROBADA como encargo

El creador pide «un botón en la greyroom para iniciar el contrato».
- **Ubicación:** consola nueva en la fila de consolas de la arena, en (-8, 4), entre el interruptor y la de ultimates. Tiene carcasa negra con franja amarilla, un gran botón rojo luminoso y el rótulo «YAKUZA CONTRACT · F start».
- **Funcionamiento:** F llama a `start_contract()`, lo mismo que el tablero del PC de la guarida.
  - Usa la dificultad actual; si hay un nivel guardado (D-107), continúa desde él con su dificultad.
  - Exige al menos un arma (P-011).
  - Si se rechaza, lo explica en pantalla.
- La ayuda F1 lo menciona.
- **Pruebas:** test de integración nuevo (F real sobre el botón, y rechazo con equipo vacío). Godot 4.7.2: importación, 217 unitarias y arranque PASS; la suite del contrato con el test nuevo PASS (22 casos). La batería de integración completa superó el límite de 10 min del runner con el PC cargado (editor abierto); todas las suites que terminaron, PASS. La repetición se detuvo a petición del creador: integración completa sin confirmar. Comprobación estática PASS. Aprobación visual pendiente.

## D-107 · Los cinco niveles del contrato diseñados y en greybox jugable; la muerte reinicia el nivel · 2026-12-29 · APROBADA como encargo

**Encargo del creador:** «diseña todos los niveles del contrato teniendo en cuenta que cada nivel debería ser 30 minutos de juego». Respuestas a las preguntas: alcance «Diseño + greybox jugable» y muerte «Reinicia el nivel actual». Diseño completo en [CONTRACT_LEVEL_DESIGN](CONTRACT_LEVEL_DESIGN.md), con principios, mapas y presupuesto de tiempo.

**Estructura:**
- 5 niveles y 16 plantas (`ContractRun.LEVEL_FLOORS = [3, 3, 3, 3, 4]`): terma 1–3, casino 4–6, Red Lotus 7–9, hospital 10–12 y torre 13–16.
- Cada intento construye solo las plantas de su nivel (`Levels.build`, un archivo por nivel en `scripts/world/levels/`).
- Los ascensores suben dentro del nivel. La última planta tiene una salida que exige el teniente muerto. La torre acaba con el jefe (H20).

**Muerte y checkpoint (sustituye a D-011 para el contrato):**
- Morir reinicia el nivel actual.
- Superar un nivel guarda `SaveData.contracts.progress = {level, difficulty, general_alarm, ghost_failed, kills, seconds}` (validado por `normalized_progress`).
- El tablero continúa desde ahí, con la dificultad guardada. Al completar el contrato se borra el progreso. Abandonar vuelve a la guarida sin borrarlo.
- Los objetivos de todo el contrato (fantasma en la terma, sin alarma general) se arrastran entre niveles. Tiempo y bajas se suman en el registro final.

**Kit de nivel (`ContractFloor`):**
- paredes con huecos;
- puertas cerradas con llave o abiertas desde fuera, y llaves en superficies o soltadas por guardias;
- `HackTerminal`: mantener cerca, ruido periódico;
- intel (2 por planta, 6 por nivel);
- salida de nivel y triggers;
- oleadas sin alarma general;
- persianas y apagón;
- `PublicZone`: con el arma guardada, guardias y cámaras no reaccionan salvo en COMBAT;
- zonas de penumbra (`SteamZone` sin partículas);
- civiles decorativos.

**Arquetipos nuevos** (provisionales, a partir de los existentes):
- `bouncer`, `bodyguard`, `cyborg`;
- `netrunner`: mientras vive bloquea la ultimate a menos de 22 m (`UltimateController.jammed`);
- `kage`;
- tenientes `saito`, `ren` e `ishida`.

**Niveles nuevos** (los niveles 1, 4 y 5 sustituyen o amplían las plantas de D-090; la planta 1 de la terma se conserva):
- **terma:** piso de servicio con puerta del dojo (llave o hackeo); dojo con cierre, cinco ninjas y Kage;
- **casino:** sala de juego pública, trastienda con cámara acorazada (tarjeta o cerradura temporal) y cierre con dos oleadas y Saitō;
- **Red Lotus:** club público con reservados en penumbra, bastidores con cinco cámaras y archivo con apagón, seis escoltas y Ren;
- **hospital:** urgencias (tarjeta del médico), plantas en anillo (tarjeta del director o hackeo del archivo, primer netrunner) y ala cerrada con cápsulas e Ishida;
- **torre:** vestíbulo y garaje nuevos (control con hackeo o rampa ruidosa) más las plantas H19/H20 reforzadas con ciborgs, netrunner y escolta.

**Ajustes:**
- El ninja D-106 de la terma (este) no tenía camino de navegación: ahora patrulla al sur de la sauna.
- El tablero de contratos muestra los 5 niveles.
- El HUD muestra nivel, planta, objetivo, llaves, intel, hackeo e interferencia.

**Valores:** todo es PROVISIONAL_VALUE / PENDING_PLAYTEST: los 30 minutos no se han medido, ni la vida de los arquetipos ni los segundos de los hackeos.

**Pruebas (Godot 4.7.2):**
- Sonda de alcance de navegación en las 16 plantas: todo alcanzable. Los mapas cenitales se revisaron y se borraron (D-098).
- Godot 4.7.2: versión, importación, 217 unitarias, 313 de integración y arranque PASS (`tools/run_tests.py`); comprobación estática PASS.
- Tests nuevos o reescritos: progresión y guardado por nivel, salida que exige objetivo, muerte que reinicia el nivel, continuar desde el tablero, llaves y hackeo, zona pública, netrunner, navegación de cada planta, intel y objetivo por nivel, y e2e completo por los 5 niveles en las tres dificultades.

**Pendiente:**
- IA de civiles;
- aspecto propio de cada teniente;
- música y neón;
- epílogo;
- medición real de la duración;
- aprobación visual y de jugabilidad del creador.

## D-106 · Ninjas en el contrato, attrezzo, cuatro armas nuevas, SPAS-12 y jeringuilla de curación · 2026-12-26 · APROBADA como encargo

El creador pide poner los ninjas de D-104 como enemigos («mezclados en el contrato») e integrar los assets nuevos. Licencias de MAC-10, SPAS-12 y jeringuilla declaradas por él («Los declaro yo»); el keypad no se hace («no hagas nada»). Registro A-032…A-040.

- **Ninjas:** arquetipo `ninja` (`resources/enemies/ninja.tres`, valores del squishy) que `ContractFloor` crea como `NinjaEnemy`. Cinco en el contrato: dos en la terma (guardia de la sala de personal y patrulla de los baños) y uno en cada planta de la torre, en lugar de squishies.
- **Attrezzo:** pilas planas de drug packs en la terma (carro y estante de toallas) y la torre (recepción y mesa del jefe). El lápiz USB sustituye a la tapa del paquete de firmware y descansa en el lector del banco de la guarida.
- **Armas (valores PROVISIONAL_VALUE / PENDING_PLAYTEST):** `smg_suppressed` MP5SD (14 daño, 30 balas, silenciada), `tec9` TEC-9 semiautomática (18, 20, cadencia 0,06 s: más lenta que los subfusiles), `deagle` Desert Eagle (60, 7, láser como la Hudson) y `mac10` MAC-10 (12, 30, cadencia 0,03 s, la más alta). Tienda KAGE ARMS con precio y dos mejoras cada una; arsenal de la guarida ampliado a 3 × 4 huecos. Catálogo de 11 armas.
- **Dos Desert Eagle:** N64 por defecto (`WeaponData.deagle_model`) y PS1 como recogida aparte en la arena (`deagle_ps1`) para que el creador elija; luego se retira la otra.
- **SPAS-12:** solo sustituye el modelo de la escopeta, ahora «SPAS-12 SHOTGUN». Mecánica de dos cartuchos sin cambios a la espera de que el creador decida si pasa a corredera.
- **Adaptador `StaticGuns`:** los GLB sin clips se muestran con brazos A-008 en pose estática y retroceso procedural del modelo. Sin Blender en este PC: agarres aproximados por huesos de la palma, pendientes de aprobación visual.
- **Jeringuilla (E):** mientras E recupera HP, la mano izquierda lleva la jeringuilla al pecho (`HealSyringe`, solo visual; ManualHeal conserva reglas y cifras). Con arma a dos manos la izquierda suelta el agarre y no se puede disparar, apuntar ni recargar. Con arma de una mano (pistolas, revólver, TEC-9, Desert Eagle) se sigue disparando. Decisiones propias a revisar: curar también bloquea la recarga e interrumpe una en curso; katana y motosierra cuentan como dos manos.

**Resultado 2026-12-26:** C `cf058be`, `965eef1`, `54442ab`, `f75b238`. Godot 4.7.2: importación, 213 unitarias, 305 de integración, arranque y comprobación estática PASS, sin errores de motor. Capturas temporales revisadas y no guardadas (D-098). Aprobación visual pendiente.

**Corrección 2026-12-26 (feedback del creador):** texturas de Desert Eagle y SPAS poco fieles, MAC-10 sin verse, MP5 enano y jeringuilla invisible. Causas y arreglos: las armas importadas llevaban sus materiales como override y `PsxLook` no las convertía (luz estándar, texturas diminutas suavizadas); ahora pasan por el material PSX como las demás, con filtro de píxel nítido (Deagle N64: filtro de 3 puntos de N64). MP5 de 0,62 a 0,85 m. MAC-10 agarrado como la TEC-9 (antes la mano izquierda en el fondo del cargador lo subía y lo pegaba a la cámara). La jeringuilla aparece al mantener E aunque no haya nada que curar (antes solo con daño y energía, y la partida empieza con 0 de energía) y se empuña como un puñal, con la aguja hacia el pecho; antes colgaba bajo la muñeca. Mismas reglas de manos. 213 + 305, importación, arranque y estático PASS.

## D-105 · Ragdoll de enemigos · 2026-12-22 · APROBADA como encargo

El creador pide muertes realistas mediante ragdoll y aporta la [guía oficial de Godot](https://docs.godotengine.org/en/stable/tutorials/physics/ragdoll_system.html). El encargo abarca al ninja, los tres arquetipos provisionales y el jefe; no cambia la muerte del jugador ni inicia B8. `PhysicalBoneSimulator3D` y `PhysicalBone3D` toman la pose actual al morir, con articulaciones limitadas y reacción acotada en la dirección del impacto. Se cancela combate/animación; salud, recompensa única y victoria conservan su contrato.

El ninja usa 17 cuerpos (incluida la katana que se suelta); dedos y huesos auxiliares siguen el rig sin física individual. Al morir se restaura la jerarquía anatómica de la mano derecha de D-104 y se libera el arma, conservando la pose global. Los enemigos provisionales y el jefe usan siete cuerpos articulados sobre sus piezas existentes. Las masas, fricción y fuerza de reacción son ajustes visuales provisionales, pendientes del creador.

Los cadáveres colisionan con el escenario y respetan pausa/Dead Eye; no bloquean al jugador, enemigos ni rayos de combate. No hay colisión entre cadáveres ni autocolisión de extremidades, para evitar conflictos entre cápsulas que se solapan en las poses. La detección de cadáveres sigue la pelvis física. F en la consola del ninja destruye también los cuerpos anteriores. Se conserva el GLB, `.blend`, materiales y clips de D-104; el antiguo clip de muerte queda disponible como referencia, sustituido en gameplay por física. No se añaden assets externos. Rama `B6-B7`, aprobación visual pendiente.

**Resultado 2026-12-22:** C `6be0920`, 147 regresiones, estático, importación, arranque y dos sondas gráficas PASS. Entrega y límites (retirada del árbol por D-098; en Git). Aprobación visual pendiente.

## D-104 · Ninja con rig, guardia, defensa y ataques en la arena · 2026-12-20 · APROBADA como encargo

El creador pide adaptar con Blender el ninja suministrado y ponerlo como enemigo de pruebas; amplía el encargo con pose de guardia, defensa que rebote balas y ataques, y exige que agarre la katana. El GLB ya trae 67 huesos y pesos de cuerpo, pero no animaciones; sus manos estaban vinculadas solo a las muñecas. Se prepara ese rig, se añaden pesos a los dedos y diez clips propios. Guardia y defensa usan las dos manos sobre la empuñadura; corte descendente, barrido y estocada alternan con recuperación. Escala de pie 1,75 m, fuente editable `.blend`, original conservado. Reutiliza A-031 de vinrax, CC BY 4.0 según metadatos suministrados; [registro](ASSET_REGISTRY.md).

Un solo `NinjaEnemy` en el fondo izquierdo de la arena F5; consola **NINJA // TEST ENEMY**, F reinicia al oponente. Reutiliza `Enemy` para navegación, visión, aviso de ataque, hitboxes, salud y muerte. Cabeza vinculada a la pose real. Defensa frontal temporal contra hitscan y proyectiles: devuelve la bala como proyectil visible, sin seguimiento; se puede esquivar y las paredes la detienen. Una reflexión por bala. Al levantar la katana, entre defensas, durante ataques y en recuperación queda expuesto. No bloquea melee ni impactos por la espalda. Guardia, animaciones y efectos siguen Dead Eye y la pausa.

Parámetros solo de prueba: salud/daño/cadencia del squishy existente, detección a 10 m, guardia con 0,16 s de preparación + 0,85 s de bloqueo y 1,45 s de descanso, cono frontal de 120°. Sin alarma ni incorporación al contrato. La petición no aprueba balance ni acabado; aprobación visual pendiente. Rama `B6-B7`, sin inicio de B8.

**Resultado 2026-12-21:** C `1706d5c`; estático, importación, 92 regresiones, arranque y sonda gráfica PASS. La mano de apoyo queda vinculada al arma y se comprueba el agarre en clips y transiciones. Entrega y capturas (retirada del árbol por D-098; en Git). Aprobación visual pendiente del creador.

## D-103 · Pulgar derecho y dos discos de la mira del revólver · 2026-12-18 · APROBADA como encargo

Tras D-102, el creador señala que el pulgar derecho no se ve bien y pide retirar las dos formas redondas marcadas en su captura. Son los dos discos traseros del material `sightdot`. Se retiran de los modelos FPS y del mundo, conservando el visor y el disco delantero. Se ajusta la articulación del pulgar derecho para apoyarlo por fuera de la empuñadura; conserva las animaciones del resto de la mano y del arma, escala y encuadre. Se mantiene el agarre a una mano de D-102 y la izquierda solo durante recargas. Aprobación visual pendiente.

**Resultado D-102/D-103:** C `dfb235f`; estático, importación, 45 regresiones de armas/slots/paredes, arranque y dos sondas gráficas PASS. Entrega y capturas (retirada del árbol por D-098; en Git). Aprobación artística pendiente del creador.

## D-102 · Revólver a una mano · 2026-12-16 · APROBADA como encargo

El creador precisa que el revólver se sostiene con una mano. Se conserva el agarre derecho, tamaño y encuadre D-066. La malla izquierda se separa en Blender y queda oculta en reposo, disparo, desenfundado y enfundado; interviene únicamente durante las recargas existentes. Cada clip restablece su visibilidad para que interrumpir una recarga no deje un agarre a dos manos. No cambia munición, tiempos, daño, colisión ni modelos del mundo. Se conservan los 44 huesos y 19 clips del pack. Revisión artística del creador pendiente.

## D-101 · Trama YUBITSUME definitiva: club de striptease y hospital, dedos con nombre y epílogo · 2026-12-26 · APROBADA

El creador cambia los niveles del contrato Yakuza a terma, casino, club de striptease, hospital y torre, y aprueba la trama que se propone sobre ellos.

- **Niveles:** 1 terma (meñique, *Sensei Kage*, maestro de las sombras), 2 casino (anular, *Goro Saitō «el Crupier»*), 3 club **Red Lotus** (corazón, *Madame Ren*, archivo de chantaje), 4 **hospital** con un ala cerrada que fabrica cyborgs (índice, *wakagashira Ishida*) y 5 torre (pulgar, Kuroda). Los dedos siguen el orden del yubitsume real.
- **Sustituye** en D-100 el mercado de pescado (nivel 3) y la clínica clandestina (nivel 4).
- **Club:** bailarinas y clientes son civiles que huyen, no objetivos. Tono de cine yakuza, nada explícito.
- **Epílogo (giro):** el contratista apoya la mano en la luz y le faltan dedos: es el antiguo oyabun que Kuroda derrocó. En la intro su mano puede mostrar ya un dedo de menos.
- **El texto de la intro no cambia.** Las líneas en inglés de Kuroda y del epílogo son propuestas.
- Detalle en [CONTRACT_YAKUZA_DESIGN §12](CONTRACT_YAKUZA_DESIGN.md). Solo documentación: no cambia código ni pruebas.

## D-100 · Historia YUBITSUME: el contrato Kuroda en cinco niveles, nueva intro y retrato de códec · 2026-12-24 · APROBADA (pendiente de aprobación visual del retrato)

El creador quiere lanzar en Steam con cinco niveles y sacar después cada contrato como DLC de cinco niveles. Los contratos son independientes entre sí. El sigilo se mantiene. Pide un hilo conductor basado en cine yakuza y boomer shooters, con la terma al inicio y la torre al final.

- **Historia:** YUBITSUME. Cuatro lugartenientes son los dedos de la mano de Kuroda y cada nivel corta uno: terma (maestro ninja, con 5 ninjas arriba), casino (gerente), mercado de pescado del puerto (contrabandista), clínica de implantes (*wakagashira*) y torre (Kuroda). Detalle en [CONTRACT_YAKUZA_DESIGN §11](CONTRACT_YAKUZA_DESIGN.md). Sustituye el casino como planta de la torre.
- **Intro nueva** (`ContractBriefing.LINES`, en inglés): «Sit. You were recommended…», «Kuroda took the clan last month…», «Four lieutenants. Four fingers…», «Start at the bathhouse…», «When the hand is open…».
- **Retrato de códec** (`BriefingDialog`, nodo `Portrait`): abajo a la izquierda, cuadrado y de la misma altura que el cuadro de texto, con silueta, un «?» en la cara, líneas de barrido y parpadeo mientras habla. El texto va a su derecha.
- **Pendiente:** el detalle de cada nivel, uno a uno, empezando por la terma.
- **Pruebas:** `tests/unit/briefing_portrait_test.gd` (posición del retrato, texto al lado, «?», parpadeo al hablar, texto de la intro). Godot 4.7.2: unit 212 y integration 275 PASS, import y smoke PASS; comprobación estática PASS. Captura real a 1280×720 revisada y borrada.

## D-099 · Dead Eye: retícula de bloqueo cyberpunk en lugar de la X roja · 2026-12-24 · APROBADA (pendiente de aprobación visual)

Al creador no le gusta la X roja tipo hitmarker de Dead Eye y pide un icono más cyberpunk.

- **Marca (`DeadEyeHud._draw_lock`)**: hexágono de aristas partidas en cian que gira despacio, copia fantasma magenta desplazada (efecto glitch; mismo magenta que la Aimbot), cuatro marcas exteriores y un rombo blanco en el centro. Aparece encajando desde el doble de tamaño (0,15 s). Sigue en la capa CRT.
- **Orden de disparo**: junto a cada marca, «01», «02»… en HomeVideo a 16 px en la capa de textos a resolución completa (`order_tag`).
- **Disparo (`_draw_burst`)**: el hexágono se abre y se desvanece, cortado por una franja glitch magenta y blanca (0,22 s).
- Se retiran la X roja y sus colores (`MARK`, `RIM`). El tinte cálido y los textos de D-097 no cambian.
- **Pruebas:** `tests/unit/ultimate_hud_text_test.gd` añade el orden de disparo. Godot 4.7.2: unit 210 y integration 275 PASS, import y smoke PASS; comprobación estática PASS.

## D-098 · Limpieza del proyecto: fuera evidencias, capturas, sondas e históricos · 2026-12-23 · APROBADA

El creador pide eliminar las imágenes de prueba y dejar lo imprescindible. Elige mantener los tests automáticos y retirar evidencias e imágenes, sondas de captura, prompts e históricos y fuentes de arte.

- **Retirado del árbol:** `validation/` (paquetes B02–B07 con capturas y resultados), `docs/evidence/`, `reports/`, `tools/art/` (sondas y scripts de preparación de arte), `prompts/`, `next_prompt.md`, `ALABARDA_MASTER_PIPELINE_MIGRATION_v2_1.md`, `docs/history/`, `docs/PROMPTS_INDEX.md`, `docs/PIPELINE_MIGRATION_REPORT.md`, `docs/DOCUMENTATION_AUDIT.md`, `docs/GDD_TECNICO_H1.md`, `docs/h02_*.json`, `art_sources/` y las herramientas de `tools/pipeline` que solo comprobaban ese material (manifiestos, checkout, documentos).
- **Se mantiene:** el juego (`scenes/`, `scripts/`, `resources/`, `assets/`, `addons/`), los tests (`tests/`, gdUnit4, `tools/run_tests.py`, `tools/perf_probe.gd`), `tools/pipeline/check_godot_static.py` y los documentos vigentes.
- **Recuperable:** todo sigue en Git, commit `3e9880e`. Los enlaces de entradas anteriores a esas rutas apuntan a ese historial.
- **Desde ahora:** no se guardan capturas ni paquetes de evidencia en el repositorio. Las capturas de revisión son temporales y se borran. Los resultados de los tests se anotan en la decisión correspondiente.

## D-097 · Textos de las ultimates legibles · 2026-12-23 · APROBADA (pendiente de prueba y aprobación visual)

El creador dice que el texto de las ultis no se entiende bien. Hay dos causas: (1) los textos de `AimbotHud` y `DeadEyeHud` se dibujaban dentro de la capa CRT de media resolución (D-076/D-083), así que un texto de 16 px se rasterizaba a 8 px sin suavizado, se ampliaba al doble y además lo separaba el desdoble RGB; (2) abreviaturas poco claras.

- **Capa de textos a resolución completa (`Labels`)** encima de la capa CRT, en HomeVideo a 20 px con placa oscura y sombra. Anillo, temporizador, corchetes y X de marca siguen en la capa CRT.
- **Bloque centrado bajo la mira, igual en las dos ultis:**
  - Aimbot: «AIMBOT ONLINE» al activarse, luego «AIMBOT 4.2 s» (ámbar en los 2 últimos segundos) y «2 heads inside the ring». En la cabeza fijada: «LOCKED» y la distancia en metros. Se quitan «ASSIST CONE 30», «TGT 03» y los segundos dentro del anillo temporizador.
  - Dead Eye: «DEAD EYE 4.2 s» o «DEAD EYE - FIRING», «3 targets marked» y «CLICK: mark a target     Q: fire now».
- **Pruebas:** `tests/unit/ultimate_hud_text_test.gd` (textos y capa fuera del SubViewport, por encima de la CRT). PASS con Godot 4.7.2.

## D-096 · Todas las páginas del PC como webs de los 2000, con publicidad de época · 2026-12-23 · APROBADA (pendiente de prueba y aprobación visual)

El creador pide «acabar todas las páginas del PC» y ponerles «publicidad dos mil era». Las tres opciones que seguían con el panel de texto pasan a ser webs, con el mismo mecanismo que D-093/D-094 (`ShopTerminal.has_web_page` ya devuelve verdadero para las cinco). El panel de texto clásico (`open()` sin ventana) no cambia.

- **Base común (`RetroWebPage`)**: lienzo en unidades de página (800 de ancho), clics registrados al pintar, diálogo OK/Cancel tipo Windows, caja de aviso y huecos de anuncio. Las páginas nuevas la extienden; KAGE ARMS y The Black Ledger no se refactorizan, solo reciben los anuncios.
- **FIRMWARE · «KAGEWARE.net Firmware Center» (`FirmwarePage`)**: portal de descargas azul, pestañas por rama (REFLEX/ASSAULT/SYSTEM), tabla de archivos (chip, versión y tamaño falsos, precio, botón verde «Download »»). Comprar es la misma transacción que la fila del terminal (`purchase_firmware`): el USB llega a la puerta. Caja «My system» con instalados, USB en camino, valor de reembolso y **Uninstall all...**, que pide confirmación y hace el mismo respec con reembolso exacto (`respec_now`; en la web no se usa R×2).
- **UPGRADES · «STREET STEEL Performance Parts» (`UpgradesPage`)**: tienda de tuning negra con llamas animadas y logo cromado; lista de armas a la izquierda (gris si no la tienes), tarjetas de pieza con pegatina STAGE, precio y **BUY NOW!** (`purchase_upgrade`). Sin el arma no se puede comprar (LOCKED, «You need this weapon first»). Dyno, Forum y Guestbook dicen «UNDER CONSTRUCTION».
- **DELIVERIES · «SILENT RUNNER Courier» (`DeliveriesPage`)**: web de seguimiento de paquetes. Tabla con número de seguimiento (`SR-xxxxx-W/U/F`), artículo, estado y progreso en tres pasos (enviado → puerta → banco), historial del paquete seleccionado y estado del servicio. Solo lectura: la cola real de H17 no cambia. Ship/Rates/Locations/Help dicen «unavailable in your area».
- **Publicidad (`RetroAds`)**: ocho anuncios originales del mundo del juego que parodian los de la época, sin marcas reales: PUNCH THE DRONE, visitante 1.000.000 (brazo cibernético gratis), aviso falso de virus en el implante con barra de escaneo, 5.000 cr a la semana desde casa, synth-noodles en tu zona, tonos para el teléfono-cráneo, smileys gratis y «LOSE 10 KG OF MEAT – go full chrome». Animados (parpadeo, arcoíris, dron que huye de la mira, $ que suben, vapor, notas, smiley que bota) y rotan cada 7 s. Cada página tiene un banner en la cabecera y otro en la columna lateral. Un clic abre un pop-up gris modal con su chiste (OK/x lo cierran); nunca se compra ni se envía nada.
- **Textos en inglés (D-078).** Webs, marcas y anuncios ficticios y propios.
- **Pruebas:** nuevo `tests/integration/retro_web_pages_test.gd`: las cinco opciones son webs con anuncios, el pop-up es modal, compra de firmware y desbloqueo del siguiente, desinstalar con cancelar/confirmar y reembolso exacto, mejoras solo de armas propias, cola de entregas real, rotación de anuncios. `weapon_shop_page_test` se actualiza: FIRMWARE ya no es panel de texto. PASS con Godot 4.7.2: 209 unitarias y 275 de integración.

## D-095 · HomeVideo en todo el juego; las webs del PC con fuentes de época · 2026-12-23 · APROBADA (pendiente de prueba y aprobación visual)

El creador pide que «los textos y números del juego» usen HomeVideo, «incluido la de las ultis». Después precisa que las webs **no** deben usar HomeVideo, sino las fuentes que se usaban entonces.

- **Juego:** HomeVideo (A-003) pasa a ser la fuente del proyecto (`gui/theme/custom_font`). La usan el HUD (vida, energía, munición, estado, slots), la línea y los avisos de las ultimates, los rótulos 3D sin fuente propia y cualquier texto nuevo. Sustituye para el HUD la limitación «no imponerla a todo el HUD» de ART_BIBLE/ASSET_REGISTRY (D-020); la legibilidad a cada tamaño sigue pendiente de revisión visual.
- **Ajustes del HUD por la fuente más ancha:** la columna derecha (sigilo, alarma, progreso, contrato) se ancla al borde derecho y crece hacia la izquierda, así que no se sale de la pantalla. La ayuda F1 se reparte en más líneas (máx. 112 caracteres).
- **Webs del PC (`WebFonts`):** fuentes «core fonts for the web» de los PC de 2000, leídas del sistema (`SystemFont`), sin copiar archivos al proyecto: Verdana (KAGE ARMS, KAGEWARE, STREET STEEL, SILENT RUNNER); Tahoma para The Black Ledger, como los foros tipo phpBB, con su título en Times New Roman (HTML sin estilo); Courier New para contadores, saldos y números de seguimiento; Impact, Arial Black y Comic Sans MS para logos y anuncios. Cada lista acaba en equivalentes de Linux/macOS; si no hay ninguna, Godot usa la del sistema. El escritorio y el arranque del portátil siguen en HomeVideo.
- **Pruebas:** en `retro_web_pages_test.gd` (fuente del proyecto en las etiquetas del HUD y la ult, anclaje de la columna derecha, `SystemFont` en las webs). PASS con Godot 4.7.2. Pendiente: los rótulos 3D pequeños del campo de pruebas se leen mal con HomeVideo.

## D-094 · Tablón de contratos estilo dark web: THE BLACK LEDGER · 2026-12-18 · APROBADA (pendiente de prueba y aprobación visual)

El creador pide la página de contratos del escritorio (D-092) con estilo dark web. Sigue el mismo mecanismo que D-093: el terminal muestra la página en lugar de su texto en la ventana CONTRACTS; el panel de texto sin intro no cambia.

- **Rediseño (2026-12-18):** la primera versión (terminal negro con fuente pixel, glitch y bloques de texto) no convenció al creador: «muy poco dark web 2000s» y peor que la tienda de armas. Se rehace como un **mercado oscuro de principios de los 2000** con el mismo oficio que D-093.
- **Página (`ContractBoardPage`)**: mercado ficticio «The Black Ledger». Fondo negro con mosaico de cuadros oscuros (como un GIF de fondo), letra normal de navegador, tablas con borde gris y filas de cabecera granate degradadas, enlaces azules subrayados (morados una vez visitados), caja de bienvenida con usuario anónimo y saldo, barra de secciones (Home, Listings; Escrow, Forum, FAQ y PGP key dicen «offline (mirror down)»), cinta roja de aviso contra phishing, contador de visitas, pie con versión del foro y huella PGP de adorno, y dirección `.onion` en la barra del navegador (`PcDesktop.url_of`).
- **Portada:** tabla de anuncios del contrato Yakuza, una fila por dificultad (EASY/NORMAL/HARD) con título enlazado, barra de riesgo, pago base («Escrow pays»), pago máximo, multiplicador de bonus, la dificultad actual marcada («« your level»), «HOT!» parpadeante en HARD y botón **Order »**. Debajo: equipo guardado (P-011: basta un arma), comentarios de compradores (ambientación) e historial de contratos. Columna izquierda: categorías (solo Wetwork tiene anuncios) y ficha del vendedor «kagemori-gumi».
- **Ficha del anuncio (clic en el título):** descripción del trabajo con las cuatro plantas (`ContractRun.FLOOR_COUNT`) y las reglas de pago, tabla de condiciones (pago, máximo, multiplicador, dureza, daño y rapidez de detección de los guardias de `DifficultyProfile`), objetivos secundarios con su bonus y **Order now »**. Las cifras salen de `ContractConfig` y `DifficultyProfile`.
- **Aceptar (interpretación de Claude, revisable):** Order abre un diálogo gris tipo Windows «Message from webpage» con **OK** / **Cancel** (y la X), porque aceptar lanza el contrato al momento. CONFIRM hace la misma petición que la fila del terminal (`request_contract` → `contract_requested`). Si se rechaza (sin armas), la página sigue abierta y muestra el motivo.
- **Textos nuevos en inglés (D-078):** información de las plantas y textos de ambientación. La fila del terminal de texto sigue diciendo «THREE-FLOOR TOWER» (anterior a D-090); no se toca en este encargo.
- **Pruebas:** nuevo `tests/integration/contract_board_page_test.gd` (tres ofertas, URL `.onion`, confirmar/cancelar el diálogo, ficha del anuncio y vuelta, secciones offline, petición igual que el terminal, rechazo sin armas, formato de multiplicadores). **NOT_RUN**: no hay Godot en este PC. `check_godot_static.py` PASS (0 errores).

## D-093 · Tienda de armas como web de los 2000: KAGE ARMS · 2026-12-18 · APROBADA (pendiente de prueba y aprobación visual)

El creador pide revisar las tiendas una a una, empezando por la de armas: que parezca una web de los años 2000, organizada por categorías, con fotos de cada arma y que al hacer clic se vea su descripción. Se aplica a la ventana WEAPONS del escritorio (D-092); el panel de texto con pestañas sin intro (`pc_intro_enabled = false`) no cambia.

- **Página (`WeaponShopPage`)**: tienda ficticia «KAGE ARMS». Cabecera roja degradada con el saldo en una caja tipo LCD, cinta de texto que se desplaza, columna gris de categorías con enlaces azules subrayados, contador de visitas, sello «128-BIT SECURE», «Best viewed at 800x600» y pie de página. Clic con el ratón en enlaces, tarjetas y botones; ESC/TAB cierran la ventana. El terminal la muestra en lugar de su texto (`ShopTerminal.has_web_page`), así que la sesión, el cierre y las compras siguen siendo los mismos.
- **Categorías (interpretación de Claude, revisable):** All products, Sidearms (pistola silenciada, revólver), SMGs (Uzi), Rifles (rifle silenciado), Shotguns (escopeta doble) y Melee (katana, espada-sierra). Salen las siete armas; las tres iniciales aparecen como «STANDARD ISSUE · OWNED» y no se venden.
- **Fotos:** el propio modelo 3D de cada arma (el de mundo de los expositores), renderizado de perfil con el cañón a la derecha en un SubViewport propio, sobre fondo claro. No se añade ningún asset.
- **Tarjetas:** foto, nombre, precio («1,500 cr»), estado (IN STOCK en verde, en camino en naranja con la etapa de la entrega, OWNED en gris) y un «NEW!» parpadeante en lo que se puede comprar.
- **Ficha (clic en la tarjeta):** foto grande, nombre, precio, estado, tabla de características leída de `WeaponData` (tipo, daño con perdigones, cargador, alcance o distancia, ruido o munición, botón derecho), descripción y **BUY NOW!**. La compra es la misma transacción que en el terminal (`purchase_weapon`): llega a la puerta y se monta en el banco. Tras comprar, un aviso amarillo muestra el mensaje y el botón pasa a «ON ITS WAY». Enlaces de migas y «« Back to catalog».
- **Textos nuevos en inglés (D-078):** descripción comercial de cada arma, sin cifras (las cifras salen de la tabla), cinta y pie de página.
- **Pruebas:** nuevo `tests/integration/weapon_shop_page_test.gd` (página en lugar del panel, una foto por producto, filtro por categorías, ficha y compra, armas iniciales no vendibles, formato de precios y características, ESC). **NOT_RUN**: no hay Godot en este PC. `check_godot_static.py` PASS (0 errores).

## D-092 · Escritorio vintage en el portátil de la guarida · 2026-12-18 · APROBADA (pendiente de prueba y aprobación visual)

El creador pide que, tras el acceso al PC, aparezca un escritorio vintage con su imagen de fondo y varios iconos como programas, uno por opción, que se abran con el ratón como si fueran webs. Sustituye el paso de D-072 en que, tras la carga, se abría directamente el panel D-044 con pestañas.

- **Respuestas del creador (2026-12-18):** usar su imagen como fondo (declara tener derechos, registrada como A-030) y **doble clic** para abrir los iconos.
- **Escritorio (`PcDesktop`):** ocupa toda la pantalla del portátil en el primer plano. Lleva el fondo A-030 y cinco iconos, uno por opción del terminal: **Firmware.exe, Weapons, Upgrades, Deliveries y Contracts**. Un clic selecciona un icono y el doble clic lo abre. Barra de tareas con botón KAGE (decorativo), la ventana abierta, **SHUT DOWN** y un reloj. Con el teclado: ↑/↓ eligen icono, INTRO/F abren y ESC/TAB apagan. Aspecto genérico propio, sin marcas de sistemas reales.
- **Ventana «KageNet Navigator»:** barra de título azul con el nombre y una X, barra `Location:` con una URL ficticia (`http://www.kagemori.net/weapons.html`…) y, como página, el terminal D-044 de siempre mostrando **solo esa opción** (`ShopTerminal.open_window`). Las compras, el respec y el contrato funcionan igual.
- **Cerrar:** ESC/TAB o la X cierran solo la ventana y se vuelve al escritorio (`window_closed`). SHUT DOWN o ESC en el escritorio terminan la sesión (`closed`) y la cámara vuelve como en D-072. Aceptar un contrato sigue cerrando todo. El menú de pausa no se abre mientras se usa el PC.
- **Sin cambios:** el acceso desde fuera de la intro (`pc_intro_enabled = false`, pruebas de tienda) conserva el panel clásico con pestañas. El mundo sigue congelado (D-075) y no se puede saltar el login (D-072).
- **Pruebas:** se adapta `pc_access_test.gd` (tras el login ya no se abre el panel, sino el escritorio), con comprobaciones de iconos, selección y doble clic, una opción por ventana, cierre de ventana, X y SHUT DOWN. **NOT_RUN**: no hay Godot en este PC. `check_godot_static.py` PASS (0 errores).

## D-091 · Dead Eye de marcar y disparar, con contorno blanco en los enemigos · 2026-12-18 · APROBADA (pendiente de prueba y aprobación visual)

El creador pide que Dead Eye resalte a los enemigos con un borde blanco en la silueta y que funcione por marcas: el jugador se queda quieto, mueve la mira, marca con el clic izquierdo y, al acabar (tiempo o Q otra vez), el arma dispara a cada marca. Cada clic deja un hit marker donde irá el disparo. **Sustituye la parte de D-009 sobre Dead Eye con arma de fuego**; D-009 sigue vigente para cuerpo a cuerpo.

- **Respuestas del creador (2026-12-18):** (1) con cuerpo a cuerpo o sin arma, ralentización clásica de D-009 (mundo al 50 %, jugador libre); (2) **marcas ilimitadas**; (3) mientras marca, el mundo va al **10 %**; (4) ejecución como **ráfaga rápida**: la cámara salta a cada marca por orden y dispara una vez en cada una.
- **Interpretación de Claude (revisable):** los disparos de la ráfaga **no gastan balas del cargador** (con marcas ilimitadas no hay que recargar en mitad de la ráfaga). Una recarga en curso al activar se interrumpe y no suma balas (D-005). Si una marca está sobre un objetivo que ya murió en un disparo anterior, se salta; las marcas en paredes o en el aire sí se disparan. La marca va pegada a lo que tocó y sigue al enemigo aunque se mueva.
- **Fases (`UltimateController`):** `SLOW` (cuerpo a cuerpo), `MARKING` y `EXECUTING`. Duración del marcado: la de siempre (6 s con 100 de energía, 10 s con 150; provisional). La ráfaga no tiene temporizador: dura lo que sus marcas. Si se pulsa Q sin marcas, la ultimate termina. Durante el marcado y la ráfaga, el jugador no se mueve, salta, hace dash, cambia de slot, recarga, cura ni interactúa. Mientras marca, mira con el ratón y puede usar la mira telescópica.
- **Disparo (`Weapon.ultimate_shot`):** mismo daño, perdigones y señal `fired` (ruido, aviso de HUD) que un disparo normal, apuntado directamente a la marca, fuera de la máquina de estados. Se reproduce solo el aspecto del disparo: clip acelerado, fogonazo, casquillo y sonidos.
- **Contorno blanco:** casco invertido (`resources/shaders/dead_eye_outline.gdshader`) como `material_overlay` en las mallas de cada objetivo vivo con cabeza (enemigos, jefe, dianas). Sale en las dos modalidades. Las paredes lo tapan (sin wallhack); se quita al morir el objetivo y al acabar la ultimate.
- **HUD (`DeadEyeHud`):** una X roja con borde claro en cada marca, que estalla al dispararla; tinte cálido con viñeta; segundos restantes, número de marcas y `LMB MARK // Q FIRE`. Pasa por el CRT del HUD, como el de la Aimbot.
- **Valores PROVISIONAL_VALUE / PENDING_PLAYTEST:** 0,12 s entre disparos, giro de 30 rad/s, tolerancia de 2°, 0,35 s máximo apuntando a cada marca, alcance de 150 m para marcar y grosor del contorno.
- **Pruebas:** se actualizan tres pruebas de `ultimates_test.gd` que suponían D-009 con la pistola (ahora usan la katana, o comprueban la nueva regla) y se añaden ocho de D-091. **NOT_RUN**: no hay Godot en este PC. `check_godot_static.py` PASS (0 errores).

## D-090 · Terma Yakuza, piso 1: el contrato empieza en la terma · 2026-12-17 · APROBADA

El creador no encuentra en el contrato la recepcionista, el vestuario ni los baños, y pide pensar cómo se distribuye una terma y hacerla. Es la parte 3 de D-087. Hasta ahora la planta 1 era la de oficinas de la torre; la terma no existía.

- **Distribución de baño público japonés (sento)**, en `Bathhouse` (`scripts/world/bathhouse.gd`), 40 × 32 m:
  - **Vestíbulo:** entrada con puertas de cristal, zapateros a los dos lados y cortina noren; mostrador de recepción con la recepcionista detrás (hace una reverencia de vez en cuando); zona de espera con sofá, sillones, televisor, máquina expendedora y dispensador de agua.
  - **Vestuarios de hombres y de mujeres:** dos filas de taquillas cada uno, tocador con espejos y taburetes a lo largo de la pared, banco, estantería de cestas y sillón de masaje. Entre los dos, la sala del personal, detrás del mostrador, con puertas a ambos vestuarios.
  - **Baños de hombres y de mujeres:** duchas sentado (taburete, cubo, grifos, espejo) a lo largo de la pared exterior; piscina grande; baño caliente (hombres) o baño frío (mujeres); sauna (mujeres); mural del monte Fuji en la pared del fondo; bañistas en remojo con la toalla en la cabeza; un murete de azulejo entre los dos baños que no llega al techo.
  - **Salida:** el ascensor de servicio al fondo, entre los dos baños.
- **Rutas.** Por el lado de hombres, por el de mujeres o cambiando de lado por la sala del personal.
- **Seguridad.** Cinco guardias, dos cámaras y dos paneles de alarma. Nadie ve la llegada: los zapateros miden 2 m para tapar al guardia de la sala de espera.
- **Vapor (`SteamZone`).** Si el guardia o el jugador están en el vapor de los baños, la visión del guardia se multiplica por 0,4 (valor provisional, a probar). Las partículas son ligeras y no ocultan al jugador ninguna amenaza.
- **Civiles.** Recepcionista y bañistas son decoración propia de primitivas: ni enemigos ni objetivos.
- **Recorrido del contrato.** Cuatro plantas: 1 terma, 2 oficinas, 3 servidores (combate), 4 antesala y jefe. `ContractRun` tiene una constante por función de planta (`GHOST_FLOOR`, `OFFICE_FIRST_FLOOR`, `COMBAT_FLOOR`, `BOSS_FLOOR`), que usan el código y las pruebas. Así el piso 2 de la terma (parte 4) solo cambia números.
- **Objetivos.** `ghost_floor_1` mide ahora la terma (GHOST IN THE BATHHOUSE) y `floor_2_cleared` la planta de combate de la torre (FLOOR CLEARED). Los ids no cambian.
- **Alarma general (D-003 y D-087 §6).** Se arrastra a las plantas siguientes del mismo edificio. La torre empieza tranquila tras una alarma en la terma, pero el objetivo `NO GENERAL ALARM` queda perdido.
- **Pendiente de la parte 4.** Piso 2 de la terma (seguridad, servidores, hackeo) y fundido al cambiar de edificio.

## D-089 · Barra de salud del jefe y Hudson como pistola inicial · 2026-12-17 · APROBADA

El creador pide una barra de salud para el jefe final y que su pistola por defecto sea la Hudson. También pregunta por las «vvv» rojas.

- **Barra del jefe (`BossHealthBar`).** Arriba en el centro: nombre y fase, barra roja con una marca donde empieza la fase 2, y un rastro claro que baja tras cada golpe. Aparece al empezar la pelea y desaparece cuando el jefe cae.
- **Hudson.** `pistol_suppressed.tres` pasa de `BERETTA_M9` a `HUDSON` (con su láser, D-082). La Beretta y la Heavy siguen en la galería de tiro para comparar.
- **«vvv» rojas.** No es un fallo: es el indicador de dirección del daño de D-076. «vvv» bajo la mira = te han dado por la espalda; «<<<» y «>>>», por los lados; «^^^», de frente. Sin cambios.

## D-088 · Mobiliario del pack OFFICE en el contrato Yakuza · 2026-12-17 · APROBADA

El creador pide usar los assets de oficina del proyecto en la intro, en la terma y en el escenario del jefe Yakuza. El pack es A-006 OFFICE (valsekamerplant, CC0 verificada), ya registrado para la oficina Yakuza.

- **Copias.** 28 GLB nuevos del pack se copian sin cambios a `resources/art_samples/office/`, junto a los seis que ya usaba la guarida. `assets/` no se importa.
- **`OfficeProps`.** Coloca un mueble por la base de su huella, con giro y escala uniforme, y le da materiales mates como los de la guarida. Los modelos están en metros y miran a +Z, salvo las sillas, que miran a -Z.
- **Intro.** La mesa, la silla, la carpeta y las patas de primitivas pasan a ser del pack: `desk2_weathered` a 0,86 (tablero a 0,765 m), `office_chair_fancy`, teléfono, papeles, bolígrafo y vaso. Alrededor, en la penumbra: moqueta, librería, archivadores, sillón de cuero y reloj de pared. La lámpara, la figura, el cenicero y la sala siguen siendo propios. Sigue habiendo una sola luz.
- **Torre, planta 1 (oficinas).** Mostrador de recepción con dos mesas, terminal, teléfono y silla; sofá de espera; dispensador de agua; escritorios con CRT, teclado y silla; biombos de madera; pizarra; archivadores y librerías en los despachos; sofá largo y máquina expendedora en el vestíbulo.
- **Torre, planta 3 (jefe).** Sofás de cuero enfrentados, librerías y sillones en la antesala. En la sala del jefe: mesa de reuniones con su sillón, teléfono y papeles detrás del estrado, librerías al fondo y sofás largos en los laterales. Los faroles y pilares se conservan.
- **Colisión.** Los muebles grandes llevan una caja de colisión de su huella en `WORLD` y entran en la navegación, como los bloques. Sillas y objetos pequeños no tienen colisión, para no cerrar rutas. Las rutas de patrulla y los puntos del jefe no cambian.
- **Terma.** Se construirá en las partes 3 y 4 con este mismo ayudante. La planta 2 de la torre (servidores) queda sin muebles hasta la parte 5 (sala de juego clandestina).

## D-087 · Contrato Yakuza v2: intro en despacho, terma y oficina · 2026-12-17 · APROBADA

El creador encarga definir y hacer el primer contrato con una intro y escenarios.

- **Sustitución.** Sustituye el recorrido del contrato de H19 y sigue siendo el único del MVP. Se conservan sus sistemas: plantas, seguridad, ascensores, jefe, objetivos y pago.
- **Recorrido.** Intro en un despacho con cámara fija: una sola luz, figura sin cara y texto en pantalla. Escenario 1, terma Yakuza: piso 1 con recepción, vestuario y baños; piso 2 con seguridad y servidores, donde el hackeo da el paso al escenario 2. Escenario 2: oficina Yakuza de varias plantas con el jefe final. Escenario 3: no, de momento.
- **Entrega.** Por partes, con capturas y el visto bueno del creador en cada una.

El creador aprueba el [diseño](CONTRACT_YAKUZA_DESIGN.md) y responde a sus seis preguntas:

- texto de la intro y clan Kuroda, aceptados;
- la planta 2 de la oficina pasa a ser una sala de juego clandestina;
- la oficina empieza sin la alarma de la terma;
- la intro se repite en cada intento y se puede saltar;
- se añade el objetivo `hack_undetected`;
- el vapor reduce la visión de los guardias, a probar.

El juego conserva el contrato actual hasta la parte 5.

**Parte 2 · intro (2026-12-17).** El despacho es `ContractBriefing` y el cuadro de texto, `BriefingDialog`. Cada intento de contrato empieza con la intro y, al terminar o saltarla, el jugador queda en la planta 1 igual que antes.

- **Sala.** Despacho bajo tierra, lejos del resto, con una sola `SpotLight3D` de 40° sobre la mesa y una cámara fija con entorno propio de relleno oscuro (9 %).
- **Luces del mundo.** Las direccionales se apagan durante la intro y vuelven al terminar, porque atravesaban el techo.
- **Figura.** De primitivas, sentada; respira y da golpecitos con una mano. La cabeza queda fuera del cono.
- **Texto.** Las cinco líneas aprobadas, a 42 caracteres/s. F, clic o Intro avanzan y Espacio salta. Esc abre la pausa.
- **Mientras dura.** Jugador, plantas, HUD, mira y reloj del contrato en espera.
- **Pruebas.** `Main.briefing_enabled` permite a las suites que prueban las plantas empezar sin la intro.

[Resultados y capturas](../validation/B06/contract_v2_intro_20261217/TEST_RESULTS.md). Aprobación visual pendiente. La captura de referencia solo aporta estructura; no se copian su arte ni su texto.

## D-086 · Cera derretida bajo la vela pequeña · 2026-12-17 · APROBADA como encargo

El creador pide una mancha blanca de cera derretida bajo la vela pequeña de D-085, con la misma textura que la vela.

- **Forma.** `HideoutWorkstation._wax_puddle()` construye una malla propia: una cúpula baja (4 mm) que se adelgaza hasta la mesa, con el borde lobulado e irregular. Mide unos 4,2 cm de radio desde la base de la vela, desplazada 6 mm en x y 1 cm en z hacia el frente.
- **Textura.** Usa la textura original de la vela (A-029). Las UV caen en la cara superior de la cera del atlas: el hexágono claro de arriba en el centro, u 0,51–0,80, v 0,18–0,48. La textura se toma del material importado y no del activo, que PsxLook puede haber sustituido ya por un shader.
- **Material.** Opaco, con el color al 85 %, porque la luz de las velas queda muy cerca y la quemaba. Sin sombra propia.
- No toca la vela grande ni sale de la mesa.

Prueba de las velas en `hideout_test.gd` ampliada y captura nueva en `tools/art/candle_probe.gd`. Godot 4.7.2: estático, importación, 205 unitarias, 238 de integración, arranque y sonda gráfica PASS. [Resultados y capturas](../validation/B07/candle_20261217/TEST_RESULTS.md). Aprobación visual pendiente.

## D-085 · Segunda vela, más pequeña, junto a la de D-084 · 2026-12-17 · APROBADA como encargo

El creador pide una vela más pequeña al lado de la de D-084. Usa el mismo modelo (A-029).

- **Vela pequeña.** Mide 0,13 m con la llama, frente a 0,20 m de la grande. Su base está centrada en x 1,31, z 0,45 del puesto, un poco por delante y a la izquierda de la grande y sin tocarla. Está girada −0,9 rad.
- **Llama.** La animación `idle` arranca desfasada un 45 % para que las dos llamas no se muevan a la vez.
- **Luz.** No se añade una segunda luz: la de D-084 alumbra las dos.
- `_place_candle()` coloca cada vela; `_candle()` pone las dos.

Prueba de la vela en `hideout_test.gd` ampliada y sonda `tools/art/candle_probe.gd` actualizada. Godot 4.7.2: estático, importación, 205 unitarias, 238 de integración, arranque y sonda gráfica PASS. [Resultados y capturas](../validation/B07/candle_20261217/TEST_RESULTS.md). Aprobación visual pendiente.

## D-084 · Vela en la esquina delantera derecha de la mesa de la guarida · 2026-12-17 · APROBADA como encargo

El creador pide añadir una vela en una esquina de la mesa del PC con el asset de `assets/PROPS/CANDLE/`, y elige la esquina derecha delantera. El asset figuraba como UNVERIFIED (D-050). El creador declara que tiene licencia y autoriza usarlo (A-029, uso local como el Retro Pc de D-046).

- **Modelo.** Copia sin cambios del GLB en `resources/local_experiments/candle/candle.glb`, con su malla con esqueleto, su textura emisiva y su animación `idle`, la llama, que pasa a bucle continuo.
- **Colocación.** `HideoutWorkstation._candle()` la escala a 0,20 m de alto con la llama, la apoya en el tablero (0,891 m) y la centra en x 1,42, z 0,38 del puesto, entre el CRT «Radar» y el borde. Está girada 0,6 rad. No tiene colisión ni interacción.
- **Luz.** `OmniLight3D` cálida (`ffb35c`, 0,55, alcance 1,3 m) sobre la llama, con un parpadeo irregular que nunca la apaga. Se detiene con `animations_enabled`.
- **Medida.** La caja en reposo de la malla con esqueleto mide el doble de alto y está 0,89 unidades por encima de lo que se dibuja, así que con ella la cera quedaba dentro de la mesa. `skinned_bounds()` mide los vértices ya deformados por los huesos.
- Si falta el archivo local, la mesa queda sin vela. Lo demás no cambia.

Prueba nueva en `hideout_test.gd` y sonda `tools/art/candle_probe.gd`. Godot 4.7.2: estático, importación, 205 unitarias, 238 de integración, arranque y sonda gráfica PASS. [Resultados y capturas](../validation/B07/candle_20261217/TEST_RESULTS.md). Aprobación visual pendiente.

## D-083 · HUD de la Aimbot: anillo del cono, temporizador y fijación · 2026-12-16 · APROBADA como encargo

El creador pide cambiar el aspecto de la ult Aimbot tomando como referencia la ult de un héroe de otro shooter (imagen en el chat): un círculo donde se apunta a los objetivos, una marca sobre el objetivo elegido y el tiempo restante junto a la mira. Se toma solo esa estructura de interfaz. El dibujo es propio y sigue la estética del juego y el lenguaje «hacker» de D-038; no se copia arte, forma ni colores de la referencia.

`AimbotHud` (`scripts/ui/aimbot_hud.gd`) sustituye a los rombos `◇` de texto. Se dibuja a baja resolución con el shader CRT del HUD de daño (D-076), con la fuente HomeVideo en rejilla fija. El desdoblamiento RGB baja a 0,35 en esta capa porque los trazos magenta se deshacían con el valor 1,0.

- **Anillo de asistencia.** Es el cono real de la asistencia (30°) proyectado en pantalla, unos 126 px de radio a 720p con FOV 75. Si la asistencia pasa a 10° tras soltar el objetivo con el ratón (D-034), el anillo se estrecha. Cuatro arcos magenta que giran despacio, marcas fijas en los cardinales y un anillo interior punteado. Al activarse arranca con un barrido y parpadeo de 0,35 s y el texto `> AIMBOT.EXE  ONLINE`; después muestra `ASSIST CONE 30` y `TGT nn` (objetivos dentro).
- **Temporizador.** 24 segmentos alrededor de la mira (radio 46 px) que se apagan en sentido horario y los segundos debajo. En los 2 últimos segundos el texto pasa a ámbar y los segmentos parpadean.
- **Objetivos.** Solo las cabezas que la ult ya ve (las paredes ocultan, sin visión a través). Fuera del anillo, rombo tenue; dentro, esquinas magenta; fijada, esquinas ámbar con rombo giratorio, `LOCK` y distancia.
- Se oculta con los menús, el portátil, la muerte y al terminar. Solo dibuja: no cambia el apuntado, el disparo, la energía ni la duración.

`UltimateController.assist_cone_deg()` expone el cono vigente. El esqueleto de D-038 sigue pendiente. Prueba nueva en `main_scene_test.gd` y sonda `tools/art/aimbot_hud_probe.gd`. Godot 4.7.2: estático, importación, 205 unitarias, 237 de integración, arranque y sonda gráfica PASS. [Resultados y capturas](../validation/B07/aimbot_hud_20261216/TEST_RESULTS.md). Aprobación visual pendiente. Sin commit, merge ni push.

## D-082 · Puntero láser en la Hudson H9 · 2026-12-16 · APROBADA como encargo

El creador pide añadir un puntero láser a la pistola Hudson. Solo afecta a la Hudson en primera persona; Beretta, Heavy, modelos del mundo, cadencia, daño y guardado no cambian.

- **Módulo.** Caja gris oscura (30 × 24 × 75 mm) bajo el guardapolvo, con lente roja delante. Va colgada del nodo `Kick`, así que sigue el retroceso, la recarga y el sacar/guardar. Queda dentro de la envolvente de pared existente.
- **Haz.** Dos planos cruzados aditivos, rojos y de 4 mm, desde la lente hacia el punto. Se desvanece en 9 m para que se lea como un láser y no como una línea sólida.
- **Punto.** Brillo rojo de tamaño fijo en pantalla donde caería el disparo. Usa el mismo rayo de cámara y la misma máscara que `Hitscan` (alcance 60 m), por lo que nunca contradice la mira. Sin impacto no hay punto.
- Solo visual: sin daño, ruido, señales de juego ni tecla nueva. Siempre encendido mientras se empuña. Haz y punto conservan su material sin la conversión PSX; el módulo sí la recibe.

**Corrección del mismo día.** El creador informa de que el haz cruzaba la pantalla de lado. `Basis.scaled()` escalaba los ejes del mundo, no los del haz, así que solo apuntaba bien mirando hacia −Z. Ahora se escalan los ejes propios del haz. La prueba comprueba tres orientaciones del jugador (falla con el código anterior).

Código en `scripts/combat/laser_sight.gd`, enganchado desde `RiggedViewmodel` (`LASER_MODELS`). Prueba nueva en `weapon_slots_test.gd`. Godot 4.7.2: estático, importación, 205 unitarias, 236 de integración, arranque y sonda gráfica de las tres pistolas PASS. [Capturas](../validation/B05/laser_20261216/TEST_RESULTS.md). Aprobación visual pendiente. Sin commit, merge ni push.

## D-081 · Cajas de glitch de colores de tele de tubo y ventana de error ajustada · 2026-12-14 · APROBADA como encargo

Tras D-080 el creador pide dos cambios:
- las cajas que aparecen al recibir daño eran rectángulos negros y rojos de un solo tamaño; las quiere de tamaños distintos, no muy grandes, y con los colores RGB clásicos de una tele de tubo;
- la ventana de error de cada golpe no encajaba: el fondo era un rectángulo que no coincidía con el marco ASCII y el texto no quedaba centrado.

**Cajas.** `screen_glitch.gdshader` usa cuatro capas de rejilla con tamaños distintos (a 720p):

| Capa | Tamaño |
|---|---|
| Tiras finas | 32 × 12 px |
| Cuadrados | 20 px |
| Puntos | 10 × 6 px |
| Barras | 53 × 16 px |

Los colores son los de las barras de una carta de ajuste: blanco, amarillo, cian, verde, magenta, rojo y azul. Cada caja puede ser:
- de color sólido (55 %);
- un solo canal RGB de la imagen (30 %);
- la imagen invertida (15 %).

Las cajas no caen en la zona del texto del HUD (arriba a la izquierda y arriba a la derecha), para que una caja blanca o amarilla no tape letras blancas. La densidad del golpe se reduce.

**Ventana de error.** La fuente HomeVideo es monoespaciada (10 px por carácter a 16 px), pero el kerning al dibujar cadenas acortaba la fila superior (375 px en vez de 390). Por eso los bordes `|` no cuadraban y el fondo sobresalía por la derecha.

Todo el texto de `CyborgDamageFx` se dibuja ahora carácter a carácter sobre una rejilla fija, como un terminal, y `line_rect` mide igual. El fondo de la ventana se ajusta al marco ASCII con el mismo margen de 6 px por los cuatro lados (`POPUP_PAD`). La posición se alinea a la rejilla de píxel del HUD.

**Robustez.** El glitch del golpe descuenta como máximo 1/30 s por fotograma, así que un tirón de rendimiento no lo hace desaparecer. Hay una prueba unitaria para ello.

Capturas reales: golpe con 90 % de vida, y 25 % y 5 % de vida. Importación, unitarias, integración y arranque F5 PASS. Aprobación visual pendiente.

## D-080 · Un glitch por golpe y glitch permanente bajo el 50 % · 2026-12-14 · APROBADA como encargo

El creador precisa D-079:
- con más del 50 % de vida, cada golpe da **un** glitch;
- por debajo del 50 %, el glitch es **permanente**, y cuanta menos vida, más difícil es ver.

**Golpe.** Cada impacto da un único glitch de 0,2 s (`HIT_GLITCH_S`) con un patrón fijo por golpe (`hit_seed`): grandes franjas desplazadas, separación RGB ancha, bloques rotos y algo de ruido. Ya no es una ráfaga que cambia cada tick. Por encima del 50 % la imagen vuelve a quedar limpia en cuanto termina.

**Por debajo del 50 %** el glitch está siempre activo y su intensidad sube hasta 1 al 0 %:
- franjas que tiemblan;
- separación RGB permanente;
- bloques rotos rojos o negros;
- ruido estático (hasta un 36 %);
- imagen desaturada y más oscura (hasta −25 %);
- banda oscura que baja.

Además hay eventos más fuertes, más frecuentes cuanto menos vida, y por debajo del 20 % algún salto vertical. Al 45 % es suave, al 25 % ya molesta y al 5 % cuesta ver a los enemigos.

El HUD y la mira siguen sin distorsionar. Se mantienen los límites de brillo y la opción SCREEN GLITCH de D-079. Todos los valores son PROVISIONAL_VALUE / PENDING_PLAYTEST.

Capturas reales de un golpe con la vida alta (durante el glitch y después) y del 45 %, 25 % y 5 %. Importación, unitarias, integración y arranque F5 PASS. Aprobación visual pendiente.

## D-079 · Glitch de pantalla a medida que baja la vida · 2026-12-14 · APROBADA como encargo

Encargo del creador: «efecto glitchy mientras la vida baja, como un flickering glitch». La visión del ciborg falla como una señal estropeada.

`resources/shaders/psx/screen_glitch.gdshader` es un shader de pantalla completa sobre la vista 3D. Lo controla `CyborgDamageFx` desde un `ColorRect` que va bajo el resto del HUD, así que el texto, las ventanas y la mira se siguen leyendo.

**Intensidad.** Es 0 por encima del 50 % de salud y sube linealmente hasta 1 al 0 % (`glitch_level()`, PROVISIONAL_VALUE). Cada impacto añade además un pico breve (0,3 s) aunque la salud sea alta.

**Eventos.** Se deciden 14 veces por segundo. La probabilidad es del 4 % al empezar y llega a más del 50 % cerca de la muerte; durante un pico de golpe, siempre. En cada evento:
- franjas horizontales de altura aleatoria saltan de lado;
- la separación RGB se ensancha;
- alguna franja cae al rojo del HUD;
- la imagen se oscurece un poco.

Fuera de los eventos, con salud baja quedan una separación RGB leve y una banda oscura que va bajando.

**Fotosensibilidad.** Los cambios de brillo son contenidos (como mucho −22 %). Además, el efecto se puede desactivar en Esc → OPTIONS → SCREEN GLITCH. Es la opción `glitch_enabled` de `GameSettings`: activada por defecto, se guarda y se aplica al momento. Así se cumple la regla de la ART_BIBLE de que los efectos retro se puedan desactivar.

Pruebas añadidas:
- unitaria: curva de intensidad según la salud y pico tras un golpe que se apaga;
- integración: la opción apaga el efecto al momento y se guarda.

Ráfaga de capturas reales a 30 % y 8 % de salud. Importación, unitarias, integración y arranque F5 PASS. Aprobación visual pendiente.

## D-078 · Juego íntegramente en inglés · 2026-12-14 · APROBADA

Decisión del creador: «Quiero TODO el juego en inglés. Generaré una única versión del juego». No habrá localización ni versión en español. Todo texto visible para el jugador pasa a inglés, y todo texto nuevo del juego se escribe en inglés. La documentación del proyecto (DECISIONS, AGENTS, entregas) sigue en español.

**Alcance.** Se traduce todo el texto visible para el jugador:
- HUD, avisos y prompts;
- menú de pausa, opciones, controles y mira;
- terminal de compra (pestañas WEAPONS/UPGRADES/DELIVERIES/CONTRACTS, FIRMWARE), arsenal y resultado del contrato;
- login KAGEMORI (USER/PASSWORD, ACCESS GRANTED, LOADING) y efectos de daño D-076/D-077;
- mesa de montaje, guarida, vitrina, carteles, seguridad y alarma, jefe y contrato;
- laboratorio de arte;
- textos de los recursos `.tres`: armas, enemigos, dificultad, firmware, catálogo, contrato y trofeos.

**Glosario.** SAFEHOUSE, CREDITS, HEALTH, ENERGY, INTEGRITY, STEALTH · HIDDEN, F · pick up, WORKBENCH, SUPPRESSED PISTOL, DOUBLE-BARREL SHOTGUN, CHAINSWORD, SUPPRESSED RIFLE, REVOLVER, EASY/NORMAL/HARD, YOU DIED.

**Sin cambios.** No cambian ids, claves, `&"..."`, nombres de nodos, acciones de entrada ni claves de guardado, así que las partidas guardadas siguen cargando. Los presets de mira se guardan como valores, no por nombre. Las pestañas de los menús se renombraron junto con su lógica.

**Ajustes de anchura:**
- el campo de clave del login se ensancha a 8 caracteres y las filas del recuadro siguen midiendo 42;
- la columna de nombre de arma en la tienda pasa a 21 caracteres por «DOUBLE-BARREL SHOTGUN».

Se exceptúa la etiqueta de prueba de tipografía «Ñá» del laboratorio de arte, que comprueba la fuente.

Las pruebas que comprobaban textos se actualizan sin debilitarlas. Importación, unitarias, integración y arranque F5 PASS. Una ejecución intermedia falló en `enemy_test`, el fallo intermitente de navegación ya conocido. Capturas reales del HUD, el login y el panel.

## D-077 · Ventanas de aviso por tramos de salud y aspecto CRT pixelado · 2026-12-14 · APROBADA como encargo

Tras ver D-076, el creador pide dos cambios:
- Una ventana de aviso por cada tramo de salud: 1 al 50 %, 2 al 40 %, 3 al 30 %, 4 al 20 % y 5 al 10 %. El mensaje dice «>= 50 %», pero se interpreta como salud igual o inferior al 50 %, porque los avisos son de salud baja.
- Que estas ventanas tengan aspecto vintage y pixelado con shader, acorde con la estética del juego.

**Ventanas por tramos.** Sustituyen al panel único de D-076. Cada una ocupa un hueco fijo, fuera de la zona de puntería y del texto superior del HUD. Las cajas de dibujo de cada ventana caben en la zona segura de pantalla.

| Salud | Hueco | Ventana |
|---|---|---|
| ≤ 50 % | abajo centro | WARNING, salud con barra, código y pista E/cobertura |
| ≤ 40 % | medio izquierda | ATTENTION, servos con latencia variable |
| ≤ 30 % | medio derecha | WARNING, blindaje con volcado hex que cambia |
| ≤ 20 % | abajo izquierda | DANGER, bus neural |
| ≤ 10 % | abajo derecha | DANGER, núcleo con «APAGADO DE EMERGENCIA» intermitente |

Desde el 20 % la ventana principal pasa a DANGER, todo parpadea más rápido y aparece estática en los bordes.

Las ventanas de cada golpe ya no tapan ninguna de estas. Si no hay sitio, no se muestran, pero quedan la interferencia y la flecha. Las flechas de dirección pasan a estar junto a la mira, justo fuera de su zona. Los tramos son PROVISIONAL_VALUE.

**Aspecto CRT.** Todo el efecto de daño se dibuja a media resolución (`PIXEL = 2`) en un SubViewport transparente, con la fuente sin suavizado y tamaños múltiplos de 2. Se muestra a pantalla completa con filtro nearest a través de `resources/shaders/psx/hud_crt.gdshader`:
- líneas de escaneo sobre la rejilla de píxeles;
- separación RGB;
- brillo de fósforo;
- parpadeo;
- desgarro de filas al recibir un golpe y, de vez en cuando, en DANGER.

El resto del HUD no cambia.

Las pruebas unitarias comprueban los tramos (0–5 ventanas), los huecos, que no se solapen con la mira, entre sí ni con las ventanas de cada golpe, y las flechas. Capturas reales con un probe. Importación, 204 unitarias, 234 de integración y arranque F5 PASS. Aprobación visual pendiente.

## D-076 · Daño de ciborg: errores ASCII y aviso de salud baja en el HUD · 2026-12-14 · APROBADA como encargo

Encargo del creador: efectos visuales al recibir daño, alineados con el tema («soy un ciborg»): señales de error ASCII vintage en el HUD y un aviso tipo «warning, salud baja». La imagen de referencia que aportó (paneles rojos con cabecera, triángulo, rayado y códigos de error) se usa solo como estilo: el panel se dibuja en código, sin copiar nada.

`CyborgDamageFx` (`scripts/ui/cyborg_damage_fx.gd`) solo dibuja: no cambia salud, daño ni controles. Se pausa con el mundo.
- **Cada impacto** abre una ventana ASCII `+-[ SISTEMA ]--+` que se escribe en 0,25 s, dura 1,6 s y parpadea al cerrarse. Tiene fondo oscuro para leerse sobre el arma, un diagnóstico según el tipo de daño, una barra de integridad con la salud tras el golpe y una línea de acción. Como máximo hay 3 ventanas, en el 66 % inferior de la pantalla.
- **Interferencia:** una ráfaga breve de bandas de ruido ASCII rojo, más intensa cuanto mayor es el golpe. Evita la mira y el texto superior del HUD.
- **Dirección:** chevrones `^^^ vvv <<< >>>` en el borde hacia el origen del daño.
- **Salud ≤ 40 %:** panel fijo WARNING abajo en el centro, con «SALUD BAJA :: INTEGRIDAD N %», barra, código de error y una pista que alterna entre «E :: REPARAR CON ENERGIA» (solo si hay energía) y «BUSCA COBERTURA».
- **Salud ≤ 20 %:** el panel pasa a DANGER / «INTEGRIDAD CRITICA», parpadea más rápido y aparece estática en los bordes.

Nada cubre la zona de puntería (centro ± 170 × 120 px a 720p), y las ventanas y los chevrones nunca tapan el panel. Los umbrales del 40 % y del 20 % son PROVISIONAL_VALUE.

`tests/unit/cyborg_damage_fx_test.gd` comprueba los límites, la mira, el panel, los umbrales y que no haya efecto sin daño real. Capturas reales con un probe. Importación, 203 unitarias, 234 de integración y arranque F5 PASS. Aprobación visual pendiente. Según ART_BIBLE, los efectos retro deberían poder desactivarse: queda pendiente una opción si el creador la quiere.

## D-075 · El mundo se congela mientras se usa el PC · 2026-12-14 · APROBADA como encargo

Nota del creador: «mientras estás en el PC, todo se para».

Desde que se pulsa F en el portátil hasta que la cámara vuelve a la vista del jugador, el juego queda congelado con el mismo mecanismo que el menú de pausa (`SceneTree.paused`). Se detienen el jugador, la física, las entregas, las pantallas animadas y el resto del mundo. También se pausa el reloj del contrato si hay uno activo. Solo siguen activos la secuencia de acceso (cámara y login) y el terminal de compras.

El reinicio del intento tras actualizar firmware usa una cuenta atrás que también se congela, así que ocurre después de recuperar el control.

El modo directo, que solo usan los tests de tienda, no cambia. El test de acceso comprueba la pausa y qué nodos siguen procesando.

Importación, unitarias, integración y arranque F5 PASS. Una ejecución intermedia falló una vez en `enemy_test` (navegación, ajeno a este cambio) y la siguiente pasó completa. Aprobación visual pendiente.

## D-074 · Pantalla del portátil medida sobre la malla · 2026-12-14 · APROBADA como encargo

Con una captura, el creador indica que el negro del login no llena toda la pantalla del portátil: quedan franjas azul oscuro a los lados.

El rectángulo de pantalla de D-051 se había medido a mano y medía 1,62 × 1,23 unidades. Medido ahora sobre las caras oscuras de la malla, mide 1,987 × 1,250, con el centro desplazado −0,008 en x. La inclinación de −18,73° y la profundidad coinciden.

Se corrige `LAPTOP_SCREEN`. Las imágenes que se pintan en esa pantalla pasan a la misma proporción de 1,59 para no deformarse:
- escritorio en reposo: 636 × 400;
- login: 1272 × 800, con `PcLoginScreen.BASE` de 636 × 400.

El menú encajado de D-073 se adapta solo y gana ancho (89 columnas en lugar de 73). Capturas reales del login, la carga, el menú y el portátil en reposo. Importación, unitarias, integración y arranque F5 PASS. Aprobación visual pendiente.

## D-073 · Menú dentro de la pantalla del portátil y cámara quieta · 2026-12-14 · APROBADA como encargo

Tras probar D-072, el creador indica dos problemas: el menú se sale de la pantalla del portátil y la cámara oscila.

**Cámara quieta.** Se elimina la flotación del primer plano: la cámara queda fija.

**Menú encajado.** Al abrirse desde el portátil, el panel de compras D-044 se coloca sobre el rectángulo de la pantalla del portátil visto desde la cámara: se proyectan sus cuatro esquinas y se deja un margen del 3,5 %. Se escala ×0,8 y usa fondo negro opaco. El mismo panel recorta todo lo que dibuja.

**Filas largas.** Las filas que no caben, sobre todo descripciones de firmware que ya desbordaban antes, se cortan con "...". El texto completo de la fila seleccionada aparece en dos líneas encima de la ayuda, y la ayuda de teclas pasa a ocupar varias líneas.

**Fuera del portátil.** Al cerrar, el panel vuelve a su tamaño y posición clásicos. El arsenal usa el mismo panel y también recorta y muestra el detalle. Los clics del ratón tienen en cuenta la escala.

**Pruebas.** Capturas reales a 720p y 1080p. Los tests comprueban que el panel queda dentro de la pantalla y que la cámara no se mueve. Importación, unitarias, integración y arranque F5 PASS. Aprobación visual pendiente.

## D-072 · Acceso hacker al portátil de la guarida · 2026-12-14 · APROBADA como encargo

El creador pide acceder al portátil como a una terminal de un RPG clásico, y aporta tres capturas de referencia de terminales de ficción. Se usan solo como referencia de estilo: sus marcas y logotipos no se copian.

**Acceso solo de frente.** El portátil solo se usa desde delante, dentro de 40° del eje de la mesa. Desde un lado, el aviso pide colocarse delante. Al pulsar F, una cámara propia se desliza durante 1,4 s desde la vista del jugador hasta un primer plano de la pantalla, que ocupa el 84 % de la altura de la vista con cualquier FOV. Durante el primer plano la cámara flota suavemente. Mientras dura, se ocultan el arma, las manos, el HUD y la mira.

**Animación en la pantalla del portátil.** Fondo negro, texto blanco HomeVideo (CC0, D-020) y scanlines. Muestra el rótulo ASCII original de una corporación inventada, KAGEMORI CYBERNETICS. El usuario se rellena solo y la clave aparece carácter a carácter. Después llega "ACCESO CONCEDIDO" y una barra de carga ASCII en el centro. Todo se coloca con las medidas reales de la fuente dentro de un margen de seguridad. Un test comprueba en cada instante que ningún texto sale de la pantalla.

**Panel y salida.** Al terminar, unos 6,4 s, se abre el panel de compras actual (D-044, sin cambios). Al cerrarlo con Esc o Tab, la cámara vuelve en 0,9 s y se devuelve el control. Por decisión del creador, la animación se reproduce siempre y no se puede saltar: toda la entrada se ignora mientras corre, también la pausa. Durante el primer plano, el efecto de pantalla usa el píxel fino para que el ASCII sea legible.

**Tests.** Los tests que solo prueban la tienda desactivan la animación (`pc_intro_enabled = false`) y abren el panel al instante, como antes. Hay tests nuevos de límites de pantalla, tiempos del login, acceso de frente y ciclo completo. Importación, unitarias, integración y arranque F5 PASS, con capturas reales de cada fase.

**Observación previa, sin cambiar.** El panel D-044 es más ancho que la pantalla del portátil, y a 1280×720 sus descripciones de firmware ya se salían de su propio marco por la derecha. Aprobación visual pendiente.

## D-071 · Menos pixelado a media distancia y televisores más grandes · 2026-12-14 · APROBADA como encargo

Con una captura, el creador indica que de cerca las pantallas se ven demasiado pixeladas y pide televisores más grandes. Con D-068 todo lo que estaba a menos de 4 m usaba el píxel máximo, así que la mesa y las teles, a unos 2 m, quedaban igual de pixeladas que el arma. Nueva curva: el píxel máximo (3 px a 720p) solo se aplica hasta 0,7 m, es decir, al arma y las manos. A partir de ahí baja gradualmente hasta 1 px a 6 m, de modo que a 2 m queda en unos 2 px. Los GIF no son la causa: tienen fotogramas de 256 px y filtro lineal. La torre D-070 se escala ×1,4, pasa a 2,19 m y su eje se mueve a x −2,6 para mantener la separación con la mesa. Importación, unitarias, integración y arranque F5 PASS, con capturas reales desde la vista del jugador a 2,3 m. Aprobación visual pendiente.

## D-070 · Torre de tres televisores distintos · 2026-12-14 · APROBADA como encargo

El creador pide que la torre de D-069 use televisores antiguos de tipos diferentes. Se sustituyen los tres terminales "brick" iguales. De abajo arriba: CRT con VHS (A-001, CC0), CRT (A-001, CC0) y televisor de oficina con antenas (A-006), que va arriba para que nada se apoye en las antenas. Giros de 0,50, 0,15 y 0,75 rad. Cada aparato se centra en el eje de la torre según sus límites reales y se apoya sobre el anterior. Altura total 1,56 m. La colisión usa la altura medida. El pack `PS1_RETRO_TV` no se usa: su licencia sigue UNVERIFIED. Imágenes provisionales A-023, a la espera de las fotos del creador. Importación, unitarias, integración y arranque F5 PASS, con captura real. Aprobación visual pendiente.

## D-069 · Torre de tres terminales junto a la mesa · 2026-12-14 · APROBADA como encargo

El creador pide tres pantallas apiladas junto a la mesa de la guarida: la del suelo y dos encima. Deben estar más separadas de la mesa y algo giradas entre sí. El terminal "brick" del suelo se desplaza de x −1,95 a −2,45 y sostiene dos más del mismo modelo (A-015, escala 0,8). Giros de 0,55, 0,25 y 0,80 rad y pequeños desplazamientos para que la pila no quede perfecta. Colisión invisible de 0,75 × 1,15 × 0,75 m. Imágenes provisionales: `screen_display_2`, `_4` y `_1` (A-023, procedencia UNVERIFIED, solo uso local), pendientes de las fotos que indique el creador. Importación, unitarias, integración y arranque F5 PASS, con captura real. Aprobación visual pendiente.

## D-068 · Tamaño de píxel según la distancia · 2026-12-14 · APROBADA como encargo

El creador indica que, con D-067, la distancia se pixela demasiado: desde el inicio la entrada de la guarida queda ilegible. Un píxel uniforme hace que lo lejano ocupe muy pocas celdas. El efecto de pantalla pasa a `psx_screen_depth.gdshader`, que lee la profundidad: 3 px hasta 4 m y 1 px a partir de 18 m, a 720 líneas y escalado con la ventana (5 y 2 px a 1080p). Se mantienen los 7 bits, la viñeta 0,2 y la ausencia de grano y de dither. El efecto se dibuja en un quad de pantalla completa al inicio de la pasada transparente. Los textos 3D, fogonazos, partículas y cristales se ven encima sin pixelar, y el HUD no cambia. F10 sigue activándolo. `psx_screen.gdshader` queda sin uso. El test de opciones comprueba la visibilidad del propio efecto. Importación, unitarias, integración y arranque F5 PASS, con capturas reales a 720p y 1080p. Aprobación visual en juego pendiente del creador.

## D-067 · Píxel limpio sin grano · 2026-12-14 · APROBADA como encargo

El creador mantiene el pixelado y las sombras de D-054, pero rechaza el aspecto granulado. Comparó capturas reales de Godot y eligió el ajuste limpio. El efecto de pantalla queda sin grano animado (`grain` 0) y sin dither Bayer (`screen_dither` 0), con color de 7 bits y la viñeta 0,2 sin cambios. El tamaño de píxel pasa de 2,5 a un valor entero: 3 a 720 líneas, escalado con la altura real de la ventana y redondeado (5 a 1080p). Así se evitan las celdas alternas de 2 y 3 px y el aspecto es igual en todas las resoluciones. El material PSX, F10 y el HUD no cambian. Importación, unitarias, integración y arranque F5 PASS. Chequeo estático NOT_RUN (falta gdtoolkit). Aprobación visual en juego pendiente del creador.

## D-066 · Tipos de mira y volumen del revólver · 2026-12-13 · APROBADA como encargo

El creador aporta una captura con barras transversales y pide distintos tipos en el menú, además de un revólver más grande. La pestaña Mira incorpora siete tipos editables. Barras XL reproduce los parámetros de la captura y Barras ofrece la variante compacta. Se mantienen los ajustes existentes hasta que se elija otra mira.

Se amplía el modelo del revólver un 24,4 % respecto a D-047. Se mantiene la escala de los brazos. El ajuste de la vista no altera los tiempos, los valores de juego ni la cámara. El volumen de guardado se calcula con el fotograma que se utiliza en esa animación. Aprobación visual pendiente.

## D-065 · Mira configurable · 2026-12-13 · APROBADA como encargo

El creador solicita instalar el addon local Customizable Crosshair y explicar la configuración. Se implementa la mira de D-035 en el HUD de F5. Se propone una cruz cian con centro y contorno, personalizable en la pausa y mediante la escena de Godot. Los ajustes son visuales. Se conserva el comportamiento del juego. El rombo de Aimbot de D-035 sigue pendiente. La aprobación visual corresponde al creador.

## D-064 · Perfil de la Heavy Pistol · 2026-12-13 · APROBADA como encargo

El creador pide una Heavy algo mayor y más alta, con especial atención a la corredera. Se propone un aumento de altura del 25 % en la corredera y del 6,1 % en la silueta completa. Se eleva el encuadre en primera persona y se conservan el agarre, las animaciones y el tamaño de la Hudson. Con campos de visión estrechos se ajusta la posición de la Heavy y, a 60°, también la de la Beretta para que las correderas permanezcan en pantalla. Acabado pendiente del creador.

## D-063 · Manos sin guantes y casquillo visual · 2026-12-13 · APROBADA como encargo

El creador pregunta por la versión sin guantes y pide un casquillo al disparar la pistola. Se elige mostrar la piel de A-008 por defecto y ofrecer los guantes en Esc → Opciones. La selección visual es común a los brazos de primera persona. La Beretta, la Heavy y la Hudson generan un casquillo por evento de disparo, incluido el último. Es un efecto visual breve, sin colisiones, sonido añadido ni cambios de cadencia. Valoración artística pendiente.

## D-062 · Encuadre de pistolas y poses de A-008 · 2026-12-13 · APROBADA como encargo

El creador autoriza abrir Godot para corregir el tamaño y las manos. Precisa que la Hudson ya tiene el tamaño deseado y que la Heavy debe destacar por su volumen. Se conserva el encuadre de la Hudson, se acerca la Beretta y se amplía la Heavy un 10 % adicional en primera persona con un ligero giro. Cada modelo recibe su propia pose. Se conservan las dimensiones del mundo, la cámara, la cadencia y los clips originales. Ajustes de presentación pendientes de valoración del creador.

## D-061 · Pistolas en la zona de pruebas · 2026-12-12 · APROBADA como encargo

El creador pide poner la Heavy Pistol y la Hudson junto a las otras armas para probarlas. La fila conserva las posiciones originales. A cada lado de la pistola del catálogo aparece uno de los otros dos modelos. Disponen de claves temporales distintas para permitir la comparación en tres slots. Se mantienen los valores y mejoras de `pistol_suppressed`. La tienda, el arsenal persistente y el guardado conservan el catálogo anterior.

## D-060 · Heavy Pistol y Hudson · 2026-12-12 · APROBADA como encargo

El creador pide animaciones, conversión a Godot y render, dando prioridad al movimiento de la corredera y a las proporciones. Se implementan como variantes visuales de `pistol_suppressed` con el mismo selector de recurso que los fusiles. La Beretta sigue como opción inicial. Se conserva la silueta de cada modelo suministrado y se mantienen las mecánicas actuales. Esta elección es revisable. Pruebas y aprobación artística a cargo del creador.

## D-059 · Tres variantes animadas del fusil · 2026-12-12 · APROBADA como encargo

El creador pide animar AS_VAL, VIHR_SR3 y VS_VIN en Blender y adaptarlos a Godot. Se implementan como tres variantes visuales del único `rifle_suppressed` actual, con AS_VAL inicial por orden del encargo. Elección de implementación revisable. No se crean compras, estadísticas, munición, controles ni identificadores de guardado adicionales. El creador se reserva las pruebas y la aprobación visual. [Fuentes y selección](../art_sources/rifles/README.md).

## D-058 · Silueta, acabado y agarre de la Beretta · 2026-12-12 · APROBADA como encargo

El creador pide un silenciador cilíndrico negro metálico y corregir el agarre. Sustituye la conservación de geometría D-056 solo en esa superficie. El modelo de primera persona y el de exposición comparten el nuevo acabado. La mano derecha tiene una pose propia para esta Beretta y sigue el retroceso D-057. El creador se reserva las pruebas y la revisión visual. Estado CODE_READY, pruebas NOT_RUN.

## D-057 · Retroceso y recorrido de la corredera en primera persona · 2026-12-12 · APROBADA como encargo

El creador pide llevar la corredera hasta el final de su movimiento y dar retroceso a la pistola para que ambos se lean con el filtro pixelado. Sustituye la conservación literal de las curvas de D-056. Se mantienen los siete clips, las mallas, las UV, los tiempos, los sonidos y el aspecto D-054. La amplitud estilizada y el breve reposo en el extremo se ajustan en el modelo de primera persona. El retroceso desplaza la mano y el modelo, con cámara y puntería estables.

Blender 5.3.1 contiene los fotogramas clave de `Kick` y `Slide`. El conversor integra las curvas exportadas y recalcula la envolvente animada. La transición compartida de ataque a recuperación conserva la pose final del ataque para eliminar un fotograma de reposo espurio. Aprobación artística pendiente. [Pruebas](../validation/B05/texture_review_20261211/TEST_RESULTS.md).

## D-056 · Mejora local de texturas de la Beretta mediante Blender · 2026-12-11 · APROBADA como encargo

El creador pide mejorar las texturas de la Beretta M9 de `assets/GUNS/PSX_PISTOL_PACK` y encarga a Codex controlar Blender y realizar el trabajo completo. Alcance: inspección de la fuente, materiales/texturas, fuente editable Blender, integración y comprobación en Godot. Conservar geometría, encuadre a una mano, animaciones y mecánicas; mantener el aspecto global D-054. Es una revisión local en `B6-B7`, no el inicio de B8 ni aprobación visual. Sin merge ni push.

Precisión posterior del creador: pide hacer también la animación de la corredera en Blender. Los siete clips existentes (creados con scripts en D-052) se conservan como acciones editables en el `.blend`; se prepara una secuencia NLA con disparo, último cartucho, bloqueo y recarga en vacío, marcadores y render de revisión. La corredera recorre 32 mm; el comportamiento del juego existente se comprueba y no se cambia su cadencia.

El atlas suministrado mide 422×148; el mismo paquete conserva las imágenes lateral (1280×850), frontal (193×600) y trasera (215×653) usadas para construirlo. Blender reconstruye un atlas de 2110×740 registrado sobre las mismas UV, con margen de color alrededor de las islas. Silenciador y gatillo reciben material oscuro propio para evitar fragmentos de la foto lateral; ninguna malla cambia. Godot importa el atlas sin pérdidas y con mipmaps. Los siete clips y los datos de geometría/UV/normales permanecen idénticos por bytes. A-024 conserva procedencia/licencia documental UNVERIFIED y uso local por encargo; no se atribuyen derechos nuevos ni se descargan imágenes externas. Pruebas y resultado final en HANDOFF.

## D-055 · Lotes B6 y B7 en la rama `B6-B7`; P-011, P-013, economía H21 y pausa · 2026-12-10 · APROBADA como encargo

Fuente: el creador pide «Crea una nueva rama (B6-B7) y haz sobre esa rama b6 y b7». Antes de implementar, Claude le pregunta los pendientes que bloquean B6/B7 y el creador elige las cuatro opciones recomendadas:

- **P-011 · salida al contrato:** basta con **1 arma** en los slots; con 0 el tablón rechaza el contrato (`NO_WEAPONS`). Los slots vacíos siguen sin bloquear al jugador.
- **P-013 · ascensores:** **solo suben** (1→2→3). No hay retorno a plantas anteriores. El ascensor recarga la energía a 150 y no cambia la salud (D-024).
- **Economía H21 (propuesta de Claude, datos PROVISIONAL_VALUE / PENDING_PLAYTEST):** pago base Fácil 800 / Normal 1200 / Difícil 1700; bonus «Fantasma en la planta 1» +400, «Sin alarma general» +300, «Planta 2 limpia» +300, «Jefe sin curarte» +300, escalados ×0,75 / ×1 / ×1,4 por dificultad. Solo cobra la victoria; morir o abandonar paga 0; cada nueva victoria vuelve a pagar. Datos en `resources/progress/contract_yakuza.tres`.
- **Pausa (H22):** Esc congela el mundo y abre un menú con Continuar, Opciones (sensibilidad, volumen, ventana/resolución, FOV, efecto PSX, subtítulos, remapeo), Abandonar contrato (sin pago) y Salir; Esc de nuevo reanuda. Sustituye el uso anterior de Esc para liberar el ratón.

Alcance: rama `B6-B7` creada desde `main` `1bbb68d`; un commit por hito (H19 `2eda145`, H20 `6574a7e`, H21 `a3407e2`, H22 posterior). Paquetes `validation/B06` y `validation/B07`. Estado máximo INTEGRATION_READY: sin autoaprobación, merge a `main` ni push sin permiso expreso. Balance, arte del contrato y del jefe y patrones definitivos siguen pendientes de playtest (P-001, P-003, P-004).

Recompensa del jefe (H20, según prompt y D-010): trofeos `yakuza_contract` y `yakuza_boss` en la vitrina y bandera `shuriken_unlocked` (arma futura, **no jugable**). Una sola transacción idempotente por intento (`contract-win-<id>`): no se paga dos veces la misma victoria. Guardado schema 3 con historial de contratos (migración 2→3).


## D-054 · psx_shader: aspecto único entre PS1 y PS2 · 2026-12-09 · APROBADA como encargo

Fuente: el creador considera el aspecto de D-053 «demasiado PS1» y pide algo entre PS1 y PS2. Tras probar presets, aprueba el intermedio, pide más grano y algo más de pixelado, y ordena dejar solo ese shader con el nombre `psx_shader`.

Ejecución (Claude, Godot 4.7.2):
- `resources/shaders/psx/psx.gdshader` pasa a `psx_shader.gdshader`; sus valores por defecto y los de `psx_screen.gdshader` son los del nuevo aspecto. Se elimina el preset PS1 y la tecla F9; **F10** sigue activando o desactivando el efecto.
- Material: Gouraud (`vertex_lighting`, ya presente en D-053), texturas con perspectiva correcta (`affine` 0) y filtro bilineal (nuevo modo `texture_filter` 2 con `albedo_tex_smooth`), snap de vértices 0,25 sobre rejilla ×2, color de 24 bits sin tramado.
- Pantalla: píxel ×2,5, color de 6 bits con tramado 0,3, grano 0,07, viñeta 0,2.
- Pruebas: importación, unit, integración y arranque PASS. Aprobación visual: el creador valida el aspecto en el juego.


## D-053 · Aspecto PSX en el juego, pistola a una mano y más grande · 2026-12-09 · APROBADA como encargo

Fuente: el creador indica que la pistola sigue siendo enana, que una pistola se sujeta con una mano, que los assets «se importan fatal», y pide aplicar a **su juego** (no al mapa de ejemplo del cementerio) el shader PSX de `assets/SHADER`. **Sustituye parcialmente a D-045** en lo relativo a no aplicar técnicas PSX: el creador las pide expresamente.

Ejecución (Claude, Godot 4.7.2):
- `assets/SHADER` solo conserva README, licencia (CC0, Francisco Cidade), `demo.gd` y la escena de ejemplo: **el código de los shaders no está** (los `.gdshader`/`.tres` contienen modelos). Implementación propia en `resources/shaders/psx/` a partir de la documentación del README, con los **mismos nombres de parámetros**, para poder sustituirla por los archivos originales.
- `scripts/world/psx_look.gd`: efecto de pantalla bajo el HUD (píxel ×3, color de 15 bits, tramado 4×4, grano y viñeta suaves) y material PSX (snap de vértices, texturas afines, luz por vértice) en los materiales internos de los modelos importados. Los materiales creados por scripts (`material_override`, overrides de superficie: greybox, pantallas, resaltados, fogonazo) no se tocan. **F10** lo activa o desactiva.
- Beretta ×1,5 en primera persona (el modelo del suelo y de la vitrina mantiene el tamaño real), material mate como lo importa Godot (antes metalizado 0,35, de ahí el aspecto blanquecino), **brazo izquierdo plegado** (agarre a una mano) y nuevo encuadre. Comparación del FBX importado por Godot frente al GLB propio: misma geometría, UV y texturas.
- Pruebas: importación, 170 + 182, arranque, estático y probe gráfico PASS. Aprobación visual pendiente.


## D-052 · Beretta M9 como pistola silenciada, carpetas GUNS/PROPS y revisión de packs nuevos · 2026-12-09 · APROBADA como encargo

Fuente: el creador pide poner en mayúsculas las carpetas de `assets/guns` y `assets/attrezzo` (esta con otro nombre, por ser objetos variados que no son armas), que la pistola principal silenciada sea la **Beretta M9 del PSX Pistol Pack** con la corredera hacia atrás al disparar si el pack la anima, y revisar televisores, NPC y los fusiles AS Val / VSS Vintorez / SR-3 Vikhr.

Ejecución (Claude, con Godot 4.7.2 en este PC):
- `assets/guns` → `assets/GUNS`, `assets/attrezzo` → `assets/PROPS`, subcarpetas en mayúsculas sin espacios ni corchetes (`PSX_PISTOL_PACK`, `PS1_RETRO_TV`, `AS_VAL`, `VS_VIN`, `VIHR_SR-3`, `RETROPSX_REGULAR_UZI`, `DEFAULT_PISTOL`, `SCREEN_DISPLAYS`). Archivos internos intactos; rutas de conversores/manifiestos actualizadas. `resources/art_samples/attrezzo/` (copia importada por el juego) no cambia.
- **Hallazgo:** `Baretta9M.fbx` no trae animación (sin AnimationStack ni skin); la imagen *PistolsMainSlidesBack* es una vista fija. Corredera, cargador y martillo/gatillo son piezas separadas: `tools/art/convert_beretta.py` crea clips propios sobre ellas. Corredera atrás y adelante en cada disparo; queda **bloqueada atrás con el último cartucho** (`idle_empty`) y la recarga en vacío (`reload_empty`) la libera. Brazos A-008 con agarre de pistola, sonidos mecánicos A3000 reutilizados.
- A3000 (D-051) deja de usarse en la pistola; sus archivos se conservan. Datos/balance de la pistola intactos salvo `viewmodel_offset` (encuadre).
- Pruebas: importación, 170 unitarias + 182 integración, arranque y probe gráfico PASS. Aprobación visual pendiente del creador. Sin merge a main ni inicio B6.


## D-051 · A3000, Uzi, cámaras CCTV y escritorio de portátil vintage · 2026-12-07 · APROBADA como encargo

Fuente: el creador pide actualizar `B4-B5` y anota: (1) nuevo modelo de arma silenciada **Tactical A3000**; (2) **nueva arma Uzi**, «tiene animaciones y muzzle effects. ÚSALES. Sustituye el recoil de las armas actual por las animaciones que tiene el asset»; (3) usar las **cámaras CCTV**; (4) portátil principal = asset *vintage laptop PS1 style*, pantallas alrededor con assets distintos y variados (garaje grunge) que reproduzcan en bucle los GIF `screen_display_*`.

Ejecución (Claude, sin Godot ni Blender en este PC):
- A3000 sustituye el modelo de la pistola silenciada (id `pistol_suppressed`, datos/balance intactos). Conversor propio Python GoldSrc→GLB (`tools/art/convert_a3000.py`): 42 huesos, manos del pack, 16 clips nativos, sonidos del pack en sus eventos. El disparo usa el clip nativo a su velocidad (ataque/recuperación = primer tramo, resto mientras READY); recarga/desenfundado se ajustan a `WeaponData`. Sustituye el retroceso procedural para esta arma. Fallback: pistola D-046 y cajas.
- Uzi = **séptima arma** del catálogo (`uzi`), automática, en tienda (1100), suelo de la arena y pared del arsenal (2×4 ganchos). Valores PROVISIONAL propuestos por Claude. **Hallazgo:** la FBX y el `.blend` del pack traen el rig pero **cero fotogramas clave** (acción `uzirigAction` vacía); los clips idle/disparo/recarga/desenfundado se han creado sobre los huesos del propio asset (`tools/art/convert_uzi.py`). Fogonazo con `muzzle.png` del pack. Manos A-008 (pose de pistola) siguiendo el retroceso. Esto amplía D-004 (seis modelos) por instrucción expresa del creador.
- Cámaras de seguridad con el modelo PS1 CCTV; jugabilidad (cono, alcance, hitbox, estados) sin cambios.
- Escritorio: portátil vintage central con F y panel grande (D-044 conservado); alrededor Retro Pc, CRT TV, CRT TV-VHS, TV y monitor OFFICE y terminal brick con los cinco GIF en bucle (hojas de sprites). Sin GIF, cada pantalla vuelve a su diagnóstico A-015.

Licencias: portátil y CCTV CC BY 4.0 con autor/URL en el GLB (atribución en THIRD_PARTY_NOTICES). Uzi: pack comprado («Thank you for buying this asset», Todai), texto de licencia no suministrado. A3000 y GIF: autor/URL/licencia **sin documentar**; los GIF parecen fotogramas de una obra audiovisual de terceros: uso local por instrucción del creador, **no publicar** sin aclarar derechos. Godot/pruebas NOT_RUN en este entorno (estático PASS); estado CODE_READY, validación Codex y aprobación visual del creador pendientes. Sin merge a main ni inicio B6.

Corrección tras prueba del creador (2026-12-07, «la posición de la pistola silenciada está muy mal y la Uzi superglicheada; no se pone el arma bien y al disparar siempre dispara hacia abajo»), verificada en Godot 4.7.2 de este PC:
- A3000: el pack está modelado para zurdos (arma a +Y GoldSrc, izquierda del ojo); como `cl_righthand` en GoldSrc, la raíz `A3000Viewmodel` refleja Y (escala −Y) y la envolvente de pared se calcula ya reflejada. Queda a la derecha con las manos del pack en la empuñadura.
- Uzi: su envolvente medía ~0,96 m de alto (desenfundado −55°/−0,32 m más el `draw_pose` procedural, y cargador caído −0,32 m); el guardia de pared la consideraba en contacto con el suelo, la plegaba (inclinada hacia abajo) y no podía devolverla al montaje. Desenfundado compacto (−18°/−0,12 m), cargador fuera del arma = visual como las manos, `SCALE` 0,06→0,045 (longitud real), `arms_offset` (0, −0,05, −0,12) cierra el puño A-008 en la empuñadura y `viewmodel_offset` (−0,04, 0,19, −0,03). El disparo (hitscan desde la cámara) no cambia.
- Tests: la integración de pared ignora la biblioteca `source/` (clips en bruto que no se reproducen) y lee la pose de recarga del propio clip; el ciclo del arsenal incluye la Uzi. Sonda visual: `tools/art/rig_weapons_probe.gd`.

## D-050 · Subida de rama y todos los assets actuales · 2026-12-07 · APROBADA como encargo

Fuente: el creador pide «Sube todo a la rama b4-b5. Asegurate de incluir todos los assets. No te compliques ni hagas comprobaciones innecasarias». Autoriza commit/push a la rama remota existente `B4-B5`, incluyendo todos los assets presentes y sus derivados. Sustituye la exclusión Git/envío remoto de A-016/A-017/A-018 y `resources/local_experiments/`; mantiene la trazabilidad y los permisos documentales desconocidos, sin inventar licencias verificadas. Se incluyen Tactical A3000, attrezzo y guns como fuentes suministradas, sin integración nueva en el juego. No se repiten pruebas para este envío; los resultados D-049 conservan su SHA. No autoriza merge a main, aprobación visual/cierre B5 o inicio B6.

## D-049 · Pruebas Godot de armas/manos autorizadas · 2026-12-07 · APROBADA como encargo

El creador pide continuar y precisa «ahora si que puedes hacer pruebas con Godot si quieres». Autoriza importar, ejecutar y revisar gráficamente la entrega D-047/D-048, corrigiendo fallos locales. Sustituye la restricción temporal de no ejecutar Godot/pruebas de esas decisiones; no aprueba por inferencia la apariencia o el cierre de B5. Probar recogida del revólver mirando al suelo y recuperación al levantar la vista, presencia de brazos en las seis armas, animaciones/munición y regresiones. Usar guardados aislados; no merge/publicación ni inicio B6.

Ejecución final sobre C `f7202fb15535d14e11e230677af556a5773cdb75`: 170+182, importación, arranque, estático y probes gráficos de revólver/seis armas PASS. Se ajusta solo el encuadre de la pistola/manos +8 cm en Y por el recorte observado en la captura inicial. [Evidencia y límites](../validation/B05/TEST_RESULTS.md). Aprobación visual y manuales B5 pendientes; este resultado técnico no concede APPROVED.

## D-048 · Manos en todas las armas y desaparición al equipar · 2026-12-06 · APROBADA como encargo

El creador informa que, tras recoger el revólver, desaparecen arma y manos; precisa que todas las armas deben llevar manos como en CS. Autoriza extender los brazos/guantes A-008 existentes a las seis armas en primera persona. El revólver EoTech mantiene su rig y clips; el resto usa agarres específicos con el rig A-008 y acompaña los movimientos existentes de cada arma. No se inventan animaciones de recarga procedentes de los packs donde no existen; estas armas conservan el movimiento de Model y sus eventos.

Diagnóstico por código/datos, sin lanzar Godot: incluir el alcance completo de brazos en la envolvente del revólver podía impedir restaurar la pose normal tras recogerlo mirando al suelo y dejarlo recogido fuera de vista. La envolvente ahora incluye solo la geometría animada del arma; los brazos son visuales y corresponden a la cápsula del jugador. Se añade margen de culling a mallas skinned para no depender de límites de reposo durante la animación. Se mantienen paredes, daños, cadencias, munición y slots. Resultado gráfico pendiente de feedback; no se ejecuta Godot ni pruebas, manteniendo la instrucción del creador. Sin aprobación final, merge/publicación ni inicio B6.

## D-047 · Revólver EoTech y brazos existentes · 2026-12-06 · APROBADA como encargo

El creador encarga sustituir el revólver por la variante con mira EoTech de `assets/revolver/`, con su rig y animaciones. Confirma «Sí, tengo permiso para este paquete», incluyendo uso y adaptación de modelo, rig y animaciones. Después pide los brazos de `psx-first-person-arms-free-game-assets`, un arma más grande y proporciones arma/brazos tomando sus imágenes de Counter-Strike: Source como referencia. Las imágenes no se incorporan al juego.

Precisión expresa: «Cuando esté listo no abras godot y gastes tokens haciendo pruebas. Dimelo y te doy feedback». Esta instrucción aplaza importación, pruebas y revisión gráfica de la versión final hasta su feedback; los resultados anteriores no la validan. Incorporación local con fuentes y derivados del revólver fuera de Git y fallback propio. [Registro](ASSET_REGISTRY.md), [entrega](../validation/B05/TEST_HANDOFF.md).

Implementación preparada: esqueleto original de 44 huesos y 19 clips incluidos los paquetes alternativos; brazos/guantes A-008 adaptados a ese rig; arma un 35 % mayor respecto a las manos y encuadre más cercano. Tiempos y eventos del juego conservados. No implica aprobación del resultado visual, cierre B5, merge, publicación ni inicio B6.

## D-046 · Assets locales de guarida y pistola · 2026-12-04 · APROBADA como encargo

Fuente: el creador pide usar «retro pc» como ordenador central, colocar el asset de `assets/pistola_silenciada/`, colores neón cyberpunk en los gráficos y «Solo pon los assets» para confirmarlos visualmente. Ante la consulta de procedencia responde «ah son de un amigo, tengo la licencia» y encarga continuar hasta acabar. Autoriza esta incorporación local; no es aprobación del resultado visual ni documentación verificable de una licencia de distribución.

Implementación C `6770e87638466563044a4a1040383a45096c3845`, rama B4-B5: ordenador, teclado y ratón del pack; cuatro CRT laterales existentes; cinco paletas diferenciadas; geometría/textura de pistola convertidas, sin brazos, sonidos o animaciones del pack. El material del silenciador ausente se sustituye por metal oscuro propio. Se conservan mecánicas, F y panel grande elegidos en D-044. Los dos GLB adaptados son opcionales en `resources/local_experiments/`, con fallback público; originales sin cambios. [Registro y permisos](ASSET_REGISTRY.md).

La dirección D-045 se aplica a esta prueba; no se reabre ni aprueba por inferencia su entrega documental. Codex registra 170+182, importación, arranque y gráficos PASS en [B05](../validation/B05/TEST_RESULTS.md). Aprobación visual y M-01…M-07 **PENDIENTES**. B5 INTEGRATION_READY, B6 NOT_STARTED; sin merge/publicación ni inicio de otro lote.


## D-045 · GoldSrc-to-Early-Source Cyberpunk · 2026-12-04 · APROBADA (APPROVED) como dirección

Fuente: [encargo documental del creador](evidence/art_direction_d045_20261204/creator_request.txt) y [precisión posterior](evidence/art_direction_d045_20261204/creator_clarifications.txt). El encargo proponía D-018 y la precisión D-019; ambos IDs ya estaban ocupados. Se usa D-045, siguiente libre, sin sobrescribir decisiones.

Identidad: **GoldSrc-to-Early-Source Cyberpunk**, dentro de **Early-2000s Cyberpunk / Y2K Techno-Grunge**. Fidelidad ligeramente superior a Counter-Strike: Condition Zero (2004) e inferior a Counter-Strike: Source (2004): arquitectura, proporciones, geometría y texturas de FPS PC early-2000s, cyberpunk industrial decadente y hacker. CRT, herramientas, cableado y equipamiento tienen más protagonismo que los efectos gráficos modernos. No implica copiar recursos protegidos ni adoptar sus motores.

**Sustituye (SUPERSEDED) la identidad y fidelidad de D-017**, así como esa parte de D-001. Conserva los pilares industriales/cyberpunk, producción híbrida D-015, legibilidad y efectos opcionales. Low/mid-poly por importancia, sin límite universal de triángulos; texturas orientativas por categoría y filtro por material, sin nearest global ni degradación artificial PS1. [ART_BIBLE](ART_BIBLE.md) detalla criterios.

D-018, D-019, D-020 y D-021 mantienen sus hechos y aprobaciones históricas: el perfil D-019 sigue en el laboratorio existente, sin convertirse en obligación visual global ni aprobación de D-045. No se cambian configuraciones técnicas, mecánicas, roles, estados, ramas, dependencias o aprobaciones de lotes. D-044 conserva cinco CRT, F y panel grande elegido por el creador.

Alcance autorizado ahora: documentación, inventario estático y sincronización de prompts. No ejecutar Godot ni producir/modificar arte. La dirección está aprobada por petición expresa; **la entrega de migración permanece PENDING_APPROVAL del creador**, al igual que las validaciones visuales futuras. B5 sigue INTEGRATION_READY; B6 NOT_STARTED. No merge ni publicación por esta decisión.


## D-044 · Escritorio de la guarida · 2026-12-04 · APROBADA como encargo/dirección

El creador pide comenzar la incorporación de arte por la guarida: un escritorio sci-fi cyberpunk con varias pantallas físicas, la central interactiva y las secundarias con animaciones cortas en bucle, siguiendo tres referencias del chat (cráneo mecánico, diagnóstico de brazo/cuerpo y mesa con CRT). Aclaración expresa posterior: **«Mantener el panel grande actual»** al usar el monitor central. Se autoriza esta revisión local de presentación sobre B5 en `B4-B5`, reutilizando assets registrados y gráficos propios; no inicia B6 ni aprueba B5 o el acabado visual. Modelos de armas/texturas adicionales se abordarán después de este primer escritorio, con selección concreta y licencias verificadas.

**2026-11-22 · pipeline v2.1.** Las reglas nuevas son instrucciones expresas del creador en el documento suministrado; la **entrega de migración** fue APROBADA por el creador el 2026-11-23 (D-028). H1–H04 conservan sus cierres; B1 requiere encargo expreso. Fuente: [documento recibido](../ALABARDA_MASTER_PIPELINE_MIGRATION_v2_1.md), cuyo nombre v2_1 conserva cabecera v2.0; discrepancia editorial registrada, fuente intacta.

## Decisiones conservadas APROBADAS

Las fechas/fuentes originales permanecen en el [registro anterior íntegro](history/pre_pipeline_v2_1/docs/DECISIONS.md). Las autorizaciones de ejecución antiguas no son nuevas autorizaciones. D-021 posterior prevalece sobre textos anteriores de revisión H04 pendiente.

- D-021 APROBADA · 2026-11-22 · **Referencia artística H04 aceptada para pruebas y continuidad**. El creador confirma «Si, todo me cuadra» tras solicitar su revisión de composición/materiales/paleta, luces, silueta/HomeVideo, cámaras/brazos/reset y regresión breve H1. Cierra H04 junto con las pruebas técnicas PASS. Se aceptan la sala y el kit en el contexto experimental entregado, manteniendo D-018/D-019/D-020. No implica modelos finales, presupuestos máximos de producción, escalados/equipos no descritos ni nueva autorización de redistribución. H05 requiere encargo propio.
- D-020 APROBADA · 2026-11-22 · **HomeVideo preferida y legible en el laboratorio H03**. El creador expresa que le gusta y se lee bien al confirmar el panel F; también confirma el movimiento de brazos en cámara 4 con A. HomeVideo queda como referencia tipográfica preferida para terminales en continuidad artística, con aprobación visual limitada al contexto probado. No implica sustitución global de HUD, aceptación de cualquier tamaño/escalado ni aprobación de modelos finales. No se cambia la UI durante el cierre.
- D-019 APROBADA · 2026-11-22 · **Perfil visual vigente y revisable**. Fuente: captura del laboratorio y declaración del creador «Esta es la decision final de momento. Quiza en el futuro cambia». Selección: Nearest + mipmaps, luz atmosférica, resolución interna 1280×720, retro desactivado, sombras activadas y niebla desactivada. Intensidad de retro conservada al 70%, sin efecto mientras esté apagado; comparación dividida desactivada en el estado seleccionado. Se aplica al abrir/restaurar el laboratorio y es referencia para el arte futuro. Sustituye la luz neutra de diagnóstico del reset anterior, sin eliminarla como alternativa de comparación. No es selección de assets finales, aprobación de condiciones de redistribución, validación manual de pruebas no mencionadas ni autorización de H04. Todo cambio posterior se registra como revisión expresa; «revisable» no reduce esta aprobación a propuesta.
- D-001 Godot 4, PC, vertical slice guarida/contrato/boss. **Arte vigente: D-045; la precisión D-017 siguiente es histórica y está sustituida solo en identidad/fidelidad.** Componente artístico precisado el 2026-11-20 por D-017: **Modern PSX / Retro Industrial Cyberpunk**; conserva los pilares industrial/cyberpunk y no exige emulación literal de PS1.
- D-002 Loadout libre 3 armas; Ninja móvil, Tanque resistente; híbridos posibles; los tres arquetipos patrullan.
- D-003 Sigilo completo, reacción a visión/ruido, romper contacto y recuperar sigilo, memoria de detección, cámaras/alarmas/cadáveres. Revisión APROBADA 2026-11-20: si se activa una alarma general, no se puede recuperar el sigilo durante el resto de ese intento.
- D-004 Seis armas: katana, pistola silenciada, rifle silenciado con mira, espada-sierra, revólver, escopeta doble cañón. Iniciales: katana, pistola silenciada, escopeta.
- D-005 Reserva de munición infinita con cargadores y recargas; cadencia ligada a animación. Escopeta 1 o 2 cañones. Katana desvía balas automáticamente equipada (este desvío automático queda SUPERSEDED por D-033: guardia con clic derecho que rebota hacia la mira).
- D-006 Mejora física de armas separada de firmware; firmware árbol con dependencias, créditos, compras ilimitadas, refund/respec y perks mixtas. Revisión APROBADA 2026-11-20: los efectos de una perk comienzan al instalar su USB, no al comprarla, y permanecen activos hasta respec.
- D-009 Tres ultimates diferentes, una equipada, se activa >=100, consume todo 100–150 y escala **solo duración**: Dead Eye mundo 50% y jugador normal, Aimbot ayuda intensa a cabezas visibles sin disparo automático, Overdrive cadencia y daño con armas de fuego. Revisión APROBADA 2026-11-20: Dead Eye ralentiza el mundo con cualquier arma; compatibilidad limita solo efectos específicos de arma.
- D-010 Contrato Yakuza 3 plantas: infiltración/combate/boss, boss dos fases con shurikens, trofeo y flag de arma futura, contrato repetible.
- D-011 Muerte reinicia contrato desde inicio sin perder mejoras compradas. Crédito única moneda, pago base + extras opcionales variados de sigilo/combate.
- D-012 Guarida interactiva: PC, tienda/contratos, timbre, paquete físico transportado a mesa, montaje simple 3–4 pasos, USB firmware, pared de armas y trofeos.
- D-013 Autosave compras, mejoras y fin de contratos; progresión persistente.
- D-014 Tres dificultades (fácil, normal, difícil); duración objetivo de contrato 15–25 min.
- D-015 Arte: assets gratuitos seleccionados/adaptados con estética consistente, sin asumir que IA genera modelos finales adecuados. Ampliada el 2026-11-20 por D-017: producción híbrida y progresiva, props propios en Blender, materiales/shaders y protagonistas personalizados; IA como apoyo conceptual.
- D-017 **SUPERSEDED en identidad/fidelidad por D-045 (2026-12-04); aprobación histórica y pilares compatibles conservados** · 2026-11-20 · **Modern PSX / Retro Industrial Cyberpunk**: reinterpretación artística del 3D de finales de los noventa con legibilidad y experiencia modernas, sin emulación literal del hardware PS1. Fuente: solicitud expresa PRE-H03 del creador. Justificación: identidad retro, atmósfera industrial y coherencia con claridad en combate/sigilo. [ART_BIBLE](ART_BIBLE.md) pasa a ser la fuente detallada. Consecuencias: producción híbrida, geometría/texturas intencionales, iluminación expresiva, shaders retro potencialmente perjudiciales configurables o desactivables; investigación y escena comparativa en H03. No modifica gameplay, números de balance ni autoriza iniciar H03. Parámetros técnicos y assets individuales siguen pendientes de validación.
- D-018 APROBADA · 2026-11-21 · Alcance de assets H03 por encargo y reiteración del creador: usar los recursos suministrados como pruebas experimentales, no como assets finales. PSXAmmoBoxes se destina a decoración bajo pared de armas/banco/estantes, nunca pickups; Malorian es referencia, no arma definitiva. Los permisos individuales se verifican antes de incorporar/distribuir. No modifica D-005 ni aprueba el resultado artístico. Afecta H03/H04 y selección futura.

## Sustituciones y ampliaciones · 2026-11-22

| ID | Estado vigente | Cambio y alcance |
|---|---|---|
| D-007 | PARCIALMENTE SUPERSEDED por D-023/D-024 | Conserva HP 0–100, energía 0–150 y antecedente de remates. F proporcional al tiempo y protección ligada a extracción dejan de definir la obtención de energía. Adaptación de remates P-017; no borrarlos ni trasladar su protección a E. Afecta H05/H06/H08/H10/H22/H23 |
| D-008 | APROBADA, ampliada por D-023/D-024 | E mantenida consume energía por salud efectiva; ascensor energía150 sin cambiar HP. H08/H19 |
| D-016 | SUPERSEDED operativamente por D-022 | Sustituye agente único/puertas por hito por roles asimétricos y lotes; conserva AGENTS, honestidad, tests y aprobación humana |
| D-022 | APROBADA; entrega aprobada 2026-11-23 (D-028) | Claude programa sin Godot/Blender; Codex valida/corrige local; cambios grandes vuelven a Claude; creador aprueba. B0–B8, checkpoints por hito, estados oficiales y paquete por SHA. DEVELOPMENT_WORKFLOW |
| D-023 | APROBADA como regla; cifras provisionales | Dos barras; salud automática, E exclusiva, coste parcial, pausa automática durante manual y muerte bloquea curación. H06/H08/H13/H14/H22 |
| D-024 | APROBADA como regla; pasiva energética SUPERSEDED por D-027 | (Pasiva hasta100 incluso combate: SUPERSEDED por D-027), bajas hasta150 sin HP, retirada F, ascensor150/HPintacto, energía compartida con ultimate. H08/H09/H10/H19/H22 |
| D-025 | APROBADA como regla; tiempos provisionales | WASD, dash WW/AA/SS/DD misma tecla, cooldown y ventana configurables, no auto-repeat/parejas mixtas; disponible para todos. H05/H14/H22 |
| D-026 | APROBADA; conflicto de etiquetas resuelto por D-027 | 1/2/3 equipa, repetir guarda, otro slot cambia directo. Slots libres sin categoría; tres armas cualesquiera sigue vigente. H07/H18/H22 |
| D-027 | APROBADA · 2026-11-23 · creador | (1) Interacción con **F**; E solo curación, también junto a objetos (resuelve P-015). (2) Ascensor: energía 150 sin cambiar HP, confirmado como excepción a «solo bajas llenan la energía». (3) **Sin regeneración pasiva de energía**: sustituye la pasiva 8/s hasta 100 de D-024. La única regeneración pasiva del juego es la de salud (5 s sin daño, 5 HP/s). La energía 0–150 solo sube por bajas confirmadas del jugador (+15, PROVISIONAL_VALUE / PENDING_PLAYTEST) y por ascensor; con energía 0, mantener E no cura. (4) 1/2/3 son slots libres sin categoría: cualquier combinación de tres armas, incluidas tres cuerpo a cuerpo; se retiran las etiquetas melee/primaria/secundaria (resuelve P-016). H05/H07/H08/H18/H19/H22 |
| D-028 | APROBADA · 2026-11-23 · creador | (1) **Migración documental pipeline v2.1 aprobada**, incluida D-027. La aprobación no inicia ningún lote: cada lote requiere encargo expreso. (2) **Una rama por lote**: `B1` se crea desde `main`; Claude programa y entrega en `B1`; Codex valida en `B1` en el PC con Godot; tras VALIDATED y APPROVED el creador fusiona `B1` en `main`, vuelve a verificar sobre `main` y la rama `B2` sale de ese `main`; igual hasta B8. (3) PC Claude ejecuta `tools/pipeline/check_godot_static.py` (sintaxis GDScript y referencias de escenas/recursos sin Godot) antes de cada checkpoint; su PASS no equivale a VALIDATED |
| D-029 | APROBADA como dirección futura · 2026-11-27 · creador | Al morir, pasar de primera a tercera persona, alejar y elevar un poco la cámara y mostrar el cuerpo del protagonista tumbado en el suelo. Registrar para desarrollo futuro; no implementar en B1 ni iniciar otro lote. Distancia, duración, respuesta a obstáculos y técnica del cuerpo/animación pendientes de concretar. Considerar en planificación H19 y presentación H23, sin asignación de implementación cerrada. [Fuente manual](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/1e30b5c1aa1ed8f949059ead5517e6c095c3d436/validation/B01/evidence/manual_review_20261127/CREATOR_RESULTS.md). |
| D-030 | APROBADA · 2026-11-27 · creador | Corrección de BUG-B1-02: conservar posicionamiento y aspecto del arma B1; al tocar una pared no puede atravesarla. No resolver mediante reducir/acercar/desplazar el modelo, ocultarlo o dibujarlo encima de la pared. La colisión debe contemplar la relación arma/movimiento/cámara. Tras el informe inicial, el creador encargó expresamente a Codex «El arma sigue traspasando la pared, solucionalo», con captura (2026-11-27). Excepción de alcance para este bug B1; fix técnico `1401e05` ejecutado y probado por Codex, aceptación visual confirmada posteriormente en D-031. [Bug y criterios](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/1e30b5c1aa1ed8f949059ead5517e6c095c3d436/validation/B01/bugs/BUG-B1-02.md). |
| D-031 | APROBADA · creador 2026-11-27; reiterada 2026-11-28 | B1 aprobado («Perfecto, funciona», «B1 queda aprobado»), incluido el fix de paredes. Integrar H05/H06 como código normal en F5, limpiar elementos innecesarios, preparar el prompt B2, publicar el proyecto completo, fusionar a **main** (nombre confirmado) y eliminar B1 local/remota. Conservar regresiones útiles y evidencia; no iniciar B2 durante esta integración. [Aprobación](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/1e30b5c1aa1ed8f949059ead5517e6c095c3d436/validation/B01/APPROVAL.md), [integración](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/1e30b5c1aa1ed8f949059ead5517e6c095c3d436/validation/B01/INTEGRATION.md). |
| D-032 | APROBADA · 2026-11-28 · creador | Tras comprobar que seguían visibles los archivos del lote cerrado, el creador pide retirar la carpeta de validación B1, el manual de raíz y los ficheros/pruebas que ya no sirven, y publicar la limpieza en GitHub. Se retira el paquete completo del árbol de trabajo, sin moverlo a otra carpeta ni añadir otro ZIP. Aprobaciones, fallos, logs y JUnit se conservan en el [commit anterior](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/commit/1e30b5c1aa1ed8f949059ead5517e6c095c3d436); las regresiones útiles del juego permanecen en tests/gameplay. No cambia gameplay ni inicia B2. |
| D-033 | APROBADA · 2026-11-30 · creador | Respuestas del creador al iniciar B2: **Q activa la ultimate**; **R recarga** y además recarga automática al vaciar; **clic derecho = acción secundaria por arma** (rifle: mantener = mira; escopeta: clic izq. 1 cañón, clic dcho. 2 cañones, 1 si solo queda un cartucho); **sin duplicados** del mismo modelo en los slots (resuelve esa parte de P-011); en la arena F5, hasta el arsenal H18, **consolas con F** para cambiar el arma del slot activo y la ultimate equipada. **Katana: desvía balas cuando se mantiene el clic derecho y las rebota hacia donde apunta la mira**; sustituye el «desvío automático con katana equipada» de D-005. Cono frontal 120° y proyectiles «desviables» (balas de la torreta) son propuesta de Claude, PROVISIONAL. Pausa sigue sin tecla. H07/H08/H09/H18/H22 |
| D-034 | APROBADA como requisito · creador 2026-11-30; registrada 2026-12-01 | Revisión B2: seis armas en el suelo, F recoge/equipa en el slot seleccionado; guardar el arma no cambia ese slot (1 y luego 1 conserva slot 1). Sustituye el armero cíclico de arena de D-033, manteniendo sin duplicados y colisión D-030. **Aimbot** es autoapuntado y **Dead Eye** ralentización. Apartar el ratón libera el objetivo sin terminar la ultimate ni volver a gastar energía; acercar la mira a otro rombo permite fijarlo. Añadir blancos móviles de prueba, sin IA H10. [Fuente y alcance manual](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/2cf0829770f808fcd84fe6e80f8556327c40e262/validation/B02/evidence/manual_review_20261130/CREATOR_RESULTS.md). Parámetros concretos provisionales; no aprobación global B2. |
| D-035 | APROBADA como recordatorio · creador 2026-11-30; registrada 2026-12-01 | **Crear un crosshair** y **hacer más grande el rombo de Aimbot**. Anotados para diseño visual/UX posterior por petición expresa «Solo como reminder ANOTALO»; no se implementan ni se da por aprobado su aspecto en esta corrección. Tamaño, estilo, animaciones, VFX y sonido finales de ultimates pendientes de concretar/revisar con el creador. La base funcional H09 no cierra por sí sola el arte final H23. [Fuente](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/2cf0829770f808fcd84fe6e80f8556327c40e262/validation/B02/evidence/manual_review_20261130/CREATOR_RESULTS.md). |
| D-036 | APROBADA como cambio de prueba revisable · 2026-12-02 · creador | Las armas siguen sin atravesar paredes, pero pueden atravesar enemigos para permitir combate cercano más dinámico. Encargo directo a Codex; el creador podrá pedir revertirlo tras probarlo. Se conserva posición/aspecto del arma (D-030), colisión de la cápsula del jugador y daño/hitboxes; no equivale a aprobación de B2. Retest específico M-06. |
| D-037 | APROBADA como adaptación temporal · 2026-12-02 · creador | M-01…M-05 OK; M-06 KO porque el arma frena el giro 360 con la espalda junto a una pared. El creador acepta expresamente «Sí, adaptación temporal al contacto»: recoger/inclinar el arma solo durante el contacto y recuperar exactamente su pose habitual al apartarse. Sustituye la obligación de encuadre fijo durante contacto de D-030; conserva paredes sólidas, modelos/materiales/escala, encuadre normal y D-036. No bloquear la cámara ni mover el jugador para completar el giro. Nuevo retest M-06, sin aprobación global B2. [Fuente](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/2cf0829770f808fcd84fe6e80f8556327c40e262/validation/B02/evidence/manual_review_20261202/CREATOR_RESULTS.md). |
| D-038 | APROBADA como dirección visual futura · 2026-12-02 · creador | Al activar Aimbot, mostrar el esqueleto de los enemigos y una HUD de estética informática/hacker, según las tres referencias aportadas en el chat. Aclaración expresa: «Solo enemigos visibles; las paredes ocultan el esqueleto». No visión a través de paredes ni cambio del autoapuntado a cabezas visibles, disparo manual o liberación/readquisición D-034. Diseño base definido ahora, producción posterior; colores, densidad, transiciones, sonidos y acabado pendientes. D-035 sigue pendiente de producción. [Especificación y lectura de referencias](ART_BIBLE.md#aimbot-esqueleto-y-hud-de-escaneo--d-038). No implementado, no aprobación B2 ni inicio H23. |
| D-039 | APROBADA · 2026-12-02 · creador | «Aprueba B2, merge a master, elimina rama b2 y sube todo a github». Cierra B2/H07-H09 y acepta las correcciones D-034/D-036/D-037 de la entrega 86e478a, runtime C 31d788a. Autoriza integración, publicación completa del proyecto y eliminación de B2 local/remota. La estable sigue llamándose main por preferencia expresa anterior; no crear master. Aceptación global sin inventar un nuevo checklist manual ni cambiar resultados históricos. D-029/D-035/D-038 y acabado final siguen futuros; B3 no iniciado. [Fuente y alcance](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/2cf0829770f808fcd84fe6e80f8556327c40e262/validation/B02/APPROVAL.md). |
| D-040 | APROBADA · 2026-12-02 · creador | «Elimina ficheros de tests y cosas aprobadas (b1, hx, etc). Integra todo el codigo. No quiero que este por partes el proyecto. Manten la carpeta de bo3, porque aun no está aceptado. Pero bo2 si, por lo que se puede eliminar». Alcance confirmado por el creador: se retiran del árbol las pruebas, fixtures y herramientas H1/H02/H03/H04 (incluida la regresión H1/H03/H04 y su control negativo) y `validation/B02`; las suites del juego pasan a `tests/unit`, `tests/integration` y `tests/support` y el runner a `tools/run_tests.py`; las herramientas de arte a `tools/art` y la instalación de GdUnit a `tools/gdunit`. Se mantienen el laboratorio de arte, `assets/`, la documentación y `validation/B03`. Todo lo retirado sigue en Git (`main` `2cf0829`). Hecho en la rama B3; no aprueba B3. |
| D-041 | APROBADA · 2026-12-02 · creador | M-01 enemigos, M-02 sigilo, M-03 seguridad, M-04 rutas y M-05 reintento: OK; «¿Apruebas B3?: sí». Ordena preparar el prompt B4, fusionar B3 en main y eliminar la rama (local/remota). Entrega P `1fb74c1`, C `3d7885a` por contexto; no aportó SHA manual. Codex confirma C limpio: 92+136, importación, arranque y pipeline PASS. Se acepta el funcionamiento entregado; cifras provisionales y arte final conservan sus pendientes. B4 no iniciado; paquete B03 conservado. [Fuente y alcance](https://github.com/alejandrodapenasanz/ALABARDA_CYBERPUNK_H1/blob/ba72feac72b5b43945a54c9e1482f0ebcdbed6a9/validation/B03/APPROVAL.md). |
| D-042 | APROBADA · 2026-12-03 · creador | Respuestas al iniciar B4 (las cuatro opciones recomendadas): (1) **P-002 firmware:** 12 perks en tres ramas REFLEX/ASSAULT/SYSTEM con dependencias y costes de [BALANCE_PROVISIONAL](BALANCE_PROVISIONAL.md); comprar no activa, instalar el USB activa hasta un respec completo con reembolso exacto; ninguno toca salud, energía, dash ni límites. (2) **Economía:** 2000 créditos iniciales; rifle silenciado 1500, espada-sierra 1200 y revólver 1000; dos mejoras físicas por arma (12) que requieren poseer el arma; comprar deja el producto pendiente de entrega (H17). (3) **P-005 guardado:** partida nueva con 2000 créditos, katana + pistola silenciada + escopeta doble, sin firmware ni mejoras, NORMAL, Dead Eye; autoguardado atómico tras cada compra/instalación/respec/cambio de dificultad (temporal → copia .bak → principal); al cargar, principal → temporal o .bak válidos → partida nueva; los archivos dañados se conservan como `*.corrupt-N` y el HUD lo indica; versión antigua se migra, versión futura no se toca y se juega en memoria; morir/reintentar conserva compras, firmware y créditos. (4) **D-034 se mantiene:** las seis armas del suelo de la arena siguen libres hasta el arsenal H18. Todas las cifras PROVISIONAL_VALUE / PENDING_PLAYTEST. Interpretación de Claude (revisable): «poseer el arma» = comprada, en propiedad o pendiente de entrega; la terminal de compras y la estación USB de la arena son interacción provisional, no la guarida H16 ni el USB físico H17 |
| D-043 | APROBADA · 2026-12-03 · creador | «B4 funciona todo. Ciérralo como aprobado. En /validation elimina todo lo no imprescindible (como b3 y b4 quedan aprobados, creo que se puede eliminar de la carpeta) y asegúrate de que el código desarrollado para b4 queda correctamente integrado en el proyecto y no queda por partes. En next_prompt deja únicamente el prompt de b5». Cierra **B4/H13–H15 como APPROVED**: M-01…M-06 declarados OK de forma global (sin desglose ni SHA manual; asociado por contexto a C `6e43603`) y aceptados los valores y las interpretaciones de D-042 en su estado provisional. **No hubo intento 02 de Codex:** la validación automática registrada es el intento 01 de Claude sobre C limpio (147+153, importación, F5, pipeline y manifest PASS); el creador aprueba sin esperarlo. Retira del árbol `validation/B03` y `validation/B04`; siguen en Git (B03 en main `ba72fea`, B04 en `c864395`). Se conservan `validation/_schemas` y `_templates`, que usan las herramientas. Sustituye la conservación de B03 de D-040. B4 queda integrado en las rutas compartidas del juego y fusionado en main local (fast-forward); publicar requiere confirmación aparte. `next_prompt.md` contiene solo el prompt B5. Limitación aceptada: la terminal y la estación USB provisionales de la arena están al alcance de la torreta de pruebas, hasta que la guarida H16 las sustituya |

Salud 0–100 y energía 0–150 independientes. Salud automática tras **5 s sin daño** a **5 HP/s**, sin energía; daño reinicia espera, muerto no regenera. E mantenida: **25 HP/s por 25 energía/s**, solo coste de HP recuperado, sin gasto a salud llena, termina al soltar/agotar energía/morir; daño no cancela si sobrevive. Manual activa pausa automática (provisional). **Sin energía pasiva** (D-027): la energía solo sube por bajas confirmadas del jugador, **+15 hasta 150**, y por ascensor; sin curación directa de HP. **Tasas, tiempos y pausa: PROVISIONAL_VALUE / PENDING_PLAYTEST.** F extracción SUPERSEDED. Ascensor: energía 150, HP intacto. Ultimate >=100 energía, consume toda; duración según energía anterior al consumo. [Contrato detallado](HEALTH_ENERGY_CONTRACT.md).

Ultimates conservan D-009: Dead Eye global 50%/jugador normal, Aimbot cabezas visibles/asistencia sin auto-fire, Overdrive firearms. Duración 6 s a100/10 s a150 e interpolación son **PROVISIONAL_VALUE / PENDING_PLAYTEST**; solo escala duración. Firmware sigue D-006 (USB/hasta respec), sin perks nuevos inventados.

## Pendientes y resoluciones

| ID | Estado | Contenido y puerta |
|---|---|---|
| P-001 | PENDIENTE / PENDING_PLAYTEST | Daño/HP enemigos, curación, regeneración, ultimates, dash, dificultad; las tasas anteriores no son balance final |
| P-002 | RESUELTA para B4 por D-042 · valores PENDING_PLAYTEST | Lista, costes, efectos y dependencias de perks, precios de armas y mejoras físicas aprobados como datos provisionales editables. Economía de contratos H21 fijada como datos provisionales por D-055; sigue pendiente el balance final |
| P-003 | PENDIENTE | Objetivos, densidad, rutas detalladas, patrones boss y parámetros IA. B3 aprobado por D-041 como implementación probada, sin fijar balance ni diseño final del contrato: parámetros por arquetipo, ruido y seguridad en [BALANCE_PROVISIONAL](BALANCE_PROVISIONAL.md), alcance de alertas en [GAME_DESIGN](GAME_DESIGN.md), sector greybox de prueba (no el contrato Yakuza H19) |
| P-004 | PENDIENTE parcialmente | Arte final, licencias individuales, presupuestos, animaciones; D-045 dirección aprobada; D-017 identidad sustituida y D-019–D-021 referencia experimental histórica aprobada; revisión visual D-045 pendiente; pipeline Blender H04 validada |
| P-005 | RESUELTA parcialmente · D-055 | E exclusiva y F (D-027); R, Q y clic derecho (D-033). **Pausa resuelta por D-055** (Esc congela el mundo y abre menú con opciones y remapeo; implementada en B7/H22). Guardado y recuperación por D-042. Falta decidir la recuperación de compras entregadas pero no montadas (H17, ver P-018) |
| P-006 | PENDIENTE parcialmente | Katana resuelta por D-033 (guardia con clic derecho, rebote hacia la mira). Pendiente: cono 120° y qué proyectiles son desviables, bonus Overdrive (x1,5 cadencia/daño propuesto), parámetros Aimbot (cono 30°, 60 m, 10 rad/s propuestos) y compatibilidades específicas por arma |
| P-007 | PENDIENTE | Exclusiones restantes y DoD final del MVP; shurikens jugables ya excluidos por D-010 |
| P-008 | RESUELTA APROBADA | Firmware solo después de instalar USB, D-006 |
| P-009 | RESUELTA APROBADA | Alarma general bloquea sigilo resto del intento, D-003 |
| P-010 | RESUELTA APROBADA | Dead Eye global con cualquier arma; compatibilidad solo bonus, D-009 |
| P-011 | RESUELTA APROBADA · D-055 | Sin duplicados del mismo modelo (D-033). Un slot vacío no bloquea al jugador. Salida al contrato con **al menos 1 arma**; con 0 se rechaza (D-055) |
| P-012 | RESUELTA | Matriz de tres dificultades a partir de H13; H05/H10 usan perfiles existentes |
| P-013 | RESUELTA APROBADA · D-055 | Ascensor NO cambia HP (D-024); recarga energía a 150; **solo sube**, sin retorno a plantas anteriores (D-055) |
| P-014 | SUPERSEDED para extracción | Liberar F/mínimo/energía temporal ya no son requisito H08. Tiempos/disparador de remates pasan a P-017 |
| P-015 | RESUELTA APROBADA · 2026-11-23 | Interacción con F, distinta de E (D-027). Antes: pendiente, sin asignar R/F por intuición |
| P-016 | RESUELTA APROBADA · 2026-11-23 | 1/2/3 son slots libres sin categoría; etiquetas melee/primaria/secundaria retiradas (D-027) |
| P-017 | PENDIENTE / PENDING_APPROVAL | Adaptar remates de D-007 sin extracción: disparador, tiempos, protección y estados; no borrarlos ni implementarlos automáticamente |
| P-018 | PROPUESTA B5 / PENDING_APPROVAL | Recuperación de entregas: un paquete en la puerta o en la mesa persiste entre sesiones y reinicios; el montaje conserva los pasos completados y pierde solo el paso en curso; al abrir, la cola se reconcilia (huérfanos fuera, compras sin paquete encoladas, un solo paquete en la mesa) sin cobrar ni devolver créditos. Implementado así en B5 |
| P-019 | PROPUESTA B5 / PENDING_APPROVAL | Paquetes con F: F recoge, F deja en la mesa si la mira, si no F suelta delante; mientras se lleva no se ataca, recarga, cambia de arma ni usa la ultimate; E sigue curando (D-027). Implementado así en B5 |
| P-020 | PROPUESTA B5 / PENDING_APPROVAL | Con el ordenador o el arsenal abiertos el mundo no se pausa: el jugador no recibe entrada y la guarida está fuera de la línea de tiro de la torreta. Implementado así; pausar el mundo sería un cambio aparte |
| P-021 | PROPUESTA B5 / PENDING_APPROVAL | Tiempos de entrega y montaje (llegada 4 s, paso 1,2 s, USB 2,5 s, cancelación a 3 m, 3 paquetes en la puerta) y que instalar mejora o firmware reinicie el intento a los 1,5 s. Valores provisionales en BALANCE_PROVISIONAL |

## Trazabilidad histórica

Los IDs D001–D004 sin guion pertenecen al registro de 2026-11-19 y no equivalen por número a D-001…: [original](history/pre_h02/docs/DECISIONES.md). D-003, D-006 y D-009 se revisaron expresamente en H02; D-017 precisó arte; D-018 limitó muestras a prueba; D-019 perfil; D-020 HomeVideo; D-021 cerró H04. [Manifiesto v2.1](history/pre_pipeline_v2_1/manifest.json) conserva toda la redacción previa, incluidas fórmulas/pendientes sustituidos. No reescribir su historial de pruebas.

# ALABARDA STUDIOS — Instrucciones permanentes para Claude y Codex

**2026-12-29 · D-108**. Botón rojo en la sala gris (fila de consolas de la arena) que inicia el contrato con F, igual que el tablero del PC: continúa el nivel guardado y exige un arma. 217 unitarias, suite del contrato y estático PASS; integración completa sin confirmar (detenida a petición del creador). [Decisión](docs/DECISIONS.md).

**2026-12-29 · D-107**. Los cinco niveles del contrato, de unos 30 minutos cada uno, diseñados ([CONTRACT_LEVEL_DESIGN](docs/CONTRACT_LEVEL_DESIGN.md)) y construidos en greybox jugable: terma, casino, Red Lotus, hospital y torre, con 16 plantas. Morir reinicia el nivel actual y el nivel superado se guarda (continuar desde el tablero). Hay puertas con llave o hackeo, zonas públicas, set pieces, tenientes y netrunners que bloquean la ultimate. Valores provisionales, sin medir. Godot 4.7.2: 217 unitarias + 313 integración, importación, arranque y estático PASS. Aprobación visual y de jugabilidad pendiente. [Decisión](docs/DECISIONS.md).

**2026-12-26 · D-106**. Ninjas mezclados en el contrato (5), drug packs en salas, USB en firmware y guarida, MP5SD silenciado, TEC-9, Desert Eagle con láser (N64 y PS1 para elegir), MAC-10, modelo SPAS-12 en la escopeta y jeringuilla de curación con E (dos manos: no dispara). Valores provisionales. 213 + 305 PASS. Aprobación visual pendiente. [Decisión](docs/DECISIONS.md).

**2026-12-22 · D-105**. Ragdoll del ninja, tres arquetipos y jefe: caída desde la pose actual, límites articulares, reacción al impacto y katana que se suelta. Pausa/Dead Eye, cadáveres, recompensa y victoria conservados. C `6be0920`; estático, importación, 147 regresiones, arranque y dos sondas gráficas PASS. Aprobación visual pendiente. Sin merge ni push; estados de lote intactos y B8 no iniciado. [Entrega](validation/B07/ragdoll_20261222/TEST_HANDOFF.md).


**2026-12-21 · D-104**. Ninja de pruebas con rig Blender, agarre de katana, guardia, defensa que rebota balas y tres ataques. F reinicia al oponente en la consola NINJA, al fondo izquierdo de la arena. C `1706d5c`; estático, importación, 92 regresiones, arranque y sonda gráfica PASS. Aprobación visual pendiente. Sin merge ni push; B8 no iniciado. [Entrega](validation/B07/ninja_20261221/TEST_HANDOFF.md).

**2026-12-18 · D-102/D-103**. Revólver a una mano, pulgar derecho articulado por fuera del agarre y dos discos traseros retirados. Izquierda solo en recarga. C `dfb235f` en `B6-B7`. Estático, importación, 45 regresiones, arranque y dos sondas gráficas PASS. Aprobación visual pendiente. Sin merge ni push. [Entrega](validation/B05/revolver_20261218/TEST_HANDOFF.md). Se conservan los estados de lote; B8 no iniciado.

**2026-12-26 · D-101**. Trama YUBITSUME definitiva: terma (Kage), casino (Saitō), club de striptease Red Lotus (Madame Ren, chantaje), hospital con ala cyborg (wakagashira Ishida) y torre (Kuroda). Sustituye el mercado de pescado y la clínica de D-100. Epílogo con giro: el contratista es el antiguo oyabun. Detalle en CONTRACT_YAKUZA_DESIGN §12.

**2026-12-24 · D-100**. Historia YUBITSUME: el juego sale en Steam con el contrato Kuroda en 5 niveles (terma con 5 ninjas, casino, mercado de pescado, clínica de implantes, torre) y cada contrato futuro es un DLC independiente de 5 niveles. El sigilo se mantiene. Nueva intro y retrato de códec del contratista con «?» abajo a la izquierda. Detalle en CONTRACT_YAKUZA_DESIGN §11.

**2026-12-24 · D-099**. La X roja de Dead Eye pasa a ser una retícula de bloqueo cyberpunk: hexágono cian partido que gira, fantasma glitch magenta, rombo blanco central y orden de disparo «01», «02»… en HomeVideo. Al disparar se abre con una franja glitch.

**2026-12-23 · D-098**. Limpieza pedida por el creador: se retiran del árbol las evidencias y capturas (`validation/`, `docs/evidence/`, `reports/`), las sondas de captura (`tools/art/`), prompts e históricos (`prompts/`, `next_prompt.md`, `docs/history/`, migración v2.1, índice de prompts, auditoría, GDD H1), `art_sources/` y las herramientas de manifiestos que solo revisaban ese material. **Se mantienen los tests** (`tests/`, gdUnit4, `tools/run_tests.py`) y la comprobación estática. Todo lo retirado sigue en Git: commit `3e9880e`. Los enlaces a esas rutas en entradas anteriores apuntan a ese historial.

**2026-12-23 · D-097**. Los textos de Aimbot y Dead Eye se dibujan a resolución completa sobre la capa CRT (HomeVideo 20 px) y con frases claras en un bloque bajo la mira. [Decisión](docs/DECISIONS.md). Pruebas PASS (Godot 4.7.2, 209 unitarias + 275 de integración). Pendiente la revisión manual del creador. Aprobación visual pendiente.

**2026-12-23 · D-096**. Las cinco opciones del escritorio son webs de los 2000: nuevas FIRMWARE («KAGEWARE.net», compra y desinstalar todo con confirmación), UPGRADES («STREET STEEL», piezas solo de armas propias) y DELIVERIES («SILENT RUNNER», seguimiento de la cola real). Todas llevan publicidad de época original y animada (`RetroAds`) con pop-up al clicar. [Decisión](docs/DECISIONS.md). Pruebas PASS (Godot 4.7.2). Pendiente la revisión manual del creador. Aprobación visual pendiente.

**2026-12-23 · D-095**. HomeVideo es la fuente del proyecto: HUD, ultimates y rótulos. Las webs del PC usan fuentes de sistema de la época (Verdana, Tahoma, Times New Roman, Courier New, Impact; `WebFonts`). Columna derecha del HUD anclada al borde. [Decisión](docs/DECISIONS.md). Pruebas PASS (Godot 4.7.2). Pendiente la revisión manual del creador. Aprobación visual pendiente.

**2026-12-18 · D-094**. La ventana CONTRACTS del escritorio es un mercado dark web de los 2000, «The Black Ledger» (.onion): tabla de anuncios (uno por dificultad, con cifras reales), ficha de cada anuncio con condiciones y objetivos, vendedor, comentarios, equipo e historial. Order pide confirmación en un diálogo tipo Windows. Rediseñada tras la primera versión tipo terminal. [Decisión](docs/DECISIONS.md). Pruebas NOT_RUN (sin Godot en este PC); estático PASS. Aprobación visual pendiente.

**2026-12-18 · D-093**. La ventana WEAPONS del escritorio es una tienda web de los 2000, «KAGE ARMS»: categorías, tarjetas con la foto renderizada del modelo de cada arma y una ficha al hacer clic (descripción, características, precio y BUY NOW!). Mismas compras que el terminal. [Decisión](docs/DECISIONS.md). Pruebas NOT_RUN (sin Godot en este PC); estático PASS. Aprobación visual pendiente.

**2026-12-18 · D-092**. Tras el acceso al PC aparece un escritorio vintage con la imagen del creador de fondo (A-030, licencia declarada por él; foto y cuadro UNVERIFIED, no publicar) y un icono por opción (Firmware, Weapons, Upgrades, Deliveries, Contracts). El doble clic abre cada opción como web en una ventana «KageNet Navigator»; ESC o la X vuelven al escritorio y SHUT DOWN sale. [Decisión](docs/DECISIONS.md). Pruebas NOT_RUN (sin Godot en este PC); estático PASS. Aprobación visual pendiente.

**2026-12-18 · D-091**. Dead Eye con arma de fuego pasa a ser de marcar y disparar: mundo al 10 %, jugador quieto, clic izquierdo marca (ilimitadas, X como hit marker) y, al acabar el tiempo o con Q, ráfaga de un disparo por marca sin gastar balas. Con cuerpo a cuerpo sigue la ralentización de D-009. Contorno blanco en los enemigos vivos. [Decisión](docs/DECISIONS.md). Pruebas NOT_RUN (sin Godot en este PC); estático PASS. Aprobación visual pendiente.

**2026-12-17 · D-090**. Terma Yakuza piso 1 (sento: recepcionista, vestuarios, baños con vapor que reduce la visión de los guardias). El contrato pasa a 4 plantas: terma → oficinas → servidores → jefe, con constantes de planta en `ContractRun`. [Decisión](docs/DECISIONS.md). Pruebas PASS, aprobación visual pendiente.

**2026-12-17 · D-089**. Barra de salud del jefe (arriba, centro) y Hudson como pistola silenciada inicial. Las «vvv» rojas son el indicador de daño por la espalda (D-076). [Decisión](docs/DECISIONS.md).

**2026-12-17 · D-088**. Mobiliario del pack OFFICE (A-006, CC0) en la intro del contrato y en la torre Yakuza (oficinas y sala del jefe) con `OfficeProps`; la terma lo usará al construirse. [Decisión](docs/DECISIONS.md). Pruebas PASS, aprobación visual pendiente.

**2026-12-17 · D-087**. Contrato Yakuza v2 (sustituye el recorrido de H19): intro en despacho con cámara fija → terma (2 pisos, hackeo) → oficina con jefe. Entrega por partes; [diseño](docs/CONTRACT_YAKUZA_DESIGN.md) APROBADO con respuestas del creador. Parte 2 (intro en despacho con cámara fija) hecha, pruebas PASS, aprobación visual pendiente. El juego conserva el contrato actual hasta la parte 5.

**2026-12-17 · D-086**. Mancha de cera derretida bajo la vela pequeña: malla propia baja e irregular con la textura de la cera de la vela. En `B6-B7`. [Decisión](docs/DECISIONS.md). Aprobación visual pendiente.

**2026-12-17 · D-085**. Segunda vela, más pequeña (0,13 m), junto a la de D-084 y con la llama desfasada; la misma luz alumbra las dos. En `B6-B7`. [Decisión](docs/DECISIONS.md). Aprobación visual pendiente.

**2026-12-17 · D-084**. Vela (A-029, licencia declarada por el creador) en la esquina delantera derecha de la mesa de la guarida: llama animada en bucle y luz cálida con parpadeo. En `B6-B7`. [Decisión](docs/DECISIONS.md). Aprobación visual pendiente.

**2026-12-16 · D-083**. HUD de la Aimbot: anillo con el cono real de asistencia, temporizador segmentado alrededor de la mira y marcas de objetivo con LOCK ámbar, a baja resolución con el CRT del HUD. Esqueleto D-038 pendiente. En `B6-B7`. [Decisión](docs/DECISIONS.md). Aprobación visual pendiente. Sin commit, merge ni push.

**2026-12-16 · D-082**. Puntero láser en la Hudson H9 (primera persona): módulo bajo el cañón, haz rojo que se desvanece y punto donde cae el disparo. Solo visual. En `B6-B7`. [Decisión](docs/DECISIONS.md). Aprobación visual pendiente. Sin commit, merge ni push.

**2026-12-14 · D-081**. Cajas del glitch de varios tamaños pequeños con colores de carta de ajuste (fuera del texto del HUD); ventana de error de cada golpe ajustada a su marco ASCII y texto en rejilla fija. En `B6-B7`. [Decisión](docs/DECISIONS.md). Aprobación visual pendiente. Sin merge ni push.

**2026-12-14 · D-080**. Glitch de pantalla: un único glitch de 0,2 s por golpe con más del 50 % de vida; por debajo, glitch permanente que dificulta la visión cuanto menos vida. En `B6-B7`. [Decisión](docs/DECISIONS.md). Aprobación visual pendiente. Sin merge ni push.

**2026-12-14 · D-079**. Glitch de pantalla completa sobre la vista 3D desde el 50 % de salud, más fuerte y frecuente cuanto menos vida; pico breve en cada golpe. Desactivable en OPTIONS → SCREEN GLITCH. En `B6-B7`. [Decisión](docs/DECISIONS.md). Aprobación visual pendiente. Sin merge ni push.

**2026-12-14 · D-078**. El juego es íntegramente en inglés (una sola versión): todo texto visible y todo texto nuevo, en inglés. Ids y claves de guardado intactos. Documentación del proyecto en español. En `B6-B7`. [Decisión](docs/DECISIONS.md). Sin merge ni push.

**2026-12-14 · D-077**. Ventanas de aviso por tramos de salud (1 al 50 % … 5 al 10 %) y efecto de daño dibujado pixelado con shader CRT. En `B6-B7`. [Decisión](docs/DECISIONS.md). Aprobación visual pendiente. Sin merge ni push.

**2026-12-14 · D-076**. Daño de ciborg en el HUD: ventanas de error ASCII por impacto, interferencia, chevrón de dirección y panel WARNING (≤40 %) / DANGER (≤20 %). En `B6-B7`. [Decisión](docs/DECISIONS.md). Aprobación visual pendiente. Sin merge ni push.

**2026-12-14 · D-075**. Mientras se usa el PC (de F hasta que vuelve la cámara) el mundo se congela como en la pausa; solo siguen la secuencia y el terminal. En `B6-B7`. [Decisión](docs/DECISIONS.md). Aprobación visual pendiente. Sin merge ni push.

**2026-12-14 · D-074**. Pantalla del portátil medida sobre la malla (1,987 × 1,250): el login, la carga y el menú llenan toda la pantalla sin franjas. En `B6-B7`. [Decisión](docs/DECISIONS.md). Aprobación visual pendiente. Sin merge ni push.

**2026-12-14 · D-073**. Menú del portátil encajado dentro de su pantalla (filas largas recortadas y detalle de la seleccionada) y cámara del primer plano sin oscilación. En `B6-B7`. [Decisión](docs/DECISIONS.md). Aprobación visual pendiente. Sin merge ni push.

**2026-12-14 · D-072**. Portátil de la guarida: solo de frente; F lleva la cámara a un primer plano flotante con login hacker (KAGEMORI, ASCII, blanco sobre negro), barra de carga y panel D-044. No se salta. En `B6-B7`. [Decisión](docs/DECISIONS.md). Aprobación visual pendiente. Sin merge ni push.

**2026-12-14 · D-071**. Píxel gordo solo para el arma y las manos (<0,7 m); a 2 m ≈2 px y a 6 m, 1 px. Torre de televisores ×1,4 (2,19 m). En `B6-B7`. [Decisión](docs/DECISIONS.md). Aprobación visual pendiente. Sin merge ni push.

**2026-12-14 · D-070**. La torre junto a la mesa usa tres televisores distintos (CRT con VHS, CRT y TV con antenas arriba). PS1_RETRO_TV sin usar por licencia UNVERIFIED. En `B6-B7`. [Decisión](docs/DECISIONS.md). Aprobación visual pendiente. Sin merge ni push.

**2026-12-14 · D-069**. Torre de tres terminales "brick" junto a la mesa de la guarida, separada y con giros distintos. Imágenes provisionales A-023 a la espera de las fotos del creador. En `B6-B7`. [Decisión](docs/DECISIONS.md). Aprobación visual pendiente. Sin merge ni push.

**2026-12-14 · D-068**. Píxel según la distancia: 3 px cerca, 1 px lejos (720p), para que lo lejano no quede ilegible. Textos 3D y transparentes sin pixelar. En `B6-B7`. [Decisión](docs/DECISIONS.md). Aprobación visual pendiente. Sin merge ni push.

**2026-12-14 · D-067**. Píxel limpio: sin grano ni dither, 7 bits, píxel entero 3 a 720p escalado con la ventana. Pixelado, sombras y viñeta D-054 intactos. En `B6-B7`. [Decisión](docs/DECISIONS.md). Aprobación visual pendiente. Sin merge ni push.

**2026-12-13 · D-066**. Esc → Mira ofrece siete tipos, incluidas Barras XL y Barras. Revólver ampliado un 24,4 % con el agarre original. C `edd3972` en `B6-B7`. [Entrega](validation/B07/hud_20261213/TEST_HANDOFF.md). Aprobación visual pendiente. Sin merge ni push.

**2026-12-13 ·** D-065. Customizable Crosshair 1.2.1 en F5. Esc → Mira ofrece vista previa y guardado. C `a08fabe` en `B6-B7`, comprobación gráfica `1bda861`. [Entrega](validation/B07/crosshair_20261213/TEST_HANDOFF.md). Aprobación visual pendiente. Sin merge ni push.

**2026-12-13 ·** D-064. Heavy más alta, con mayor volumen en la corredera. Ajuste de la Heavy y la Beretta con campos de visión estrechos. Hudson intacta. C `fdb763c` en `B6-B7`. [Entrega](validation/B05/heavy_20261213/TEST_HANDOFF.md). Aprobación visual pendiente. Sin merge ni push.

**2026-12-13 ·** D-063. Manos sin guantes por defecto, opción de guantes y casquillo en las tres pistolas. C `fe0fd88` en `B6-B7`. [Entrega](validation/B05/hands_20261213/TEST_HANDOFF.md). Aprobación visual pendiente. Sin merge ni push.

**2026-12-13 · D-062**. El creador autoriza Godot y pide mayor volumen en la Heavy conservando la Hudson. Tres poses de mano, Beretta más cerca y distinción entre pared y suelo al cambiar de slot. C `cafa4ad` en `B6-B7`. [Comparativa y entrega](validation/B05/pistols_20261213/TEST_HANDOFF.md). Aprobación visual pendiente. Sin merge ni push.

**2026-12-12 · D-061**. Heavy Pistol y Hudson se recogen con F junto a la Beretta en la arena. Se pueden comparar en los tres slots. C `5f935f9` en `B6-B7`, CODE_READY. Pruebas a cargo del creador, NOT_RUN. [Entrega](validation/B05/TEST_HANDOFF.md).

**2026-12-12 · D-060**. Heavy Pistol y Hudson como variantes de `pistol_suppressed`. [Pistol Model](resources/weapons/pistol_suppressed.tres) conserva la Beretta inicial. C `c7d20ab` en `B6-B7`, CODE_READY. [Renders y fuentes](art_sources/pistols/README.md). [Entrega](validation/B05/TEST_HANDOFF.md). Pruebas y revisión visual reservadas al creador, NOT_RUN. Sin merge, push ni inicio de B8.

**2026-12-12 · D-059**. AS_VAL, VIHR_SR3 y VS_VIN como variantes de `rifle_suppressed`. Selección en [Rifle Model](resources/weapons/rifle_suppressed.tres), AS_VAL inicial. C `8297e44` en `B6-B7`, CODE_READY. Pruebas y revisión visual a cargo del creador, NOT_RUN. [Entrega](validation/B05/TEST_HANDOFF.md). Sin merge, push ni inicio de B8.

**2026-12-12 · D-058**. Beretta con silenciador cilíndrico negro metálico y pose propia de la mano derecha. C `e1e46ff` en `B6-B7`, CODE_READY. El creador se encarga de las pruebas y la revisión visual. NOT_RUN, sin merge ni push. [Entrega](validation/B05/TEST_HANDOFF.md).

**2026-12-12 · D-057**. El creador pide mayor recorrido de la corredera y retroceso visible con el filtro pixelado. Las curvas de Blender se integran en los siete clips existentes de la Beretta. Se conserva la pose al pasar de ataque a recuperación. Cámara, cadencia y aspecto D-054 intactos. [Entrega conjunta D-056/D-057](validation/B05/texture_review_20261211/TEST_HANDOFF.md). Aprobación visual pendiente en `B6-B7`, sin iniciar B8, fusionar ni publicar.

**2026-12-11 · D-056:** revisión local de texturas de la Beretta por encargo del creador, usando Blender 5.3.1 en `B6-B7`. Atlas reconstruido desde imágenes mayores del mismo pack (422×148 → 2110×740), material propio oscuro para silenciador/gatillo, fuente editable `art_sources/beretta_m9/beretta_m9.blend`. Conservar geometría, UV, siete clips, mecánicas y aspecto global D-054. [Entrega y pruebas](validation/B05/texture_review_20261211/TEST_HANDOFF.md). Aprobación visual pendiente; no inicia B8, sin merge ni push.

**2026-12-10 · D-055:** el creador encarga B6 y B7 en la rama `B6-B7`. P-011 (1 arma basta), P-013 (ascensores solo suben), economía H21 y pausa con Esc resueltas por el creador. B6 INTEGRATION_READY (C `a3407e2`, 186+214 PASS): [entrega](validation/B06/TEST_HANDOFF.md). B7 INTEGRATION_READY (C `0824f21`, 193+223 PASS; Esc = pausa, ya no libera el ratón): [entrega](validation/B07/TEST_HANDOFF.md). Sin merge a `main` ni push sin permiso.

**2026-12-09 · D-054:** `psx_shader` sustituye al aspecto PS1 de D-053: término medio PS1–PS2 (Gouraud, texturas bilineales con perspectiva correcta, snap leve, pantalla ×2,5 con grano). Un solo aspecto, sin presets; F10 activa/desactiva. [Decisión](docs/DECISIONS.md).

**2026-12-09 · D-053:** aspecto PSX en el juego por encargo del creador (sustituye a D-045 en ese punto): `PsxLook`, efecto de pantalla y material PSX en modelos importados, F10 activa/desactiva. Shaders propios en `resources/shaders/psx/` con los parámetros del pack CC0, cuyo código falta en `assets/SHADER`. Beretta ×1,5 a una mano. Pruebas PASS. [Decisión](docs/DECISIONS.md).

**2026-12-09 · D-052:** Beretta M9 (PSX Pistol Pack) sustituye a la A3000 como pistola silenciada, con clips propios por piezas: corredera en cada disparo, bloqueada tras el último cartucho y liberada en la recarga en vacío. Carpetas `assets/GUNS` y `assets/PROPS`. Godot 4.7.2 en este PC: 170+182, importación, arranque y probe PASS; aprobación visual pendiente. [Decisión](docs/DECISIONS.md).

**2026-12-07 · D-051:** A3000 sustituye el modelo de la pistola silenciada con sus animaciones; Uzi como 7.ª arma automática (clips propios sobre su rig: el pack no trae fotogramas clave) con fogonazo; cámaras CCTV; portátil vintage central y pantallas variadas con GIF en bucle. Conversores Python en `tools/art/`. Claude sin Godot: estático PASS, resto NOT_RUN; CODE_READY. A3000/GIF sin licencia documentada: no publicar. [Decisión](docs/DECISIONS.md), [registro](docs/ASSET_REGISTRY.md).

**2026-12-07 · D-050:** el creador encarga subir todo a la rama remota `B4-B5`, incluidos todos los assets actuales, sin pruebas ni comprobaciones innecesarias. Autoriza versionar y enviar originales suministrados y derivados de `resources/local_experiments/`, sustituyendo sus exclusiones Git anteriores. También se incluyen los packs nuevos Tactical A3000, attrezzo y guns tal como se suministran, sin incorporarlos al runtime. Esta autorización de envío no aporta licencias documentales nuevas ni aprobación artística/B5. Sin merge a main ni inicio B6. [Registro](docs/ASSET_REGISTRY.md).

**2026-12-07 · D-049:** el creador autoriza expresamente continuar y hacer pruebas con Godot. Se levanta para esta revisión la restricción de pruebas de D-047/D-048. Alcance: recoger/equipar revólver, manos visibles con las seis armas, animaciones y regresiones afectadas; conservar guardado real mediante fixtures. Aprobación visual sigue reservada al creador. Sin merge/publicación ni inicio B6. [Entrega](validation/B05/TEST_HANDOFF.md).

**Resultado D-049:** C `f7202fb` en B4-B5; importación, 170 unitarias + 182 integración, arranque, estático y dos probes gráficos reales PASS en copia limpia. Revólver visible al recogerlo mirando al suelo y al levantar la vista; seis armas con manos y ciclo guardar/sacar comprobado. Pistola/manos elevadas 8 cm para mostrar el agarre. Guardado real intacto. B5 conserva INTEGRATION_READY, manuales/aprobación artística pendientes. [Resultados](validation/B05/TEST_RESULTS.md).

**2026-12-06 · D-048:** el creador informa que revólver/manos desaparecen al recogerlo y encarga manos con todas las armas, como en CS. Brazos/guantes A-008 incorporados a las seis armas FPS con agarres específicos; EoTech conserva su rig/19 clips. Colisión del revólver limitada al arma, brazos cubiertos por la cápsula del jugador; margen de render para las mallas skinned. Se mantiene la petición de no abrir Godot ni ejecutar pruebas; revisión pendiente de feedback, sin certificar corrección visual. [Entrega](validation/B05/TEST_HANDOFF.md). Sin merge/publicación ni inicio B6.

**2026-12-06 · D-047:** revólver EoTech local con rig/19 clips y brazos/guantes A-008, arma ampliada ×1,35 respecto a manos, encuadre más cercano según referencias del creador. Permiso del paquete confirmado expresamente; derivados fuera de Git. El creador ordena **no abrir Godot ni ejecutar más pruebas antes de su feedback**; versión final NOT_RUN, sin aprobación visual. [Entrega vigente](validation/B05/TEST_HANDOFF.md), [registro](docs/ASSET_REGISTRY.md). Esta precisión prevalece para este encargo sobre el procedimiento habitual de pruebas. B5 conserva el estado histórico INTEGRATION_READY, sin validar esta revisión; B6 NOT_STARTED, sin merge/publicación.

**2026-12-04 · D-046:** encargo visual local posterior a la migración documental: Retro Pc central, pistola suministrada y diagnósticos neón incorporados en `B4-B5`, C `6770e87`. Codex: importación, 170+182, arranque y captura gráfica real PASS. El creador declara disponer de licencia; originales y derivados locales fuera de Git, fallback conservado. [Registro](docs/ASSET_REGISTRY.md), [entrega vigente](validation/B05/TEST_HANDOFF.md). Mantener F/panel grande. Aspecto y manuales B5 pendientes; B5 INTEGRATION_READY, B6 NOT_STARTED. No merge ni publicación. D-045 sigue como dirección; su restricción documental corresponde a aquella entrega.


**2026-12-04 · D-045:** migración exclusivamente documental a **GoldSrc-to-Early-Source Cyberpunk**; dirección aprobada por encargo, aceptación de esta entrega pendiente del creador. [ART_BIBLE](docs/ART_BIBLE.md) es la fuente principal. Arquitectura/proporciones/texturas FPS PC early-2000s, detalle ambiental, CRT, herramientas y cableado por encima del posprocesado. No aplicar técnicas PSX automáticamente, nearest global ni límites universales de polígonos. Inspeccionar recursos existentes y registrar licencias; separar implementación, pruebas técnicas y aprobación visual. D-019–D-021 conservan alcance histórico y configuración existente, sin validar D-045. No se ejecuta Godot ni se modifican assets/runtime en esta migración. [Informe](docs/ART_DIRECTION_MIGRATION_D045.md). B5 y B6 conservan sus estados.


**Actualización 2026-12-04 · D-044:** revisión local del escritorio de la guarida por encargo del creador, en `B4-B5`: cinco CRT, central con F y panel grande actual (elección expresa), secundarios con diagnósticos originales en bucle. C `a84fd34`, Codex 170+182 PASS y capturas reales; aprobación visual y manuales B5 pendientes. B5 conserva INTEGRATION_READY, sin merge/publicación ni inicio B6. HANDOFF y paquete B05 tienen la entrega vigente; el C inicial inferior es histórico.

**Versión 0.13 · pipeline v2.1 · 2026-12-02.** Migración aprobada por el creador (D-027/D-028). La aprobación de la migración no inicia lotes: cada lote requiere encargo expreso y se desarrolla en su rama (`B1`, `B2`…) desde `main`. H1–H04 conservan sus aprobaciones históricas.

**Estado vigente:** B1 (H05/H06) APPROVED por el creador, integrado en el flujo normal (`scenes/main.tscn`, F5). Jugador compartido `PlayerController`; suites `tests/unit` y `tests/integration`, runner `tools/run_tests.py` (D-040). B2 (H07/H08/H09) APPROVED por el creador el 2026-12-02 (D-039), con correcciones D-034/D-036/D-037 y automáticas 68+106 PASS sobre C 31d788a. D-039 autoriza integrar en main, publicar y retirar B2; se conserva el historial de pruebas sin inventar un nuevo desglose manual. B3 (H10–H12) APPROVED por el creador el 2026-12-02 (D-041), M-01…M-05 OK y automáticas Codex 92+136 PASS sobre C `3d7885a`. D-041 autoriza merge en main, retirada de B3 y preparación del prompt B4. **B4 (H13–H15) APPROVED** por el creador (D-043) en la rama `B4-B5` (no fusionado en main); D-042 fija firmware, economía y guardado como datos provisionales. D-043 retira del árbol los paquetes B03 y B04, conservados en Git. **B5 (H16–H18) INTEGRATION_READY** el 2026-12-03 en la rama `B4-B5` (guarida, ordenador, entregas físicas, montaje, USB, arsenal y vitrina), pendiente de validación Codex y de M-01…M-07 del creador ([paquete](validation/B05/TEST_HANDOFF.md)). B4 y B5 **no están fusionados en main**. `next_prompt.md` conserva el prompt B5; B6 NOT_STARTED. D-036 permite que el arma atraviese enemigos, conservando paredes y cápsula del jugador; cambio revisable tras probarlo. D-037 permite recoger/inclinar temporalmente el arma al contacto con paredes para liberar la cámara, restaurando su pose habitual al separarse. D-035 anota crosshair y rombo mayor para después. D-038 define para producción futura esqueletos visibles y HUD hacker durante Aimbot, ocultados por paredes; dirección base aprobada, acabado e implementación pendientes. `next_prompt.md` recoge el paso siguiente; no inicia otros lotes. D-031 autoriza merge a main y retirada de B1; la rama estable se llama **main**. El código futuro amplía el juego actual, no un runtime paralelo por lote. D-032 retira los archivos de entrega B1 del árbol actual: su aprobación y evidencia se conservan en Git, commit `1e30b5c1aa1ed8f949059ead5517e6c095c3d436`; no recrear esa carpeta ni el manual de raíz. Las regresiones útiles viven en `tests/`. D-040 retira del árbol las pruebas, fixtures y herramientas H1/H02–H04 y el paquete B02 aprobado; se conservan en Git (`main` `2cf0829`). El laboratorio de arte, `assets/` y la documentación se mantienen.

## 0. Lectura obligatoria por conversación o lote

1. Este `AGENTS.md` íntegro, siempre en la raíz Godot.
2. [GAME_VISION](docs/GAME_VISION.md) y [MVP_SCOPE](docs/MVP_SCOPE.md).
3. [DECISIONS](docs/DECISIONS.md), [ROADMAP](docs/ROADMAP.md) y [DEVELOPMENT_WORKFLOW](docs/DEVELOPMENT_WORKFLOW.md).
4. [ARCHITECTURE](docs/ARCHITECTURE.md), [GAME_DESIGN](docs/GAME_DESIGN.md), [HEALTH_ENERGY_CONTRACT](docs/HEALTH_ENERGY_CONTRACT.md), [CONTROLS](docs/CONTROLS.md) y [BALANCE_PROVISIONAL](docs/BALANCE_PROVISIONAL.md).
5. [ART_BIBLE](docs/ART_BIBLE.md) y [ASSET_REGISTRY](docs/ASSET_REGISTRY.md) íntegros antes de afectar escenarios, personajes, armas, interfaces, animaciones, modelos o audio.
6. [TEST_STRATEGY](docs/TEST_STRATEGY.md), [VALIDATION](docs/VALIDATION.md), [HANDOFF](docs/HANDOFF.md), implementación/tests reales y `git status`.
7. Encargo del creador y sus hitos.

Señalar documentos ausentes sin fingir lectura. H02 autorizó la consolidación: no recrear alias españoles ni copias `(1)`. Los históricos (H02, originales anteriores a v2.1, prompts y evidencias) se retiraron del árbol en D-098 y están en Git (`3e9880e`). El GDD H1 y los históricos no son especificación vigente.

## 1. Autoridad y alcance

Prevalecen las decisiones expresas más recientes del creador y DECISIONS; después visión/alcance/diseño/biblia aprobados; después PDF original y GDD histórico; finalmente propuestas y prototipos. Una propuesta numérica no es una aprobación de balance. Ante contradicción material, parar solo la funcionalidad afectada, registrarla y pedir decisión. No ampliar el MVP ni ejecutar lotes por la mera existencia de un prompt.

## 2. Roles y estados

Claude programa los lotes autorizados, prepara escenas de texto, Resources, tests y documentación. En B1 su PC **no tenía Godot ni Blender**. En cada nuevo entorno comprueba disponibilidad real: si dispone de motor puede abrir el proyecto completo y ejecutar pruebas; si falta, registra NOT_RUN y no certifica importación, gameplay, gráficos, animaciones o rendimiento. Ejecuta comprobaciones documentales/lógica externa disponibles, incluido `tools/pipeline/check_godot_static.py` antes de cada checkpoint, y registra resultados reales.

Codex integra y valida en el PC con Godot/Blender sobre el commit exacto del paquete. Conserva evidencia y hace solo correcciones pequeñas/locales. Devuelve cambios estructurales o grandes a Claude con bugs reproducibles. Blender solo cuando el lote lo exige. El creador valida sensaciones, arte, animación, gunplay, dificultad, legibilidad y UX y concede la aprobación final.

Estados de trabajo: `NOT_STARTED`, `IN_PROGRESS`, `CODE_READY`, `INTEGRATION_READY`, `VALIDATION_FAILED`, `VALIDATED`, `APPROVED`, `BLOCKED`. Pruebas: `PASS`, `FAIL`, `NOT_RUN`, `BLOCKED`. CODE_READY no significa VALIDATED; únicamente el creador permite APPROVED. Transiciones en DEVELOPMENT_WORKFLOW.

## 3. Decisiones vigentes resumidas

- Godot 4, PC/Windows, FPS, brazo izquierdo cyborg; GoldSrc-to-Early-Source Cyberpunk (D-045), familia Early-2000s Cyberpunk / Y2K Techno-Grunge; fidelidad ligeramente superior a Condition Zero e inferior a Source, sin limitaciones artificiales PS1; legibilidad moderna y efectos retro configurables/desactivables.
- Guarida interactiva y contrato Yakuza repetible: tres plantas, tres dificultades, boss dos fases; 15–25 minutos es objetivo de diseño.
- Tres armas cualesquiera de seis; iniciales katana, pistola silenciada y escopeta doble. Reserva infinita, cargadores, recarga/recuperación por animación. Firmware al instalar USB y hasta respec; mejoras físicas separadas.
- Salud 0–100 y energía 0–150 independientes, HUD rojo/azul. Salud automática tras 5 s sin daño a 5 HP/s; E mantenida cura a 25 HP/s gastando 25 energía/s; sin energía pasiva: solo cada baja confirmada del jugador aporta +15 hasta 150, y el ascensor la fija a 150 (D-027). **Tasas y tiempos PROVISIONAL_VALUE / PENDING_PLAYTEST**, no balance final. Matar no cura HP. Extracción mantenida con F **SUPERSEDED**. Contrato y límites en HEALTH_ENERGY_CONTRACT.
- E exclusiva para curar incluso junto a objetos; interacción con **F** (D-027). WASD; dash WW/AA/SS/DD; 1/2/3 seleccionan slots y repetir el equipado lo guarda. 1/2/3 son slots libres sin categoría: cualquier combinación de tres armas, incluidas tres cuerpo a cuerpo (D-027).
- Una ultimate equipada; >=100 energía, consume toda y solo escala duración. Dead Eye global con cualquier arma; Aimbot asiste a cabezas visibles sin disparo automático; Overdrive para armas de fuego. Ascensores recargan energía a 150 **sin modificar HP**, excepción a sobrecarga por bajas.
- Sigilo reversible con memoria, patrullas, alarmas, cámaras y cadáveres; alarma general impide volver al sigilo durante ese intento.
- PC → timbre → paquete transportado → montaje 3–4 pasos o USB → equipar; créditos, autosave y progreso persistente. Boss entrega trofeo y flag de shurikens futuro.

## 4. Procedimiento por lote

Antes de editar: leer §0, examinar repo/índice, diagnosticar alcance, criterios, dependencias y dudas reales. Claude declara herramientas ausentes; Codex verifica versiones y comandos. Preservar cambios ajenos y funcionalidades/rutas anteriores; no resetear el índice histórico.

Durante: solo lote autorizado, incrementos con checkpoint por hito (archivos, interfaces, tests preparados/ejecutados, dependencias, bugs y commit separado cuando sea posible). Puede continuar los hitos autorizados del mismo lote sin fingir aprobación intermedia. Preferir Resources de configuración y señales desacopladas cuando aporten claridad; conservar estilo, sin dependencias innecesarias ni refactors ajenos. No marcar cerrado por haber escrito código.

Después: ejecutar los tests (`tools/run_tests.py`) y la comprobación estática, y registrar comandos, resultados reales, bugs y pendientes en DECISIONS/HANDOFF. Desde D-098 no se guardan en el repositorio capturas, sondas ni paquetes de evidencia; las capturas de revisión son temporales y se borran. El creador revisa a mano.

No comenzar otro lote sin encargo explícito. Solapar lotes autorizados solo con ramas aisladas, interfaces estables y sin bloqueos críticos/decisiones creativas pendientes, según workflow. No fusionar a estable código sin validar. No cerrar lote/hito sin pruebas críticas satisfechas y aprobación manual expresa.

## 5. Pruebas y honestidad

Preparar integridad/importación, unitarias, integración, regresión, manuales y export Windows cuando corresponda. Registrar comando, cwd, commit, versiones, exit, contadores, logs y límites. Tests críticos no ejecutables impiden VALIDATED; distinguir BLOCKED de NOT_RUN. Headless no aprueba estética/jugabilidad. Conservar H1–H04 sin atribuir cobertura de nuevas mecánicas.

GdUnit4 6.2.3 vendorizado; comandos/Godot probado en ARCHITECTURE/TEST_STRATEGY. No asumir herramientas iguales en ambos PC. Cada corrección exige nuevo commit y repetir test del bug y regresiones afectadas; conservar fallos previos. No cambiar tests para esconder fallos.

## 6. Assets y continuidad artística

Inspeccionar y reutilizar recursos compatibles antes de crear/descargar. Producción híbrida: assets gratuitos legales adaptados, props Blender propios, materiales/shaders y protagonistas personalizados; IA conceptual. Registrar antes de incorporar nombre/versión, autor, URL oficial, licencia exacta/fecha, permisos de modificación/distribución/uso comercial, atribución, exclusiones, rutas y cambios. Autoría/licencia ambigua bloquea ese recurso; una referencia no autoriza copiar videojuegos. Mantener THIRD_PARTY_NOTICES. No mezclar estilos sin revisión.

Muestras suministradas experimentales, no finales. Malorian opcional local, fuera del público; conservar fallback y exclusiones del registry. Aplicar D-045 y respetar los hechos/aprobaciones históricas D-019/D-020/D-021 dentro de su alcance; no extenderlas automáticamente al nuevo estilo. Mantener coherencia de materiales, texturas, modelos, iluminación y animaciones. Actualizar registry/handoff y prompts futuros afectados sin ejecutar esos hitos.

## 7. Pendientes y continuidad

Consultar P-001…P-017: balance, perks/economía, niveles/IA/boss, compatibilidades, controles sin decidir, duplicados/slots vacíos, retorno entre plantas, remates independientes y alcance final. No borrar remates al retirar extracción; su adaptación requiere revisión. Decisiones con fecha, fuente y estado `APROBADA`, `PENDIENTE`, `DESCARTADA` o `SUPERSEDED`; conservar sustituciones históricas.

Cada prompt empieza leyendo este archivo, distingue rol, lote/hitos, objetivo, requisitos, fuera de alcance, archivos, pruebas y aceptación. Al terminar un chat, HANDOFF debe permitir continuar sin memoria del chat. La confirmación de H1 y cierres H02–H04 conservan su alcance exacto, sin inventar ejecuciones.

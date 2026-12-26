# ASSET_REGISTRY — estado actual y trazabilidad

## Archivo de nuevos assets · 2026-12-26

El creador solicita expresamente subir todos los assets nuevos a B6-B7. Se archivan 13 archivos originales (9 recursos/packs), sin adaptación ni integración nueva en el juego. Se conserva assets/.gdignore. La autorización de subida no aporta licencias documentales a los packs sin metadatos ni aprobación artística. Para los GLB que declaran CC BY 4.0 se conserva autor, fuente, licencia y atribución en THIRD_PARTY_NOTICES; modificación, redistribución y uso comercial sujetos a sus condiciones. Los demás permisos siguen UNVERIFIED. Inspección de metadatos y hashes; Godot/Blender y pruebas jugables NOT_RUN por ser una subida de originales.

| Archivo | SHA-256 | Procedencia / licencia |
|---|---|---|
| `assets/GUNS/desert_eagle_n64.glb` | `cd98f267b338dd5451bfabc80633439f2d64cdc44178eefe37142218dfffc97d` | dactilardesign (https://sketchfab.com/dactilardesign); CC-BY-4.0 (http://creativecommons.org/licenses/by/4.0/); https://sketchfab.com/3d-models/desert-eagle-n64-0ffb11b6938c4ab8a7fd33714cebb9ad (metadatos incrustados, sin nueva consulta web). |
| `assets/GUNS/franchi-spas-12-ps1-style/source/Spas12.glb` | `f1a391a721650f7f7f2581c6adbfb5d9eb1d8874932915c523b74c0e4bd9980b` | Autor, fuente y licencia UNVERIFIED; original suministrado. |
| `assets/GUNS/franchi-spas-12-ps1-style/textures/Spas12_0.png` | `9ebcf1bbc0a73cb707d3edc350fb78f223a19dc5ed5481a939499f73819d4c35` | Autor, fuente y licencia UNVERIFIED; original suministrado. |
| `assets/GUNS/franchi-spas-12-ps1-style/textures/internal_ground_ao_texture.jpeg` | `05a64f42de87e5320fcf87ec8d3d041d599640119823051c9bfab4a560578f44` | Autor, fuente y licencia UNVERIFIED; original suministrado. |
| `assets/GUNS/lowpoly_tec9_rigged.glb` | `be49dd70cc7894b13c4b1791f6a0b5e103289f0c1c576d81106450e74499985b` | void (https://sketchfab.com/void22); CC-BY-4.0 (http://creativecommons.org/licenses/by/4.0/); https://sketchfab.com/3d-models/lowpoly-tec9-rigged-573d0a2bbb4143008fdc6afdbaa2c0c9 (metadatos incrustados, sin nueva consulta web). |
| `assets/GUNS/psx-mac-10/source/PSX_Mac10.glb` | `debb86680eec6f442a4c0047ac7f98a92eb37dd4b8b75db310e426ff78cbb70c` | Autor, fuente y licencia UNVERIFIED; original suministrado. |
| `assets/GUNS/psx-mac-10/textures/T_Mac10.png_0.png` | `37f3d3a940425677dd8b960928fa55ba5e60419970e3eda9b3d1fa7d5e0dfbe2` | Autor, fuente y licencia UNVERIFIED; original suministrado. |
| `assets/GUNS/retro_mp5sd.glb` | `feaa6e0adf8fcc2e931ee637d7b4bdcfb31f74802df1b8506fdc4d5261700081` | Firewarden3D (https://sketchfab.com/Firewarden); CC-BY-4.0 (http://creativecommons.org/licenses/by/4.0/); https://sketchfab.com/3d-models/retro-mp5sd-eaf0a97afd4e45c599d769a816490b30 (metadatos incrustados, sin nueva consulta web). |
| `assets/PROPS/drug_pack.glb` | `7f75e64936a8d6c0b397c152a0605fc075eef903a797e013fd11e061b2d774ff` | streetpharmacy (https://sketchfab.com/streetpharmacy); CC-BY-4.0 (http://creativecommons.org/licenses/by/4.0/); https://sketchfab.com/3d-models/drug-pack-af40636101a3437786e2998f96b716f4 (metadatos incrustados, sin nueva consulta web). |
| `assets/PROPS/psx-adrenaline-syringe/source/adrenalin.glb` | `d945ab48b710bd91179b870d7c9864e28dd46579f94366764312bb1de6a56773` | Autor, fuente y licencia UNVERIFIED; original suministrado. |
| `assets/PROPS/psx-adrenaline-syringe/textures/adrenalin_0.png` | `23d0f6e95b863696847324534b88a306da1e940655ad88308ce127e8f08fe079` | Autor, fuente y licencia UNVERIFIED; original suministrado. |
| `assets/PROPS/usb_stick.glb` | `5c3c53fd1489343bd5481fd3d465de204f9db686ae4fe2478c15b321bcbf089a` | ZwiebelGames (https://sketchfab.com/ZwiebelGames); CC-BY-4.0 (http://creativecommons.org/licenses/by/4.0/); https://sketchfab.com/3d-models/usb-stick-066385e7e4fa4602b9bb6cf799bb8097 (metadatos incrustados, sin nueva consulta web). |
| `assets/PROPS/weed_bag_half_full.glb` | `91100a72e2cce3dabd5a51156118bb7f3093c1056b8fb6dd1580b2ae2f5551db` | streetpharmacy (https://sketchfab.com/streetpharmacy); CC-BY-4.0 (http://creativecommons.org/licenses/by/4.0/); https://sketchfab.com/3d-models/weed-bag-half-full-c8e17ed670fe4c87b71d977f92f777fb (metadatos incrustados, sin nueva consulta web). |

## D-106 · A-032…A-040 Armas, attrezzo y jeringuilla integrados · 2026-12-26

Integración en el juego de nueve originales archivados el mismo día (tabla anterior). Copias byte a byte (mismo SHA-256 que el original) en `resources/art_samples/`, porque `assets/` lleva `.gdignore`. En el juego solo cambian por instancia escala, giro, posición y, en las armas, una pose estática de los brazos A-008; no se editan mallas, UV ni texturas. Las mallas con piel se aplanan en Godot a su pose de reposo (misma geometría, sin animaciones). Sin Blender en este PC.

- **A-032 Drug Pack** · streetpharmacy · CC BY 4.0 (metadatos del GLB) · `resources/art_samples/attrezzo/drug_pack.glb`. Attrezzo en terma y torre (`ContractFloor.drug_packs`).
- **A-033 USB Stick** · ZwiebelGames · CC BY 4.0 · `resources/art_samples/attrezzo/usb_stick.glb`. Lápiz de los paquetes de firmware y del lector del banco de la guarida.
- **A-034 PSX Adrenaline Syringe** · `resources/art_samples/attrezzo/adrenaline_syringe.glb` · **licencia declarada por el creador** (respuesta «Los declaro yo», 2026-12-26), como A-029. Autor, URL y texto de licencia UNVERIFIED: no publicar sin documentarlos.
- **A-035 [Retro] MP5SD** · Firewarden3D · CC BY 4.0 · `resources/art_samples/guns/mp5sd.glb`. Subfusil silenciado `smg_suppressed`.
- **A-036 Lowpoly Tec9 Rigged** · void · CC BY 4.0 · `resources/art_samples/guns/tec9.glb`. Pistola `tec9`.
- **A-037 Desert Eagle N64** · dactilardesign · CC BY 4.0 · `resources/art_samples/guns/deagle_n64.glb`. Modelo por defecto de `deagle`.
- **A-038 PS1/PSX Style Desert Eagle** · Disme_B_red · CC BY 4.0 · `resources/art_samples/guns/deagle_ps1.glb`. Segundo modelo de `deagle` (solo las piezas montadas de la lámina; recogida aparte en la arena para comparar).
- **A-039 PSX MAC-10** · `resources/art_samples/guns/mac10.glb` · **licencia declarada por el creador** (2026-12-26). Autor/URL UNVERIFIED.
- **A-040 Franchi SPAS-12 PS1 style** · `resources/art_samples/guns/spas12.glb` · **licencia declarada por el creador** (2026-12-26). Sustituye el modelo de `shotgun_double` (se excluye la malla `Arm` del pack). Autor/URL UNVERIFIED.

Atribuciones CC BY en THIRD_PARTY_NOTICES. Weed Bag Half Full y el keypad no se integran.

## D-095 / D-096 · Fuentes de las webs y publicidad del PC · 2026-12-23

Sin archivos nuevos en el proyecto.

- **HomeVideo (A-003, CC0 1.0 ya verificada)** pasa a ser la fuente del proyecto (`gui/theme/custom_font`): HUD, ultimates y rótulos (D-095). La licencia no cambia. La legibilidad a cada tamaño queda pendiente de revisión visual.
- **Fuentes de las webs del portátil (`WebFonts`):** Verdana, Tahoma, Arial, Arial Black, Times New Roman, Courier New, Impact y Comic Sans MS se **leen del sistema del jugador** (`SystemFont`). No se copian, empaquetan ni redistribuyen, así que no entran en el repositorio ni en la exportación. Si faltan, Godot usa equivalentes (DejaVu, Liberation) o la fuente del sistema. Antes de copiar a `assets/` alguna de estas fuentes de Microsoft habría que registrar su licencia, que no permite redistribuirlas libremente.
- **Publicidad (`RetroAds`) y webs FIRMWARE/UPGRADES/DELIVERIES:** propias, dibujadas por código (degradados, llamas, dron, smiley, chip, barras). Marcas, productos y textos son inventados y parodian anuncios genéricos de la época, sin marcas, logotipos ni personajes reales.

## D-092 · A-030 Fondo del escritorio del portátil · 2026-12-18

El creador pega una imagen para el fondo del escritorio vintage del portátil y declara que tiene derechos para usarla (respuesta «Usar la foto: tengo derechos» del 2026-12-18). Es una fotografía de un salón con un cuadro grande de remeros en la pared. Se registra la declaración para el uso local, como A-029 en D-084. No se inventan fotógrafo, autor del cuadro, URL, texto de licencia, atribución ni permisos de distribución o uso comercial: siguen UNVERIFIED. **La foto y la obra que aparece en ella pueden tener derechos de terceros distintos: hay que documentar ambos antes de publicar.**

- **A-030 Fondo de escritorio:** original suministrado `assets/PC/desktop_wallpaper.png`, PNG RGB de 860 × 1204, SHA-256 `7d8589bfcf3143d7b99ed74048fb6eb25bf4ab241deb279c5a7225179889d36e`. Se copia sin cambios en `resources/local_experiments/pc_desktop/wallpaper.png`. En el juego solo se recorta al dibujarlo (`PcDesktop`, que cubre la pantalla centrando el recorte al 45 % de la altura para que se vea el cuadro). Si falta el archivo, el escritorio usa un fondo turquesa liso.
- **Resto del escritorio:** propio, dibujado por código (biseles, barras de título, iconos de 16 × 16 píxeles). Usa la fuente HomeVideo (A-003, ya registrada). Aspecto genérico de finales de los 90, sin logotipos, nombres ni elementos de ningún sistema operativo real.

## D-105 · Física sobre A-031 y figuras provisionales · 2026-12-22

Se reutilizan el GLB y `.blend` del ninja de D-104 sin modificar sus bytes, UV, pesos ni animaciones. El ragdoll se construye en Godot; al morir cambia únicamente la jerarquía/pose de la instancia y suelta la katana. Los demás enemigos y el jefe conservan mallas/materiales procedurales del proyecto. No se incorpora ningún recurso de las demos enlazadas por la guía de Godot; código propio usando la API del motor. Atribución de vinrax y condiciones CC BY 4.0 de A-029 intactas. Sin nuevos recursos de terceros.

## D-104 · A-031 Ninja Character PSX Style · 2026-12-19

Modelo GLB suministrado por el creador en `assets/NPC/Modern Rebel Soldier Character/ninja_character_psx_style.glb`; es un recurso distinto del soldado de esa carpeta. Autor **vinrax**, [fuente](https://sketchfab.com/3d-models/ninja-character-psx-style-160f0a294cee42979c782f63c0becb03), versión sin numerar. `asset.extras` del original identifica título, autor, fuente y **CC BY 4.0**. Consulta del 19-12-2026: ficha no accesible con el navegador; se conserva la declaración incrustada y su hash, sin fingir verificación web de la ficha. [Licencia oficial](https://creativecommons.org/licenses/by/4.0/): permite adaptación, redistribución y uso comercial con atribución, enlace e indicación de cambios, sin restricciones adicionales.

Encargo local: preparar el rig existente en Blender, crear guardia, defensa con rebote de balas y ataques, e incorporar un enemigo de pruebas a la arena. Se conservan malla, UV y textura; se normalizan pose de enlace/escala/orientación y se crean diez animaciones propias. Los pesos originales se conservan salvo en 46 vértices de la mano izquierda y 48 de la derecha: se vinculan a los dedos para cerrar el agarre, pues las manos originales solo seguían las muñecas. Fuente editable `art_sources/ninja/ninja.blend`, conversor `tools/art/prepare_ninja.py`, derivados e inventario `resources/characters/ninja/`. Original intacto. Atribución en THIRD_PARTY_NOTICES. No se integra el soldado contiguo ni se inicia B8; aceptación visual pendiente del creador.

## D-103 · Pulgar y mira del revólver · 2026-12-18

Revisión local de A-018/A-008 a partir de la captura del creador: retirada de dos discos traseros `sightdot` (52 caras) en los derivados FPS y de exposición; ajuste de la articulación del pulgar derecho sobre el rig existente. No se incorpora la captura como textura. Originales y licencias conservados; producción reproducible en `tools/art/prepare_revolver_eotech.py`, inventario en `resources/local_experiments/revolver_eotech/conversion.json`.

## D-102 · Revólver a una mano · 2026-12-16

Reutilización local de A-018 y A-008 por encargo del creador. El conversor Blender separa la malla de brazos en derecha y apoyo izquierdo conservando UV, pesos, materiales y rig. La izquierda solo se muestra durante la recarga; reposo, disparo y sacar/guardar usan la derecha. Se conservan el tamaño D-066, encuadre, 44 huesos y 19 clips. Originales intactos; mismas licencias y permisos registrados. Inventario y hashes en `resources/local_experiments/revolver_eotech/conversion.json`.

## D-088 · A-006 OFFICE en el contrato Yakuza · 2026-12-17

El creador pide usar el pack de oficina en la intro, la terma y el escenario del jefe. A-006 (valsekamerplant, CC0 verificada) ya estaba registrado para la oficina Yakuza; la licencia no cambia.

- **Copias sin cambios** en `resources/art_samples/office/` (SHA-256, 16 primeros caracteres): `desk2_weathered` 719f4d918e04964c, `desk2` 55fd7b7b12b96cd8, `conference_desk` b397dc6ee5f65e07, `office_chair_fancy` 5dade1599c0e4f75, `office_chair_black` f1a786ae69137cc7, `office_chair_grey` b14334a4c172081b, `conference_chair_black` bf3bbd0ee87bd2c3, `desk_phone_with_cable` fdc6c8db6e2da66e, `glass` 8db865237292cf89, `wall_clock` 6a2e89b5acdd068a, `water_cooler_bottle_attached` cf6b27f0e068978c, `coffee_machine` 3f48337e760f4ed7, `whiteboard` 092bc855c08a5eb3, `circular_desklamp` 774c441cd377dc82, `paper_stack` 28d9df107e19e8db, `pen` a28c1cc5a6f06950, `file_binder` 961e8fae4d9fac0f, `books` b6dc71bb86e7b776, `book_case_with_back` fccc16e17c540231, `file_cabinet_largest` b8e5e64e37e2c30c, `file_cabinet_small` 18ae26fd377a44cc, `armchair_red` b2f920af4c63b54e, `couch_red` 0cdfb10a07595b6d, `couch_large_red` c14f7c20f3449338, `couch_pattern` 8d349fc1718a7992, `floor_3x3` f4f5cdfad06a4974, `computer_keyboard` 0851afa1a288ed9c, `divider_wood_low` 9521ddd89ce296d4.
- **Cambios en el juego:** solo por instancia: posición, giro, escala uniforme y materiales duplicados (más mates, filtro lineal). Las texturas van embebidas en cada GLB; Godot las extrae al importar.
- **Sin usar todavía:** `conference_chair_black`, `circular_desklamp` y `file_binder`, reservados para la terma y la sala de juego.
- **D-090:** `file_cabinet_large` (5ac8fc7017677ae7), mueble del televisor en la sala de espera de la terma. La terma usa también `TV`, sofás, sillones, librería, máquina expendedora, dispensador, monitor, teléfono, papeles, silla y archivadores pequeños del pack. Estructura, taquillas, piscinas, mural, figuras y texturas de azulejo, madera y taquilla son propios (primitivas e imágenes generadas por código).

## D-084 · A-029 Vela · 2026-12-17

El creador encarga poner la vela de `assets/PROPS/CANDLE/` en la mesa de la guarida y declara que tiene licencia («Tengo licencia, úsalo»). Se registra esa declaración para el uso local, como A-016 en D-046. No se inventan autor, URL, texto de licencia, atribución ni permisos de distribución o uso comercial, que siguen UNVERIFIED. Hay que documentarlos antes de publicar.

- **A-029 Vela:** fuente `assets/PROPS/CANDLE/source/candle_1.glb`, SHA `01cba7e9624b3fc18b408133d280e83116628b4c53351ad2cb6de7370b32bffd` (Blender glTF I/O 5.2.39, sin datos de autor). Una malla con esqueleto de cinco huesos, material con transparencia y textura emisiva embebidas, y la animación `idle`. Se copia sin cambios en `resources/local_experiments/candle/candle.glb`. En el juego solo cambian por instancia la escala, la posición, el giro y el bucle de la animación. Las texturas sueltas de `assets/PROPS/CANDLE/textures/` no se usan.
- **D-085:** una segunda instancia del mismo GLB, más pequeña, junto a la primera. Mismas condiciones de uso.
- **D-086:** el charco de cera es una malla propia que reutiliza la textura del GLB (zona de la cara superior de la cera). Mismas condiciones de uso.

## D-066 · A-018, A-008 y A-028 · 2026-12-13

Se reutilizan los recursos locales registrados. La captura del creador sirve de referencia para los parámetros de Barras XL. Las miniaturas usan instancias de la misma escena de la mira. Se conservan sin cambios los archivos originales del addon.

Se regeneran los dos GLB del revólver con Blender 4.5.3 LTS y SourceIO 6.1.0. El factor de escala respecto a las manos pasa de 1,35 a 1,68. Se añade el volumen inicial del guardado al [inventario](../resources/local_experiments/revolver_eotech/conversion.json). Se mantienen las condiciones de uso local de A-018 y la autorización de versionado de D-050. Sin derechos adicionales de distribución.

## D-065 · A-028 · Customizable Crosshair 1.2.1 · 2026-12-13

[Mediocracy / Mark Velez](https://github.com/MarkVelez/godot-customizable-crosshair/tree/c2daf22cf1f2f4770eb7f5c82caf47a3c5f8ee3a). ZIP local suministrado por el creador, procedencia del repositorio indicada en la descarga. SHA-256 del ZIP `30b7cd93471232ef5db6b8c13d1c179e3538ecb83f187b33b332ab24007e0ddc`. Los siete archivos de la carpeta coinciden con el ZIP. [MIT](../addons/customizableCrosshair/LICENSE), copyright 2024-present Mark Velez. Permite modificación, distribución y uso comercial conservando el aviso y la licencia en copias o porciones sustanciales. Sin garantía. Se incluye el addon completo en `addons/customizableCrosshair/`. Escena derivada de ALABARDA en [crosshair.tscn](../scenes/ui/crosshair.tscn) con ajustes y vista previa propios.

## D-064 · Heavy Pistol A-026 · 2026-12-13

Nueva silueta en [Blender](../art_sources/pistols/heavy_pistol.blend) y en los dos GLB de Godot. Aumento local de altura y anchura por encima de la mano. Se conservan fuente, créditos, texturas, UV y clips D-060. [Medidas y hashes](../resources/local_experiments/pistols/heavy_pistol/conversion.json). Se mantienen las condiciones de uso local de A-026. Sin recursos nuevos de terceros.

## D-063 · Manos sin guantes y efecto de casquillo · 2026-12-13

Se reutiliza la variante sin guantes de [PSX First Person Arms](https://drillimpact.itch.io/psx-first-person-arms-free), A-008 de Drillimpact, CC0 1.0. El archivo `resources/art_samples/arms/arms_rig_arms_01.png` ya incluido coincide con `arms_01.png` del pack (SHA-256 `997e272eafee2293d1095c321b83237a4556491818d62f49c9341260af0bd490`). La selección de material conserva malla, UV y animaciones. El casquillo es una malla visual propia de ALABARDA generada en Godot. Sin descargas ni licencias nuevas.

## D-062 · A-008 con A-024, A-026 y A-027 · 2026-12-13

Se reutilizan los guantes A-008 de Drillimpact (CC0) con tres poses en [weapon_grips.glb](../resources/viewmodels/arms/weapon_grips.glb), generadas por Blender 4.5.3 LTS. Se corrige el giro del antebrazo y se adaptan los dedos al contorno de cada modelo. [Registro y hashes](../resources/viewmodels/arms/conversion.json). Se actualiza la [comparativa](../validation/B05/pistols_20261212/comparativa.png) en Blender 5.3.1. Sin fuentes externas nuevas.

## D-060 · Dos variantes de pistola · 2026-12-12

Fuentes locales suministradas por el creador. Versión sin numerar, GLB 2.0. Créditos y [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) según `asset.extras` de cada original. Esta revisión local conserva la atribución y registra los cambios. No se han comprobado por separado los derechos sobre diseños de terceros ni se autoriza publicación.

- A-026 · [Chaos JKE-X1 Maelstrom cyberpunk](https://sketchfab.com/3d-models/chaos-jke-x1-maelstrom-cyberpunk-5b466f3f65624565bc6825d5bf8954a8) de [leoxx300](https://sketchfab.com/leoxx300), en `assets/GUNS/HEAVY PISTOL/`. Se agrupan las islas de la malla y se conservan los mapas PBR. [Inventario](../resources/local_experiments/pistols/heavy_pistol/conversion.json).
- A-027 · [low-poly Hudson H9](https://sketchfab.com/3d-models/low-poly-hudson-h9-43d2f680cdb44222ba7436afcdcc6a59) de [D_U](https://sketchfab.com/DU1701), en `assets/GUNS/hudson/`. Se excluyen los elementos sueltos de presentación. [Inventario](../resources/local_experiments/pistols/hudson/conversion.json).

En ambos casos se adapta la escala al agarre de A-008, se crean grupos móviles para siete clips basados en las curvas propias D-057 y se prepara el modelo estático de exposición. [Blender, Godot y renders](../art_sources/pistols/README.md).

## D-059 · AS_VAL, VIHR_SR3 y VS_VIN · 2026-12-12

Modelos y atlas suministrados en `assets/GUNS/{AS_VAL,VIHR_SR-3,VS_VIN}`. Uso local encargado. Autor, versión, URL oficial, licencia, atribución, modificación, distribución y uso comercial UNVERIFIED. Sin publicación. Se respetan las UV y la visibilidad de la escena, incluida la pieza oculta en VIHR_SR-3. Se resuelven las referencias antiguas de imágenes con los PNG suministrados. Se añaden poses propias sobre A-008 de Drillimpact (CC0), cinco clips y modelos estáticos sin manos.

[Fuentes editables y herramienta](../art_sources/rifles/README.md). Inventarios de fuentes y derivados de [AS_VAL](../resources/local_experiments/rifles/as_val/conversion.json), [VIHR_SR3](../resources/local_experiments/rifles/vihr_sr3/conversion.json) y [VS_VIN](../resources/local_experiments/rifles/vs_vin/conversion.json). Sustituye el estado histórico de revisión sin integrar para estos tres modelos.

## D-058 · A-024 y A-008 · 2026-12-12

Revisión local de la Beretta. Superficie redondeada y textura procedural propia `Beretta_BlackMetal` incrustada en ambos GLB. Pose `beretta_m9` para el rig de Drillimpact (A-008, CC0). Sin nuevas fuentes externas ni cambios en la licencia de A-024. [Proceso](../art_sources/beretta_m9/README.md).

## D-057 · A-024 · animación en primera persona · 2026-12-12

Curvas propias sobre las piezas suministradas, editadas en [Blender](../art_sources/beretta_m9/beretta_m9.blend). [Datos de movimiento](../art_sources/beretta_m9/beretta_motion.json) para regenerar el GLB de primera persona. El modelo estático conserva el resultado D-056. Sin fuentes adicionales ni cambios en la licencia UNVERIFIED. [Proceso y límites](../art_sources/beretta_m9/README.md).

## D-056 · A-024 · revisión de texturas con Blender · 2026-12-11

Encargo local expreso del creador: mejorar la Beretta existente con Blender. Fuentes intactas en `assets/GUNS/PSX_PISTOL_PACK/Files/Baretta9M/`; autor, URL oficial, versión comercial, licencia exacta, atribución y permisos de distribución/comerciales siguen UNVERIFIED. Se reutilizan únicamente imágenes incluidas en ese mismo paquete para recuperar detalle del atlas existente; no se incorporan referencias externas. Fuente editable en `art_sources/beretta_m9/` (Blender 5.3.1, texturas empaquetadas), derivados en `resources/local_experiments/beretta_m9/`; [hashes y transformaciones](../resources/local_experiments/beretta_m9/texture_revision.json). Atlas 422×148 → 2110×740 mediante registro de las tres vistas originales, inversión horizontal y margen de color de 12 píxeles. Material mate oscuro propio (sin fuente externa) en silenciador/gatillo; geometría, UV y clips intactos. Importación del atlas sin pérdidas con mipmaps. Acabado sujeto a aprobación del creador; sin publicación.

## D-053 · PSX - Godot Shader · 2026-12-09

- **A-025 PSX - Godot Shader** (`assets/SHADER/`): Francisco Cidade, **CC0 1.0** según su LICENSE (incluido, con el nombre de archivo cambiado, en `ember.png`); modelos de ejemplo Kenney Graveyard Kit CC0. En el repositorio faltan los archivos de shader: los nombres no corresponden a su contenido. `resources/shaders/psx/` es implementación propia a partir del README (mismos parámetros). Pendiente: volver a descargar el pack desde itch.io y sustituir esos cinco archivos. El ejemplo del cementerio no se usa.
- A-024 Beretta: vista ×1,5, material mate y una sola mano (D-053).


## D-052 · A-024 Beretta M9 · carpetas GUNS/PROPS · revisión de packs · 2026-12-09

- **Renombrado:** `assets/guns/` → `assets/GUNS/` y `assets/attrezzo/` → `assets/PROPS/`, con subcarpetas en mayúsculas (`PSX_PISTOL_PACK`, `PS1_RETRO_TV`, `AS_VAL`, `VS_VIN`, `VIHR_SR-3`, `RETROPSX_REGULAR_UZI`, `DEFAULT_PISTOL`, `SCREEN_DISPLAYS`; `CANDLE` sin cambios). Las rutas de este registro se han actualizado; los textos históricos que dicen «attrezzo»/«guns» se refieren a estas carpetas.
- **A-024 Beretta M9** (`assets/GUNS/PSX_PISTOL_PACK/Files/Baretta9M/`): autor/URL/licencia **UNVERIFIED** (el pack no incluye texto de licencia). FBX con 7 mallas rígidas y **sin animaciones**. `tools/art/convert_beretta.py` → `resources/local_experiments/beretta_m9/` (`beretta_m9.glb`, `beretta_m9_world.glb`, `conversion.json` con hashes): geometría/UV/texturas originales, gatillo y martillo separados por posición, clips propios (idle, idle_empty, shoot, shootlast, reload, reload_empty, draw). `Magazine` suelto y `9MM` (atrezo de las previews) no se usan. Sustituye a A-019 en FPS, vitrina y pickups.
- **Revisados sin integrar** (licencias UNVERIFIED):
  - `PROPS/PS1_RETRO_TV`: tv01–03 en FBX/GLB, una malla estática cada uno, textura común; sin rig ni animación. El `.blend` contiene los tres cubos.
  - `NPC/Modern Rebel Soldier Character`: esqueleto **Mixamo** de 25 huesos deformantes (`mixamorig:*`) y 15 mallas segmentadas con skin. La FBX **no exporta animaciones**; el `.blend` (Blender 5.0) guarda una acción `mixamo.com` con curvas en todos los huesos (contenido/duración por comprobar en Blender). Compatible con clips Mixamo.
  - `GUNS/AS_VAL`, `GUNS/VS_VIN`, `GUNS/VIHR_SR-3`: mallas rígidas por pieza (cuerpo, cañón, cargador, gatillo, extractor, seguro…), sin rig; la acción `CorpsAction` tiene un solo fotograma (pose estática). Animables por piezas como la Beretta.
- `assets/SHADER/`: los nombres de archivo no corresponden a su contenido (p. ej. `demo.gd` es un PNG, `psx.gdshader` un glTF); necesita una copia limpia del pack original antes de usarlo.


## Envío completo reiterado por el creador · 2026-12-08

Se archivan íntegros en `B4-B5` los nuevos packs suministrados: `assets/NPC/Modern Rebel Soldier Character/`, `assets/SHADER/`, `assets/PROPS/CANDLE/`, `assets/PROPS/PS1_RETRO_TV/`, `assets/GUNS/AS_VAL/`, `assets/GUNS/PSX_PISTOL_PACK/`, `assets/GUNS/VIHR_SR-3/` y `assets/GUNS/VS_VIN/`. Se incluyen modelos, texturas, fuentes editables, copias de respaldo y previews tal como están presentes. Sin adaptación ni integración nueva en runtime; `assets/.gdignore` se conserva. Autor, versión, URL oficial, licencia exacta, atribución y permisos de modificación/distribución/uso comercial pendientes de documentar (UNVERIFIED); el encargo de envío no acredita licencias ni aprobación visual. También se incluyen los cambios existentes en los 12 metadatos de importación PNG de A3000/Uzi, sin modificar las imágenes originales. No se ejecutan pruebas para esta subida.

## D-051 · A-019…A-023 · 2026-12-07

- **A-019 Tactical A3000** (`assets/Tactical A3000/`): GoldSrc `v_usp.mdl` v10 (42 huesos, 16 secuencias, manos `REF_HANDS`, 11 texturas paleta 8 bits) + 7 WAV. Autor/URL/licencia **UNVERIFIED**; uso local por encargo del creador. Conversor propio `tools/art/convert_a3000.py` (Python, sin Blender): `resources/local_experiments/a3000/` (`a3000.glb`, `a3000_world.glb`, `sound/`, `conversion.json` con hashes). `w_usp.mdl` (nombre interno `w_ump45.mdl`) no se usa. Sustituye a A-017 en FPS/vitrina; A-017 queda como fallback.
- **A-020 RetroPSX Regular UZI** (`assets/GUNS/RETROPSX_REGULAR_UZI/`): Todai, pack comprado según `thanks!.txt`; texto de licencia no suministrado. FBX/.blend sin fotogramas clave (verificado leyendo ambos). `tools/art/convert_uzi.py` → `resources/local_experiments/uzi/`: geometría/rig/textura originales, clips propios sobre ese rig, nodo `Kick` y `Muzzle`, `muzzle.png` copiado. `uzi3_9mm.fbx`, `bulletTex.png`, Desert Eagle y Hudson H9 no se usan.
- **A-021 Vintage Laptop – PS1 Style**: Claudjr96, Sketchfab, **CC BY 4.0** (metadatos del GLB, LICENSE_VERIFIED a partir del archivo; atribución obligatoria). Copia sin cambios en `resources/art_samples/attrezzo/`.
- **A-022 PS1 CCTV Camera**: ivanovartem826, Sketchfab, **CC BY 4.0** (metadatos del GLB). Copia sin cambios en `resources/art_samples/attrezzo/`.
- **A-023 screen_display_1…5.gif**: procedencia **UNVERIFIED**; aparentan fotogramas de una obra audiovisual de terceros. `tools/art/prepare_screen_displays.py` → hojas PNG + duraciones en `resources/local_experiments/screen_displays/`. Uso local por instrucción expresa; **bloqueado para publicación/distribución** hasta aclarar derechos.
- Reutilizados sin cambios de licencia: A-001 `CRTTVHS.gltf`, A-006 `computer_monitor`, `TV`, `desktop_brick`, `computer_tower_alt`, `horizontal_desktop` (copias en `resources/art_samples/`), A-016 Retro Pc como pantalla secundaria, A-008 brazos (pose pistola) en la Uzi.

Godot/Blender NOT_RUN en este PC; conversión verificada con renders por software propios, sin aprobación técnica ni visual.


## Envío completo de assets · D-050 · 2026-12-07

El creador solicita expresamente subir todo a `B4-B5`, incluidos todos los assets actuales. Se versionan y envían `assets/Retro Pc/`, `assets/pistola_silenciada/`, `assets/revolver/` y los derivados de `resources/local_experiments/`, además de los packs ya versionados. Esta instrucción sustituye sus exclusiones Git anteriores; las declaraciones de licencia y las incógnitas documentales A-016/A-017/A-018 se conservan. No se inventan permisos comerciales o licencias verificadas a partir de la autorización de envío.

También se incluyen tal como se suministraron **Tactical A3000** (`assets/Tactical A3000/`, 17 archivos), **attrezzo** (`assets/PROPS/`, 7 archivos) y **guns** (`assets/GUNS/`, 11 archivos). Autor, URL oficial, versión y licencia exacta pendientes de identificación; únicamente se archivan por encargo explícito, sin integrarlos ni adaptarlos al runtime en esta entrega. Originales intactos. Las entradas inferiores que indican «fuera de Git» describen el estado anterior a D-050.

**Revisión D-049 · 2026-12-07:** pruebas Godot autorizadas por el creador. Sin nueva conversión ni cambios de licencia: se conserva A-008/A-018. La pistola FPS y sus manos se elevan juntas 8 cm mediante `WeaponData.viewmodel_offset` para evitar que el agarre quede cortado por el borde inferior; pickups/vitrina conservan su posición. Es un ajuste de instancia, sin modificar originales ni los GLB. Capturas y alcance de validación en [entrega B05](../validation/B05/TEST_HANDOFF.md); acabado sujeto al creador.

## A-008 · Brazos y guantes para todas las armas FPS · D-048 · 2026-12-06

Reutilización autorizada expresamente del pack existente de Drillimpact, [PSX First Person Arms](https://drillimpact.itch.io/psx-first-person-arms-free), CC0 1.0 previamente verificada (2026-11-21): modificación, distribución y uso comercial permitidos, sin atribución obligatoria; se conserva el crédito. `tools/art/prepare_weapon_arms.py` usa exclusivamente `arms_rig.glb` y `arms_gloves_01.png` de A-008. Conserva malla/UV/guantes y esqueleto de 52 huesos; adapta gestos de agarre nativos a siete poses: seis armas y la variante de pistola local. Los brazos se mueven con el Model animado existente; no son nuevas recargas articuladas. El EoTech conserva las manos adaptadas a sus animaciones propias. Originales intactos; no incluye datos Source del revólver.

Derivado versionado `resources/viewmodels/arms/weapon_grips.glb`; [hashes de fuente, versión Blender, poses y SHA256 del resultado](../resources/viewmodels/arms/conversion.json). Los personajes sin arma equipada, pickups y vitrinas no muestran brazos. Se amplía la muestra por elección del creador, sin aprobar todavía agarres, acabado o brazo cyborg final. Godot/pruebas/revisión gráfica de esta entrega NOT_RUN.

**A-018 en D-048:** geometría y clips locales conservados; `conversion.json` calcula ahora la envolvente física usando solo la malla del arma, excluyendo los brazos. Las mallas skinned reciben margen de culling en runtime. Esto corrige dos mecanismos que podían ocultar el conjunto; el resultado necesita feedback del creador. Permisos/exclusiones locales de A-018 intactos.

## A-018 · Revólver EoTech local · D-047 · 2026-12-06

Corrección tras feedback «No se ven las manos llevando el arma»: el conversor anterior seleccionaba un auxiliar de visualización del rig y el GLB no incluía la malla de brazos. Se desactivan esos auxiliares y se selecciona la malla por su modificador Armature. Derivado regenerado con la geometría/UV y guantes reales de A-008; hashes actuales e inventario en [conversion.json](../validation/B05/evidence/revolver_20261206/conversion.json). Los hashes de la primera entrega consignados más abajo son históricos y se conservan en `conversion_1749335.json`. Sin cambio de permisos, escala prevista o clips. Godot/pruebas no ejecutados; pendiente de nuevo feedback visual.

El creador suministra `assets/revolver/` y encarga sustituir el revólver por la variante EoTech con su rig y todas sus animaciones. Confirma expresamente «Sí, tengo permiso para este paquete», incluyendo uso y adaptación de modelo, rig y animaciones. Autor, versión comercial, URL oficial, texto de licencia, atribución y permisos de redistribución/comerciales no documentados; no se inventan ni se hereda la declaración A-017. Se autoriza la incorporación local; originales y derivados excluidos de Git/publicación, con fallback propio. Fecha de declaración: 2026-12-06.

Fuente: MDL/VVD/VTX de `#Required(Iron Sights)`, materiales de `Attachments/EoTech` y variantes de `Separated DRAW Anims`. Conversión con Blender 4.5.3 y SourceIO 6.1.0 (T-003), preservando fuentes. `tools/art/prepare_revolver_eotech.py` selecciona accesorios mediante los materiales suministrados, conserva el esqueleto de 44 huesos y 19 clips (7 principales + 6 + 6 alternativos). La biblioteca conserva los clips completos; copias de gameplay se ajustan a los tiempos/eventos actuales. No incorpora audio ni añade una mecánica de apuntado.

Por selección expresa del creador se reutiliza **A-008**, Drillimpact, [PSX First Person Arms](https://drillimpact.itch.io/psx-first-person-arms-free), CC0 1.0 previamente verificada en este registro: permite adaptación, distribución y uso comercial sin atribución obligatoria. Se conservan geometría/UV y textura `arms_gloves_01.png`, se adapta la pose y se reasignan pesos al rig del revólver. El GLB original de 52 huesos/18 clips permanece intacto. A-008 no licencia el revólver. Las manos originales del pack del revólver se sustituyen, por lo que su material ausente `v_hands` no se necesita. Acabado cyborg izquierdo final pendiente.

Arma ampliada ×1,35 respecto a las manos, anclada en la empuñadura; conjunto desplazado 12 cm hacia cámara, 3 cm arriba y 2 cm a la izquierda respecto a la conversión inicial. Referencia de proporciones: imágenes aportadas de Counter-Strike: Source; no constituyen aprobación del encuadre final. Destino local `resources/local_experiments/revolver_eotech/`: `revolver_eotech.glb` SHA256 `2339f6737fd3244fee97dab5a693bb958c27f322809ac601bda3d316c12027d1`; representación estática sin brazos `revolver_eotech_world.glb` SHA256 `e9d5704c785b11e78f77d4f7737dcb7ed2dc19b36290d279c1ed9794b17e62d6`. [Inventario, hashes fuente, clips y correspondencia de huesos](../validation/B05/evidence/revolver_20261206/conversion.json). Conversión terminada; importación/pruebas/render de esta versión **NOT_RUN por petición expresa del creador**; revisión visual pendiente.

## Prueba local incorporada · D-046 · 2026-12-04

El creador encarga Retro Pc central, la pistola de `assets/pistola_silenciada/` y colores neón; revisará el aspecto personalmente. Declara: «ah son de un amigo, tengo la licencia». Se registra su autorización para esta prueba local, sin inventar nombre del autor, URL oficial, texto de licencia, atribución o permisos de distribución/comerciales. Fecha de declaración: 2026-12-04. Los 66 archivos originales conservan sus bytes; adaptaciones en `resources/local_experiments/`, excluidas de Git/distribución, con fallback propio/CRT. No se publica ninguno de estos modelos o texturas.

- **A-016 Retro Pc:** versión identificada por SHA del GLB fuente `9b2d1b46363a2075341f08b1ad5b8ed4a7c597c7633f05b2dd3d49419e796ba7`; autor declarado amigo del creador, nombre/URL/licencia documental no facilitados. Blender 4.5.3: orientación, escala y origen normalizados, UV frontal de pantalla y material `RetroPCScreen`; monitor, caja, teclado, ratón, cables y 18 texturas conservados. Nueve meshes, 2.416 triángulos. GLB derivado: `resources/local_experiments/retro_pc/retro_pc.glb`, SHA `d68b1a00c44131c88ca88a3f9bc1f413b35eb4c96a7890f74d82e283b26ffd14`. Filtro lineal con mipmaps y armonización de materiales por instancia. Revisión visual pendiente.
- **A-017 Pistola silenciada:** pack Source suministrado; MDL fuente SHA `15cf180ac333cd31be98c1029f78b1a968af38233593bbf03338169296b81693`. `Render.jpg` identifica «Echo Five-Seven / Default model retextured»; autoría original completa/URL/licencia exacta no documentadas, no se atribuye al amigo por inferencia. MDL/VVD/VTX convertido con SourceIO y textura VTF `echo_diffuse`; solo geometría de arma (994 triángulos), sin brazos/esqueleto, animaciones o WAV del pack. Material `pist_usp` ausente: sustitución propia de metal oscuro. Largo normalizado 0,55 m, eje de disparo −Z; animaciones y mecánicas actuales intactas. Derivado `resources/local_experiments/pistol_suppressed/pistol_suppressed.glb`, SHA `79914cec4a2b6f6248975aee0b64cba8129622766ecb09f2dbb8bb5af607b752`. Revisión visual pendiente.
- **A-015 diagnósticos originales:** cambio a cinco paletas neón (cian, magenta, violeta, ámbar y turquesa); dibujos y bucles existentes, sin copiar las imágenes del chat. Cuatro CRT A-001, mesa A-006 y fuente A-003 mantienen procedencia/licencias previas.
- **T-003 SourceIO 6.1.0:** herramienta externa, REDxEYE, MIT; [release oficial](https://github.com/REDxEYE/SourceIO/releases/tag/6.1.0), consultada 2026-12-04. ZIP SHA `dbfb12ec8904e5ccb5b109fe424317a76a4d8530075d9b5bcea3fab51d932da2`. Instalación aislada `C:/dev/tools/sourceio-6.1.0`, sin guardar preferencias de Blender ni incluir herramienta en el juego. Su licencia no sustituye la de los modelos.

Conversión reproducible: `tools/art/prepare_local_visual_assets.py`; comandos, hashes de fuente/export y capturas en [entrega B05](../validation/B05/TEST_HANDOFF.md) y [evidencia D-046](../validation/B05/evidence/local_assets_20261204/). Importación y render real comprobados sobre C `6770e87`; no concede LICENSE_VERIFIED ni VISUALLY_APPROVED. Para futura distribución faltan términos documentados; el encargo local está realizado. La ficha D-045 inferior describe la inspección anterior a este encargo.

## Evaluación provisional D-045 · 2026-12-04

Dirección: **GoldSrc-to-Early-Source Cyberpunk**, familia Early-2000s Cyberpunk / Y2K Techno-Grunge. Inspección **estática** de carpetas, hashes, cabeceras PNG y estructuras glTF/GLB; no Godot, Blender, importación ni nueva inspección visual de modelos. Resoluciones/conteos describen datos, no calidad visual certificada. [Inventario](evidence/art_direction_d045_20261204/assets_inventory.json), [fuente y precisión del creador](evidence/art_direction_d045_20261204/creator_clarifications.txt).

KEEP = candidato temáticamente compatible; ADAPT = necesita evaluación/adaptación; REFERENCE_ONLY = referencia, no final; REPLACE = sustitución propuesta si se acredita incompatibilidad; UNVERIFIED = información insuficiente. **Todas las clasificaciones son provisionales y no conceden aprobación visual/legal.** No se propone REPLACE sin evidencia suficiente. Se preservan las licencias y estados históricos de las entradas inferiores, cuyo inventario de 2026-11-21 no describe presencia actual.

| ID / pack | Presencia y clasificación | Detalle/texturas observados; coherencia/adaptación propuesta | Uso / prioridad | Licencia, evidencia y aprobación |
|---|---|---|---|---|
| A-001 · CRT_TV_VHS_fbx_gltx_blend_textures | Presente · **KEEP** | Cuatro glTF: 398–1662 tri; 50 PNG 1024² y 2 de 2048². Hardware compatible; revisar plástico, desgaste, filtro y densidad junto al taller, sin reducir originales ahora | CRT/VHS protagonista, guarida · alta | loafbrr, CC0 verificada en README/ficha (2026-11-21), URL y permisos abajo. Muestra técnica histórica, no final D-045 |
| A-002 · CRTVHS_GodotFiles | Presente · **REFERENCE_ONLY** | Geometría equivalente 398–1662 tri, 24 PNG 1024². Escenas/materiales antiguos con incompatibilidades históricas; preferir A-001 | Referencia de montaje/materiales · baja | Mismo autor/CC0 verificada; bloqueo técnico de escenas anteriores no resuelto ni reprobado ahora |
| A-003 · HomeVideo_Font_0_9 | Presente · **KEEP** | Regular/negrita TTF/OTF/WOFF/WOFF2; legibilidad depende de tamaño/escala, no textura 3D. Candidata prioritaria de terminal, no HUD global | PC, firmware, contratos, diagnóstico · alta | GGBotNet, CC0 1.0, License.txt/ficha v0.9 verificados. D-020/D-021 limitados a muestras probadas; nuevos usos pendientes |
| A-004 · Industrial_exterior_v1 (1) | Presente, interior v2 · **ADAPT** | FBX sin nuevo conteo geométrico; 68 PNG entre 128² y 512², incluidos rectangulares. Revisar siluetas, brillo, paleta y desgaste con mayor detalle ambiental | Instalaciones/ventilación/props · alta | godgoldfear, CC BY 4.0 verificada en ficha; atribución y aviso de cambios obligatorios, conservados. Barril/ventilación probados históricamente; D-045 pendiente |
| A-005 · Malorian | Ausente · **REFERENCE_ONLY** | Sin inspección actual; referencia histórica de silueta industrial, textura 128² observada entonces. No fija calidad final FPS | Inspiración/experimento local opcional · baja | Wildenza CC0 del archivo verificada históricamente; derechos del diseño derivado UNVERIFIED. Exclusión pública y fallback intactos; no aprobación comercial/final |
| A-006 · OFFICE | Presente · **ADAPT** | 180 GLB (1–752 tri por archivo) y FBX alternativos; desk seleccionado 236 tri. 21 JPG + 13 PNG de tamaños heterogéneos. Ajustar escala de desgaste, volumen y densidad según cercanía; no juzgar todo el pack por la mesa | Oficina Yakuza y mobiliario guarida · alta | valsekamerplant, CC0 verificada en ficha; edición local por hash. Aprobación histórica contextual, ninguna final D-045 |
| A-007 · PSX Electronics Asset Pack | Ausente · **UNVERIFIED** | Sin inspección actual; utilidad tecnológica solo hipótesis. Revisar detalle y reemplazar imágenes sin trazabilidad antes de cualquier uso autorizado | Decoración electrónica candidata · media | Animimo, CC0 declarada históricamente; imágenes Pexels/Wikimedia sin cadena suficiente. Exclusión pública conservada |
| A-008 · psx-first-person-arms-free-game-assets | Presente · **ADAPT** | GLB actual 1176 tri, 52 huesos/18 clips; anterior 2248 tri. 3 PNG 512² y 1 de 256². Rig útil; evaluar volumen de manos/articulaciones y personalizar brazo izquierdo cyborg para fidelidad FPS | Referencia de rig y futura adaptación autorizada · alta | Drillimpact, CC0 1.0 verificada; animación histórica confirmada, diseño final del brazo no aprobado |
| A-009 · PSXAmmoBoxes | Ausente · **UNVERIFIED** | Sin inspección actual; fidelidad y texturas por revisar. Mantener intención ambiental debajo de pared de armas solo si obtiene permiso y viabilidad; cajas propias mientras tanto | Decoración, nunca pickups · condicionada | Doctor_sci3nce: restricciones/licencia exacta ambiguas, uso bloqueado. No ampliar permisos por la intención del creador |
| A-010 · CRTTVHS Preview.blend | Presente · **REFERENCE_ONLY** | Nombre real CRTTVHS (no el alias CRTVHS del encargo); copia idéntica por hash al preview A-001. No abrir Blender ni inferir nueva calidad | Referencia de composición/fuente · baja | Misma procedencia CC0 A-001; no recurso final independiente |
| A-016 · Retro Pc | Carpeta nueva del creador, sin seguimiento Git · **UNVERIFIED** | GLB: 2416 tri, 9 meshes, 7 materiales, 18 imágenes JPEG embebidas; monitor/PC/teclado/ratón/cables por nombres. Texturas Color/Normal/Roughness presentes; calidad, escala efectiva y coherencia visual pendientes. Sidecars AppleDouble no son modelos adicionales | Candidato de equipamiento del escritorio · alta, condicionada | Creador declara «es licenica free para todo su usso»; no URL, autor, versión ni texto exacto. Permisos de modificación/distribución/comercial UNVERIFIED. No incorporado/importado por Codex; sin aprobación técnica o visual |

La carpeta `assets/Retro Pc/` apareció durante la revisión; se registra sin tocar, borrar, importar o añadir sus binarios a Git. [Hashes de preservación](evidence/art_direction_d045_20261204/retro_pc_user_snapshot.json). La carpeta `assets/` conserva `.gdignore`. No se descarga ningún recurso. Ausentes actuales: Malorian, Electronics y AmmoBoxes; las cifras y permisos de las secciones históricas no son inspección nueva.

| Recursos propios existentes | Continuidad provisional D-045 |
|---|---|
| A-011 primitivas/laboratorio | **ADAPT**: infraestructura y fallback conservados; no fijan detalle final ni se reabren H03/H04 |
| A-012 shader retro opcional | **REFERENCE_ONLY**: comparación técnica histórica; no requisito artístico, sigue apagado según perfil existente |
| A-013 kit industrial | **ADAPT**: revisar densidad/detalle/contexto; GLB y fuentes intactos, aprobación D-021 limitada a la muestra |
| A-014 materiales/composición | **ADAPT**: no extender texturas procedurales 64² o paleta del laboratorio como límites universales |
| A-015 escritorio/diagnósticos | **KEEP** como dirección compatible: cinco CRT, F y panel grande D-044; composición/legibilidad final pendientes del creador |

No cambia ninguna verificación legal previa, distribución o THIRD_PARTY_NOTICES: no se incorpora un recurso nuevo. Futura adaptación requiere registrar rutas/versión/cambios, permisos, compatibilidad y revisión visual D-045 antes de declararlo final. El workflow vigente comprueba herramientas reales en cada PC; las referencias inferiores a capacidades de Claude describen el entorno histórico.


## Escritorio multimonitor de la guarida · 2026-12-04

Encargo directo del creador: varios monitores físicos, central interactivo y secundarios con breves animaciones de diagnóstico en bucle. Reutilización de A-001 (CRT de loafbrr, CC0), A-006 (mesa de valsekamerplant, CC0) y A-003 (HomeVideo 0.9 de GGBotNet, CC0 1.0), con las fuentes, permisos de modificación/distribución/uso comercial y créditos ya registrados abajo. Los binarios originales se conservan; cambian las instancias, escala, disposición y materiales de pantalla.

**A-015 · Diagnósticos animados y ensamblaje del escritorio, versión 1:** autoría propia por código para ALABARDA, Codex, 2026-12-04. Fuentes editables: `scripts/world/hideout_workstation.gd` y `scripts/ui/diagnostic_display.gd`. Esquemas mecánicos, radar ficticio, gráficos y terminal de reposo dibujados y animados en Godot; soportes, teclado y cables propios. Sin imágenes, audio o geometría de terceros adicionales; no requiere atribución ni licencia externa nueva. Las tres imágenes del chat son referencias de composición/lenguaje visual, no texturas incorporadas: autor/URL/licencia no facilitados. No se copian sus personajes, marcas o diseños. Revisión visual del nuevo conjunto pendiente del creador; no convierte los assets previos en finales.

**Transferencia GitHub2026-11-23:** se incluyen también originales ya verificados de CRT, HomeVideo, industria CC BY4.0, oficina y brazos, más kit propio y muestras. No se editan sus bytes ni se aprueban como finales. Malorian/local_experiments, PSXAmmoBoxes y los originales Electronics con imágenes sin trazabilidad siguen excluidos. Inventario exacto en checkout_manifest.json y [guía de transferencia](GITHUB_TRANSFER.md). Esta actualización autoriza distribución únicamente dentro de los permisos documentados; no amplía licencias ambiguas.

**2026-11-22 · migración v2.1:** cero assets nuevos o modificados. No cambian licencias ni distribución. A-013/A-014 y señales HomeVideo aprobados en la referencia experimental por D-021; A-005 opcional local, A-009 excluido. Los estados previos inferiores son antecedentes fechados, no reapertura de aprobaciones. Verificación legal, técnica y visual siguen separadas.

Claude no tiene Blender/Godot; prepara referencias/registros, Codex valida importación/autoría cuando proceda y el creador estética. Reutilizar kit y muestras compatibles, no descargar por defecto. [Workflow](DEVELOPMENT_WORKFLOW.md). Nueva UI/animación se rige por [dos barras](HEALTH_ENERGY_CONTRACT.md), sin extracción F. Esta edición solo sincroniza documentación, sin alterar entradas históricas.

# ASSET_REGISTRY — H04 y antecedentes H03

**Aprobación manual H04 · 2026-11-22 · D-021:** A-013 (kit propio), A-014 (composición/materiales) y el uso de HomeVideo en señales obtienen **VISUALLY_APPROVED para la referencia experimental entregada**. Se acepta el conjunto de las muestras en ese contexto, sin convertir ningún modelo en final ni ampliar sus permisos. A-005 continúa exclusivamente local/opcional; A-009 continúa excluido. Las limitaciones de dimensiones/equipos no expresamente probados y de redistribución se conservan. Los estados pendientes inferiores son antecedentes de la entrega previa.

Preparación pública A-013: eliminada únicamente la carpeta personal del explorador de archivos almacenada en los `.blend`, usando Blender. Geometría/materiales/UV y GLB intactos; hashes de fuente actualizados en manifiesto. `build_kit.py` limpia ese estado antes de guardar; `sanitize_sources.py` verifica UV/conteos y que los GLB existentes no cambien. No se alteran los packs suministrados ni la referencia aprobada.

**Resultado técnico H04 · 2026-11-22:** A-013 y A-014 TECHNICALLY_VALIDATED / EXPERIMENTAL, VISUALLY_APPROVED pendiente. Pipeline Blender 4.5.3→GLB→Godot ejecutada, pivote/metros/UV/materiales comprobados. [Manifiesto de fuentes y exports](../resources/art_kit/manifest.json), [suite](evidence/h04/run_02/summary.json).

| Asset propio A-013 | Fuente editable | Export / conteo real |
|---|---|---|
| Armario de servicio | art_sources/h04/service_cabinet.blend | resources/art_kit/service_cabinet.glb · 248 tri |
| Panel modular | art_sources/h04/wall_panel.blend | resources/art_kit/wall_panel.glb · 104 tri |
| Caja de transporte ambiental | art_sources/h04/transit_case.blend | resources/art_kit/transit_case.glb · 124 tri |

Ocho instancias en sala: cuatro paneles, un armario, tres cajas. SHA-256 de blend/GLB y versión Blender en manifiesto; autoría original por código, sin imágenes/modelos externos. Geometría chamfer de un segmento, UV y materiales exportados; corrección de color sRGB→lineal en export. Superficie de ruido 64² propia añadida por instancia en Godot, sin editar GLB.

Cambios de muestras externas H04: roughness mínimo 0.78, metallic máximo 0.3; tintes moderados de escritorio y barril, reubicación industrial. Son adaptaciones de instancia, originales/selección binaria intactos. A-003 además se usa en dos señales físicas; texto a 40 px, viewport 320×128, filtro lineal para reducción. La aprobación D-020 se conserva para H03; **el uso/legibilidad en estas señales nuevas requiere revisión H04**. Créditos actualizados en THIRD_PARTY_NOTICES. A-005 sigue local opcional, A-009 excluido, A-008 rig separado.

## H04 autorizado · 2026-11-22 · registro previo de producción

El creador solicita comenzar H04 tras cerrar H1–H03. Se reutilizan A-001 CRT, A-003 HomeVideo, A-004 industria, A-006 escritorio y A-008 brazos desde la selección ya verificada. Los originales y sus texturas no se editan; armonización solo mediante materiales de instancia. A-005 conserva uso opcional local; A-009 sigue sustituido por cajas propias. Todos son muestras, no selección final.

- **A-013 · Kit industrial propio H04:** armario de servicio, panel modular y caja ambiental. Autoría nueva producida por Codex para este proyecto, sin geometría, imágenes ni marcas externas. Fuente reproducible `tools/art/build_kit.py`; fuente Blender en `art_sources/h04/`, export GLB en `resources/art_kit/`. Sin licencia de terceros ni atribución externa obligatoria. Pivotes al suelo, metros, transforms aplicados, UV y materiales incluidos. Estado inicial: EN PRODUCCIÓN; importación, presupuesto y revisión visual pendientes hasta ejecución.
- **A-014 · Materiales y composición H04:** texturas procedurales propias, paleta provisional compartida, luces de inspección y silueta estática. Se desarrolla la misma sala H03, sin nueva IA ni interacción. Parámetros en `resources/art_kit/lookdev.tres`; no límites artísticos finales.
- **T-002 · Blender portátil 4.5.3:** herramienta externa de autoría, GPL, obtenida del [servidor oficial](https://download.blender.org/release/Blender4.5/), comprobada contra SHA-256 oficial antes de ejecutar. No addon externo ni cambio del renderer. Ejecutable fuera del proyecto; la herramienta no se distribuye con el juego. Evidencia en `docs/evidence/h04/blender_download.json`.

**Cierre 2026-11-22, aprobado por el creador:** A-003 HomeVideo obtiene VISUALLY_APPROVED para legibilidad/preferencia en la muestra H03 (D-020); se mantiene como referencia preferida de terminales, sin selección final universal ni extensión automática al HUD. A-008: animación en cámara 4 con A confirmada manualmente; no se declara aprobado el diseño de un brazo definitivo. El laboratorio y perfil D-019 quedan aceptados para cerrar H03. Todos los modelos continúan EXPERIMENTALES y las licencias/restricciones conservan su alcance.

**2026-11-22 · D-019:** aprobado el perfil visual de la captura (nearest+mips, atmosférica, 1280×720, retro off, sombras on, niebla off), revisable en el futuro. Se modifica únicamente el valor inicial/restaurado de iluminación del laboratorio. Ningún binario/textura/modelo cambia; los assets siguen EXPERIMENTALES, sin selección final ni nuevas condiciones legales aprobadas.

## Revisión A-005 previa a incorporación local · 2026-11-22

El creador reitera que espera la Malorian equipada como prueba. Nueva consulta de la [fuente oficial Wildenza](https://wildenza.itch.io/psx-malorian-armscyberpunk): ficha CC0 y respuesta del autor que permite uso y modificación. Se corrige la cautela aplicada al experimento anterior: **LICENSE_VERIFIED para el archivo; uso experimental local autorizado**, sin aprobar el diseño para versión final ni afirmar resueltos derechos de terceros. El bloqueo de dependencia local de A-005 de la entrega inicial queda sustituido por este estado; publicación/distribución del modelo sigue excluida.

Destino experimental: `resources/local_experiments/malorian/`, FBX y dos PNG copiados del pack suministrado, originales intactos. Hashes en manifiesto local. Sin atribución obligatoria CC0; crédito voluntario Wildenza y URL retenidos. La muestra local es opcional: el repositorio público conserva un arma abstracta propia cuando no existe ese recurso. `.gitignore` y el empaquetador público excluyen toda la carpeta local_experiments. Importación y render local comprobados: el FBX aporta dos meshes, se selecciona el arma y se excluye la munición suelta; sus materiales importados no resolvían texturas, por lo que se asigna explícitamente `Malorian_Base.png` 128² a una copia de material. Escala normalizada a longitud 0.50 m de muestra, pivote centrado y yaw 170° para apuntar hacia delante; lámpara de inspección solo sobre viewmodel. Son ajustes experimentales, no dimensiones finales. Sin unión a los huesos de los brazos ni animación de equipar. No se implementan disparo/daño/recarga ni se sustituye H1. A-005 TECHNICALLY_VALIDATED local; VISUALLY_APPROVED pendiente.

A-011/A-012 modificados en esta revisión: cámara general frontal/más próxima, rótulos trasladados a UI externa, arma abstracta reducida para fallback público; shader con cuantización de 15 pasos, scanlines 0.10 y mezcla regulable 0–1 (0.70 inicial), comparación dividida opcional. Sin imágenes ni modelos externos nuevos. La UI propia se construye en GDScript y la fuente Godot mantiene controles legibles; panel HomeVideo oculto inicialmente y desplegable con F.

Los metadatos `.import` de las muestras públicas reflejan ahora la detección 3D realizada por Godot: mipmaps generados, compresión VRAM S3TC y normal map identificado en CRT. Se conservan esos ajustes en la publicación comprobada; los PNG/GLB/FBX fuente no cambian de bytes ni resolución. Son derivados del importador, no edición destructiva del pack.

Los apartados fechados 2026-11-21 inferiores conservan el estado inicial de esa entrega; para A-005 prevalece esta revisión.

**2026-11-21 · Inventario técnico/legal; revisión visual PENDING_APPROVAL.** Originales incorporados por el creador. H03 no descarga modelos, fuentes ni texturas. [Inventario completo por archivo](evidence/h03/assets_inventory.json): **638 archivos / 10 entradas / 30 grupos de duplicados exactos**, con hashes, formatos, glTF, materiales, texturas, rig y dependencias. La versión local se identifica por hash cuando no consta número de edición.

DISCOVERED, LICENSE_VERIFIED, TECHNICALLY_VALIDATED y VISUALLY_APPROVED son dimensiones distintas; BLOCKED identifica uso impedido. REJECTED no se aplica a ningún pack completo. UNVERIFIED indica ausencia de evidencia. **A-003 tiene aprobación visual limitada a la prueba H03; ningún modelo es un asset final aprobado.** Las tablas de inspección inferiores conservan sus datos de procedencia; el cierre de esta cabecera actualiza el estado manual.

## Packs detectados

Rutas de la segunda columna relativas a assets/. Consulta oficial: **2026-11-21**. [Atribuciones](../THIRD_PARTY_NOTICES.md).

| ID | Pack / ruta original | Autor y fuente oficial | Archivos reales | Licencia / evidencia | Uso y estado |
|---|---|---|---|---|---|
| A-001 | CRT_TV_VHS_fbx_gltx_blend_textures | [loafbrr](https://loafbrr.itch.io/crt-tv-asset) | 4 glTF, 4 FBX, 1 blend, 52 PNG, README | CC0; README y ficha. Versión del pack UNVERIFIED | LICENSE_VERIFIED; CRTTV glTF TECHNICALLY_VALIDATED. Electrónica/guarida, muestra experimental |
| A-002 | CRTVHS_GodotFiles | [loafbrr](https://loafbrr.itch.io/crt-tv-asset) | 4 glTF, 4 tscn, 5 material, 24 PNG, README | CC0; README. Versión UNVERIFIED | LICENSE_VERIFIED; escenas antiguas BLOCKED técnicamente. Preferir A-001 |
| A-003 | HomeVideo_Font_0_9 | [GGBotNet](https://ggbot.itch.io/home-video-font) | Regular/negrita en TTF/OTF/WOFF/WOFF2; License.txt y URL | CC0 1.0 Universal, texto local y ficha v0.9 | LICENSE_VERIFIED / TECHNICALLY_VALIDATED TTF regular. Candidata a terminal, no HUD global |
| A-004 | Industrial_exterior_v1 (1) | [godgoldfear](https://godgoldfear.itch.io/psx-industrial-environment-asset-pack) | Interior Industrial_exterior_v2: 1 FBX, 68 PNG | CC BY 4.0 International explícita en Asset license de ficha; versión local v2 por carpeta | LICENSE_VERIFIED / TECHNICALLY_VALIDATED FBX. Barril y ventilación experimentales |
| A-005 | Malorian | [Wildenza](https://wildenza.itch.io/psx-malorian-armscyberpunk) | 1 FBX, 2 PNG; versión UNVERIFIED | CC0 del autor del archivo; derechos del diseño derivado de Cyberpunk UNVERIFIED | DISCOVERED; BLOCKED dependencia/distribución. Referencia visual, nunca arma definitiva |
| A-006 | OFFICE | [valsekamerplant](https://valsekamerplant.itch.io/psx-style-opulent-office) | 180 GLB + 180 FBX alternativos, 21 JPG + 13 PNG | CC0 explícita en ficha; versión local exacta UNVERIFIED, web v1.4.2 | LICENSE_VERIFIED; escritorio desk1_weathered GLB TECHNICALLY_VALIDATED. Oficinas/guarida |
| A-007 | PSX Electronics Asset Pack | [Animimo Studios](https://animimostudios.itch.io/psx-electronics-asset-pack-free) | 1 GLB, 1 blend; 13 meshes / 1088 tri; versión UNVERIFIED | CC0 declarada; imágenes Pexels/Wikimedia según autor, trazabilidad individual UNVERIFIED | DISCOVERED técnico / LICENSE_VERIFIED declaración del autor. Reservado, sin duplicar electrónica en escena |
| A-008 | psx-first-person-arms-free-game-assets | [Drillimpact](https://drillimpact.itch.io/psx-first-person-arms-free) | Actual y Old Versions: 2 GLB, 2 FBX, 2 blend, 4 PNG | CC0 1.0 en ficha/devlog; versión web 1.1.0, revisión local por hash | LICENSE_VERIFIED / TECHNICALLY_VALIDATED GLB actual. Referencia de rig, no brazo cyborg final |
| A-009 | PSXAmmoBoxes | [Doctor_sci3nce](https://doctor-sci3nce.itch.io/psx-ammo-boxes) | 8 OBJ/MTL, 8 FBX, 25 PNG; versión UNVERIFIED | UNVERIFIED: etiqueta CC-BY sin versión frente a texto no comercial, compra para comercial y prohibición de redistribuir incluso modificados | DISCOVERED / BLOCKED licencia. Decoración bajo pared de armas, banco/estantería; nunca pickups |
| A-010 | CRTTVHS Preview.blend | loafbrr, procedencia A-001 por hash idéntico | 1 blend, 6.29 MB | Identidad binaria con blend de A-001; CC0 | DISCOVERED. Conservar sin importar. Función de preview inferida del nombre; interior Blender UNVERIFIED |

## Permisos, restricciones y organización

CC0 permite modificar/distribuir, también en un juego comercial, sin atribución obligatoria; se mantienen créditos voluntarios. No resuelve marcas ni derechos de terceros: [texto oficial](https://creativecommons.org/publicdomain/zero/1.0/). A-001/A-002/A-006/A-007 abrevian CC0; A-003/A-008 identifican CC0 1.0. No se inventa otra licencia. El permiso del archivo Malorian no demuestra derechos sobre el diseño: no se carga en el laboratorio.

A-004 permite modificación y distribución comercial bajo [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), con atribución, enlace e indicación de cambios en THIRD_PARTY_NOTICES. No se incorpora el paquete Unity de pago.

A-009 requiere aclaración del autor y, si procede, prueba de compra y términos aplicables. No constan. Se usan cajas propias abstractas, sin copiar marcas/diseños del pack. El uso ambiental pedido por el creador queda registrado; no cambia reserva infinita/cargadores/recarga.

- Originales intactos en assets/, excluidos de importación por assets/.gdignore añadido. Esto no autoriza a distribuir el repositorio completo.
- Selección única importable en resources/art_samples/: 74 archivos trazados en [manifiesto](../resources/art_samples/manifest.json). Separa fuentes intactas de dependencias entregables y evita importar FBX y GLB de un mismo modelo. PNG/JPG extraídos por Godot son derivados del importador.
- Ajustes de escala/material/orientación en instancias; no cambios destructivos de binarios. No existe categoría física de finales porque ninguno está aprobado.
- 29 grupos duplicados exactos entre packs CRT; FBX/glTF alternativos aunque no idénticos en bytes. El blend suelto es el trigésimo grupo. No se elimina nada.
- A-002 usa format=2, PoolByteArray y rutas res://CRTVHS ajenas: preparación antigua de Godot. Se elige glTF de A-001 sin conversión masiva.
- Nombre real del preview: **CRTTVHS Preview.blend**. Carpeta industrial exterior v1, contenido v2. Originales sin renombrar.

## Compatibilidad y adaptaciones observadas

Godot 4.7.2 / GL Compatibility / Windows. [Inspección importada](evidence/h03/imported_samples.json) y [VALIDATION](VALIDATION.md). Una muestra importada no certifica todo su pack.

| Muestra | Datos y adaptación real | Límites / trabajo pendiente |
|---|---|---|
| CRTTV glTF | 1662 tri; AABB local aprox. 0.65 × 0.55 × 1.02; texturas/materiales cargados, colocado sobre escritorio | Pantalla verde sin terminal interactivo; revisar escala/profundidad/densidad. Otros tres modelos no probados |
| Escritorio GLB | 236 tri; aprox. 2.21 × 0.89 × 1.09; textura embebida cargada, filtro por instancia | Desgaste más ruidoso que paneles propios; adaptar coherencia tras revisión H04 |
| Industrial FBX | ufbx integrado carga 78 MeshInstance3D; sin rig/animaciones. Solo Barrel_1 y Ventilation_1 en sala, eliminando transform de catálogo | Carpeta experimental Textures normalizada a textures por referencias FBX; original intacto. Modularidad, conectores/colisiones NOT_RUN |
| Brazos actuales GLB | 1176 tri, 52 huesos, 18 clips, textura 512²; esqueleto/animación comprobables. Escala 0.7 sobre peana, cámara 4 | Muestra de rig completa; ajuste ergonómico arma/brazos FPS pendiente. No robóticos: requieren diseño izquierdo original, geometría/materiales, pesos y animaciones propias |
| Brazos antiguos | Estático: 2248 tri, 50 joints, 11 clips | No importados; evitar duplicar versiones. Runtime NOT_RUN |
| HomeVideo | TTF regular 138264 bytes; glifos españoles sin fallback; 14/20/28 px lógicos, ventanas 1280×720 y 960×540 | 14 px y escalado 75% pierden limpieza; 20 px candidato, autor sugiere múltiplos de 20. Sin aprobación humana |
| PSXAmmoBoxes | Inspección OBJ/MTL y PNG; rutas Texture/Textures/textures; fuente indica atlas 240² | Importación/render/escala NOT_RUN por licencia; no presupuesto de resolución aprobado |
| Malorian | Fuente declara 822 tri, 128²/64²; PNG locales inventariados | Triángulos FBX no medidos en motor; escala/rig/brazos/render NOT_RUN por derechos pendientes |
| Electronics | GLB estático autocontenido, 13 meshes con transforms de catálogo | Sin importación runtime ni adaptación de densidad; no segunda selección por redundancia con CRT |

Blender no está resuelto en PATH ni en la ubicación habitual inspeccionada. No se instala. No se afirma haber abierto los blend. Se conserva el pipeline glTF/GLB/FBX probado. AABB/unidades del laboratorio no equivalen a escala artística aprobada.

## Recursos propios y dependencia de desarrollo

| ID | Recurso | Procedencia / derechos / cambios | Estado |
|---|---|---|---|
| A-011 | Primitivas, textura procedural 64², silueta, cajas y arma abstracta en scripts/art_reference/lab_world.gd | Generados por Codex para H03, sin material externo; no derivados de Malorian/PSXAmmoBoxes. Sin licencia externa atribuida | TECHNICALLY_VALIDATED; EXPERIMENTAL, visual pendiente |
| A-012 | resources/shaders/subtle_retro.gdshader | Propio: cuantización/líneas sutiles solo sobre 3D, apagado por defecto | Compilación gráfica y reversibilidad probadas; EXPERIMENTAL |
| T-001 | addons/gdUnit4 | Mike Schulze / Godot GdUnit Labs; [v6.2.3](https://github.com/godot-gdunit-labs/gdUnit4/tree/v6.2.3), MIT; LICENSE incluido; ZIP fijado por SHA-256 | Preflight positivo antes de integrar, sin plugin de editor activado |

H02/PRE-H03 no incorporaron packs por Codex. [Registro vacío de entrada](evidence/h03/asset_registry_before.txt). Reglas generales de AGENTS/ART_BIBLE vigentes.


## Reutilización de primitivas en la revisión B2 · 2026-12-01

`scripts/interaction/weapon_pickup.gd` instancia el modelo de cajas del catálogo existente `resources/weapons/*.tres` mediante `Weapon`, exclusivamente como vista en el suelo. No incorpora mallas, imágenes, fuentes ni audio externos. Conserva geometría/materiales/transformaciones del arma en mano. `TargetDummy` reutiliza sus cajas y aplica el mismo material de estado a cabeza/cuerpo; movimiento de prueba por código. No descarga recursos ni cambia permisos de assets previos. Presentación provisional, pendiente de revisión humana.

## D-037 — adaptación por código, 2026-12-02

Se reutilizan los modelos propios del catálogo de seis armas y sus clips existentes. Solo cambia el transform temporal de la instancia equipada durante contacto con geometría; se restaura el mount normal. Sin nuevos assets, descargas, cambios de malla/material/escala ni nuevas licencias. La aprobación global de B2 D-039 acepta la adaptación actual; los modelos/clips siguen provisionales, sin ampliar licencias ni aprobación de assets finales.

## Guarida B5 · reutilización · 2026-12-03

Sin descargas ni assets externos nuevos. La guarida (`scripts/world/hideout.gd`) reutiliza: panel de pared, armario de servicio y caja de transporte del kit H04 (A-013); el televisor CRT (A-001); la mesa `desk1_weathered` (A-006); una instancia de `Barrel_1` y otra de `Ventilation_1` de `IndustrialHorror_PS_like.fbx` (A-004, CC BY 4.0, atribución ya en THIRD_PARTY_NOTICES); y la fuente HomeVideo (A-003) en carteles y terminales. Los paquetes de entrega usan la caja A-013 escalada; el sobre USB, los pedestales de la vitrina y el piloto del timbre son primitivas generadas por código. El sonido del timbre es un tono sintetizado en código (`DeliveryBay.doorbell_stream()`), sin archivo de audio. Archivos originales sin modificar; solo instancias, escala, posición y materiales en tiempo de ejecución.

## Referencias visuales de Aimbot — D-038 · 2026-12-02

El creador adjunta en el chat tres imágenes: radar multicolor sobre fondo oscuro; composición técnica roja sobre gris/negro; personaje con esqueleto amarillo de segmentos. Son referencias de lenguaje visual, descritas en [ART_BIBLE](ART_BIBLE.md#aimbot-esqueleto-y-hud-de-escaneo--d-038), no assets incorporados. Autor, URL oficial y licencia de esas imágenes no facilitados/verificados; no se han descargado ni copiado al repositorio, ni se afirma permiso de redistribución o uso como textura. No hay ficheros locales de referencia que enlazar. La futura HUD/esqueleto tendrá producción propia o recursos con trazabilidad; cero modelos, imágenes, fuentes, shaders o audio nuevos en esta actualización documental.

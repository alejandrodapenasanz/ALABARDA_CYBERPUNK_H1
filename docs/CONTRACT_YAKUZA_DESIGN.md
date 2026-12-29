# Contrato Yakuza v2 — diseño · D-087

**Estado:** APROBADO por el creador el 2026-12-17, con las respuestas de §10 · rama `B6-B7`.
**Actualización D-100 (2026-12-24):** la historia y la estructura del contrato pasan a ser **YUBITSUME, cinco niveles** (§11). Prevalece §11 sobre §1, §2 y §5 donde choquen; el texto de la intro de §3 queda sustituido.
**Actualización D-101 (2026-12-26):** trama definitiva con club de striptease y hospital (§12). Prevalece §12 sobre la tabla de §11 donde choquen.

Sustituye el recorrido del contrato Yakuza de H19 (torre de tres plantas: oficinas, servidores y antesala). Se conservan sus sistemas. El juego conserva el contrato actual hasta que llegue la parte 5.

## 1. Decisiones del creador (2026-12-17)

- El contrato nuevo **sustituye** al actual y sigue siendo el único del MVP.
- Tiene una **intro y escenarios**. La intro es una **escena de cámara fija** en un despacho.
- **Escenario 1:** terma Yakuza de dos pisos. Piso 1: recepción, vestuario y baños. Piso 2: sala de seguridad y servidores. Al hackear los servidores se pasa al escenario 2.
- **Escenario 2:** oficina Yakuza de varias plantas, con el jefe final.
- **Escenario 3:** de momento no existe.
- Se entrega **por partes**, cada una con pruebas y capturas, y no se pasa a la siguiente sin el visto bueno del creador.

La captura que aportó el creador sirve solo de referencia de estructura: despacho, figura que da el encargo y cuadro de texto inferior. No se copian su arte, su texto ni su composición.

## 2. Recorrido

```
CONTRACTS (PC) → INTRO: despacho (cámara fija, texto)
              → ESC. 1 · TERMA
                   P1 recepción · vestuario · baños        [infiltración]
                   ── ascensor de servicio (solo sube, energía 150) ──
                   P2 seguridad · servidores → HACKEO      [sigilo/combate]
              ── transición: el hackeo revela el piso franco del jefe ──
              → ESC. 2 · OFICINA YAKUZA
                   P1 oficinas                            [infiltración]
                   P2 planta de combate                   [combate]
                   P3 antesala + arena del jefe           [jefe de dos fases]
              → victoria: pago, trofeos, guarida
```

Son cinco plantas jugables en lugar de tres. Para mantener el objetivo de 15–25 minutos (objetivo de diseño, sin medir), cada planta de la terma será más pequeña que las actuales.

## 3. Intro · el despacho

- **Espacio.** Despacho cerrado, casi a oscuras: paredes desconchadas, suelo de baldosa, una mesa de metal y madera y una puerta de ascensor al fondo. Sin ventanas iluminadas.
- **Luz.** Un único punto de luz, una lámpara colgante sobre la mesa con un cono estrecho y cálido. No hay luz ambiental que rellene: lo que no cae en el cono queda en negro o casi.
- **La figura.** Una persona sentada detrás de la mesa, de traje oscuro. El cono le ilumina las manos y el torso, y la cabeza queda por encima, en sombra: se le ve el cuerpo y nunca la cara. Se hace con primitivas propias (el NPC de `assets/NPC` está UNVERIFIED). Movimiento mínimo: respira y mueve una mano.
- **Cámara.** Fija, a la altura de los ojos del jugador sentado o de pie frente a la mesa. Sin arma ni manos en pantalla. HUD oculto.
- **Texto.** Cuadro inferior con el estilo del juego (HomeVideo, CRT del HUD). El texto aparece letra a letra; F o clic completa la línea y luego pasa a la siguiente. Esc abre la pausa, como siempre. Todo el texto en inglés (D-078).
- **Fin.** Tras la última línea, fundido a negro y el jugador aparece en la recepción de la terma.

**Texto vigente (D-100, aprobado por el creador):**

1. `Sit. You were recommended, and I do not like recommendations.`
2. `Kuroda took the clan last month. He hides behind his men like a fist hides a coin.`
3. `Four lieutenants. Four fingers. Cut them, one by one.`
4. `Start at the bathhouse in the harbour district. His shadows train there.`
5. `When the hand is open, go to the tower and take what is inside.`

**Retrato del contratista (D-100):** llamada de estilo códec. Abajo a la izquierda, un retrato cuadrado con marco, de la misma altura que el cuadro de texto: pantalla verde azulada oscura con líneas de barrido, silueta de cabeza y hombros y un «?» grande donde iría la cara. Parpadea mientras se escribe la línea. El cuadro de texto queda justo a su derecha.

El borrador anterior (D-087) se sustituye.

## 4. Escenario 1 · terma Yakuza

Estilo D-045: azulejo blanco y verde gastado, madera oscura, neones rotos, vapor y luz fluorescente. La estructura (paredes, piscinas, taquillas) es de primitivas; el mobiliario sale del pack OFFICE (A-006) con `OfficeProps` (D-088): mostrador y sillas de recepción, sofás de espera, sala de seguridad con escritorios, monitores y archivadores.

### Piso 1 · recepción, vestuario y baños (infiltración)

- **Recepción.** Mostrador, banco de espera, cortina noren a la entrada, un guardia en el mostrador y una cámara.
- **Vestuario.** Filas de taquillas que dan cobertura, un pasillo estrecho y patrulla de un guardia.
- **Baños.** Sala amplia con dos o tres piscinas y vapor. El vapor reduce el alcance de visión de los guardias dentro de esa zona: es una ruta de sigilo, a cambio de pasar cerca de ellos. Dos guardias sentados o de pie y uno que patrulla.
- **Salida.** Ascensor de servicio detrás de los baños. Solo sube y pone la energía a 150 sin curar (D-024/D-027).

### Piso 2 · sala de seguridad y servidores

- **Sala de seguridad.** Monitores de las cámaras y un guardia. Al neutralizarlo, F en el panel apaga las cámaras del piso. Es una ayuda opcional, no un requisito.
- **Servidores.** Pasillos de racks con más guardias que en el piso 1 y poca cobertura.
- **Hackeo.** F en el terminal central inicia una descarga de unos 12 s (valor provisional). Durante ella:
  - el jugador puede moverse, pero si se aleja más de 2,5 m del terminal, la descarga se pausa;
  - una barra en el HUD muestra el progreso;
  - la descarga hace ruido y atrae a los guardias cercanos.
- Al terminar aparece en pantalla, al estilo hacker, la dirección del piso franco, y se pasa al escenario 2.

## 5. Escenario 2 · oficina Yakuza

Se reutiliza la torre actual de H19/H20 con su jefe de dos fases, su arena y sus ascensores:

- **P1 oficinas:** como ahora, para infiltración.
- **P2:** sala de juego clandestina (mesas, máquinas y barra), con la misma función de combate que la actual sala de servidores, que repetiría el piso 2 de la terma.
- **P3 antesala y arena del jefe:** como ahora.

## 6. Reglas entre plantas y escenarios

- **Ascensores.** Solo suben y ponen la energía a 150 sin curar, en los dos escenarios.
- **Cambio de escenario.** Fundido y aparición en la entrada de la oficina, con la energía a 150 y sin curar, igual que un ascensor.
- **Alarma general.** Dentro de un edificio se arrastra a sus plantas (D-003). Al pasar de la terma a la oficina, el edificio nuevo empieza tranquilo. Aun así, el objetivo `NO GENERAL ALARM` cuenta para todo el contrato.
- **Muerte.** Reinicia el contrato desde el piso 1 de la terma (D-011) y conserva el progreso persistente. La intro se repite en cada intento y se puede saltar con una tecla.
- **Abandonar desde la pausa:** sin pago, como ahora.

## 7. Objetivos y pago

Los ids y las claves de guardado no cambian (D-078). Solo cambian el texto visible y la planta que mide cada objetivo:

| id | Nombre visible (propuesta) | Qué mide |
|---|---|---|
| `ghost_floor_1` | GHOST IN THE BATHHOUSE | Salir del piso 1 de la terma sin que ningún guardia entre en combate y sin que te detecte una cámara |
| `no_general_alarm` | NO GENERAL ALARM | Ninguna alarma general en todo el contrato |
| `floor_2_cleared` | FLOOR CLEARED | Todos los guardias de la planta de combate de la oficina abatidos antes de su ascensor |
| `boss_no_heal` | BOSS WITHOUT HEALING | Sin curar con E durante la pelea con el jefe |

El pago base y los bonus de `contract_yakuza.tres` se mantienen (valores provisionales). Como el contrato es más largo, se revisarán en el playtest. Se añade un quinto objetivo, «hackeo sin ser detectado», con id nuevo `hack_undetected` (nombre visible `CLEAN HACK`). Cuenta si ningún guardia entra en combate y ninguna cámara te ve mientras dura la descarga. Bonus provisional: 300.

## 8. Arte, assets y licencias

- **Greybox.** Primitivas propias con la paleta D-045, como las plantas actuales. No se incorpora ningún asset de terceros sin registrarlo antes en ASSET_REGISTRY.
- **Figura de la intro.** Propia, con primitivas. El NPC de `assets/NPC` (UNVERIFIED) no se usa salvo autorización del creador.
- **Vapor.** Partículas sencillas, sin ocultar amenazas a la vista del jugador (ART_BIBLE): el vapor dificulta que te vean los guardias, no que los veas tú.

## 9. Entrega por partes

| Parte | Contenido | Pruebas y evidencia |
|---|---|---|
| 1 | Este documento y D-087 | Revisión del creador |
| 2 | Intro: despacho, luz, figura, cuadro de texto y transición · **hecha, aprobación visual pendiente** ([resultados](../validation/B06/contract_v2_intro_20261217/TEST_RESULTS.md)) | Integración y capturas reales |
| 2b | Mobiliario del pack OFFICE (A-006) en la intro y en la torre (plantas 1 y 3) · **hecha, aprobación visual pendiente** (D-088, [resultados](../validation/B06/contract_office_pack_20261217/TEST_RESULTS.md)) | Integración y capturas reales |
| 3 | Terma P1: recepción, vestuario, baños, vapor y ascensor · **hecha, aprobación visual pendiente** (D-090, [resultados](../validation/B06/contract_bathhouse_20261217/TEST_RESULTS.md)). El contrato ya empieza en la terma y sigue por la torre (4 plantas) | Integración, sigilo y capturas |
| 4 | Terma P2: seguridad, servidores, hackeo y paso a la oficina | Integración, hackeo y capturas |
| 5 | Oficina: P2 nueva, objetivos con texto nuevo, pago, regresiones del contrato y documentación | Batería completa (las 13 + 4 + 4 + 2 pruebas actuales del contrato, adaptadas) |

Cada parte: estático, importación, unitarias, integración, arranque y sonda gráfica. Aprobación visual del creador antes de seguir.

## 10. Respuestas del creador (2026-12-17)

1. Texto de la intro y clan Kuroda: **sí**.
2. Planta 2 de la oficina: **sala de juego clandestina**.
3. La oficina **empieza tranquila**: la alarma de la terma no pasa.
4. Al morir, la intro **se repite y se puede saltar**.
5. Objetivo «hackeo sin ser detectado»: **sí**.
6. El vapor reduce la visión de los guardias: **sí, se prueba**.

## 11. Historia YUBITSUME y estructura en cinco niveles · D-100 (2026-12-24)

**Decisiones del creador:**

- El juego sale en Steam con **un contrato de cinco niveles**. Después, cada contrato nuevo es un **DLC de cinco niveles**.
- **Los contratos son independientes entre sí:** ni personajes ni trama compartidos. El contratista de este contrato no enlaza con otros.
- **El sigilo se mantiene** como pilar. Regla de diseño propuesta: el sigilo prepara y el tiroteo es el clímax. Cada nivel tiene una entrada donde el sigilo rinde y un momento ruidoso garantizado; cómo te hayas infiltrado decide cómo llegas a ese momento.
- Nivel 1 terma (inicio) y nivel 5 torre (final) ya existen. El detalle de cada nivel se decide después, uno a uno (por ejemplo, el vestuario de la terma).

**Hilo conductor: YUBITSUME (cortarse un dedo como penitencia yakuza).** El nuevo oyabun Kuroda es intocable mientras conserve su mano: cuatro lugartenientes, cada uno con un negocio. El contratista encarga cortar los dedos uno a uno; cuando la mano se abre, Kuroda (el pulgar) queda expuesto en la torre.

| Nivel | Escenario | Dedo (lugarteniente) | Negocio | Momento ruidoso | Pista al siguiente | El clan… |
|---|---|---|---|---|---|---|
| 1 | Terma | Maestro de la escuadra ninja | Información: el clan se reúne aquí | En el piso de arriba, **5 ninjas muy fuertes** (enemigo ninja ya hecho en el otro PC) | Al morir el maestro suena su teléfono: el gerente del casino pide los libros | …no sabe quién eres |
| 2 | Casino ilegal | El gerente, un jugador nato | Dinero | Cierre total: puertas blindadas, todo el casino contra ti | El dinero paga un cargamento que llega de madrugada al mercado de pescado | …sospecha |
| 3 | Mercado de pescado del puerto, de madrugada | «El Carnicero», contrabandista | Armas e implantes | Cámaras frigoríficas, atunes colgando, carretillas y grúas | El cargamento eran implantes militares para una clínica | …te tiende una emboscada |
| 4 | Clínica clandestina de implantes | El *wakagashira*, mano derecha de Kuroda, a medio convertir en cyborg | La fábrica de su ejército | Los cyborgs salen de las cápsulas; contrahackers que bloquean las ultis | El chip de su cráneo tiene los códigos de la torre | …se adapta a ti |
| 5 | Torre | Kuroda, el pulgar | El clan entero | Jefe de dos fases | — | …te espera |

**Recursos de la historia (propuestas, por aprobar al detallar cada nivel):**

- **El clan escala:** un tipo de enemigo nuevo por nivel, cada uno con su motivo en la historia (ninjas, matones del casino, pesados del puerto, cyborgs; todos juntos en la torre).
- **Kuroda habla desde el nivel 2** por megafonía, teléfonos o tragaperras, cada vez más nervioso.
- **Progreso visible:** en el tablón de contratos del PC, una mano con cada dedo cortado tachado en rojo.
- **Tono:** cine yakuza (violencia seca, jerarquía *oyabun–kobun*, *sakazuki*, tatuajes *irezumi* en la terma, santuario en la azotea de la torre) y ritmo de boomer shooter. Inspiración general, sin copiar obras concretas.

**Queda sustituido:** el casino como planta 2 de la torre (§5 y respuesta 2 de §10) pasa a ser el nivel 2 propio. El hackeo de los servidores de la terma (§4, piso 2) se revisa al detallar el nivel 1, porque ahora el piso de arriba es la pelea con los ninjas.

## 12. Trama definitiva · D-101 (2026-12-26)

**Decisión del creador:** los niveles son terma, casino, club de striptease, hospital y torre. Se mantienen el hilo YUBITSUME, la intro de §3 y los recursos de §11 (el clan escala, Kuroda habla desde el nivel 2, la mano tachada en el tablón, el tono). Sustituye en §11 el mercado de pescado (nivel 3) y la clínica (nivel 4).

**Premisa.** Hace un mes, Kuroda se hizo con el clan con un golpe interno. Es intocable mientras conserve la mano: cuatro lugartenientes, cada uno con un negocio que lo protege. Un contratista sin rostro encarga cortar los dedos uno a uno, en el orden del yubitsume real: del meñique al pulgar.

| Nivel | Escenario | Dedo · lugarteniente | Negocio | Sigilo | Momento ruidoso | Pista al siguiente | El clan… |
|---|---|---|---|---|---|---|---|
| 1 | Terma | Meñique · *Sensei Kage*, maestro de la escuadra de sombras | Protección e información: el clan se reúne y entrena aquí | Recepción, vestuario y baños con vapor; conversaciones del clan | Dojo de arriba: 5 ninjas y después Kage | Suena su teléfono: el gerente del casino tiene los libros listos | …no sabe quién eres |
| 2 | Casino ilegal | Anular · *Goro Saitō, «el Crupier»*, jugador nato con anillos de oro | Dinero: todo el clan cobra a través del casino | Entras como cliente por la sala de juego hasta la sala de recuento | Cierre total: persianas blindadas y todo el casino contra ti | Los libros muestran pagos al club Red Lotus por «servicios de archivo» | …sospecha |
| 3 | Club de striptease **Red Lotus** | Corazón · *Madame Ren*, dueña del club, la más lista de los cuatro | Chantaje: cámaras ocultas en los reservados VIP; controla a policías, jueces y médicos | Escenario, barra, camerinos y reservados; la música tapa los pasos y los neones delatan | Emboscada: el casino avisó; se va la luz, para la música y entran sus guardaespaldas | El archivo revela al director médico del hospital central comprado y una planta «cerrada por obras» | …te tiende una trampa |
| 4 | **Hospital** central, de noche | Índice · *wakagashira Ishida*, mano derecha de Kuroda, a medio convertir en cyborg | El ejército: el ala cerrada fabrica cyborgs con implantes militares | Urgencias y pasillos casi vacíos hasta el ala cerrada | Los cyborgs salen de las cápsulas; contrahackers bloquean las ultis; Ishida se levanta de la mesa de operaciones | El chip de su cráneo tiene los códigos de la torre | …se adapta a ti |
| 5 | Torre | Pulgar · Kuroda | El clan entero | — | Todos los tipos de enemigo juntos; jefe de dos fases en el santuario de la azotea | — | …te espera |

**Civiles.** En el club, bailarinas y clientes son civiles que huyen, no objetivos; en el hospital, el ala está cerrada y casi vacía. Tono de cine yakuza, nada explícito.

**Kuroda por megafonía (propuestas, en inglés):**

- Nivel 2, megafonía y tragaperras: `You cut a finger. Do you know how many hands I have?`
- Nivel 4: `Ishida was my son in all but blood.`

**Epílogo (giro).** Vuelta al despacho de la intro: misma luz, misma figura sin cara. Esta vez apoya la mano en el cono de luz y le faltan dedos. Es el antiguo oyabun al que Kuroda derrocó, que se cortó los dedos como penitencia ante él. Última línea (propuesta): `Now the hand is mine again.` Para sembrarlo, en la intro su mano puede mostrar ya un dedo de menos sin llamar la atención.

**Pendiente:** el detalle jugable de cada nivel, uno a uno, empezando por la terma.

## 13. Diseño jugable de los cinco niveles · D-107 (2026-12-29)

Cada nivel dura unos 30 minutos y tiene tres plantas (cuatro en la torre). Cada nivel es un checkpoint: la muerte reinicia el nivel actual, y el nivel superado se guarda. Hay puertas con dos soluciones (llave o hackeo), zonas públicas, set pieces y lugartenientes. El detalle por planta, los mapas y los principios están en [CONTRACT_LEVEL_DESIGN](CONTRACT_LEVEL_DESIGN.md). Esto resuelve el «pendiente» de §12.

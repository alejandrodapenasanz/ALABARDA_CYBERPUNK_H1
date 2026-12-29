# CONTRACT_LEVEL_DESIGN — Diseño de los cinco niveles del contrato YUBITSUME · D-107

**Estado:** greybox jugable (primitivas propias + mobiliario OFFICE A-006), 2026-12-29. Trama en [CONTRACT_YAKUZA_DESIGN §12](CONTRACT_YAKUZA_DESIGN.md). Código: `scripts/world/levels/` (un archivo por nivel) y el kit de nivel de `ContractFloor`.
**Todas las cifras (tiempos, enemigos, segundos de hackeo, vida de los arquetipos nuevos) son PROVISIONAL_VALUE / PENDING_PLAYTEST.** Los 30 minutos por nivel son el objetivo de diseño, no una medida: nadie ha jugado aún los niveles enteros.

## 1. Principios de diseño

1. **30 minutos = 3 plantas de unos 10 minutos.** La torre tiene 4 (vestíbulo, oficinas, servidores, jefe). Cada planta tiene un objetivo claro: llegar al ascensor o a la salida. Hay que superar una puerta o terminal y hay lecturas opcionales.
2. **Llegada con vista.** El jugador sale del ascensor de llegada (pared sur), mirando al norte hacia el hito principal de la planta: fuente, escenario, mesa de recepción. Los guardias de la entrada quedan fuera del primer cono de visión.
3. **Tres rutas por planta:** pública o social, sigilosa por servicio y frontal o ruidosa. Las paredes tienen varios huecos, así que las rutas forman **bucles**, no pasillos: se puede rodear a un guardia y volver atrás.
4. **Puertas con dos soluciones.** Cada puerta cerrada se abre con una **llave** o con un **hackeo**. La llave se encuentra explorando o la lleva un guardia, que la suelta al morir. El hackeo se mantiene a menos de 2,5 m y hace ruido cada 2,5 s. Nunca hay una sola forma de avanzar.
5. **Hitos y lectura.** Cada zona tiene un rótulo y un color propio para orientarse sin mapa: neón, carteles en inglés y luces de color.
6. **Exploración recompensada.** Hay 2 documentos de *intel* por planta (6 por nivel; en la torre, en el vestíbulo, las oficinas y los servidores). Cuentan la historia: las pistas que llevan al siguiente dedo y siembran el epílogo. En los callejones sin salida hay drug packs o intel.
7. **El sigilo prepara, el clímax es ruidoso.** Las dos primeras plantas de cada nivel premian el sigilo. La última termina en un **set piece**: cierre, emboscada o despertar, con oleadas y el teniente. El set piece no cuenta como alarma general (`ContractFloor.wave`), así que no rompe el objetivo de no alarma.
8. **Enseñar y después girar.** Cada nivel presenta una idea y la retuerce en su última planta:
   - terma: vapor → dojo cerrado;
   - casino: zona pública → cierre del cámara acorazada;
   - club: zona pública oscura → apagón;
   - hospital: enemigos nuevos → fábrica de ciborgs;
   - torre: todo junto.
9. **Tensión y descanso.** Tras cada pico (oleada, teniente) hay un tramo tranquilo. El ascensor recarga la energía a 150 entre plantas (D-027) y la muerte solo cuesta el nivel actual.
10. **Unos 25–35 enemigos por nivel**, más las oleadas del set piece. Las plantas de sigilo tienen 9–15 guardias, 1–5 cámaras y 1–3 paneles.

## 2. Estructura y checkpoint

- Las plantas se numeran de forma global del 1 al 16 (`ContractRun.LEVEL_FLOORS = [3, 3, 3, 3, 4]`):

  | Nivel | Plantas | Escenario |
  |---|---|---|
  | 1 | 1–3 | terma |
  | 2 | 4–6 | casino |
  | 3 | 7–9 | Red Lotus |
  | 4 | 10–12 | hospital |
  | 5 | 13–16 | torre |

- Cada intento construye **solo las plantas del nivel actual**.
- **Muerte = reiniciar el nivel actual** (sustituye a D-011 para el contrato). Se recarga la escena con `contract_session.level`. Las bajas, el tiempo, la alarma general y el fallo de fantasma de los niveles ya superados se conservan en `progress`.
- **Nivel superado = guardado:**
  - `SaveData.contracts.progress = {level, difficulty, general_alarm, ghost_failed, kills, seconds}`.
  - Desde el tablero se continúa otro día en el nivel siguiente, con la dificultad guardada.
  - Al completar el contrato se borra `progress`.
- **Salida del nivel:** en la última planta, una salida marcada en verde que solo se abre con el teniente muerto («cut the finger first»). En la torre, el jefe cierra el contrato como antes (H20).
- Las llaves (`ContractRun.keys`) y el intel valen solo para el intento del nivel.

## 3. Kit de nivel (ContractFloor)

| Pieza | Uso |
|---|---|
| `wall_x` / `wall_z` con huecos | Distribución de salas y bucles |
| `locked_door(name, …, key, label)` | Puerta que bloquea cuerpos, vista y balas; dintel hasta el techo |
| `key_pickup` / `key_on(enemy, key)` | Llave en una superficie / la suelta un guardia al morir |
| `hack(…, seconds, on_done)` | Terminal: mantener cerca; ruido periódico |
| `intel(…)` | Documento opcional (contador en el HUD, 6 por nivel) |
| `add_level_exit` | Salida del nivel; exige `target_down` |
| `trigger` | Área que dispara un set piece una sola vez |
| `wave` | Enemigos que ya cazan al jugador, sin alarma general |
| `shutter` / `set_shutters` | Persianas de acero de los cierres |
| `set_blackout` | Luces al 8 % y luces rojas de emergencia |
| `public_zone` | Con el arma guardada, guardias y cámaras no reaccionan (salvo en COMBAT) |
| `steam(…, factor, false)` | Zona que reduce la visión (vapor, penumbra de reservados, morgue) |
| `figure` | Civil decorativo, nunca objetivo |

**Arquetipos nuevos** (provisionales, a partir de los existentes):

| Arquetipo | Base / rasgo | Vida |
|---|---|---|
| `bouncer` | portero | — |
| `bodyguard` | escolta | — |
| `cyborg` | blindado y lento | — |
| `netrunner` | mientras vive, bloquea la ultimate a menos de 22 m (HUD «JAMMED») | — |
| `kage` | ninja | 420 |
| `saito` | — | 520 |
| `ren` | a distancia | 260 |
| `ishida` | — | 650 |

## 4. Nivel 1 · LA TERMA (meñique · Sensei Kage) · ~30 min

Idea: **el vapor esconde** (reduce la visión de los guardias). Giro: el dojo se cierra y aparecen cinco ninjas.

### Planta 1 · Sento (D-090 + D-107) · 8–10 min

Recepción, vestuarios y baños con vapor. La **tarjeta de personal** está en el estante de toallas y hace falta para el ascensor. Hay 2 intel: libro de cuentas y nota.

### Planta 2 · Servicio y seguridad (44 × 36) · 10 min

```
 N  [ALMACÉN ][SALA SEGURIDAD][ PUERTA DOJO ][TAQUILLAS CLAN]
    [  CALDERAS (vapor)  ]   pasillo   [ SANTUARIO ]
 S  [LAVANDERÍA][ COCINA ]  llegada  [ ...          ]
```

- **Rutas:** lavandería y calderas (vapor), cocina y pasillo, taquillas y santuario.
- **Puerta del dojo:** llave del jefe de seguridad (tank) o hackeo «SECURITY DOOR CONTROL» de 12 s.
- 10 enemigos, 2 cámaras, 2 paneles, 2 intel.

### Planta 3 · Dojo (44 × 40) · 10–12 min

Recorrido: genkan → sala de té, guardia y armería → patio con estanque koi → gran salón.

- **Set piece:** al entrar en el salón caen 3 persianas y los 5 ninjas arrodillados atacan. Con 3 caídos aparece **Kage**. Al morir Kage se abren las persianas.
- **Salida:** «ROOF STAIRS».
- 7 guardias fuera, 5 ninjas y Kage.

## 5. Nivel 2 · EL CASINO (anular · Goro Saitō) · ~30 min

Idea: **zona pública**. En la planta de juego eres un cliente mientras lleves el arma guardada. Giro: cierre de la cámara acorazada con oleadas.

### Planta 4 · Sala de juego (48 × 40) · 10 min

```
 N  [SEGURIDAD][ DESCANSO ][ASCENSOR][ JAULA CAJA (contadores) ]
    ===== pasillo de personal ===== [STAFF ONLY] ===== [CAJA]
    [TRAGAPERRAS]   [ MESAS · civiles ]          [ BARRA ]
    ------------------- ZONA PÚBLICA -------------------
 S  [GUARDARROPA]   [ VESTÍBULO · llegada ]   [ ASEOS ]
```

- **Puerta STAFF ONLY:** la abre la tarjeta del **jefe de sala** (bouncer que patrulla hasta los aseos: matarlo a solas allí es la jugada limpia) o el hackeo «CAGE LOCK» de 20 s junto a la jaula. Esa ruta entra por la caja y conecta con el pasillo por un hueco lateral.
- Cartel «PUBLIC AREA · KEEP YOUR WEAPON HOLSTERED».
- 11 enemigos, 2 cámaras, 2 intel: abrigo en el guardarropa y cuadrante de turnos.

### Planta 5 · Trastienda (44 × 36) · 10 min

- **Distribución:**
  - banda sur: salón VIP (civiles jugando), llegada, oficina de seguridad con el hackeo «CCTV LOOP», que apaga las cámaras;
  - banda media: almacén de efectivo (estanterías como cobertura), sala de recuento (contadores civiles) y sala del personal;
  - banda norte: puerta de la cámara acorazada.
- **Puerta de la cámara:** tarjeta del **jefe de recuento** (squishy que rodea las mesas) o «VAULT TIME LOCK» de 20 s.
- **Callejones con premio:** anexo de efectivo (intel de facturas al Red Lotus) y sala del generador.
- 10 enemigos, 3 cámaras.

### Planta 6 · Cámara acorazada · CIERRE (40 × 36) · 8–10 min

- **Distribución:** pasillo de entrada con persiana, salas de depósitos y oro a los lados, galerías laterales, salón de palés (cobertura) y despacho de Saitō entre dos cámaras selladas.
- **Set piece:** al entrar en el salón cae la persiana y se apagan las luces (rojas). Oleada 1 (3), después oleada 2 (4, con tank) y Saitō, que ya caza.
- Al morir Saitō se levantan las persianas, vuelve la luz y se abre la salida «PRIVATE ELEVATOR».
- Pista: pagos al Red Lotus.

## 6. Nivel 3 · RED LOTUS (corazón · Madame Ren) · ~30 min

Idea: zona pública **oscura y vigilada**. Los reservados en penumbra reducen la visión y las cámaras ocultas alimentan el archivo de Ren. Giro: **apagón y emboscada**. Tono D-101: sugerente, nunca explícito. Bailarinas y clientes son civiles decorativos.

### Planta 7 · Club (48 × 40) · 10 min

```
 N  [DESPACHO GERENTE][ALMACÉN]   [ BASTIDORES · ascensor ]
    ====[puerta trasera barra]===========[BACKSTAGE]=====
    [BARRA]  [DJ]  [ ESCENARIO + pasarela ]   [RESERVADOS
             [ PISTA (luces) ]                 en penumbra]
    ------------------- ZONA PÚBLICA -------------------
 S  [GUARDARROPA]   [ VESTÍBULO · llegada ]   [ ASEOS ]
```

- **Puerta BACKSTAGE:** pase que está en la mesa del gerente. Se llega por la puerta trasera de la barra, vigilada por un portero, después el almacén y luego el despacho.
- 9 enemigos, 2 cámaras, 2 intel.

### Planta 8 · Bastidores · OJOS EN TODAS PARTES (44 × 36) · 10 min

- **Distribución:**
  - camerinos (el de Madame Ren guarda el **código del ático**);
  - almacén de vestuario;
  - pasillo con cámaras;
  - utilería (cobertura);
  - sala de monitores;
  - salón VIP con tres reservados, cada uno con su cámara oculta.
- **Sala de monitores:** «MONITOR ROOM» de 12 s apaga las 5 cámaras.
- **Puerta del ático:** el código o «PENTHOUSE LOCK» de 18 s.
- 10 enemigos, 5 cámaras (la mayor densidad del juego), 2 intel.

### Planta 9 · Archivo · EMBOSCADA (40 × 36) · 8–10 min

- **Distribución:** vestíbulo, salón y terraza a los lados, sala de archivo con estanterías de cintas (cobertura alta), y despacho con la panic room.
- **Set piece:** al entrar en el archivo hay apagón y 6 escoltas por detrás. Cuando caen falla la cerradura de la panic room y **Ren** sale disparando.
- **Salida:** «FIRE ESCAPE».
- Pista: el director del hospital y el ala cerrada.

## 7. Nivel 4 · HOSPITAL CENTRAL (índice · wakagashira Ishida) · ~30 min

Idea: **enemigos nuevos**. Los ciborgs son blindados y lentos. Los netrunners bloquean la ultimate mientras vivan: hay que matarlos primero. Giro: la **fábrica** de ciborgs. Pacientes y personal son civiles decorativos.

### Planta 10 · Urgencias (48 × 40) · 10 min

- **Sala de espera:** zona pública con pacientes y mostrador.
- **Banda media:** triaje con boxes, pasillo con camillas y farmacia (drug packs).
- **Banda de personal:** sala de guardia, suministros y ascensor de servicio.
- **Ascensor de servicio:** exige la **tarjeta del médico**, que está en la mesilla de la sala de guardia.
- Primer ciborg delante del ascensor.
- 9 enemigos, 3 cámaras, 2 intel.

### Planta 11 · Plantas · EL ANILLO (44 × 36) · 10 min

```
 N  [QUIRÓFANO]  [VESTÍBULO ALA 4 ▣]  [MORGUE (penumbra)]
    ============== pasillo anular =================
 H  ║  [ARCHIVO ][DESPACHO DIRECTOR]  ║  H
 A  ║  [   CONTROL ENFERMERÍA     ]   ║  A
 B  ============== pasillo anular =================
 S  [LENCERÍA]        llegada        [FAMILIAS]
```

- Las habitaciones van a los lados. Las patrullas recorren el anillo en sentidos contrarios: es el bucle por excelencia.
- **Puerta del ala 4:** **tarjeta del director** (en su despacho) o «RECORDS ACCESS» de 14 s en el archivo, donde está el primer **netrunner**.
- 10 enemigos, 3 cámaras, 2 intel.

### Planta 12 · Ala cerrada · LA FÁBRICA (44 × 40) · 8–10 min

- **Distribución:** pasillo de descontaminación, laboratorios, sala de cápsulas (filas de tubos como cobertura) y quirófano tras una persiana cerrada.
- **Set piece:** al entrar en la sala se abren las cápsulas: 3 ciborgs, 2 netrunners y 1 escolta. Cuando caen se levanta la persiana e **Ishida** se baja de la mesa.
- **Salida:** «AMBULANCE BAY».
- Pista: el chip con los códigos de la torre.

## 8. Nivel 5 · LA TORRE KURODA (pulgar · jefe) · ~35 min

Idea: **todo junto**:
- zona pública;
- puertas con hackeo;
- ciborgs y netrunners;
- ninjas;
- el jefe de dos fases (H20).

### Planta 13 · Vestíbulo y garaje (48 × 40) · 10 min

- Se llega por el montacargas del garaje.
- **Ruta sigilosa:** la plaza pública (cola de visitantes) y el control con arcos detectores. La puerta del control se abre con «CHECKPOINT OVERRIDE», 12 s en la garita de seguridad.
- **Ruta ruidosa:** la rampa del garaje entra directamente en el ala este del atrio, entre coches, tank, ciborg y squishy.
- Atrio con fuente y estatua de Kuroda, pilares y netrunner.
- El ascensor ejecutivo exige los **TOWER CODES** del chip de Ishida, que el jugador ya lleva al empezar.
- 15 enemigos, 3 cámaras, 2 intel.

### Plantas 14–16

Oficinas (H19) más un netrunner, un ciborg y 2 intel. Servidores (combate) más un ciborg, un escolta y 2 intel. Antesala y jefe (H20).

## 9. Presupuesto de tiempo (objetivo, sin medir)

| Nivel | Planta 1 | Planta 2 | Planta 3 | (4) | Total |
|---|---|---|---|---|---|
| Terma | 8–10 | 10 | 10–12 | — | ~30 |
| Casino | 10 | 10 | 8–10 | — | ~30 |
| Red Lotus | 10 | 10 | 8–10 | — | ~30 |
| Hospital | 10 | 10 | 8–10 | — | ~30 |
| Torre | 10 | 8 | 7 | 8–10 | ~35 |

## 10. Verificación hecha y pendientes

- **Sonda de alcance de navegación:** desde el punto de aparición hasta cada terminal, puerta, enemigo y punto de patrulla de las 16 plantas. Resultado: todo alcanzable tras corregir el ninja de la terma y la camilla de la morgue. Los mapas cenitales se revisaron y se descartaron (D-098).
- **Pendiente:**
  - IA de civiles (huyen o no);
  - aspecto visual propio de cada teniente (ahora son cápsulas del arquetipo base);
  - música y neón animado;
  - epílogo (D-101);
  - medición real de los 30 minutos y del balance de los arquetipos nuevos.

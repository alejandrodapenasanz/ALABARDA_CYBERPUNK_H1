# GAME_DESIGN — reglas funcionales vigentes

**v1.0 · 2026-11-22.** Diseño aprobado/solicitado no significa implementado. B1 APPROVED e integrado en el juego normal (D-031); B2–B8 NOT_STARTED; migración aprobada por el creador 2026-11-23 (D-028). [Decisiones](DECISIONS.md), [arquitectura real](ARCHITECTURE.md).

## Combate y loadout [APROBADO]

- Tres armas cualesquiera, sin bloqueos por clase/categoría; selecciones antes del contrato.
- Ninja: katana, pistola silenciada, rifle silenciado con mira. Tanque: espada-sierra, revólver, escopeta doble cañón. Son identidades recomendadas, no restricciones.
- Munición de reserva infinita; cargadores y secuencias de recarga. Disparos/ataques se desbloquean por finalización de animación/estado de recuperación, no cadencias independientes sin animación.
- Escopeta: modo un cañón (clic izq.) y doble (clic dcho.). Katana: con clic derecho mantenido desvía balas y las rebota hacia la mira (D-033, sustituye el desvío automático). Mejoras físicas independientes de perks.

## Salud, energía y ultimates

Salud 0–100 y energía 0–150 independientes. Salud automática tras **5 s sin daño** a **5 HP/s**, sin energía; daño reinicia espera, muerto no regenera. E mantenida: **25 HP/s por 25 energía/s**, solo coste de HP recuperado, sin gasto a salud llena, termina al soltar/agotar energía/morir; daño no cancela si sobrevive. Manual activa pausa automática (provisional). **Sin energía pasiva** (D-027): la energía solo sube por bajas confirmadas del jugador, **+15 hasta 150**, y por ascensor; sin curación directa de HP. **Tasas, tiempos y pausa: PROVISIONAL_VALUE / PENDING_PLAYTEST.** F extracción SUPERSEDED. Ascensor: energía 150, HP intacto. Ultimate >=100 energía, consume toda; duración según energía anterior al consumo. [Contrato detallado](HEALTH_ENERGY_CONTRACT.md).

Duración ultimate **6 s a100 / 10 s a150**, interpolación lineal **PROVISIONAL_VALUE / PENDING_PLAYTEST**. Dead Eye (D-091): contorno blanco en los enemigos vivos; con arma de fuego, mundo al 10 %, jugador quieto, clic izquierdo marca (ilimitadas) y al acabar el tiempo o con Q dispara una vez a cada marca en ráfaga, sin gastar balas; con cuerpo a cuerpo o sin arma, mundo/IA/proyectiles al 50 % y jugador normal (D-009). Aimbot destaca cabezas visibles con asistencia intensa, respeta oclusión y requiere disparo manual. Overdrive potencia/cadencia firearms por animaciones. Una equipada; más energía solo duración, no potencia. [Contrato íntegro y remates pendientes](HEALTH_ENERGY_CONTRACT.md).

## Movimiento e inputs

WASD y dash WW/AA/SS/DD dentro de ventana configurable; cooldown, un dash por par, sin auto-repeat ni parejas mixtas. Disponible en todos los builds. 1/2/3 equipa slot, mismo equipado guarda, otro cambia directo. 1/2/3 son slots libres sin categoría (D-027), sin duplicados (D-033); un slot vacío no bloquea. R recarga, Q ultimate, clic derecho secundaria por arma (D-033). E siempre curación; interacción con F (D-027). Tabla única y casos [CONTROLS](CONTROLS.md). Q dash/R reset quedan únicamente en la fixture histórica `tests/fixtures/h1`; el juego actual en F5 usa doble toque.

## Muerte: presentación futura (D-029)

Petición expresa del creador, 2026-11-27: al morir, transición de primera a tercera persona; cámara que se aleja y sube un poco mostrando al protagonista tumbado en el suelo. Dirección aprobada para el futuro, no implementada en B1. La cámara B1 todavía permite mirar muerto; movimiento, dash, interacción y disparo se bloquean. No hay instrucción de bloquear ahora el ratón.

Distancia/tiempos, colisiones de cámara y técnica para mostrar el cuerpo quedan pendientes de concretar; no se presupone ragdoll ni animación específica. Registrar la dependencia de cuerpo completo y presentación en H19/H23 sin iniciar esos hitos. No cambia la política de derrota/progreso.

## Arma B1 frente a paredes (D-030)

Conservar posición, escala, encuadre y aspecto del arma; cuando toque la pared no puede atravesarla. BUG-B1-02 tiene fix técnico `1401e05`, encargado directamente a Codex: una envolvente física cubre el arma y sus poses de animación; el movimiento y el giro se detienen antes de penetrar. Al tocar una pared hay que apartarse o girar en dirección libre. El creador confirmó que funciona y aprobó B1 (D-031); la integración conserva este comportamiento. Reducir, desplazar, ocultar o superponer el arma sobre la pared no satisface el requisito.

## IA y sigilo [APROBADO]

- Los tres arquetipos patrullan; percepción visual/auditiva, sospecha, investigación, combate y búsqueda tras romper visión; enemigos conservan memoria de detección/última posición; pueden perder contacto y retornar al sigilo.
- Cámaras, alarmas y detección de cadáveres. Jefe Yakuza dos fases, shurikens, cambia patrón.
- Excepción D-003 revisada: una alarma general impide recuperar el sigilo durante el resto de ese intento. Antes de alarma general se conserva el retorno tras perder contacto.

### Alcance de alertas implementado en B3 (aceptación funcional D-041; valores provisionales)

- **Local (reversible):** una cámara que detecta del todo al jugador avisa a los enemigos a 14 m o menos de la cámara; un enemigo que entra en combate avisa a sus aliados a 12 m o menos; quien encuentra un cadáver avisa a sus aliados en ese radio. Los avisados investigan; si no encuentran nada, buscan y vuelven a patrullar con el nivel de alerta subido.
- **Alarma física:** la cámara arma su panel vinculado, o un guardia que puede dar la alarma (squishy o tirador; el tanque nunca) corre al panel libre más cercano tras entrar en combate o encontrar un cadáver. Un solo corredor a la vez; matarlo o bloquear su ruta evita la alarma. El panel tarda 3 s en dispararse y **F** lo neutraliza durante ese tiempo (también antes de que lo armen), apagando sus cámaras.
- **General (irreversible en el intento):** al dispararse el panel, todos los enemigos del sector saben dónde estaba el jugador, la detección pasa a ser inmediata y nunca vuelven a patrullar. El HUD muestra SIGILO · PERDIDO. Nada de esto se guarda: reintentar empieza con la seguridad limpia.
- Cámaras destruidas o neutralizadas no avisan; destruir una cámara no da energía y hace el ruido del arma usada.

## Progresión [APROBADO]

- Créditos única moneda, contrato Yakuza repetible con pago base y bonus por objetivos variados de sigilo/combate.
- Tres plantas (infiltración, combate, boss), ascensores entre plantas con recarga hasta 150, tiempo meta 15–25 min; dificultades fácil/normal/difícil.
- Derrota reinicia contrato, conserva compras/mejoras/firmware/trofeos. Al derrotar boss: trofeo + flag de shurikens futuro.
- Firmware en árbol con prerequisitos, créditos y sin límite comprado. Efectos activos solo al instalar USB, no al comprar (D-006 revisada); respec reembolsa y desactiva/retira perks reembolsadas. Mezcla estadísticas y efectos mecánicos.
- Guarida física, ordenador tienda/contratos, timbre, paquete transportable, montaje 3–4 interacciones, instalación USB, pared loadout, vitrina. Equipo inicial: katana, pistola silenciada y escopeta doble cañón.
- Guardado automático en compras, mejoras y final de contratos; estado persistente entre sesiones.

Ascensores dejan HP intacto. Bajas del jugador aportan energía una sola vez sin premio extra por arquetipo. No persistir daño/alertas del intento como progreso; política detallada de reinicio/guardado P-005. Firmware sigue instalación USB y respec, sin añadir efectos nuevos sobre las barras por intuición.

## Contrato Yakuza, jefe y pago — B6 (D-055) · valores provisionales

- **Entrada:** tablón CONTRATOS del ordenador de la guarida; se elige dificultad y se sale con al menos 1 arma (P-011). El contrato empieza en la planta 1 del siguiente intento.
- **Tres plantas:** 1 oficinas, pensada para infiltración (paneles y cámaras); 2 sala de servidores, pensada para combate; 3 antesala y arena del jefe. Cada planta termina en un ascensor que **solo sube** (P-013), recarga la energía a 150 y no cura. La alarma general se arrastra a las plantas siguientes (D-003). Morir reinicia el contrato en la planta 1.
- **Jefe:** se activa al cruzar la puerta de la arena. Fase 1 lanza abanicos y ráfagas de shurikens; al 50 % de vida hace una transición invulnerable breve y pasa a fase 2, más rápida, con abanicos más abiertos y una embestida con tajo. Todos los ataques se avisan antes (líneas, disco y visor). Los pilares sirven de cobertura.
- **Recompensa:** trofeos del contrato y del jefe en la vitrina y bandera de shurikens (arma futura, no jugable, D-010). No cura ni da HP.
- **Pago:** base por dificultad más bonus de los objetivos secundarios conseguidos en esa victoria (fantasma en planta 1, sin alarma general, planta 2 limpia, jefe sin curarte con E). Derrota o abandono pagan 0. Cada victoria nueva vuelve a pagar. Tras ganar se muestra el desglose y se vuelve a la guarida (8 s o F/ENTER).

## Pausa, opciones y accesibilidad básica — B7 (D-055)

- Esc pausa el mundo en cualquier momento salvo con el ordenador o el arsenal abiertos; el tiempo del contrato no corre en pausa.
- Abandonar el contrato desde la pausa no paga nada y lleva a la guarida; morir sigue reiniciando en la planta 1.
- Opciones guardadas aparte del progreso: sensibilidad, volumen, campo de visión, ventana/resolución, efecto PSX, ayuda en pantalla y rótulo del sonido del timbre. Teclado remapeable salvo Esc, F1, F10, INTRO y TAB; el ratón no se remapea.
- La primera vez la ayuda indica el camino: guarida → ordenador → contrato.

## Presentación y pendientes

GoldSrc-to-Early-Source Cyberpunk (D-045), familia Early-2000s Cyberpunk / Y2K Techno-Grunge: fidelidad ligeramente superior a Condition Zero e inferior a Source, detalle ambiental/CRT/herramientas/cableado, legibilidad y efectos sutiles opcionales según [ART_BIBLE](ART_BIBLE.md). Sin límites PS1, simplificación extrema ni nearest global. D-019/D-020/D-021 conservan su referencia experimental histórica aprobada, sin validar assets finales ni nuevas escenas D-045. HUD salud roja/energía azul con etiquetas y feedback distintos.

Balance, perks, compatibilidades/parry, niveles, economía, controles sin asignar, slots y remates: [DECISIONS](DECISIONS.md). Extracción F SUPERSEDED; no eliminar remates de combate sin decisión P-017. [Documento anterior íntegro](history/pre_pipeline_v2_1/docs/GAME_DESIGN.md) conserva fórmulas antiguas; no son requisitos actuales.


## Revisión funcional de B2 — D-034/D-035

El slot seleccionado persiste al guardar el arma. En la arena las seis armas están en el suelo: F equipa la recogida en ese slot; se mantienen rechazo de duplicados, estados ocupados y colisión con paredes. Las recogidas desaparecen tras el éxito; reiniciar F5 las repone. Es un dispositivo de prueba, no el arsenal persistente H18.

Aimbot puede mantener una cabeza visible y seguir su movimiento; apartar el ratón libera esa fijación sin cancelar la duración ni consumir más energía. La mira queda libre para acercarse a otro rombo y adquirir ese objetivo. Sin auto-fire, sin atravesar oclusión, sin obligar a matar al objetivo previo. Dead Eye conserva ralentización global y Overdrive sus efectos en armas de fuego.

Dos blancos de la arena se mueven lateralmente con el reloj de mundo; un tercero permanece fijo. Cabeza y cuerpo comparten HP y color vivo/derribado, no tienen reservas de vida separadas. D-035 deja crosshair y rombo mayor como recordatorios pendientes, junto al diseño visual final de ultimates.


## Armas frente a enemigos — D-036 · 2026-12-02

Por encargo del creador, el volumen visual del arma puede entrar en enemigos/blancos durante movimiento, giro, ataque y asistencia Aimbot. Su envolvente solo bloquea contra geometría del mundo; la cápsula del jugador sigue chocando con enemigos. Las hitboxes y el daño no cambian: solapar el modelo no da daño gratuito ni atraviesa paredes con disparos. Se conservan posición, escala, materiales y animaciones del arma. Cambio disponible para probar y revisable por el creador, no aprobación del lote.

## Giro junto a paredes — D-037 · 2026-12-02

El creador acepta adaptación temporal al contacto tras rechazar que el arma bloquee un giro de 360° con la espalda junto a una pared. La cámara queda libre; el arma puede recogerse/inclinarse de forma temporal para mantener sus mallas y poses de ataque/recarga fuera de la geometría. Recupera exactamente su mount habitual al disponer de espacio. No se modifica escala, material, modelos ni animaciones de ataque, ni se empuja al jugador para girar.

Esta excepción expresa sustituye la parte de D-030 que exigía encuadre fijo durante contacto. Fuera de contacto sigue vigente la pose aprobada; D-036 (arma atraviesa enemigos, cuerpo sólido) permanece. No hay disparo automático ni cambios de daño: el origen/dirección lógica sigue siendo la cámara y las paredes continúan bloqueando disparos. Presentación de la adaptación pendiente de retest del creador.

## Presentación futura de Aimbot — D-038 · 2026-12-02

Dirección expresamente solicitada: esqueleto superpuesto sobre enemigos visibles y HUD de escaneo informático durante Aimbot. Las paredes ocultan los trazos, también en cobertura parcial; no visión a través de obstáculos. Conserva cabeza visible para fijación, disparo manual y libertad de cambiar objetivo D-034. Descripción y pendientes en [ART_BIBLE](ART_BIBLE.md#aimbot-esqueleto-y-hud-de-escaneo--d-038). Se define la base visual para desarrollo posterior; no está implementada ni aprueba B2. Paleta, densidad, animaciones/audio y acabado siguen pendientes.

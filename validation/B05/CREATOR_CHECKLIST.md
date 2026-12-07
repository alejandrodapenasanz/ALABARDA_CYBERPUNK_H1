# Pruebas manuales B5 — para el creador (paso a paso)

## Revisión visual D-046 · assets colocados

Abrir este proyecto en B4-B5 y pulsar F5. Entrar por la puerta GUARIDA de la pared izquierda; revisar Retro Pc central con teclado y ratón y los cuatro CRT laterales durante 8 s. Confirmar escala, orientación, textura y paletas neón. F en el central abre el panel grande elegido; ESC vuelve al juego.

En una partida nueva, pulsar **2** para la pistola (en un guardado con loadout personalizado, usar su slot o equiparla en el arsenal). Revisar tamaño y pose; disparar y recargar con R. El silenciador usa metal oscuro porque su textura no venía en el pack. Los brazos/animaciones/sonidos Source no se han importado.

[Escritorio real](evidence/local_assets_20261204/graphics/front.png) · [Pistola real](evidence/local_assets_20261204/graphics/pistol_fps.png). Automáticas 170+182 y captura PASS sobre C `6770e87`; tu aprobación visual sigue pendiente. Los manuales B5 inferiores mantienen su alcance y estado.


**Revisión del escritorio · 2026-12-04 · C `a84fd34` (D-044):** abrir el proyecto de `C:/dev/ALABARDA_CYBERPUNK_H1` en `B4-B5`, F5, entrar por la puerta GUARIDA de la pared izquierda de la arena. En el escritorio comprobar cinco CRT, ver al menos un ciclo de 8 s (mano, cráneo, radar y señales), acercarse y rodear la mesa. F mirando al central abre el **panel grande conservado por tu elección**; ESC cierra y recupera FPS. Los laterales son decorativos. Confirmar composición, legibilidad y animaciones. Esto no sustituye M-01…M-07 ni aprueba automáticamente B5. [Captura real](evidence/workstation_20261204/graphics/front.png).

Hazlas cuando Codex confirme que las pruebas automáticas pasan. Van en orden: cada prueba parte de donde termina la anterior. Marca **OK** o **KO** en cada una; si es KO, escribe una línea con lo que pasó. Duración aproximada: 30–40 minutos.

## 0. Preparación (una sola vez)

### 0.1 Tener la rama correcta
1. En VS Code, abajo a la izquierda, debe poner **`B4-B5`**. Si pone otra cosa, en una terminal dentro de la carpeta del proyecto ejecuta `git checkout B4-B5`.
2. La carpeta del proyecto es `C:\Users\<tu usuario>\Documents\me\ALABARDA_CYBERPUNK_H1`.

### 0.2 Abrir el proyecto en Godot
1. Abre **Godot 4.7.2** y, en el Gestor de proyectos, haz doble clic en `ALABARDA // Cyberpunk` (o **Importar** → `project.godot`).
2. Espera a que termine la importación.
3. Lanza el juego con **F5** (botón ▶ «Ejecutar proyecto»). **No uses F6.**

### 0.3 Guardado: copia y empezar de cero
- F5 guarda en `%APPDATA%\Godot\app_userdata\ALABARDA -- Cyberpunk\saves\progress.json`. Pega esa ruta en la barra del Explorador.
- **Antes de nada, copia la carpeta `saves` a otro sitio.** B5 guarda con un formato nuevo (esquema 2) que B4 no sabe leer. Con la copia puedes volver a B4 con tu partida.
- **Empezar de cero** = cerrar el juego y mover fuera **todos** los archivos de `saves` (`progress.json`, `.bak`, `.tmp`, `.corrupt-N`). Al pulsar F5, la partida empieza con 2000 créditos.
- (Opcional) Si en vez de empezar de cero abres una partida de B4 con compras pendientes, al arrancar verás «ENTREGAS REPARADAS»: esas compras se convierten en paquetes que llegan a la puerta de la guarida.

### 0.4 Dónde está la guarida
Al pulsar F5 apareces en la parte de atrás de la arena, mirando al fondo.

```text
                    FONDO (norte) · blancos · puerta al sector
   ┌──────────────────────────────────────────────────────────┐
 G │                                                          │
 U ▒ ← PUERTA GUARIDA (pared izquierda, a media arena)         │
 A ▒                                                          │
 R │ [DIF] [ULT]   [armero]                                   │
 I │                                                          │
 D │  zona daño      armas en el suelo   TÚ                   │
 A │                                              (●) torreta │
   └──────────────────────────────────────────────────────────┘
   IZQUIERDA (oeste)        atrás (sur)          DERECHA (este)
```

- **La puerta:** una abertura en la **pared izquierda**, unos 12–14 m **más al fondo** que las consolas DIFICULTAD y ULTIMATES. Encima tiene el cartel flotante «GUARIDA ← / ordenador · arsenal · mesa».
- **Dentro de la guarida, entrando de frente:**

```text
                 ORDENADOR (pared derecha)
   ┌────────────────────────────────────────────┐
   │ VITRINA                            [cajas] │ ← zona de ENTREGAS (al entrar, a la derecha)
   │                                            ▒ ← ENTRADA (desde la arena)
   │ MESA DE MONTAJE                     timbre │
   │                                            │
   └────────────────────────────────────────────┘
                 ARSENAL (pared izquierda)
   (fondo)
```

- **La pared derecha (TERMINAL DE COMPRAS y ESTACIÓN USB) ya no tiene consolas:** B5 las sustituye por el ordenador y la mesa de la guarida. La torreta naranja sigue en la arena, pero **no alcanza la guarida**.

### 0.5 Cómo se usa una estación
1. Acércate (menos de 2,5 m) y mira la estación con el centro de la pantalla.
2. Arriba a la izquierda aparece en amarillo el aviso, por ejemplo **«F · ORDENADOR: compras, firmware y contratos»**.
3. Pulsa **F**. (**E** es solo curar.)

### 0.6 Dentro del ordenador o del arsenal
| Control | Hace |
|---|---|
| **Ratón** | Aparece el cursor. **Clic en una pestaña** la abre. **Clic en una línea** la elige (marca `>`) y **otro clic sobre ella** la confirma. La **rueda** mueve la selección |
| ↑ / ↓ (o W / S) | Mover la selección |
| ← / → (o A / D) | Cambiar de pestaña |
| **F** o Intro | Confirmar la línea elegida |
| **R** dos veces | Respec del firmware (pestaña FIRMWARE del ordenador) |
| **ESC** o TAB | Cerrar y volver a controlar al personaje |

Mientras está abierto, tu personaje no se mueve ni dispara, pero el juego no se pausa (en la guarida no hay peligro).

---

## 1. Recorrer la guarida (M-01)
**Inicio:** partida de cero (0.3).
1. Camina hacia la pared izquierda, deja atrás DIFICULTAD y ULTIMATES y busca la abertura con el cartel **GUARIDA ←** (0.4).
2. Entra. Debes reconocer sin ayuda: el **ORDENADOR** (CRT sobre una mesa, a la derecha), el **ARSENAL** (pared con armas, a la izquierda), la **MESA DE MONTAJE** y la **VITRINA** (pared del fondo), y los carteles **ENTREGAS / PUERTA** y **SALIDA → ENTRENAMIENTO** junto a la entrada.
3. Mira cada estación de cerca: aparece su aviso F.
4. Quédate unos 30 s dentro: la vida no baja (la torreta no llega).
5. Recorre los bordes de la sala: no te atascas ni atraviesas paredes. Sal por la misma puerta a la arena y vuelve a entrar.

¿Se entiende la sala de un vistazo? Anota cualquier cosa confusa (carteles, luz, tamaño).

- [ ] OK  - [ ] KO → ______

## 2. Ordenador: entrar, ratón y teclado, comprar y salir (M-02)
**Inicio:** dentro de la guarida, 2000 créditos.
1. **F** en el ORDENADOR: se abre el panel en la pestaña FIRMWARE y aparece el **cursor**. Mueve el ratón: la cámara **no** gira.
2. **Con el ratón:** clic en la pestaña **ARMAS**. Clic en **REVÓLVER (1000)** para elegirlo y **otro clic** para comprar → créditos **1000** y estado **EN CAMINO**.
3. **Con el teclado:** **→** hasta **MEJORAS**, baja hasta **CARGADOR RÁPIDO** (bloque REVÓLVER, 350) y pulsa **F** → créditos **650**.
4. Vuelve a **FIRMWARE** y compra **A1 RECARGA RÁPIDA** (300) → créditos **350**.
5. Pestaña **ENTREGAS:** las tres compras en orden de compra, con EN CAMINO o EN LA PUERTA. Pestaña **CONTRATOS:** «YAKUZA · TORRE DE TRES PLANTAS … NO DISPONIBLE · llega en B6».
6. **ESC:** el cursor desaparece y el ratón vuelve a mover la cámara.
7. Sal a la arena: en la pared derecha **ya no están** la TERMINAL DE COMPRAS ni la ESTACIÓN USB. Vuelve a la guarida.

- [ ] OK  - [ ] KO → ______

## 3. Timbre, transporte y montaje de un arma (M-03)
**Inicio:** final de la prueba 2 (tres compras hechas).
1. Mientras tanto suena el **timbre** («ding-dong») con el aviso **«♪ DING-DONG · PAQUETE EN LA PUERTA DE LA GUARIDA: …»**. Junto a la entrada, a la derecha, aparecen las **cajas** (el firmware es un sobre pequeño de USB). Llega uno cada pocos segundos.
2. Mira la caja **CARGADOR RÁPIDO** y pulsa **F** («F · RECOGER PAQUETE: …»). La llevas delante. Prueba a disparar y a pulsar 2: no pasa nada. **E** sí cura.
3. Llévala a la **MESA**, mírala y pulsa **F** → «CARGADOR RÁPIDO EN LA MESA · monta antes el arma REVÓLVER». Pulsa **F** otra vez en la mesa: la caja vuelve a tus manos. Mira al suelo y pulsa **F**: se queda en el suelo («PAQUETE EN EL SUELO…»).
4. Recoge la caja **REVÓLVER**, déjala en la mesa y pulsa **F** → paso **1/4 «ABRIR LA CAJA»**. Quédate al lado hasta «PASO 1/4 COMPLETADO · F para el siguiente».
5. Pulsa **F** (paso 2) y **aléjate más de 3 m** antes de que termine → «MONTAJE CANCELADO · pasos completados 1/4 (se conservan)».
6. **Cierra el juego** (cierra la ventana) y vuelve a pulsar F5. Entra en la guarida: el revólver **sigue en la mesa** y la mesa ofrece el paso siguiente (ENSAMBLAR EL CUERPO).
7. Termina los pasos (F en cada uno, sin alejarte) → «**REVÓLVER MONTADA · disponible en el ARSENAL**». En la pared del arsenal el revólver pasa a EN PROPIEDAD.

- [ ] OK  - [ ] KO → ______

## 4. Montar la mejora e instalar el USB (M-04)
**Inicio:** final de la prueba 3.
1. **F** en el ARSENAL → pestaña **SLOT 3** → elige **REVÓLVER** → ESC. Pulsa **3**, dispara 2–3 veces, pulsa **R** y fíjate en lo que dura la recarga. Haz lo mismo con la pistola (**2**).
2. Recoge **CARGADOR RÁPIDO** (está en el suelo; si cerraste el juego, junto a la entrada) y llévalo a la mesa. Haz sus **3 pasos** → «CARGADOR RÁPIDO INSTALADA · reiniciando intento». En un momento reapareces **en la entrada de la guarida**.
3. Recoge el **USB A1**, déjalo en la mesa y pulsa **F** → barra «> mount /dev/usb0 · install firmware [####------] …%». Quédate cerca hasta el 100 % → «FIRMWARE A1 INSTALADO · reiniciando intento».
4. Repite las recargas del paso 1: las dos son **más cortas**. Los créditos siguen en **350**.

- [ ] OK  - [ ] KO → ______

## 5. Interrupciones: morir con un paquete y cerrar el juego (M-05)
**Inicio:** final de la prueba 4 (350 créditos).
1. ORDENADOR → FIRMWARE → compra **R1 PASOS DE SEDA** (300) → créditos **50**. Espera el timbre.
2. Recoge el **USB R1** y, con él en las manos, sal a la arena y ve hacia la **torreta naranja** (esquina derecha de atrás). Deja que te mate (unos 25 s).
3. Tras reaparecer, vuelve a la guarida: el **USB R1 está otra vez junto a la entrada**.
4. Cierra el juego y vuelve a pulsar F5. En el ORDENADOR → ENTREGAS, R1 aparece **EN LA PUERTA**; créditos **50**.
5. Instala R1 en la mesa → reinicio en la guarida.

- [ ] OK  - [ ] KO → ______

## 6. Arsenal: tres armas, ultimate y firmware (M-06)
**Inicio:** final de la prueba 5 (revólver montado y en SLOT 3).
1. **F** en el ARSENAL. Pestañas **SLOT 1**, **SLOT 2**, **SLOT 3**, **ULTIMATE** y **FIRMWARE**.
2. **SLOT 3** pone «ahora: REVÓLVER». Ve a **SLOT 1** y elige **REVÓLVER** → «ya está en otro slot (sin duplicados)».
3. **SLOT 2:** elige **RIFLE SILENCIADO** (NO COMPRADA) → «no la tienes: cómprala en el ORDENADOR».
4. **SLOT 2:** elige **— VACÍO —** → el slot queda vacío. El pie indica «Armas en los slots: 2/3 · salir con menos de 3: PENDIENTE (P-011)».
5. **ULTIMATE:** elige **Aimbot** → «ULTIMATE EQUIPADA». **FIRMWARE:** lista A1 y R1, solo consulta.
6. **ESC.** Tecla **3** = revólver; tecla **2** no saca nada; con la energía a 100, **Q** activa Aimbot.
7. Cambia la dificultad en la arena (reinicia el intento) o muere, y después cierra y reabre el juego: el revólver en SLOT 3, el SLOT 2 vacío y Aimbot **se conservan**.
8. Para dejarlo como estaba: SLOT 2 → PISTOLA SILENCIADA; DIFICULTAD otra vez en NORMAL.

- [ ] OK  - [ ] KO → ______

## 7. Vitrina y vuelta al juego (M-07)
**Inicio:** cualquier partida.
1. **F** en la VITRINA → aviso con «SELLO DEL CONTRATO YAKUZA: BLOQUEADO · …», «TROFEO DEL JEFE YAKUZA: BLOQUEADO · …» y «SHURIKENS (arma futura, todavía no jugable): BLOQUEADO …». Los pedestales están **apagados**.
2. Sal a la arena. **F** en DIFICULTAD cambia y reinicia (déjala en NORMAL).
3. Recoge un arma del suelo con **F**. Entra en el sector norte: enemigos, sigilo y alarma como en B4.
4. Comprueba que **E** solo cura y nunca interactúa.

- [ ] OK  - [ ] KO → ______

---

## Decisiones que te pido (propuestas de Claude, ya implementadas así)
- **P-018:** los paquetes y los pasos completados sobreviven a morir, reiniciar y cerrar el juego; solo se pierde el paso en curso. ¿Aceptas?
- **P-019:** F recoge, F en la mesa deja, F en otro sitio suelta; con el paquete no se ataca. ¿Aceptas?
- **P-020:** con el ordenador o el arsenal abiertos el juego no se pausa. ¿Aceptas, o prefieres pausa?
- **P-021:** tiempos: llegada 4 s, paso 1,2 s, USB 2,5 s, cancelar a 3 m, 3 cajas en la puerta. ¿Valen como provisionales?
- **P-011 (sigue abierta):** ¿se podrá salir al contrato con menos de tres armas? (afecta a B6)

## Respuesta (copiar y rellenar)

```text
B5 · C 2fca678
M-01: El mouse me deja cambiar de menú superior (firmware armas mejoras entregas contratos), pero no me deja seleccionar diferentes opciones pasos de seda, hoja templada, etc
M-02 OK/KO:
M-03 OK/KO:
M-04 OK/KO:
M-05 OK/KO:
M-06 OK/KO:
M-07 OK/KO:
P-018 / P-019 / P-020 / P-021:
P-011:
Notas:
```

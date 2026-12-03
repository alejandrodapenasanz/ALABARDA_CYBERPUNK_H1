# Pruebas manuales B4 — para el creador (paso a paso)

Hazlas cuando Codex confirme que las pruebas automáticas pasan. Marca **OK** o **KO** en cada prueba; si es KO, escribe una línea con lo que pasó.

## 0. Preparación (una sola vez)

### 0.1 Tener la rama correcta
1. En VS Code, abajo a la izquierda, debe poner **`B4-B5`**. Si pone otra cosa, en una terminal dentro de la carpeta del proyecto ejecuta `git checkout B4-B5`.
2. La carpeta del proyecto es `C:\Users\<tu usuario>\Documents\me\ALABARDA_CYBERPUNK_H1`.

### 0.2 Abrir el proyecto en Godot
1. Abre **Godot 4.7.2** (`Godot_v4.7.2-stable_win64.exe`).
2. En el **Gestor de proyectos**, si `ALABARDA // Cyberpunk` ya está en la lista, haz doble clic sobre él. Si no está: **Importar** → selecciona el archivo `project.godot` de la carpeta anterior → **Importar y editar**.
3. Espera a que termine la barra de importación (la primera vez puede tardar un poco).
4. **No hace falta abrir ninguna escena a mano.** La escena principal es `scenes/main.tscn` (la arena de siempre). Se lanza con **F5** (o el botón ▶ «Ejecutar proyecto», arriba a la derecha). **No uses F6** («ejecutar escena actual»): solo funciona si tienes abierta precisamente `main.tscn`.

### 0.3 Dónde se guarda la partida y cómo empezar de cero
- F5 guarda en `%APPDATA%\Godot\app_userdata\ALABARDA -- Cyberpunk\saves\progress.json`. Pega esa ruta en la barra del Explorador de Windows para abrir la carpeta.
- **Empezar de cero** = cerrar el juego y borrar (o mover fuera) **todos** los archivos de esa carpeta `saves`: `progress.json`, `progress.json.bak` y cualquier `.tmp` o `.corrupt-N`. Al volver a pulsar F5, la partida empieza con 2000 créditos.
- Si la carpeta `saves` no existe, ya estás de cero: el juego no crea nada hasta tu primera compra o cambio de dificultad.

### 0.4 Orientarse en la arena (importante)
Al pulsar F5 apareces en la **parte de atrás de la arena, mirando hacia el fondo**. Delante, al fondo, tienes tres blancos (BLANCO 60, BLANCO 80, TANQUE) y a la derecha del muro del fondo la puerta al sector de enemigos.

```text
                FONDO (norte) · blancos · puerta al sector (fondo derecha)
   ┌──────────────────────────────────────────────────────────┐
   │                                                          │
   │                                                          │
   │                                          [USB]  ← ESTACIÓN USB
   │ [DIF] [ULT]   [armero]                                   │
   │                                         [TIENDA] ← TERMINAL DE COMPRAS
   │  zona daño      armas en el suelo   TÚ                   │
   │                                              (●) torreta │
   └──────────────────────────────────────────────────────────┘
   IZQUIERDA (oeste)        atrás (sur)          DERECHA (este)
```

- **Lo que buscas:** las consolas son **cajas pequeñas moradas encima de un pedestal gris oscuro**, a la altura de la cintura, con un **texto blanco flotando encima**.
  - **TERMINAL DE COMPRAS:** pegada a la **pared derecha**, casi a tu altura (unos 16 pasos a tu derecha, un poco hacia delante). Rótulo «TERMINAL DE COMPRAS / F · abrir».
  - **ESTACIÓN USB:** pegada a la misma pared derecha, unos 5 m **más hacia el fondo** que la terminal. Rótulo «ESTACIÓN USB / F · instalar firmware».
  - **DIFICULTAD:** en el lado **izquierdo**, la consola más pegada a la pared, junto a la de ULTIMATES. Rótulo «DIFICULTAD / F · cambiar».
- **Lo que NO es una terminal:** el **cilindro naranja** de la esquina derecha de atrás es la **torreta de pruebas** de la arena (B1). No se abre ni vende nada: te dispara bolas cuando estás a menos de 22 m.

### 0.5 Cómo se abre una consola
1. Camina hasta quedar **pegado al pedestal**: tiene que estar a menos de 2,5 m.
2. **Mira a la caja morada** con el centro de la pantalla.
3. Arriba a la izquierda, debajo de las barras de vida y energía, aparece en amarillo, por ejemplo, **«F · TERMINAL DE COMPRAS (provisional)»**. Si no aparece, acércate más o apunta mejor.
4. Pulsa **F** (no E: E es curar).

### 0.6 Dentro de la terminal (solo teclado)
| Tecla | Hace |
|---|---|
| ↑ / ↓ (o W / S) | Mover la selección (la línea marcada con `>`) |
| ← / → (o A / D) | Cambiar de pestaña: **FIRMWARE**, **ARMAS**, **MEJORAS** (la activa va entre corchetes arriba) |
| **F** o Intro | Comprar o instalar la línea seleccionada |
| **R** dos veces | Respec: devolver todo el firmware (solo en la pestaña FIRMWARE) |
| **ESC** o TAB | Cerrar |

- **Arriba:** el panel muestra los **CRÉDITOS**.
- **Abajo:** el resultado de la última acción.
- **Mientras está abierto, no te mueves:** las teclas no llegan al juego.
- **En el HUD,** arriba a la derecha, verás siempre `CRÉDITOS … | DIFICULTAD …`.

> ⚠ **Aviso:** la terminal y la estación USB están dentro del alcance de la torreta naranja. Mientras tienes la terminal abierta te sigue disparando: 8 de vida cada 2 s, unos 25 s hasta morir. Haz cada prueba sin entretenerte. Si la vida baja mucho, pulsa ESC y aléjate hacia la izquierda hasta que deje de dispararte; la vida se recupera sola tras 5 s sin daño. Es un fallo de colocación conocido, pendiente de que decidas si se mueven las consolas.

---

## 1. Comprar (M-01)
**Inicio:** partida de cero (0.3); el HUD dice `CRÉDITOS 2000 | DIFICULTAD NORMAL`.
1. Abre la **TERMINAL DE COMPRAS** (0.4 y 0.5). Se abre en la pestaña **FIRMWARE**, con la primera línea **R1 PASOS DE SEDA** seleccionada.
2. Pulsa **F** → abajo: «R1 COMPRADO · instálalo en la ESTACIÓN USB». Créditos **1700**. Las líneas R2 y R4 cambian de BLOQUEADO a DISPONIBLE.
3. Pulsa **F** otra vez sobre R1 → «YA COMPRADO»; los créditos siguen en 1700.
4. Pulsa **→** una vez: pestaña **ARMAS**. Katana, pistola silenciada y escopeta doble aparecen **EN PROPIEDAD** y no se pueden seleccionar. Baja con **↓** hasta **REVÓLVER (1000 cr)** y pulsa **F** → PENDIENTE DE ENTREGA, créditos **700**. Pulsa **F** otra vez → YA COMPRADO.
5. Pulsa **→**: pestaña **MEJORAS**. Las de RIFLE SILENCIADO y ESPADA-SIERRA ponen «(necesitas el arma)» / NECESITA EL ARMA. Selecciona una y pulsa F → «NECESITAS EL ARMA», sin cobro.
6. Baja hasta **CARGADOR RÁPIDO** (bloque REVÓLVER, 350) y pulsa **F** → créditos **350**. Selecciona **CAÑÓN PESADO** (450) y pulsa F → CRÉDITOS INSUFICIENTES.
7. **ESC**. Puedes moverte otra vez; el intento no se reinicia. Pulsa 1, 2 y 3: siguen siendo katana, pistola y escopeta (comprar no entrega el arma; eso será H17).

- [ ] OK  - [ ] KO → ______

## 2. Instalar firmware en la estación USB (M-02)
**Inicio:** partida de cero.
1. Pulsa **2** (pistola), dispara 3–4 veces contra un blanco y pulsa **R**: fíjate en cuánto tarda la recarga.
2. Abre la TERMINAL DE COMPRAS, pestaña FIRMWARE. Baja hasta **A1 RECARGA RÁPIDA** y pulsa F; después **A2 ESTABILIZADOR** y pulsa F. Créditos **1200**. Pulsa ESC: el intento no se reinicia y la recarga sigue igual (comprar no activa).
3. Camina unos 5 m hacia el fondo, pegado a la pared derecha, hasta la **ESTACIÓN USB** y ábrela con F. Lista: «A1 … F · INSTALAR» y «A2 … instala antes A1».
4. Selecciona **A2** y pulsa F → «INSTALA ANTES SUS REQUISITOS». Selecciona **A1** y pulsa F → «A1 INSTALADO».
5. Pulsa **ESC** → mensaje «FIRMWARE ACTUALIZADO · reiniciando intento» y, en un segundo, vuelves al punto de inicio.
6. Repite el paso 1: la recarga es claramente **más corta**.
7. (Opcional) Instala también **A2** en la estación USB y cierra: tras el reinicio, la escopeta (3) dispersa menos los perdigones.

- [ ] OK  - [ ] KO → ______

## 3. Respec (M-03)
**Inicio:** donde acabó la prueba 2 (A1 y A2 comprados).
1. Anota los créditos del HUD.
2. Abre la TERMINAL DE COMPRAS (pestaña FIRMWARE) y pulsa **R** → abajo: «RESPEC: pulsa R otra vez para reembolsar 800 cr…».
3. Pulsa **R** otra vez → «RESPEC COMPLETO · +800 cr». Los créditos suben exactamente 800 y todo el firmware vuelve a DISPONIBLE o BLOQUEADO.
4. **ESC** → el intento se reinicia. La recarga de la pistola vuelve a durar lo de siempre.
5. Abre la terminal otra vez y pulsa R dos veces → «NADA QUE REEMBOLSAR».

- [ ] OK  - [ ] KO → ______

## 4. Cerrar, reabrir y guardado dañado (M-04)
**Inicio:** partida de cero.
1. En la TERMINAL DE COMPRAS (FIRMWARE), compra **R1** (quedan 1700) y luego **S1 FIRMA FRÍA** (quedan **1400**). ESC.
2. Cierra el juego: cierra la ventana o pulsa ■ «Detener» en el editor.
3. Pulsa **F5** otra vez: el HUD dice **1400** y en la terminal R1 y S1 aparecen COMPRADO · USB PENDIENTE.
4. Cierra el juego. Abre la carpeta `saves` (0.3), abre `progress.json` con el Bloc de notas, **borra todo, escribe cualquier cosa** (por ejemplo «hola») y guarda.
5. Pulsa **F5**: durante unos segundos el HUD dice «ARCHIVO DAÑADO CONSERVADO…» y «GUARDADO RECUPERADO DESDE BAK». Los créditos son **1700**: es la copia anterior, de antes de comprar S1.
6. En la carpeta `saves` sigue tu archivo estropeado, renombrado `progress.json.corrupt-1`. El juego nunca lo borra.

- [ ] OK  - [ ] KO → ______

## 5. Dificultad (M-05)
**Inicio:** cualquier partida.
1. Anota los créditos. Ve al lado **izquierdo** de la arena, a la consola **DIFICULTAD**, mírala y pulsa **F** → «DIFICULTAD DIFÍCIL · reiniciando intento». Tras el reinicio, el HUD dice `DIFICULTAD DIFÍCIL`.
2. Entra en el sector por la puerta del fondo a la derecha. Los enemigos aguantan más (a un squishy le hace falta un disparo de pistola más) y te detectan antes.
3. Vuelve y pulsa **F** en DIFICULTAD dos veces más, comprobando el HUD tras cada reinicio: **FÁCIL** y después **NORMAL**.
4. Cierra y vuelve a pulsar F5: se conserva la última dificultad. Los créditos no cambian en ningún momento.

- [ ] OK  - [ ] KO → ______

## 6. Morir y reintentar (M-06)
**Inicio:** con alguna compra y un firmware instalado (por ejemplo, tras la prueba 2).
1. Anota los créditos y lo que muestra la terminal.
2. Entra en el sector (puerta del fondo a la derecha), mata a un enemigo, deja que salte la alarma general y déjate matar.
3. Tras la recarga: mismos créditos y compras; el firmware sigue activo; los enemigos están vivos, sin cadáveres ni alarma (HUD `SIGILO · OCULTO`).

- [ ] OK  - [ ] KO → ______

---

**Respuesta (cópiala y rellénala):**

```text
B4 manual · SHA probado: ______ · fecha: ______
M-01 comprar: OK/KO —
M-02 USB: OK/KO —
M-03 respec: OK/KO —
M-04 cerrar/reabrir y guardado dañado: OK/KO —
M-05 dificultad: OK/KO —
M-06 morir/reintentar: OK/KO —
Valores provisionales (perks, precios, dificultad): aceptar / cambiar —
¿Mover terminal y estación USB fuera del alcance de la torreta?: sí/no
¿Apruebas B4?: sí/no
```

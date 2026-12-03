# Pruebas manuales B4 — para el creador

Hazlas cuando Codex confirme que las automáticas pasan, con la rama `B4-B5` en el commit indicado en [TEST_HANDOFF](TEST_HANDOFF.md).

**Cómo abrir el juego para estas pruebas.** Usa una ranura de guardado aparte, para no mezclar estas pruebas con tu partida normal (`progress.json`). En PowerShell, desde la carpeta del proyecto:

```text
& "<ruta>\Godot_v4.7.2-stable_win64.exe" --path . -- --save-slot=manual_b4
```

- **Guardado de prueba:** `%APPDATA%\Godot\app_userdata\ALABARDA -- Cyberpunk\saves\manual_b4.json`.
- **Empezar de cero:** cierra el juego y borra `manual_b4.json` y sus `.bak`, `.tmp` y `.corrupt-N`.
- **F5 desde el editor también funciona,** pero usa la ranura normal `progress.json`.

**Controles nuevos (todo provisional hasta la guarida H16 y el USB físico H17).** **F** sobre las consolas de la arena:
- **DIFICULTAD:** oeste, junto a ULTIMATES.
- **TERMINAL DE COMPRAS** y **ESTACIÓN USB:** pared este.

Dentro de la terminal:
- ↑/↓ o W/S eligen.
- ←/→ o A/D cambian de pestaña (FIRMWARE, ARMAS, MEJORAS).
- **F** o Intro confirman.
- **R dos veces** hace el respec (pestaña FIRMWARE).
- **ESC** o TAB cierran.

Mientras la terminal está abierta, el mundo no recibe teclas. Arriba a la derecha, el HUD muestra `CRÉDITOS … | DIFICULTAD …`.

Marca **OK** o **KO** en cada prueba; si es KO, escribe una línea con lo que pasó.

## 1. Comprar (M-01)
Partida nueva: `CRÉDITOS 2000 | DIFICULTAD NORMAL`.
1. F en TERMINAL DE COMPRAS. En FIRMWARE, F sobre R1 → «R1 COMPRADO», 1700 créditos; R2 y R4 pasan de BLOQUEADO a DISPONIBLE.
2. F otra vez sobre R1 → «YA COMPRADO», sin cobrar.
3. Pestaña ARMAS: katana, pistola y escopeta aparecen EN PROPIEDAD. Baja a REVÓLVER (1000) y pulsa F → PENDIENTE DE ENTREGA, 700 créditos. F otra vez → YA COMPRADO.
4. Pestaña MEJORAS: las del rifle y la espada-sierra dicen NECESITA EL ARMA y no se pueden comprar. Compra CARGADOR RÁPIDO del revólver (350) → 350 créditos. CAÑÓN PESADO (450) → CRÉDITOS INSUFICIENTES.
5. ESC: el intento no se reinicia; 1/2/3 siguen siendo katana, pistola y escopeta (comprar no entrega el arma; eso es H17).

- [ ] OK  - [ ] KO → ______

## 2. Instalar firmware en la estación USB (M-02)
Partida nueva.
1. Con la pistola (2), dispara unos tiros y recarga (R). Fíjate en lo que tarda.
2. En la terminal, compra A1 y A2 y cierra: nada cambia todavía (comprar no activa).
3. F en ESTACIÓN USB: A1 «F · INSTALAR», A2 «instala antes A1». F sobre A2 → INSTALA ANTES SUS REQUISITOS. F sobre A1 → A1 INSTALADO.
4. ESC → «FIRMWARE ACTUALIZADO» y el intento se reinicia. La recarga de la pistola ahora es más corta.
5. (Opcional) Instala también A2: tras el reinicio, la escopeta dispersa menos.

- [ ] OK  - [ ] KO → ______

## 3. Respec (M-03)
Sigue desde la prueba 2.
1. Anota los créditos. En la terminal, pestaña FIRMWARE, pulsa R: aviso con el importe (800 si compraste A1 y A2).
2. Pulsa R otra vez: «RESPEC COMPLETO · +800 cr». Los créditos suben exactamente eso y todo el firmware vuelve a estar sin comprar.
3. ESC: el intento se reinicia y la recarga vuelve a la duración de siempre.
4. Otra vez R dos veces: «NADA QUE REEMBOLSAR».

- [ ] OK  - [ ] KO → ______

## 4. Cerrar, reabrir y guardado dañado (M-04)
Partida nueva.
1. Compra R1 y S1 (quedan 1400). Cierra el juego y vuelve a abrirlo con el mismo comando: 1400 créditos, R1 y S1 comprados.
2. Cierra el juego. Abre `manual_b4.json` con el Bloc de notas, borra todo, escribe cualquier cosa y guarda.
3. Abre el juego: durante unos segundos el HUD dice ARCHIVO DAÑADO CONSERVADO y GUARDADO RECUPERADO DESDE BAK. Hay 1700 créditos: el estado de la copia anterior, antes de comprar S1.
4. En la carpeta sigue tu archivo estropeado como `manual_b4.json.corrupt-1`; el juego nunca lo borra.

- [ ] OK  - [ ] KO → ______

## 5. Dificultad (M-05)
1. Anota los créditos. F en la consola DIFICULTAD: pasa a DIFÍCIL y el intento se reinicia.
2. En el sector norte, los enemigos aguantan más (un squishy necesita un disparo de pistola más) y te detectan antes.
3. Pulsa F dos veces más: FÁCIL y después NORMAL. Comprueba el HUD tras cada reinicio.
4. Cierra y reabre: se conserva la última dificultad. Los créditos no cambian en ningún momento.

- [ ] OK  - [ ] KO → ______

## 6. Morir y reintentar (M-06)
Con alguna compra y un firmware instalado (por ejemplo, tras la prueba 2):
1. Anota los créditos y lo que muestra la terminal.
2. Entra al sector, mata a un enemigo, provoca la alarma general y déjate matar.
3. Tras la recarga: mismos créditos y compras; el firmware sigue activo; los enemigos están vivos, sin cadáveres ni alarma (`SIGILO · OCULTO`).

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
¿Apruebas B4?: sí/no
```

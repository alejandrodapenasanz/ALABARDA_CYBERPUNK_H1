# Pruebas manuales B2 — para el creador

Hazlas cuando Codex confirme que las automáticas pasan. Rama `B2` actualizada, Godot 4.7.2, abre `project.godot` y pulsa **F5**.

**Controles:** WASD · doble toque dash · Shift · Espacio · ratón · **clic** atacar · **clic derecho** secundaria (rifle: mira; escopeta: 2 cañones; katana: guardia) · **1/2/3** slots (repetir = guardar) · **R** recargar · **E** mantener = curar · **Q** ultimate · **F** interactuar.
En la arena hay tres consolas con F: la original, el **ARMERO** (cambia el arma del slot activo) y la de **ULTIMATES** (cambia la equipada). Arriba a la izquierda: barra roja de salud, barra azul de energía, estado, slots y ultimate.

Marca **OK** o **KO** en cada prueba; si es KO, escribe una línea con lo que pasó.

## 1. Slots y armero (M-01)
1. Empiezas con la pistola (slot 2). Pulsa 2: se guarda. Pulsa 2 otra vez: se saca.
2. Pulsa 1 (katana) y luego 3 (escopeta): cambia directo, sin quedarte desarmado.
3. Ve al ARMERO y pulsa F varias veces: cambia el arma del slot activo, sin repetir nunca un arma que ya esté en otro slot.
4. Pégate a una pared con la pistola y pulsa 3: debería salir "SIN ESPACIO PARA SACAR EL ARMA".

- [ ] OK  - [ ] KO → ______

## 2. Las seis armas (M-02)
1. Prueba cada arma contra los blancos (usa el armero para pasar por las seis).
2. Con un arma de fuego, dispara unas balas y pulsa R: recarga aunque no esté vacía. Al vaciarla, recarga sola.
3. Rifle: mantén clic derecho → zoom. Escopeta: clic izquierdo = 1 cañón, clic derecho = 2 cañones.
4. ¿Cadencias y daños te parecen un buen punto de partida?

- [ ] OK  - [ ] KO → ______

## 3. Guardia de la katana (M-03)
1. Con la katana, acércate a la torreta naranja (esquina del fondo a la derecha).
2. Mantén clic derecho mirando hacia un blanco: las balas rebotan hacia donde apuntas (aviso "BALA DESVIADA") y no te dañan.
3. Sin clic derecho, o de espaldas a la torreta, las balas sí te dañan.

- [ ] OK  - [ ] KO → ______

## 4. Energía y curación (M-04)
1. Empiezas con 0 de energía. Derriba blancos: cada baja suma 15 (barra azul).
2. Espera sin matar: la energía no sube sola.
3. Recibe daño en la zona roja y mantén E: la salud sube y la energía baja al mismo ritmo. Con energía 0, E no cura.
4. Junto a una consola, E cura y no la activa; F sí la activa.

- [ ] OK  - [ ] KO → ______

## 5. Ultimates (M-05)
1. Consigue 100 de energía con bajas y pulsa Q: se gasta toda la energía; dura 6 s con 100 y hasta 10 s con 150.
2. **Dead Eye:** las balas de la torreta van a la mitad de velocidad; tú te mueves normal.
3. Cambia a **Aimbot** en la consola: marca las cabezas visibles y gira la mira hacia ellas, pero no dispara solo; detrás de una pared no marca nada.
4. Cambia a **Overdrive:** las armas de fuego disparan más rápido y hacen más daño; la katana no cambia.
5. Muere con una ultimate activa: todo vuelve a la normalidad.

- [ ] OK  - [ ] KO → ______

---

## Devuélveme esto a Claude

```
Pruebas manuales B2 (SHA de B2 probado: ________)
1 Slots y armero: OK/KO — notas:
2 Seis armas: OK/KO — notas:
3 Katana: OK/KO — notas:
4 Energía y curación: OK/KO — notas:
5 Ultimates: OK/KO — notas:
¿Apruebo B2?: SÍ / NO
```

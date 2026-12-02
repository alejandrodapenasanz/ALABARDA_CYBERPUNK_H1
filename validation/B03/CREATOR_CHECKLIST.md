> Cierre 2026-12-02: M-01…M-05 OK y B3 APPROVED por el creador (D-041). [Respuesta y alcance](APPROVAL.md). Los pasos siguientes se conservan como checklist original.

# Pruebas manuales B3 — para el creador

Hazlas cuando Codex confirme que las automáticas pasan. Con la rama `B3` actualizada, abre `project.godot` en Godot 4.7.2 y pulsa **F5**.

**Controles:** WASD · doble toque = dash · Shift correr · Espacio · ratón · **clic** atacar · **clic derecho** secundaria (katana: guardia) · **1/2/3** slots · **R** recargar · **E** mantener = curar · **Q** ultimate · **F** interactuar (también neutraliza paneles de alarma).

**Dónde está todo:** desde la arena, ve al muro del fondo, a la derecha: hay una **puerta** al sector de infiltración.
- **Rutas:** tras el vestíbulo, un muro con tres huecos da paso a RUTA OESTE, HALL y RUTA ESTE, que acaban en la META DE RUTAS.
- **Paneles de alarma:** uno en el muro norte de la meta y otro a media ruta este.
- **Cámaras:** tres, con un cono de luz azul; una en el corredor oeste, otra en la esquina del hall y otra al fondo de la ruta este.
- **HUD:** arriba a la derecha, la línea **SIGILO** y debajo la línea de alarma.

**Colores de los enemigos:** el visor es azul cuando patrulla, amarillo cuando sospecha o busca, y rojo en combate. Encima aparece "?" o "!".

Marca **OK** o **KO** en cada prueba; si es KO, escribe una línea con lo que pasó.

## 1. Enemigos y combate (M-01)
1. Entra sin que te vean y observa: un squishy en el corredor oeste, un tanque dando vueltas en el hall, un tirador en la ruta este y otro squishy en la meta. ¿Se distinguen a simple vista?
2. Deja que un squishy te alcance: antes de golpear aparece un disco rojo en el suelo. Haz dash al verlo: no te da.
3. Ponte a tiro del tirador: aparece un láser rojo y la puntería se queda quieta justo antes del disparo. Haz dash en ese momento.
4. Con la katana, mantén clic derecho mirando al tirador: su bala vuelve y le hace daño.
5. Dispara al tanque hasta que pierda las placas de armadura (se vuelve rojizo) y abátelo. Cada baja da +15 de energía.
6. Con 100 de energía: Dead Eye ralentiza a los enemigos; Aimbot marca solo las cabezas visibles, no las que hay detrás de un muro.

- [ ] OK  - [ ] KO → ______

## 2. Sigilo (M-02)
1. Anda detrás de un guardia de espaldas: no te oye. Corre (Shift): se gira con "?".
2. Dispara la pistola silenciada lejos de los guardias; después la escopeta. La escopeta atrae a guardias mucho más lejanos.
3. Déjate ver hasta que se ponga rojo y escóndete detrás de un muro. Debería ir a tu última posición, buscar alrededor (BÚSQUEDA) y al rato volver a patrullar (OCULTO).
4. Repite: asómate durante la búsqueda. Te vuelve a detectar antes que la primera vez.
5. ¿La detección te parece justa y legible?

- [ ] OK  - [ ] KO → ______

## 3. Cámaras, alarmas y cadáveres (M-03)
1. Ponte delante de la cámara del corredor oeste: se vuelve amarilla y luego roja. Los guardias cercanos vienen a mirar y en la línea de alarma aparece "ALARMA ARMÁNDOSE 3 s".
2. Corre al panel de la meta (muro norte) y pulsa **F** antes de que acabe la cuenta: queda NEUTRALIZADO y sus cámaras se apagan.
3. Destruye de un disparo la cámara de la ruta este: deja de vigilar y no da energía.
4. Abate a un guardia donde otro pueda ver el cuerpo. El otro investiga, avisa a los cercanos y uno corre a un panel (aviso "UN GUARDIA CORRE A DAR LA ALARMA"). Mátalo antes de que llegue: no hay alarma.
5. Deja que un panel se dispare: aparece "ALARMA GENERAL" y SIGILO · PERDIDO. Escóndete y comprueba que ya no vuelven a patrullar; si te ven, te detectan al instante.

- [ ] OK  - [ ] KO → ______

## 4. Tres rutas (M-04)
1. Intenta llegar a META DE RUTAS sin alarma general por el corredor oeste, por el hall y por la ruta este. Puedes cambiar de ruta por los huecos de los muros laterales, a mitad de camino.
2. ¿Las tres son practicables? ¿Densidad, cobertura y distancias de detección te parecen un buen punto de partida?

- [ ] OK  - [ ] KO → ______

## 5. Reintento limpio (M-05)
1. Con la alarma general disparada, déjate matar.
2. Cuando la escena se recargue, la línea de sigilo pone OCULTO, no hay alarma, los paneles esperan y las cámaras vuelven a estar activas.

- [ ] OK  - [ ] KO → ______

## Propuestas que necesitan tu decisión
- **Reglas de alcance:** una cámara avisa a 14 m; un guardia avisa a sus aliados a 12 m. Solo squishy y tirador dan la alarma (el tanque no) y solo uno corre a la vez. El panel tarda 3 s en dispararse y F lo neutraliza incluso antes de que lo armen.
- **Cámaras:** una cámara destruida no avisa a nadie (solo cuenta el ruido del disparo) y las cámaras no detectan cadáveres.
- **Valores:** todos los números de IA, ruido y seguridad son provisionales ([BALANCE_PROVISIONAL](../../docs/BALANCE_PROVISIONAL.md)).

---

**Respuesta (cópiala y rellénala):**

```text
B3 manual · SHA probado: ______ · fecha: ______
M-01 enemigos: OK/KO — 
M-02 sigilo: OK/KO — 
M-03 seguridad: OK/KO — 
M-04 rutas: OK/KO — 
M-05 reintento: OK/KO — 
Propuestas (alcance, cámaras, valores): aceptar / cambiar — 
¿Apruebas B3?: sí/no
```

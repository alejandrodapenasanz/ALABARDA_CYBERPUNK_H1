# Revisión del creador y aclaraciones — recibidas 2026-11-30

Checkout inspeccionado: paquete `bd2643d`, runtime anterior `a3622161121e21018c5904c32ec6669526000f79`. El creador no transcribió SHA: asociación con el checkout inspeccionado, no identificación escrita por él. Registro preparado 2026-12-01. No hay aprobación de B2.

| Caso | Comunicación recibida | Alcance |
|---|---|---|
| M-01 | «Va bien pero el armero solo cambia arma tras apratar f en un lado» | FAIL de acceso/UX comunicado; resto descrito como correcto, sin inventar casos individuales |
| M-02 | Probó pistola, katana, escopeta y rifle con zoom; no pudo probar las seis | NOT_RUN para la prueba completa; no se atribuye PASS a espada-sierra/revólver |
| M-03 | «OK -> peudo desviar balas» | PASS comunicado para desvío; no se infieren más comprobaciones de las descritas |
| M-04 | «regeneración de vida OK» | PASS comunicado de autoHP; el conjunto energía por bajas/E no está confirmado, NOT_RUN para lo restante |
| M-05 | Pregunta cómo cambiar ultimate; autoapuntado demasiado fuerte, rombo a veces no visible, duda sobre cabeza gris | FAIL de sensación/legibilidad comunicado; pide revisión y blancos móviles |

Peticiones expresas: seis armas en el suelo, F recoge y equipa en el slot actual; «Si aprieto 1 y luego 1 aunque este desarmado, mi slot es 1». Recordatorios para decisiones: crear crosshair y un rombo mayor en Aimbot. Pregunta por alcance y diseño final de ultimates.

Aclaraciones del creador:

- Nombres: «Sí, Aimbot para autoapuntado y Dead Eye para ralentización».
- Ratón: «Soltar el objetivo y cuando me acerque a otor rombo auto lock in. Por si quiero cambiar de target en mi ulti y noi etsar obligado a matar a un enemigo si quiero apsar a otro target».
- Cabeza: «la cabeza del maniqui gris. Crea targets que se muevan, para probar la ulti de iambot en movimiento».

No se ejecutan manuales por Codex. Estos comentarios preceden a C `66f784b5d5a25b7142e27bb8ec2c61f10d44af95`; la nueva revisión de ese candidato está pendiente. Las decisiones D-034/D-035 registran alcance y recordatorios sin autoaprobar el lote.

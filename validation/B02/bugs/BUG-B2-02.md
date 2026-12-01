# BUG-B2-02 — Aimbot impide elegir libremente otro objetivo

- H09, B2, C observado `a362216`, paquete `bd2643d`. Severidad: mayor de control; corrección técnica PASS, retest humano pendiente.
- Revisión: asistencia demasiado fuerte, pide apartar ratón para liberar y adquirir otro rombo sin terminar la ultimate. [Fuente](../evidence/manual_review_20261130/CREATOR_RESULTS.md).

## Diagnóstico

El código anterior aplicaba corrección hacia la cabeza cada paso, sin distinguir intención manual ni conservar una liberación; un movimiento pequeño podía corregirse enseguida. No se afirma una medición manual de fuerza por Codex. El [probe de nombres](../evidence/attempt_03/diagnostic/name_probe.stdout.log) confirma que ya eran correctos: Dead Eye, Aimbot, Overdrive; no se renombra la ralentización. La cabeza gris tenía material distinto y comparte HealthComponent con el cuerpo: no era una reserva de salud separada a cero.

## Corrección y regresión

C `66f784b5d5a25b7142e27bb8ec2c61f10d44af95`: fijación explícita, liberación por ratón acumulado, readquisición cerca de otra cabeza sin renovar coste/duración; mantiene oclusión/no auto-fire/guardia de pared. Dos blancos móviles con reloj de mundo, cabeza/cuerpo con mismo material de estado; selector rotulado y aviso de selección conservado. Tres nuevos tests de ultimates y uno de selector/nombres; [100 integración PASS](../evidence/attempt_03/summary.json). No se aumentó el rombo ni se diseñó el crosshair: D-035 es recordatorio. M-05 y ajustes de sensibilidad/legibilidad pendientes del creador.

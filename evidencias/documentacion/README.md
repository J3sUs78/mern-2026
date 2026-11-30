# Evidencias documentales — Studio Valenur

> Fecha de recopilación: **2026-11-23** · Estado: fichas generadas; capturas a cargo del autor.

## Índice

| ID | Ficha | Qué demuestra | Estado |
|---|---|---|---|
| EV-DOC-01 | [Trazabilidad de requerimientos](EV-DOC-01-trazabilidad-requerimientos.md) | 50 RF, 4 RN, 14 RNF, 27 HU y 19 CP con correspondencia | Generada; capturas pendientes |
| EV-DOC-02 | [Entregables y estructura de documentación](EV-DOC-02-entregables-documentales.md) | 47 archivos en `docs/`, anexos, informes y contexto vivo | Generada; capturas pendientes |
| EV-DOC-03 | [Control de versiones](EV-DOC-03-control-versiones.md) | 95 commits, remoto GitHub, autoría y fecha de corte | Generada; capturas pendientes |
| EV-DOC-04 | [Ejecución de casos de prueba](EV-DOC-04-ejecucion-casos-prueba.md) | 19 ejecutados; CP-14 reejecutado el 2026-11-24 con `/delivery` y `/confirm` Aprobados, sin ocultar el Fallido histórico | Generada; capturas pendientes |
| EV-DOC-05 | [Decisiones, deuda y calidad](EV-DOC-05-decisiones-deuda-calidad.md) | Decisiones D-013…D-026, deuda abierta y criterio de lint | Generada; capturas pendientes |

## Cómo completar

1. Seguir las ranuras listadas en [`capturas/README.md`](capturas/README.md) (20 imágenes previstas).
2. Reemplazar cada marca `PENDIENTE` en la tabla “Capturas asociadas” de la ficha por el enlace a
   la imagen correspondiente.
3. Mantener la fecha de corte cuando se actualicen cifras variables (commits, archivos, lint).

## Reglas

- No reescribir resultados históricos: si un caso falló en una corrida, se conserva y se anota la
  corrección posterior con su fecha.
- No citar `git rev-list --count --all` como commits del proyecto: incluye refs de checkpoints.
- No incluir correos personales, tokens ni contenido de `.env` en las capturas.
- Los documentos fuente están en `docs/`; esta carpeta sólo los referencia y organiza.

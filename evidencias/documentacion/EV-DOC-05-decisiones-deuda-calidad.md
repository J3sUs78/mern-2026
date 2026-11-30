# EV-DOC-05 — Decisiones técnicas, deuda y calidad

**Fecha:** 2026-11-23 · **Estado:** Generada; capturas pendientes.

## 1. Qué demuestra

Que los cambios relevantes fueron decididos, fechados y justificados, y que los hallazgos
pendientes se registran sin ocultarlos. La evidencia cubre el objetivo “Evaluar y gestionar
proyectos durante su ciclo de vida” y el criterio de mejora continua.

## 2. Fuente

`docs/memory/decisions.md` (registro append-only), `docs/memory/state.md`,
`docs/contexto/deuda-tecnica.md` y `docs/casos-de-prueba.md` §7.4.

## 3. Resultado observado

### Decisiones técnicas recientes (registro fechado)

| ID | Fecha | Decisión | Consecuencia verificable |
|---|---|---|---|
| D-013 | 2026-11-18 | Auditoría de título sobre base scratch | 19/19 casos ejecutados; anexo Git real y deuda conciliada |
| D-014 | 2026-11-18 | Contexto documental alineado con código y auditoría | Backlog, tablero, índice y Anexo D actualizados |
| D-016 / D-017 / D-023 | 2026-11-21/23 | Total estimado en “Nuevo pedido” y “Total” en “Mis pedidos” | Misma regla de cálculo en cliente y correos (D-024) |
| D-018 / D-019 / D-022 / D-025 / D-026 | 2026-11-22/23 | Buzones designados por acción de pedido, selector de usuarios y acciones rápidas | 12 acciones de aviso; sin correo masivo por rol |
| D-020 | 2026-11-22 | Entrega parcial, hilo de mensajes y precios congelados por línea | Migración 009, tablas de entregas/mensajes/notificaciones |
| D-021 | 2026-11-23 | Modo claro/oscuro con tokens semánticos | `darkMode: 'class'`, 12 tokens, preferencia persistida |
| D-022 | 2026-11-23 | Aviso por cancelación de cita y panel del Funcionario | Migración 010, notificación web y correo al buzón designado |
| D-024 | 2026-11-23 | Precio unitario, subtotal y total en correos de estado | Verificado con SMTP simulado en pedido #6: $35.000 + $8.000 = $43.000 |

El registro completo contiene decisiones desde D-001 y no se reescriben entradas pasadas: cuando
una decisión se revierte, se agrega una nueva.

### Deuda técnica: estado honesto

| Hallazgo | Estado registrado | Evidencia |
|---|---|---|
| DT-12 (`validateSchema`) | FIXED, verificado por CP-15 | `docs/casos-de-prueba.md` §7.2 |
| DT-17 (revalidación de `is_active`) | FIXED, verificado por CP-19 | `docs/casos-de-prueba.md` §7.2 |
| DT-24 (trazabilidad de bodega en entregas) | FIXED: `/delivery` y `/confirm` verificados el 2026-11-24 (0→1 en ambos) | `qa-cp14-resultados.json`, CP-14 §7.5 y `docs/memory/state.md` |
| DT-18 (rate limit solo en login) | Abierto | Extender a `forgot-password` / `reset-password` |
| DT-06, DT-23 (Zod y transacciones en mutaciones de pedidos) | Abiertos, prioridad media | `docs/contexto/deuda-tecnica.md` |
| Lint del cliente | Línea base no limpia | 75 errores / 28 warnings al 2026-11-23 (ver EV-SIS-06) |

### Calidad verificable

- Sin runner de tests automatizados: la validación es manual + build + lint + arranque de API.
- El build de producción compila (EV-SIS-06), con una advertencia de tamaño de chunk no bloqueante.
- El lint se compara contra la línea base; el objetivo es **no introducir errores nuevos**, no
  presentar una puerta limpia.
- Las migraciones sobre bases existentes se verifican dos veces para comprobar idempotencia
  (EV-SIS-04).

## 4. Cómo reproducirlo

```bash
grep -n '^## D-' docs/memory/decisions.md | tail -12
grep -n 'Resumen de la corrida' docs/casos-de-prueba.md
grep -n 'FIXED\|Abierta\|Pendiente' docs/contexto/deuda-tecnica.md | head -20
```

## 5. Capturas asociadas

| Ranura | Contenido esperado | Pie de foto sugerido | Estado |
|---|---|---|---|
| `EV-DOC-05-CAP-01.png` | `docs/memory/decisions.md` con las decisiones D-020 a D-026 | “Registro append-only de decisiones técnicas” | **PENDIENTE** |
| `EV-DOC-05-CAP-02.png` | `docs/contexto/deuda-tecnica.md` con estados y prioridades | “Deuda técnica priorizada y conciliada” | **PENDIENTE** |
| `EV-DOC-05-CAP-03.png` | Correo simulado del pedido #6 con el desglose de precios | “D-024: precio unitario, subtotal y total en el correo” | **PENDIENTE** |

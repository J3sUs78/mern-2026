# TABLERO SCRUM — STUDIO VALENUR

**Proyecto:** Studio Valenur — Plataforma Web de Gestión para PYME de Cuidado Personal, Manicura y Repostería

**Metodología:** Scrum adaptado al contexto académico (dos estudiantes acreditados en `README.md` y en el informe final): trabajo por sprints, backlog priorizado con MoSCoW, revisiones de trabajo y validación contra los requerimientos.

**Período:** Fase 1 (S1–S6) · Fase 2 (S7–S12) · Fase 3 (S13–S18) — 18 semanas académicas.

---

## 1. Tablero Scrum (vista tipo Trello)

### Columna: Backlog

Pendiente, priorizado (ver `docs/backlog.md`).

| ID | Descripción | Prioridad | Estado |
|---|---|---|---|
| F3-05 | Preparación y cierre del despliegue | Baja | Pendiente |
| Mejoras UX / RNF-11 | Interfaz responsive y validaciones visibles | Media | Pendiente |
| DT-18 | Extender el límite de intentos a `forgot-password` y `reset-password` | Media | Abierta |
| DT-23 | Transacciones en `updateOrder` / `deleteOrder` | Media | Abierta |
| DT-06 | Validación Zod en mutaciones de pedidos | Media | Abierta |
| DT-07, DT-09 | Import roto en `AuthContext` y ruta `/parameters-tools` sin `<Route>` | Media | Abiertas |
| Validación de reset | Devolver 400, no 500, ante un token de restablecimiento malformado | Baja | Abierta |

### Columna: En progreso

| ID | Descripción | Prioridad | Estado |
|---|---|---|---|
| F2-06 | Desarrollo iterativo con entregas incrementales; cierre de deuda técnica | Alta | En curso |
| F3-03 | Corrección de hallazgos de seguridad e integridad | Alta | Completado — DT-24 FIXED en `/delivery` y `/confirm` (verificado 2026-11-24) |
| F3-04 | Documentación final, evidencias y evaluación de cumplimiento | Media | En curso |

Nota: los hallazgos corregidos durante la auditoría (revalidación de `is_active`, recuperación sin
enumeración incluso con SMTP caído, `updateStock` transaccional y evidencias Git/QA) quedaron
consolidados en el commit `6ef4886` (`feat fices`); su documentación se actualizó en `1ba80df`
(`updt context`) y se auditó de nuevo en `b3dedc1` (`update context`).

### Columna: En revisión

- Sin ítems pendientes de revisión en este tablero. Las correcciones de la corrida QA están
  registradas en `docs/casos-de-prueba.md` §7 y en `docs/contexto/deuda-tecnica.md`.

### Columna: En prueba / QA

- **19/19 casos ejecutados** (`docs/casos-de-prueba.md` §7). Corrida original 2026-11-18: 15 Aprobado,
  3 Aprobado con observación (CP-02, CP-03, CP-18) y 1 Fallido (CP-14 por DT-24).
- CP-14 reejecutado el 2026-11-24 sobre `bodega_valenur_cp14`: 0→1 movimientos y **Aprobado**
  con `/delivery` y con `/confirm`, tras cerrar DT-24 en `confirmOrder`. El resultado Fallido de
  2026-11-18 se conserva con su fecha. Ver §7.5.
- Ejecución original sobre la base scratch `bodega_valenur_qa`; `/health` respondió `200` con
  `{"status":"ok"}` antes y después de la corrida. La base de desarrollo no se modificó.

### Columna: Done

| ID | Descripción | Fase | Estado |
|---|---|---|---|
| F2-01 | Autenticación, sesión JWT y RBAC | F2 | Completado |
| F2-02 | Catálogo: categorías, unidades, productos, departamentos, stock | F2 | Completado |
| F2-03 | Agenda de servicios y reservas con concurrencia | F2 | Completado |
| F2-04 | Ciclo completo de pedidos y contra-oferta | F2 | Completado |
| F2-05 | Notificaciones por correo y recordatorios | F2 | Completado |
| F3-01 | Ejecución de los 19 casos funcionales | F3 | Completado |
| F3-02 | Pruebas técnicas y de seguridad sobre la deuda técnica | F3 | Completado |
| DT-24 | Movimiento de bodega transaccional en entregas parciales | F3 | FIXED: `/delivery` y `/confirm` verificados el 2026-11-24 (0→1 en ambos) |

---

## 2. Registro de sprints

### Fase 1 — Análisis y diseño (S1–S6)

| Sprint | Objetivo | Estado |
|---|---|---|
| S1–S2 | Levantamiento y análisis de requerimientos | Completado |
| S3–S4 | Planificación y priorización del backlog | Completado |
| S5–S6 | Diseño de la solución (arquitectura, modelo de datos) | Completado |

### Fase 2 — Desarrollo e implementación (S7–S12)

| Sprint | Objetivo | Estado |
|---|---|---|
| S7–S8 | Desarrollo: autenticación, sesión y RBAC (F2-01) | Completado |
| S9–S10 | Desarrollo: catálogo y agenda/reservas (F2-02, F2-03) | Completado |
| S11–S12 | Desarrollo: pedidos, contra-oferta y notificaciones (F2-04, F2-05); F2-06 en curso | F2-06 En curso |

### Fase 3 — Pruebas, cierre y despliegue (S13–S18)

| Sprint | Objetivo | Estado |
|---|---|---|
| S13–S15 | Diseño y ejecución de casos de prueba; correcciones de seguridad e integridad | Completado |
| S16–S18 | Evidencias, documentación final y cierre del despliegue | En curso — despliegue pendiente |

---

## 3. Definición de Done

Un ítem del sprint pasa a **Done** cuando:

1. Cumple con el/los RF/RN/RNF asociados.
2. La validación usa los schemas Zod compartidos.
3. Las reglas de negocio críticas están cubiertas (incluidas transacciones cuando aplica).
4. Hay commit en Git con mensaje descriptivo.
5. La evidencia queda registrada en la documentación del sprint o en los docs correspondientes.

---

## 4. Métricas y cierre de sprint

- **Velocidad:** historial de puntos de historia completados por sprint.
- **Burndown:** esfuerzo estimado vs. restante por sprint.
- **Retrospectiva simplificada:** qué salió bien, qué se ajusta en el siguiente sprint.

---

## 5. Referencias

- `docs/backlog.md` — backlog priorizado por fases e ítems (F1–F3).
- `docs/historias-de-usuario.md` — 26 historias (132 pts) con RF, criterios de aceptación y estado; base para estimaciones y velocidad.
- `docs/casos-de-prueba.md` — casos de prueba y registro de ejecución (§7, 19/19 ejecutados).
- `docs/contexto/deuda-tecnica.md` — bugs, riesgos y prioridades.
- `docs/ANEXO_D_Evidencias_Control_Versiones.md` — evidencia real de Git/GitHub.
- `docs/informe-tecnico-fase1.md` — informe técnico, plan de trabajo y carta Gantt.
- `docs/informe-tecnico-fase2.md` — avance de la Fase 2 y plan de pruebas.

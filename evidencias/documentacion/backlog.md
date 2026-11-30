# BACKLOG DEL PROYECTO — STUDIO VALENUR

**Proyecto:** Studio Valenur — Plataforma Web de Gestión para PYME de Cuidado Personal, Manicura y Repostería

**Metodología:** Ágil basada en Scrum, adaptada al contexto académico (dos estudiantes acreditados en `README.md` y en el informe final); desarrollo iterativo con entregas incrementales.

**Historias de usuario:** derivadas de este backlog en `docs/historias-de-usuario.md` (HU-01–HU-26, 132 puntos, con RF, criterios de aceptación y estado frente a la deuda técnica).

---

## FASE 1 — Análisis y diseño (S1–S6)

| ID | Descripción | Requisitos | Prioridad | Estado |
|---|---|---|---|---|
| F1-01 | Levantamiento y análisis de requerimientos (funcionales, no funcionales, reglas de negocio) | RF-01–RF-43, RN-01–RN-04, RNF-01–RNF-14 | Alta | Completado |
| F1-02 | Diseño de arquitectura cliente-servidor y API REST | RF-07, RF-09, RNF-07, RNF-09 | Alta | Completado |
| F1-03 | Diseño del modelo de datos relacional (ER + diccionario) | RF-13–RF-20, RNF-06 | Alta | Completado |
| F1-04 | Diseño del flujo de pedidos, reservas y contra-oferta | RF-21–RF-39, RN-04 | Alta | Completado |
| F1-05 | Integración de servicios externos (Gmail, Cloudinary) | RF-41–RF-44, RNF-14 | Media | Completado |
| F1-06 | Planificación y priorización del backlog; definición y ejecución de casos de prueba | RF/RN/RNF priorizados | Alta | Completado |

---

## FASE 2 — Desarrollo e implementación (S7–S12)

| ID | Descripción | Requisitos | Prioridad | Estado |
|---|---|---|---|---|
| F2-01 | Implementar autenticación, sesión (JWT) y RBAC | RF-01–RF-08, RNF-01–RNF-05 | Alta | Completado |
| F2-02 | Implementar catálogo: categorías, unidades, productos, departamentos, stock | RF-13–RF-20, RN-01–RN-02 | Alta/Media | Completado |
| F2-03 | Implementar agenda de servicios y reservas con control de concurrencia | RF-21–RF-28, RN-03–RN-04 | Alta | Completado |
| F2-04 | Implementar ciclo completo de pedidos (solicitar → aprobar → confirmar → entregar) y contra-oferta | RF-29–RF-39 | Alta | Completado |
| F2-05 | Implementar notificaciones por correo y recordatorios | RF-41–RF-42 | Media | Completado |
| F2-06 | Desarrollo iterativo con entregas incrementales sobre base previa (bugs de deuda técnica registrados) | RN-04, RNF-06 | Alta | En curso — quedan abiertas DT-18 y DT-23; DT-24 FIXED en `/delivery` y `/confirm`, verificado el 2026-11-24 |

---

## FASE 3 — Pruebas, cierre y despliegue (S13–S18)

| ID | Descripción | Requisitos | Prioridad | Estado |
|---|---|---|---|---|
| F3-01 | Ejecutar casos de prueba funcionales diseñados (`docs/casos-de-prueba.md`) | RF/RN críticos | Alta | Completado — 19/19 ejecutados; tras la reejecución de CP-14 (2026-11-24): 16 Aprobado, 3 con observación, 0 Fallido (el Fallido de 2026-11-18 se conserva en §7.2) |
| F3-02 | Ejecutar pruebas técnicas: bugs de `docs/contexto/deuda-tecnica.md` y controles de seguridad | RNF-01–RNF-05, RNF-12 | Alta | Completado — DT-12/13/15/16/17/21/22/24 FIXED (24 verificado el 2026-11-24 en `/delivery` y `/confirm`); DT-06/07/09/18/23 siguen abiertas |
| F3-03 | Corrección de hallazgos de seguridad e integridad | RN/RNF críticos | Alta | Completado; DT-24 corregido en `/delivery` (2026-11-22) y en `/confirm` (2026-11-24), verificado en ambos |
| F3-04 | Documentación final, evidencias y evaluación de cumplimiento de objetivos | RNF-10 | Media | En curso — evidencias Git (Anexo D al 2026-11-21) y QA actualizadas; cierre académico pendiente |
| F3-05 | Preparación y cierre del despliegue | RNF-13, RNF-14 | Baja | Pendiente |

> Evidencia de Fase 3: los 19 casos y sus resultados reales están en `docs/casos-de-prueba.md` §7.
> CP-14 quedó **Fallido** en la corrida del 2026-11-18 por DT-24: la entrega descontaba stock
> pero no registraba el movimiento de bodega con `/confirm`. El 2026-11-24 se reejecutó sobre
> `bodega_valenur_cp14`: con `/delivery` hay 0→1 movimientos y con `/confirm` 0→1 tras cerrar
> DT-24; ambos pasan a **Aprobado** (§7.5). Sin tocar la base de desarrollo.

---

## Resumen ejecutivo del backlog

| Fase | Alcance | Total ítems |
|---|---|---|
| Fase 1 | Análisis y diseño | 6 |
| Fase 2 | Desarrollo e implementación | 6 |
| Fase 3 | Pruebas, cierre y despliegue | 5 |
| **Total** | | **17 ítems** |

**Prioridad global (de mayor a menor impacto):** Seguridad/Rotura → Integridad → Calidad → Rendimiento/UX.

---

## Priorización MoSCoW

### Must Have (Debe tener — núcleo esencial)

| ID | Requisito | Fase | Estado |
|---|---|---|---|
| RF-01–RF-08 | Autenticación, sesión JWT, contraseñas, recuperación de acceso | F2 | Completado |
| RF-09–RF-12 | Roles y permisos (RBAC) | F2 | Completado |
| RF-13–RF-14 | Productos/servicios con categoría y unidad | F2 | Completado |
| RF-21–RF-28 | Agenda de servicios y reservas de horas | F2 | Completado |
| RF-29–RF-39 | Ciclo completo de pedidos y contra-oferta | F2 | Completado |
| RF-41 | Notificaciones por correo | F2 | Completado |
| RN-01–RN-04 | Reglas de negocio críticas | F1–F3 | En curso |
| RNF-01–RNF-05 | Controles de seguridad | F2–F3 | En curso (DT-18 abierta) |

### Should Have (Debería tener — importante)

| ID | Requisito | Fase | Estado |
|---|---|---|---|
| RF-15–RF-20 | Catálogo completo: CRUD, stock, departamentos, imágenes | F2 | Completado |
| RF-07 | Gestión de usuarios por administrador | F2 | Completado |
| RF-42 | Detalle de productos en notificaciones de estado | F2 | Completado |
| RNF-06, RNF-08 | Rendimiento y escalabilidad | F2–F3 | Pendiente |

### Could Have (Podría tener — fase posterior o diferida)

| ID | Requisito | Fase | Estado |
|---|---|---|---|
| RF-43 | Almacenamiento de imágenes vía Cloudinary | F2 | Completado |
| RF-44 | Límite de tamaño de imagen (2 MB) y borrado | F2 | Completado |
| Mejoras de UX / usabilidad (RNF-11) | Interfaz responsive, validaciones visibles | F3+ | Pendiente |

### Won't Have (No tendrá — fuera del alcance actual)

| ID | Requisito | Motivo |
|---|---|---|
| Pagos en línea / pasarelas de pago | Diferido a etapas posteriores |
| Notificaciones push / mensajería | Diferido |
| Versión móvil / PWA | Diferido |
| Facturación electrónica | Diferido |

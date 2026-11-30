# EV-DOC-01 — Trazabilidad de requerimientos, historias y pruebas

**Fecha:** 2026-11-23 · **Estado:** Generada; capturas pendientes.

## 1. Qué demuestra

Que el proyecto no se implementó de forma improvisada: los requerimientos levantados de la PYME
están documentados, priorizados, vinculados a historias de usuario y al backlog, y verificados
mediante casos de prueba trazables. Cubre el objetivo específico 1 (“Analizar procesos y
requerimientos de la PYME”) y el 6 (“Validar mediante pruebas funcionales y técnicas”).

## 2. Fuente

| Documento de origen | Uso en esta evidencia |
|---|---|
| `docs/requerimientos.md` | Lista base de requerimientos funcionales, reglas de negocio y no funcionales |
| `docs/requerimientos-trazabilidad.md` | Lista canónica y resolución del RF-40 duplicado |
| `docs/historias-de-usuario.md` | 27 historias de usuario con estimación y trazabilidad |
| `docs/backlog.md`, `docs/sprint-board.md` | Estado de avance y priorización |
| `docs/casos-de-prueba.md` | 19 casos derivados de RF/RN/RNF y de deuda técnica |

## 3. Resultado observado

| Ítem | Cifra verificada | Verificación |
|---|---|---|
| Requerimientos funcionales | **50 RF** (RF-01 … RF-50 en la lista canónica) | Lista canónica de `docs/requerimientos-trazabilidad.md`; el enunciado original declara 43 por duplicidad de RF-40 |
| Reglas de negocio | **4 RN** | Conteo de identificadores `RN-*` en `docs/requerimientos.md` |
| Requerimientos no funcionales | **14 RNF** (RNF-01 … RNF-14) | Conteo de identificadores `RNF-*` en `docs/requerimientos.md` |
| Historias de usuario | **27 HU / 137 puntos** | `docs/historias-de-usuario.md` y `docs/memory/state.md` |
| Casos de prueba | **19 CP** (CP-01 … CP-19) | `docs/casos-de-prueba.md` §5 y §7 |

### Mapa objetivo → documento → implementación

| Objetivo específico | Documento | Evidencia en código / sistema |
|---|---|---|
| 1. Analizar procesos y requerimientos | `docs/requerimientos.md` §§1–2 | Actores y contexto de la PYME |
| 2. Diseñar arquitectura y modelo de datos | `docs/anexo-b-arquitectura.md`, `docs/anexo-c-modelo-bd.md` | Ver EV-SIS-01 y EV-SIS-03 |
| 3. Desarrollar módulos de gestión | `docs/requerimientos-trazabilidad.md` §§RF-13–RF-50 | `server/routes/`, `client/src/pages/` |
| 4. Autenticación, autorización y validación | `docs/contexto/arquitectura/05` y `06` | `server/middlewares/`, `server/schemas/` (EV-SIS-02) |
| 5. Integrar Gmail y Cloudinary | `docs/contexto/arquitectura/07-servicios-externos.md` | `server/utils/emailService.js`, Cloudinary en controladores |
| 6. Validar con pruebas | `docs/casos-de-prueba.md` | EV-DOC-04 |

### Ejemplos de trazabilidad completa

| Requerimiento | Historia / backlog | Caso de prueba | Resultado documentado |
|---|---|---|---|
| RF-02, RN-02 (autorregistro con RUT opcional) | HU-01, F2-01 | CP-05 | Aprobado: 201 sin RUT, 400 con RUT inválido, 201 con RUT válido |
| RF-03–RF-05 (login y cookie JWT) | HU-02, F2-01 | CP-01 | Aprobado: 200, cookie `httpOnly`, expiración 3600 s |
| RF-08, RF-12 (RBAC) | HU-07, F2-01 | CP-06 | Aprobado: 403 en ruta administrativa con sesión de cliente |
| RF-23, RF-25 (disponibilidad y horas pasadas) | HU-13, F2-03 | CP-07, CP-08 | Aprobados: horas libres y rechazo de horario vencido |
| RF-24, RF-26, RN-04 (no doble reserva) | HU-14, F2-03 | CP-09 | Aprobado: 201 para un cliente, 409 para el otro |
| RF-37, RF-38, RF-45 (entrega y trazabilidad) | HU-21, F2-04 | CP-14 | Fallido en 2026-11-18 con `/confirm`; Aprobado el 2026-11-24 con `/delivery` y `/confirm` (0→1 movimientos) |
| RF-45…RF-48 (entrega parcial, mensajería, campana y precios) | HU-21, HU-25; `docs/contexto/funcionalidades/06-pedidos.md` y `09` | Ver EV-SIS-05 | Implementado y documentado (D-020) |
| RF-49, RF-50 (aviso por cancelación y panel del Funcionario) | HU-27, F2-05 | Ver EV-SIS-05 | Implementado y documentado (D-022) |

## 4. Cómo reproducirlo

```bash
grep -oE 'RF-[0-9]+' docs/requerimientos.md | sort -u | tail -5    # RF-46 … RF-50
grep -oE 'RNF-[0-9]+' docs/requerimientos.md | sort -u              # RNF-01 … RNF-14
grep -oE 'HU-[0-9]+' docs/historias-de-usuario.md | sort -u | wc -l  # 27
grep -n '^| CP-' docs/casos-de-prueba.md | tail -5
```

## 5. Capturas asociadas

| Ranura | Contenido esperado | Pie de foto sugerido | Estado |
|---|---|---|---|
| `EV-DOC-01-CAP-01.png` | `docs/requerimientos.md` renderizado en GitHub, sección de RF | “Requerimientos funcionales documentados y priorizados” | **PENDIENTE** |
| `EV-DOC-01-CAP-02.png` | `docs/requerimientos-trazabilidad.md` con la lista canónica | “Lista canónica de 50 RF y trazabilidad con objetivos” | **PENDIENTE** |
| `EV-DOC-01-CAP-03.png` | `docs/historias-de-usuario.md` con el resumen 27 HU / 137 pts | “Historias de usuario estimadas y vinculadas al backlog” | **PENDIENTE** |
| `EV-DOC-01-CAP-04.png` | Tabla de casos de prueba del §5 de `docs/casos-de-prueba.md` | “Casos de prueba derivados de requerimientos y deuda técnica” | **PENDIENTE** |

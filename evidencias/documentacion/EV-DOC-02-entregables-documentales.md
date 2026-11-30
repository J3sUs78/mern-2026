# EV-DOC-02 — Entregables y estructura de la documentación

**Fecha:** 2026-11-23 · **Estado:** Generada; capturas pendientes.

## 1. Qué demuestra

Que la documentación es un entregable sistemático y mantenido, no un apéndice improvisado: existe
un índice derivado del código, documentación por capa y por funcionalidad, anexos técnicos,
informes de fase, registro de decisiones y un inventario de deuda técnica.

## 2. Fuente

`find docs -type f` y revisión de `docs/.context/proyecto-indice.md`,
`docs/contexto/README.md`, `docs/sprint-board.md` y `docs/memory/`.

## 3. Resultado observado

**47 archivos** bajo `docs/` al 2026-11-23.

| Colección | Cantidad | Archivos representativos | Qué evidencia |
|---|---|---|---|
|Informes de fase|2|`informe-tecnico-fase1.md`, `informe-tecnico-fase2.md`|Planificación, ejecución, evidencias E1–E9 y evaluación|
|Anexos técnicos|3|`anexo-b-arquitectura.md`, `anexo-c-modelo-bd.md`, `ANEXO_D_Evidencias_Control_Versiones.md`|Diseño de capas, modelo de datos y Git real|
|Ingeniería de requerimientos|4|`requerimientos.md`, `requerimientos-trazabilidad.md`, `historias-de-usuario.md`, `modelos-datos.md`|Levantamiento, lista canónica, HU y modelado|
|Gestión|2|`backlog.md`, `sprint-board.md`|Priorización y seguimiento de hitos|
|Validación|1|`casos-de-prueba.md`|Diseño y ejecución de 19 casos|
|Arquitectura (contexto vivo)|8|`docs/contexto/arquitectura/01…08`|Una capa por documento: backend, frontend, BD, auth, Zod, integraciones e infraestructura|
|Funcionalidades (contexto vivo)|11|`docs/contexto/funcionalidades/01…11`|Un módulo de negocio por documento; incluye notificaciones, bodega y métricas|
|Calidad|1|`docs/contexto/deuda-tecnica.md`|Hallazgos priorizados con estado FIX/abierto|
|Índice derivado del código|1|`docs/.context/proyecto-indice.md`|Rutas, endpoints, contextos y tablas derivados del código|
|Memoria compartida|5+|`docs/memory/state.md`, `decisions.md`, `gotchas.md`, `archive/2026.md`|Continuidad entre sesiones y decisiones fechadas|
|Otros|—|`presentacion.md`, `docs/img/diagrama-er.png`, `.docx` de informes|Material de sustentación y modelo gráfico|

### Documentos que se entregan como evidencia directa

| Entregable académico | Ruta | Estado |
|---|---|---|
| Análisis y diseño de la solución | `docs/informe-tecnico-fase1.md`, `docs/anexo-b-arquitectura.md`, `docs/anexo-c-modelo-bd.md` | Generado |
| Prototipo y avance funcional | `docs/informe-tecnico-fase2.md` §§2–3, `docs/sprint-board.md` | Generado |
| Plataforma funcional e integrada | `README.md`, `docs/.context/proyecto-indice.md`, EV-SIS-01…05 | Generado + capturas pendientes |
| Pruebas y documentación técnica | `docs/casos-de-prueba.md`, `docs/contexto/`, EV-DOC-04, EV-SIS-06 | Generado + capturas pendientes |
| Control de versiones | `docs/ANEXO_D_Evidencias_Control_Versiones.md`, EV-DOC-03 | Generado |
| Evaluación de cumplimiento | `docs/informe-tecnico-fase2.md`, `docs/requerimientos-trazabilidad.md` | Generado |

> Nota de honestidad: `docs/informe-tecnico-fase2.md:147` conserva el marcador
> `[COMPLETAR: insertar capturas de pantalla de las principales vistas…]`. Esta carpeta existe
> precisamente para resolver ese pendiente; las ranuras están en `sistema/capturas/README.md`.

## 4. Cómo reproducirlo

```bash
find docs -type f | wc -l                                   # 47
find docs/contexto/arquitectura -type f | wc -l             # 8
find docs/contexto/funcionalidades -type f | wc -l          # 11
grep -n 'COMPLETAR' docs/informe-tecnico-fase2.md
```

## 5. Capturas asociadas

| Ranura | Contenido esperado | Pie de foto sugerido | Estado |
|---|---|---|---|
| `EV-DOC-02-CAP-01.png` | Árbol de `docs/` en GitHub o en el explorador | “Documentación técnica versionada del proyecto” | **PENDIENTE** |
| `EV-DOC-02-CAP-02.png` | `docs/.context/proyecto-indice.md` renderizado | “Índice técnico derivado del código” | **PENDIENTE** |
| `EV-DOC-02-CAP-03.png` | `docs/img/diagrama-er.png` | “Modelo entidad-relación del sistema” | **PENDIENTE** |
| `EV-DOC-02-CAP-04.png` | `docs/contexto/README.md` con la lista de capas y funcionalidades | “Documentación viva por arquitectura y funcionalidad” | **PENDIENTE** |

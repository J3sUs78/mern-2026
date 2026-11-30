# EV-DOC-04 — Ejecución de los 19 casos de prueba

**Fecha de la corrida documentada:** 2026-11-18 (UTC-3) · **Reejecución de CP-14:** 2026-11-24 · **Estado:** Generada; capturas pendientes.

## 1. Qué demuestra

Que la validación se diseñó con criterios de disciplina (trazabilidad a RF/RN/RNF y a deuda técnica),
se ejecutó en un ambiente aislado y se registró con resultados, controversias y correcciones. No se
reescribe el resultado histórico: CP-14 quedó fallido en la corrida de 2026-11-18 con `/confirm`.
El 2026-11-24 se reejecutó sobre otra base scratch: con el flujo vigente `/delivery` quedó
**Aprobado** (0→1 movimientos) y, tras completar el FIX en `confirmOrder`, el endpoint histórico
`/confirm` también quedó **Aprobado** (0→1). DT-24 está cerrada en ambos puntos de entrega.

## 2. Fuente y ambiente

- Documento fuente: `docs/casos-de-prueba.md` §§5–7.
- Base: `bodega_valenur_qa`, creada desde `db_bodega.sql`; **no se modificó** la base de desarrollo.
- API: `DB_DATABASE=bodega_valenur_qa node server/index.js` en `http://localhost:3000`.
- MariaDB 10.4 en Docker (`bodega-db`, healthy), frontend en `http://localhost:5173`.
- Seis usuarios QA (ids 10–15) con contraseña de prueba; CP-18 usó una segunda instancia en el
  puerto 3001 con SMTP y Cloudinary inválidos simulados.
- Los guiones `qa-run.mjs`, `qa-cp18.mjs` y `qa-cp04.mjs` se ejecutaron fuera del repositorio; por
  eso la evidencia pública consiste en el registro documentado, respuestas HTTP y capturas.

## 3. Resultado observado

**19 casos ejecutados, ninguno sin ejecutar:** 15 Aprobado, 3 Aprobado con observación, 1 Fallido
en la corrida de 2026-11-18. **Tras la reejecución de CP-14 (2026-11-24):** 16 Aprobado,
3 con observación, 0 Fallido; el resultado histórico se conserva con su fecha.

| Módulo | Casos | Resultados relevantes |
|---|---|---|
| Autenticación, sesión y acceso | CP-01…CP-06, CP-19 | Cookie `httpOnly` con JWT de 3600 s (CP-01); credenciales inválidas responden **400**, no 401 como preveía el diseño (CP-02/CP-03); sexto intento → 429 (CP-03); recuperación sin enumeración con SMTP normal y caído (CP-04); 403 en ruta admin con rol Cliente (CP-06); usuario desactivado → 401 (CP-19) |
| Agenda y reservas | CP-07…CP-10 | Horas disponibles calculadas (CP-07); rechazo de hora pasada (CP-08); doble reserva concurrente 201 / 409 con una sola fila en `tb_service_bookings` (CP-09); la hora se libera al cancelar (CP-10) |
| Ciclo de pedidos | CP-11…CP-14 | Creación atómica con línea y reserva (CP-11); aprobación con historial de estados (CP-12); contraoferta completa descartar → reproponer → aceptar (CP-13); **CP-14 reejecutado el 2026-11-24**: Aprobado con `/delivery` y `/confirm` (0→1 movimientos); el Fallido de 2026-11-18 con `/confirm` se conserva |
| Seguridad y validación | CP-15…CP-17 | Campos extra no persistidos y `<script>` rechazado (CP-15); `' OR '1'='1` neutralizado por Zod y consultas parametrizadas (CP-16); imagen de 2 MB → 413 sin subida a Cloudinary (CP-17) |
| Integraciones | CP-18 | Con SMTP/Cloudinary inválidos: health 200, login 200, recuperación 200, pedido 201; el producto con imagen falla pero sin persistencia parcial |

### Cobertura de deuda técnica verificada por pruebas

| Hallazgo | Caso(s) | Estado según el registro |
|---|---|---|
| DT-06 (schemas de pedidos sin conectar) | CP-11, CP-12 | Cubierto; sigue figurando como deuda de diseño |
| DT-12 (`validateSchema` descartaba el resultado) | CP-15 | FIXED y verificado |
| DT-14 (rutas de roles sin autorización) | CP-06 | Verificado 403 |
| DT-15 (enumeración de usuarios) | CP-04 | Corregido durante la corrida y reejecutado |
| DT-17 (`is_active` no revalidado) | CP-19 | FIXED y verificado |
| DT-18 (rate limit solo en login) | CP-03, CP-04 | Bloqueo en login verificado; extensión a recuperación pendiente |
| DT-21/DT-23 (transacciones críticas) | CP-11, CP-14 | Parcial; pendiente en `updateOrder`/`deleteOrder` (`confirmOrder` ya es transaccional desde DT-21) |
| DT-24 (entrega sin movimiento de bodega) | CP-14 | FIXED: `/delivery` y `/confirm` verificados el 2026-11-24 (0→1 en ambos) |

### Correcciones aplicadas durante la ejecución

1. Enumeración bajo fallo SMTP: `requestPasswordReset` volvía 500 solo para correos existentes;
   se envolvió `sendRecoveryEmail` en `try/catch` y la respuesta volvió a ser 200 idéntica.
2. Revalidación de `is_active` en `authRequired` y `/api/verify`, sin logs con token/contraseña.
3. Ajustes al guion de prueba (nombre duplicado, horarios ocupados, `USE` ausente en `docker exec`):
   no se contabilizaron como fallos del sistema.

## 4. Cómo reproducirlo / verificar el entorno

```bash
curl -i http://localhost:3000/health          # HTTP/1.1 200 OK · {"status":"ok"}
grep -n '^| CP-' docs/casos-de-prueba.md | tail -20
grep -n 'Resumen de la corrida' docs/casos-de-prueba.md
```

La recreación completa de los 19 casos requiere el guion QA utilizado en la corrida original, que
estaba fuera del repositorio; para una nueva corrida, documentar fecha, base scratch, resultados y
capturas con el mismo formato. CP-14 sí es reproducible desde esta carpeta:

```bash
# Con la API en :3001 contra la base scratch bodega_valenur_cp14
DB_ROOT_PASSWORD='<credencial de desarrollo>' node aevidencias/sistema/comandos/qa-cp14.mjs
cat aevidencias/sistema/comandos/qa-cp14-resultados.json
```

## 5. Capturas asociadas

| Ranura | Contenido esperado | Pie de foto sugerido | Estado |
|---|---|---|---|
| `EV-DOC-04-CAP-01.png` | Resultado de `curl -i /health` con API y BD levantadas | “API y base de datos disponibles durante la corrida” | **PENDIENTE** |
| `EV-DOC-04-CAP-02.png` | Respuesta de login con cabecera `Set-Cookie: token=…; HttpOnly` (token oculto) | “CP-01: sesión JWT en cookie httpOnly” | **PENDIENTE** |
| `EV-DOC-04-CAP-03.png` | Respuestas 201 y 409 de la reserva concurrente (CP-09) | “CP-09: control de concurrencia de horarios” | **PENDIENTE** |
| `EV-DOC-04-CAP-04.png` | Respuesta 413 por imagen de 2 MB (CP-17) | “CP-17: límite de tamaño de imagen” | **PENDIENTE** |
| `EV-DOC-04-CAP-05.png` | Consulta a `tb_warehouse_movements` tras la reejecución de CP-14 (o el JSON `qa-cp14-resultados.json`) | “CP-14 revertificado: `/delivery` y `/confirm` con movimiento de bodega” | **PENDIENTE — reejecución hecha el 2026-11-24; falta la captura** |

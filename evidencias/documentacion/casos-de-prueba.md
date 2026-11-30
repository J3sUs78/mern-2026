# CASOS DE PRUEBA DISEÑADOS

**Proyecto:** Studio Valenur — Plataforma Web de Gestión para PYME de Cuidado Personal, Manicura y Repostería

**Versión:** 1.0 (Informe de avance — Fase 2, Semana 9)

---

## 1. Objetivo

Definir los casos de prueba que verificarán el cumplimiento de los requerimientos funcionales (RF), reglas de negocio (RN) y requerimientos no funcionales (RNF) de prioridad Alta, junto con la corrección de los hallazgos de seguridad e integridad registrados en `docs/contexto/deuda-tecnica.md`. Este documento contiene el **diseño de pruebas** (secciones 1–6) y el **registro de ejecución de las semanas 16–18** (sección 7, actividad 6 del plan de trabajo).

## 2. Fuentes de derivación

Los casos de prueba se derivan de dos fuentes trazables:

1. **Requerimientos de prioridad Alta** documentados en `docs/requerimientos.md` (cada caso referencia los RF/RN/RNF que verifica).
2. **Registro de deuda técnica** (`docs/contexto/deuda-tecnica.md`): cada hallazgo de prioridad Alta queda asociado a al menos un caso de prueba que verificará su corrección (ver sección 5).

## 3. Ambiente y herramientas de ejecución

- **Frontend:** React + Vite, `http://localhost:5173`.
- **Backend:** Node.js/Express, `http://localhost:3000` (API REST).
- **Base de datos:** MariaDB 10.4 en Docker (`docker-compose.yml`), puerto 3306.
- **Herramientas:** navegador web, cliente REST (Postman/Thunder Client/curl), dos sesiones de navegador simultáneas para casos de concurrencia, consola de base de datos para verificación de persistencia.

## 4. Convenciones

- **Estados del caso:** Diseñado → Pendiente de ejecución → Aprobado / Fallido.
- Los casos fallidos se registran con evidencia (captura y/o respuesta HTTP), se corrigen y se re-ejecutan hasta su aprobación.
- **Criterio de aceptación del módulo:** todos los casos asociados a sus RF de prioridad Alta en estado Aprobado.

## 5. Tabla de casos de prueba

### 5.1 Autenticación, sesión y control de acceso

| ID | RF/RN/RNF asociado | Caso de prueba | Precondiciones | Datos de entrada | Pasos | Resultado esperado | Resultado obtenido | Estado |
|---|---|---|---|---|---|---|---|---|
| CP-01 | RF-03, RF-05 | Inicio de sesión con credenciales válidas | Usuario activo registrado | Correo válido y contraseña correcta | 1. `POST /api/login` | 200; cookie `httpOnly` con JWT (expiración 1 h); acceso al dashboard según rol | Ver §7 | Aprobado |
| CP-02 | RF-03, RNF-02 | Inicio de sesión con contraseña incorrecta | Usuario registrado | Correo válido y contraseña errónea | 1. `POST /api/login` | 401; no se emite token; mensaje genérico que no revela la causa del error | Ver §7 | Aprobado con observación |
| CP-03 | RNF-02 (ajuste A2) | Bloqueo por intentos fallidos de login (rate limiting) | Usuario registrado | 6 intentos fallidos consecutivos | 1. `POST /api/login` × 6 | Los primeros 5 intentos responden 401; el 6.º responde 429 (límite excedido) | Ver §7 | Aprobado con observación |
| CP-04 | RF-06 | Recuperación y restablecimiento de contraseña | Usuario registrado | Correo registrado; correo no registrado | 1. `POST /api/forgot-password` 2. Abrir enlace recibido 3. `POST /api/reset-password` | Se envía correo con enlace y token con expiración; la respuesta es idéntica para correos no registrados (sin enumeración de usuarios); token expirado o inválido es rechazado | Ver §7 | Aprobado |
| CP-05 | RF-02, RN-02 | Autorregistro de cliente con RUT opcional | — | Registro sin RUT; con RUT en formato inválido; con RUT válido | 1. `POST /api/register` (cliente) | Sin RUT: registro exitoso; RUT inválido: 400 con error de formato; RUT válido: registro exitoso | Ver §7 | Aprobado |
| CP-06 | RF-08, RNF-03 | Control de acceso por rol (RBAC) en backend y frontend | Sesión activa con rol Cliente | Token JWT de cliente | 1. `GET /api/auth/users` (endpoint administrativo) 2. Intentar acceder a ruta admin en la UI | 403 del middleware `hasPermission`; la interfaz no expone la ruta ni las opciones restringidas | Ver §7 | Aprobado |
| CP-19 | RF-07, RNF-03 | Bloqueo de acceso de usuario desactivado con sesión vigente | Usuario desactivado con JWT aún válido (≤ 1 h) | Token válido de usuario desactivado | 1. Acceder a un endpoint protegido | Acceso denegado (401/403); el middleware de autenticación verifica `is_active` (verifica corrección del hallazgo DT-17) | Ver §7 | Aprobado |

### 5.2 Agenda y reserva de horas

| ID | RF/RN/RNF asociado | Caso de prueba | Precondiciones | Datos de entrada | Pasos | Resultado esperado | Resultado obtenido | Estado |
|---|---|---|---|---|---|---|---|---|
| CP-07 | RF-23 | Consulta de horas disponibles de un servicio | Servicio con programación semanal y una reserva existente | Servicio + fecha | 1. `GET` disponibilidad del servicio para la fecha | Lista de horas programadas excluyendo la hora ya reservada | Ver §7 | Aprobado |
| CP-08 | RF-25 | Rechazo de reserva en fecha u hora pasada | Servicio con programación vigente | Fecha pasada; hora vencida del día actual; hora no programada | 1. Crear pedido con la reserva indicada | 400 con mensaje de validación; no se crea la reserva | Ver §7 | Aprobado |
| CP-09 | RF-24, RF-26, RN-04 | Doble reserva concurrente del mismo horario | Hora disponible para un servicio | Dos sesiones de clientes distintos | 1. Ambos clientes crean pedido con la misma hora en paralelo | Solo una transacción se confirma; la otra recibe 409 (conflicto) y no quedan datos inconsistentes | Ver §7 | Aprobado |
| CP-10 | RF-27 | Liberación de horas al cancelar o rechazar un pedido | Pedido con reserva en estado Solicitada | — | 1. Cancelar/rechazar el pedido 2. Consultar disponibilidad de la fecha | Las horas reservadas quedan liberadas y vuelven a estar disponibles | Ver §7 | Aprobado |

### 5.3 Ciclo de pedidos

| ID | RF/RN/RNF asociado | Caso de prueba | Precondiciones | Datos de entrada | Pasos | Resultado esperado | Resultado obtenido | Estado |
|---|---|---|---|---|---|---|---|---|
| CP-11 | RF-29, RF-30, RN-04 | Creación de pedido con servicio y reserva (transacción atómica) | Cliente autenticado; servicio con `allows_booking` | Productos/servicios + hora disponible | 1. `POST /api/orders` | Pedido creado con sus líneas y reserva en una sola transacción; ante un error intermedio no quedan datos parciales (rollback) | Ver §7 | Aprobado |
| CP-12 | RF-32, RF-33, RF-38, RF-40 | Aprobación de pedido por revisor | Pedido en estado Solicitada | Cantidades aprobadas y comentario | 1. Aprobar el pedido como revisor | Estado pasa a "Aprobada"; se registra en el historial de estados; se envía correo al cliente con el detalle | Ver §7 | Aprobado |
| CP-13 | RF-28, RF-34, RF-35, RF-36 | Flujo completo de contra-oferta de hora | Pedido con servicio reservado | Nueva hora propuesta por el revisor | 1. Revisor propone nueva hora 2. Cliente descarta la línea 3. Revisor re-propone 4. Cliente confirma | Pedido pasa a "En confirmación" con notificación; el descarte habilita la re-propuesta; la confirmación fija la nueva hora y libera la anterior | Ver §7 | Aprobado |
| CP-14 | RF-37, RF-20 | Registro de entrega y descuento de stock | Pedido aprobado con productos con stock | Cantidades entregadas | 1. Bodeguero registra la entrega con `PATCH /api/orders/:id/delivery` 2. Verificar stock y movimientos en BD | Estado "Entregada"; stock descontado de forma transaccional; movimiento registrado en bodega con usuario responsable | Ver §7.2 (corrida 2026-11-18) y §7.5 (reejecución 2026-11-24) | Aprobado el 2026-11-24 con `/delivery` y `/confirm` tras el FIX de DT-24; el Fallido del 2026-11-18 se conserva como registro histórico |

### 5.4 Seguridad y validación de datos

| ID | RF/RN/RNF asociado | Caso de prueba | Precondiciones | Datos de entrada | Pasos | Resultado esperado | Resultado obtenido | Estado |
|---|---|---|---|---|---|---|---|---|
| CP-15 | RNF-04 | Validación de datos de entrada con schemas Zod | Sesión de administrador | Crear producto con campos inválidos/vacíos y campos extra no declarados | 1. `POST /api/products` | 400 con detalle de errores del schema; los campos no declarados no se persisten (verifica corrección del hallazgo DT-12) | Ver §7 | Aprobado |
| CP-16 | RNF-01 | Intento de SQL Injection | — | `' OR '1'='1` en login y en búsqueda de productos | 1. `POST /api/login` 2. `GET` búsqueda de productos | Las consultas parametrizadas neutralizan la entrada; no hay acceso indebido ni exposición de datos | Ver §7 | Aprobado |
| CP-17 | RF-43 | Restricción de tamaño máximo de imagen (2 MB) | Sesión de administrador; producto existente | Imagen mayor a 2 MB | 1. Cargar imagen al producto | La carga es rechazada con mensaje claro al usuario; no se sube a Cloudinary | Ver §7 | Aprobado |

### 5.5 Integración con servicios externos

| ID | RF/RN/RNF asociado | Caso de prueba | Precondiciones | Datos de entrada | Pasos | Resultado esperado | Resultado obtenido | Estado |
|---|---|---|---|---|---|---|---|---|
| CP-18 | RNF-14 | Aislamiento de fallo de servicio externo | Credenciales de Gmail/Cloudinary inválidas (simulado) | — | 1. Ejecutar una operación que envía correo o sube imagen | El fallo del servicio externo se registra y no interrumpe el funcionamiento principal de la aplicación | Ver §7 | Aprobado con observación |

## 6. Trazabilidad con el registro de deuda técnica

Cada hallazgo de prioridad Alta del registro `docs/contexto/deuda-tecnica.md` queda cubierto por al menos un caso de prueba que verificará su corrección durante la fase de pruebas:

| Hallazgo de deuda técnica | Descripción resumida | Caso(s) de prueba que verifican su corrección |
|---|---|---|
| DT-06 | Schemas de pedidos sin conectar a la validación | CP-11, CP-12 |
| DT-12 | `validateSchema` descarta el resultado validado | CP-15 |
| DT-14 | Rutas de roles sin autorización por permiso | CP-06 |
| DT-15 | Enumeración de usuarios en recuperación de contraseña | CP-04 |
| DT-17 | `is_active` no verificado en el middleware de autenticación | CP-19 |
| DT-18 | Rate limiting limitado solo a login | CP-03 (y extensión a `forgot-password`/`reset-password` en CP-04) |
| DT-21/23 | Operaciones críticas sin transacción (DT-22 ya FIXED) | CP-11, CP-14 |
| DT-24 | Entrega sin trazabilidad en bodega (FIX 2026-11-22 en `/delivery` y 2026-11-24 en `/confirm`; verificado en ambos) | CP-14 (ambas variantes, §7.5) |

## 7. Registro de ejecución (S16–S18)

### 7.1 Condiciones de ejecución

- **Fecha:** 2026-11-18 (UTC-3). Ejecución completa de los 19 casos diseñados en la sección 5.
- **Aislamiento de datos:** se creó la base scratch `bodega_valenur_qa` a partir de `db_bodega.sql` (único dump, sin migraciones históricas). **No se modificó la base de desarrollo `bodega_valenur`.**
- **API bajo prueba:** `DB_DATABASE=bodega_valenur_qa node server/index.js` en `http://localhost:3000`. MariaDB 10.4 en Docker (`bodega-db`, healthy).
- **Datos QA:** seis usuarios (ids 10–15) con contraseña `QaPass123!`: Administrador, dos Clientes, Revisor, Bodeguero y un usuario inactivo. Se agregaron dos registros públicos desde CP-05.
- **CP-18:** segunda instancia de la API en `http://localhost:3001` con `SMTP_HOST=127.0.0.1`, `SMTP_PORT=2525`, `EMAIL_USER/EMAIL_PASS` inválidos y credenciales Cloudinary inválidas. No se leyó ni imprimió `.env`.
- **Reproducibilidad:** el guion `qa-run.mjs` y los complementos `qa-cp18.mjs`/`qa-cp04.mjs` se ejecutaron desde `/home/vinuro/.cache/opencode/tmp/opencode/` (fuera del repositorio). Salida JSON en `qa-results.json`.
- **Evidencia de arranque (API + BD levantadas):**

```http
curl -i http://localhost:3000/health
HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8

{"status":"ok"}
```

### 7.2 Resultado de los 19 casos

| ID | Estado | Evidencia obtenida | Observaciones |
|---|---|---|---|
| CP-01 | Aprobado | `POST /api/login` → 200; cookie `token` con `HttpOnly`; JWT `exp - iat = 3600 s` | Cookie de sesión y payload acordes al diseño. |
| CP-02 | Aprobado con observación | 400; `{"message":["Credenciales incorrectas"]}`; sin cookie | Mensaje genérico correcto. El código real es **400**, no 401 como indicaba el diseño. |
| CP-03 | Aprobado con observación | Intentos 1–5 → 400; intento 6 → 429 | El bloqueo funciona en el sexto intento; los fallidos son 400 (diseño: 401). Limitador en memoria por IP+identificador. |
| CP-04 | Aprobado | SMTP normal: existente 200 e inexistente 200 con cuerpo idéntico; token inválido 500; token válido 200. SMTP caído: 200/200 idéntico | Token leído de `tb_users`, nunca de logs. Durante la ejecución se detectó enumeración bajo fallo SMTP y se corrigió (ver 7.3). Token malformado responde 500: rechazado, pero con código no ideal. |
| CP-05 | Aprobado | Sin RUT 201; RUT inválido `123` → 400; RUT válido `90111119-9` → 201 | Ruta real: `POST /api/register-client`. |
| CP-06 | Aprobado | Cliente → `GET /api/users` 403; `GET /api/user/permissions` 200 | El diseño citaba `/api/auth/users`; la ruta real es `/api/users` porque `auth.routes.js` se monta con prefijo `/api`. |
| CP-07 | Aprobado | 200; `availableHours: ["14:11"]` para 2026-11-24 | Servicio 1, programación del martes. |
| CP-08 | Aprobado | 400; `La hora 14:11 de hoy ya pasó. Elige otra.` | No se creó reserva. |
| CP-09 | Aprobado | Cliente A 201 / Cliente B 409; una sola reserva en `tb_service_bookings`; pedido ganador 2 | Verificación en BD del slot `2026-11-24 14:11`. |
| CP-10 | Aprobado | Cancelación 200; reservas tras cancelar 0; disponibilidad 200 con `14:11` libre | La hora volvió a estar disponible. |
| CP-11 | Aprobado | Crear 201 (pedido 4), 1 línea, 1 reserva; duplicado 409; pedidos 1→2→2 | Sin datos parciales tras el conflicto. |
| CP-12 | Aprobado | `PATCH /orders/4/status` 200; estado `Aprobada` en BD; 1 fila en `tb_order_status_history` | Incluye notificación al cliente. |
| CP-13 | Aprobado | Crear 201; aprobar 200 → `En confirmación`; descartar 200; reproponer 200; aceptar 200 → `Aprobada`; reserva final `Reservada 2026-12-01 14:11`; 1 fila de historial de propuesta | Flujo de contraoferta completo. |
| CP-14 | **Fallido** (resultado histórico del 2026-11-18, vía `/confirm`) | Crear 201; aprobar 200; entregar 200 → `Entregada`; stock 1→0; movimientos de bodega 0→0 | Falla la trazabilidad: `confirmOrder` descontaba stock pero no insertaba en `tb_warehouse_movements`. Deuda **DT-24** abierta en ese momento. La porción RF-37 (entrega y descuento transaccional) sí pasa. **FIX (2026-11-22)** en `orderDelivery.controller.js:250-275` y **FIX (2026-11-24)** en `order.controller.js:2279-2314`; reejecutado el 2026-11-24 con dos variantes: ver §7.5. |
| CP-14 (reejecución 2026-11-24) | **Aprobado** en `/delivery` y `/confirm` | Crear 201; aprobar 200; entregar 200 → `Entregada`; stock 1→0; movimientos de bodega 0→1 en ambas variantes sobre `bodega_valenur_cp14` | `/delivery` es el flujo vigente; `/confirm` pasó a Aprobado tras completar el FIX de DT-24 en `confirmOrder`. Registro reproducible en `aevidencias/sistema/comandos/qa-cp14-resultados.json` (última corrida 13:03:20Z). |
| CP-15 | Aprobado | Campo extra declarado en el body → 201 sin persistirse; nombre `<script>` → 400; fila persistida `Producto QA Extra / 1000` | `validateSchema` reemplaza `req.body` con el resultado de Zod (DT-12 FIXED). |
| CP-16 | Aprobado | Login con `' OR '1'='1` → 400 (Zod); búsqueda con la misma cadena → 200; consulta de control devolvió los 11 usuarios de la base scratch | La consulta directa concatenada ilustra el riesgo; la API usa placeholders y no expuso datos. |
| CP-17 | Aprobado | Imagen de 2 MB + 4 KB → 413 `File size limit has been reached`; 0 productos creados | No se intentó subida a Cloudinary. |
| CP-18 | Aprobado con observación | Health 200 antes y después; login 200; `forgot-password` 200 con SMTP caído; pedido 201; producto sin imagen 201; producto con imagen 500; consulta posterior 200 | El proveedor caído no derriba la API ni bloquea los flujos sin imagen. La subida con Cloudinary inválido aborta **ese** producto, sin persistencia parcial. |
| CP-19 | Aprobado | Login 200 del usuario 15; tras `is_active = 0`, `GET /api/profile` → 401 `{"message":"Unauthorized"}` | Verifica la revalidación de sesión (DT-17 FIXED). |

**Resumen de la corrida 2026-11-18:** 15 Aprobado, 3 Aprobado con observación, 1 Fallido (CP-14). Los 19 casos fueron ejecutados; ninguno quedó sin ejecutar. **Estado tras la reejecución de CP-14 (2026-11-24):** 16 Aprobado, 3 Aprobado con observación, 0 Fallido, sin reescribir el resultado histórico (§7.5). DT-24 quedó **FIXED** en `/delivery` y `/confirm`.

### 7.3 Correcciones aplicadas durante la ejecución

1. **Enumeración bajo fallo de SMTP (CP-04/CP-18).** La primera corrida de CP-18 mostró que `requestPasswordReset` devolvía 500 solo cuando el correo existía y el SMTP fallaba, mientras que un correo inexistente devolvía 200: una vía de enumeración en escenario degradado. Se envolvió `sendRecoveryEmail` en `try/catch` (`auth.controller.js`): el error se registra en logs y la respuesta sigue siendo 200 con el mensaje genérico. **Re-ejecución:** SMTP normal y SMTP caído devuelven 200 idéntico para correo existente e inexistente.
2. **Riesgos de seguridad cerrados antes de la corrida:** revalidación de `is_active` en `authRequired` y `/api/verify` (CP-19), eliminación de logs con token/contraseña y respuesta uniforme en recuperación (CP-04), `updateStock` transaccional con `req.user.id` (no cubierto directamente por un caso de los 19, verificado por inspección y rollback).
3. **Ajustes al guion de prueba (no al producto):** nombre de registro duplicado, campo `newPassword` mal escrito, horarios ya ocupados, producto sin stock y falta de `USE` en `docker exec`. Ninguno se contabilizó como fallo del sistema.

### 7.4 Hallazgos abiertos confirmados por la ejecución

> Estado al cierre documental del 2026-11-24: DT-24 quedó **FIXED** en `/delivery` y `/confirm`; los demás siguen abiertos.
> La reejecución de CP-14 se registró sin reescribir el resultado de la corrida de 2026-11-18 (§7.5).

- **DT-24 (medio, FIXED 2026-11-24):** entrega sin movimiento de bodega, confirmado por CP-14 el 2026-11-18. `registerDelivery` (`orderDelivery.controller.js:250-275`) y `confirmOrder` (`order.controller.js:2279-2314`) insertan el movimiento con `user_id` de la sesión dentro de la misma transacción que descuenta el stock; el segundo escribe `Descontar Stock` o `Agregar Stock` según el delta. La reejecución del 2026-11-24 confirma 0→1 movimientos por `/delivery` y por `/confirm` (**Aprobado** en ambas variantes).
- **DT-18 (medio):** el limitador de intentos cubre solo `/api/login`; `forgot-password` y `reset-password` siguen sin límite (CP-03/CP-04).
- **Validación de tokens de reset:** un JWT malformado responde 500 en vez de 400 (CP-04). El token es rechazado, pero el código de estado no distingue entrada inválida de error interno.
- **Códigos de respuesta del diseño:** CP-02 y CP-03 preveían 401 para credenciales inválidas; la implementación responde 400. Se documenta la divergencia sin cambiar el comportamiento.

### 7.5 Reejecución de CP-14 (2026-11-24)

CP-14 se redefine al **flujo vigente de entrega** (`PATCH /api/orders/:id/delivery`), que es el que
la aplicación usa hoy para registrar retiros y descuentos. Se ejecutaron dos variantes sobre la base
scratch `bodega_valenur_cp14` (creada desde `db_bodega.sql`, 24 tablas) con la API en `:3001` y el
producto 2 (`Aplicado de Acondicionador de Bambú`, stock inicial 1). Usuarios QA de los roles
Cliente, Revisor y Bodeguero; la base de desarrollo no se modificó.

| Variante | Endpoint de entrega | Crear | Aprobar | Entregar | Estado final | Stock | Movimientos | Resultado |
|---|---|---|---|---|---|---|---|---|
| A — caso histórico | `PATCH /api/orders/:id/confirm` | 201 | 200 | 200 | `Entregada` | 1→0 | 0→1 | **Aprobado** |
| B — flujo vigente | `PATCH /api/orders/:id/delivery` | 201 | 200 | 200 | `Entregada` | 1→0 | 1→2 | **Aprobado** |

- Ambas variantes dejan una fila en `tb_warehouse_movements` con su detalle de producto, dentro de
  la misma transacción que descuenta el stock (RF-20, DT-24 **FIXED**).
- La variante A quedó Aprobada tras completar el FIX en `confirmOrder`
  (`order.controller.js:2279-2307`): escribe `Descontar Stock` o `Agregar Stock` según el sentido
  del ajuste, con `user_id` de la sesión y `stock_at_movement` previo.
- Controles adicionales sobre `/confirm`: 401 sin sesión, 403 sin `order:confirm` y 400 con cantidad
  superior a la aprobada. Una devolución de stock (entregado 1→0) registró `Agregar Stock` y
  restauró el inventario 1→2 sin cambiar el estado del pedido.
- Registro reproducible: `aevidencias/sistema/comandos/qa-cp14.mjs` y
  `aevidencias/sistema/comandos/qa-cp14-resultados.json` (fecha `2026-11-24T13:03:20.851Z`).
- Captura asociada: `EV-DOC-04-CAP-05.png` (pendiente).

---

*Fin del documento de casos de prueba.*

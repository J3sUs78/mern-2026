# HISTORIAS DE USUARIO — STUDIO VALENUR

**Proyecto:** Studio Valenur — Plataforma Web de Gestión para PYME de Cuidado Personal, Manicura y Repostería

**Fecha:** 2026-11-20 · **Actualizado:** 2026-11-23 · **Versión:** 1.2

**Metodología:** Scrum adaptado al contexto académico (dos estudiantes acreditados en `README.md`): backlog priorizado con MoSCoW, estimación en puntos de historia (Fibonacci) y validación con casos de prueba.

**Fuente:** comportamiento real del código (`server/`, `client/src/`), `docs/requerimientos.md`, `docs/requerimientos-trazabilidad.md` (numeración canónica RF-41–RF-44), `docs/.context/proyecto-indice.md`, `docs/backlog.md` y `docs/sprint-board.md`.

> La numeración RF de este documento sigue `docs/requerimientos-trazabilidad.md`, que resuelve el RF-40 duplicado del documento base: **RF-40 = abono de reserva**, **RF-41–RF-44 = integraciones externas**.

---

## 1. Actores

| Rol | Responsabilidad en el sistema |
|---|---|
| **Cliente** | Consultar catálogo, reservar horas, crear pedidos, responder contraofertas y seguir sus solicitudes |
| **Administrador** | Supervisar todas las áreas; gestionar usuarios, roles, permisos, agenda y métricas |
| **Revisor** | Aprobar o rechazar pedidos, proponer nuevas horas y validar solicitudes |
| **Bodeguero** | Gestionar productos, stock y movimientos; confirmar entregas y abonos |
| **Funcionario** | Consultar catálogos y crear pedidos internos |

Convenciones de la tabla resumen:

- **Prioridad:** `Alta` equivale a *Must Have* en `docs/backlog.md`; `Media` a *Should Have*.
- **Pts:** estimación Fibonacci (1, 2, 3, 5, 8) del esfuerzo original de implementación.
- **Backlog:** ítem F1/F2/F3 al que se vincula la historia.
- **Estado:** `Implementado` según el código actual; cuando hay deuda abierta se marca con el ID de `docs/contexto/deuda-tecnica.md`.

---

## 2. Tabla resumen (27 historias · 137 puntos)

| ID | Historia (resumen) | Rol | Prioridad | RF / RN | Backlog | Pts | Estado |
|---|---|---|---|---|---|---:|---|
| HU-01 | Registrarse y verificar la cuenta | Cliente | Alta | RF-02, RN-02 | F2-01 | 5 | Implementado |
| HU-02 | Iniciar sesión con correo o RUT | Todos | Alta | RF-03–RF-05 | F2-01 | 5 | Implementado |
| HU-03 | Recuperar la contraseña | Todos | Alta | RF-06 | F2-01 | 3 | Implementado · DT-18 |
| HU-04 | Editar el perfil propio y el correo | Todos | Alta | D-012 | F2-01 | 5 | Implementado |
| HU-05 | Administrar usuarios internos | Administrador | Alta | RF-01, RF-07 | F2-01 | 5 | Implementado |
| HU-06 | Asignar permisos por rol | Administrador | Alta | RF-09–RF-11 | F2-01 | 5 | Implementado |
| HU-07 | Navegar solo según el rol | Todos | Alta | RF-08, RF-12 | F2-01 | 3 | Implementado |
| HU-08 | Gestionar productos y servicios | Admin / Bodeguero | Alta | RF-13, RF-14, RF-17–RF-19, RF-43, RF-44 | F2-02 | 8 | Implementado |
| HU-09 | Administrar categorías, unidades y departamentos | Administrador | Media | RF-15, RF-16 | F2-02 | 5 | Implementado |
| HU-10 | Ocultar un producto sin borrarlo | Admin / Bodeguero | Media | D-010 | F2-02 | 2 | Implementado |
| HU-11 | Consultar el catálogo | Cliente / Funcionario | Alta | RF-13 | F2-02 | 3 | Implementado |
| HU-12 | Configurar la agenda semanal | Administrador | Alta | RF-21, RF-22 | F2-03 | 5 | Implementado |
| HU-13 | Consultar horas disponibles | Cliente | Alta | RF-23, RF-25 | F2-03 | 3 | Implementado |
| HU-14 | Reservar una hora al pedir | Cliente | Alta | RF-24, RF-26, RN-04 | F2-03 | 8 | Implementado |
| HU-15 | Recibir recordatorios de la cita | Cliente | Media | RF-41 | F2-05 | 5 | Implementado |
| HU-16 | Crear un pedido con reservas | Cliente / Funcionario | Alta | RF-29, RF-30, RF-32, RN-04 | F2-04 | 8 | Implementado · DT-06/DT-23 |
| HU-17 | Seguir el estado del pedido | Cliente | Alta | RF-31, RF-38 | F2-04 | 5 | Implementado |
| HU-18 | Aprobar o rechazar pedidos | Revisor | Alta | RF-33, RF-34, RF-42 | F2-04 | 5 | Implementado |
| HU-19 | Proponer otra hora (contraoferta) | Revisor | Alta | RF-28, RF-36, RF-41 | F2-04 | 8 | Implementado |
| HU-20 | Confirmar o descartar líneas | Cliente | Alta | RF-28, RF-35 | F2-04 | 5 | Implementado |
| HU-21 | Confirmar la entrega | Bodeguero | Alta | RF-37, RF-38, RF-45 | F2-04 | 5 | Fallido en la corrida 2026-11-18 con `/confirm`; CP-14 Aprobado el 2026-11-24 con `/delivery` y `/confirm` (DT-24 FIXED) |
| HU-22 | Cancelar una solicitud y liberar la hora | Cliente | Alta | RF-27 | F2-04 | 3 | Implementado |
| HU-23 | Registrar el abono de una reserva | Admin / Bodeguero | Alta | RF-40 | F2-04 | 5 | Implementado |
| HU-24 | Registrar movimientos de stock | Bodeguero | Media | RF-19, RF-20 | F2-02 | 5 | Implementado |
| HU-25 | Ver notificaciones por rol | Todos | Media | RF-41 | F2-05 | 5 | Implementado |
| HU-26 | Consultar métricas del negocio | Administrador | Media | D-008 | F2-06 | 8 | Implementado |
| HU-27 | Avisar cita cancelada y atender pendientes | Funcionario / Cliente | Alta | RF-49, RF-50 | F2-05 | 5 | Implementado |

**Totales por épica**

| Épica | Historias | Puntos |
|---|---:|---:|
| 1. Acceso y gestión de cuenta | 5 | 23 |
| 2. Roles y permisos | 2 | 8 |
| 3. Catálogo de productos y servicios | 4 | 18 |
| 4. Agenda y reservas | 4 | 21 |
| 5. Pedidos y contraoferta | 8 | 44 |
| 6. Bodega e inventario | 1 | 5 |
| 7. Notificaciones y métricas | 3 | 18 |
| **Total** | **27** | **137** |

---

## 3. Épica 1 — Acceso y gestión de cuenta

### HU-01 — Registro público de clienta

`Cliente` · `Alta` · `RF-02, RN-02` · `5 pts` · `F2-01`

**Historia:** Como clienta, quiero registrarme con mi correo y un RUT opcional, para solicitar servicios sin depender de un usuario interno.

**Criterios de aceptación**

- Dado el formulario público `/registro`, cuando envío datos válidos, se crea la cuenta **inactiva** y recibo un correo de verificación.
- Hasta confirmar el enlace `GET /verify-email/:token`, mi cuenta no puede iniciar sesión.
- Si ingreso RUT, debe cumplir `12345678-K`; el registro está limitado a 5 intentos por hora (HTTP 429).

### HU-02 — Inicio de sesión seguro

`Todos` · `Alta` · `RF-03–RF-05` · `5 pts` · `F2-01`

**Historia:** Como usuario, quiero entrar con mi correo o RUT y contraseña, para acceder solo a mis funciones.

**Criterios de aceptación**

- El sistema compara la contraseña con bcrypt y emite un JWT de 1 hora en cookie `httpOnly`.
- Una cuenta desactivada pierde la sesión de inmediato, aunque el token siga vigente (`is_active` se revalida por request).
- Tras 5 intentos fallidos en 15 minutos se bloquea el acceso temporalmente con respuesta 429.

### HU-03 — Recuperación de contraseña sin exponer cuentas

`Todos` · `Alta` · `RF-06` · `3 pts` · `F2-01`

**Historia:** Como usuario que olvidó su clave, quiero recibir un enlace de restablecimiento, para recuperar el acceso sin ayuda.

**Criterios de aceptación**

- La respuesta es siempre la misma, exista o no el correo, incluso si falla el SMTP (anti-enumeración).
- El token de reset expira en 1 hora y solo permite definir una nueva contraseña.
- Deuda abierta DT-18: `forgot-password` y `reset-password` aún no tienen rate limit, y un token malformado responde 500 en vez de 400.

### HU-04 — Edición segura del perfil propio

`Todos` · `Alta` · `D-012` · `5 pts` · `F2-01`

**Historia:** Como usuario, quiero actualizar mi nombre y RUT, y solicitar un cambio de correo, para mantener mis datos al día sin tocar cuentas ajenas.

**Criterios de aceptación**

- `PATCH /users/me/profile` deriva la identidad desde `req.user`; no acepta ID de usuario ni rol/departamento.
- El correo nuevo queda en `pending_email` y solo se aplica al confirmar el enlace enviado a esa dirección.
- Todos los roles tienen `profile:update`; `user:update` permanece reservado a Administrador.

### HU-05 — Administrar usuarios internos

`Administrador` · `Alta` · `RF-01, RF-07` · `5 pts` · `F2-01`

**Historia:** Como administrador, quiero crear, activar y desactivar cuentas del equipo, para controlar quién opera la plataforma.

**Criterios de aceptación**

- El alta de usuarios internos (`POST /register`) exige el permiso `user:create`.
- Puedo listar usuarios, editar otra cuenta y darla de baja lógica (`is_active`) sin eliminarla.

---

## 4. Épica 2 — Roles y permisos

### HU-06 — Configurar permisos por rol

`Administrador` · `Alta` · `RF-09–RF-11` · `5 pts` · `F2-01`

**Historia:** Como administrador, quiero asignar y activar/desactivar permisos por rol, para que cada persona solo acceda a lo que le corresponde.

**Criterios de aceptación**

- El sistema administra 32 permisos granulares (p. ej. `order:approve`, `order:deliver`, `product:update`, `schedule:manage`, `report:view`); los conteos activos por rol son Admin 30, Bodeguero 20, Funcionario 11, Revisor 10 y Cliente 4.
- La siembra activa asigna 30 permisos a Administrador, 20 a Bodeguero, 11 a Funcionario, 10 a Revisor y 4 a Cliente.
- Los cambios se gestionan en `/roles-tools` y el backend los consulta en cada petición, sin caché.
- Desde `/roles-tools` se pueden crear roles (nombre y permisos opcionales), renombrarlos y activarlos/desactivarlos. Un rol desactivado bloquea el acceso de sus usuarios; no se puede desactivar Administrador ni el rol propio.

### HU-07 — Navegación restringida por perfil

`Todos` · `Alta` · `RF-08, RF-12` · `3 pts` · `F2-01`

**Historia:** Como usuario, quiero ver solo las opciones de mi rol, para no acceder a funciones ajenas.

**Criterios de aceptación**

- El menú lateral y las rutas se filtran con `routePermissions` en `client/src/utils/roleOptions.js`.
- Una ruta no autorizada redirige a `/home` mediante `ProtectedRoute`.
- El middleware `hasPermission` bloquea la operación en backend aunque se manipule el cliente.

---

## 5. Épica 3 — Catálogo de productos y servicios

### HU-08 — Gestionar productos y servicios

`Admin / Bodeguero` · `Alta` · `RF-13, RF-14, RF-17–RF-19, RF-43, RF-44` · `8 pts` · `F2-02`

**Historia:** Como administrador o bodeguero, quiero crear productos y servicios con categoría, unidad, precio, stock e imagen, para mantener el catálogo actualizado.

**Criterios de aceptación**

- Cada ítem define si es reservable (`allows_booking`) y muestra una imagen servida desde Cloudinary.
- La carga de imágenes está limitada a 2 MB y el archivo temporal se elimina después de subirlo.
- Los campos obligatorios se validan con schemas Zod antes de persistir.

### HU-09 — Mantenedores de catálogo

`Administrador` · `Media` · `RF-15, RF-16` · `5 pts` · `F2-02`

**Historia:** Como administrador, quiero administrar categorías, unidades y departamentos, para organizar los productos y al equipo.

**Criterios de aceptación**

- CRUD con activar/desactivar para cada mantenedor (`/categories`, `/units`, `/departments`).
- Puedo asignar usuarios a departamentos; el detalle se usa en las notificaciones de estado.

### HU-10 — Ocultar un producto sin eliminarlo

`Admin / Bodeguero` · `Media` · `D-010` · `2 pts` · `F2-02`

**Historia:** Como personal, quiero ocultar temporalmente un producto, para no perder su imagen ni su historial.

**Criterios de aceptación**

- `PATCH /products/:id/visibility` actualiza solo `is_active` con permiso `product:update`.
- El catálogo público deja de mostrar el producto, pero su imagen se conserva al volver a publicarlo.

### HU-11 — Consultar el catálogo

`Cliente / Funcionario` · `Alta` · `RF-13` · `3 pts` · `F2-02`

**Historia:** Como clienta, quiero ver servicios y productos con fotos, descripción y disponibilidad, para decidir qué solicitar.

**Criterios de aceptación**

- La vista muestra solo productos activos (`is_active = 1`).
- Distingue servicios reservables de productos controlados por stock.

---

## 6. Épica 4 — Agenda y reservas

### HU-12 — Configurar la agenda semanal

`Administrador` · `Alta` · `RF-21, RF-22` · `5 pts` · `F2-03`

**Historia:** Como administrador, quiero definir los horarios atendidos por cada servicio, para ofrecer citas reales.

**Criterios de aceptación**

- La agenda se configura por servicio, día de semana y franja horaria en `/service-schedule`.
- No se permiten dos franjas iguales para el mismo servicio y día.

### HU-13 — Consultar horas disponibles

`Cliente` · `Alta` · `RF-23, RF-25` · `3 pts` · `F2-03`

**Historia:** Como clienta, quiero ver las horas libres de un servicio en una fecha, para elegir cuándo ir.

**Criterios de aceptación**

- La respuesta excluye fechas pasadas, horas ya vencidas del día actual y horarios no programados.
- La disponibilidad semanal refleja los cupos ya reservados.

### HU-14 — Reservar una hora al pedir

`Cliente` · `Alta` · `RF-24, RF-26, RN-04` · `8 pts` · `F2-03`

**Historia:** Como clienta, quiero reservar una hora al formar mi pedido, para asegurar mi cupo.

**Criterios de aceptación**

- La clave única `uk_booking_active_slot` impide dos citas activas para la misma fecha y hora.
- La creación del pedido y la reserva ocurren en una sola transacción (RN-04).
- Al cancelar o rechazar el pedido, los triggers liberan la hora reservada.

### HU-15 — Recibir recordatorios de la cita

`Cliente` · `Media` · `RF-41` · `5 pts` · `F2-05`

**Historia:** Como clienta, quiero recibir recordatorios 24 h y 2 h antes de mi cita, para no olvidarla.

**Criterios de aceptación**

- El scheduler envía un correo por reserva y por evento (24 h / 2 h), sin duplicados.
- Cada envío queda registrado en `tb_booking_reminders`.

---

## 7. Épica 5 — Pedidos y contraoferta

### HU-16 — Crear un pedido con reservas

`Cliente / Funcionario` · `Alta` · `RF-29, RF-30, RF-32, RN-04` · `8 pts` · `F2-04`

**Historia:** Como clienta, quiero pedir varios productos o servicios con cantidades y elegir hora para los servicios, para hacer una sola solicitud.

**Criterios de aceptación**

- `POST /orders` valida el cuerpo con `createOrderSchema` y crea el pedido en estado **Solicitada**.
- Solo los ítems con `allows_booking = 1` pueden llevar reserva de hora.
- Deuda abierta: DT-06 (validación Zod incompleta en otras mutaciones) y DT-23 (`updateOrder`/`deleteOrder` sin transacción).

### HU-17 — Seguir el estado del pedido

`Cliente` · `Alta` · `RF-31, RF-38` · `5 pts` · `F2-04`

**Historia:** Como clienta, quiero ver el listado y detalle de mis pedidos con su estado e historial, para saber en qué van.

**Criterios de aceptación**

- Solo veo mis propios pedidos; el Administrador ve todos (`order:view_all`).
- Los estados son **Solicitada, Aprobada, Rechazada, En confirmación, Entregada y Cancelada**, cada uno con un mensaje explicativo.
- Cada cambio queda en `tb_order_status_history`.

### HU-18 — Aprobar o rechazar pedidos

`Revisor` · `Alta` · `RF-33, RF-34, RF-42` · `5 pts` · `F2-04`

**Historia:** Como revisor, quiero aprobar o rechazar pedidos indicando cantidades aprobadas y un comentario, para formalizar la solicitud.

**Criterios de aceptación**

- `PATCH /orders/:id/status` registra la decisión, el historial y envía correo con el detalle al cliente.
- Rechazar exige motivo, libera las horas reservadas y marca el pedido como **Rechazada**.
- El correo incluye productos, reservas de hora y departamento.

### HU-19 — Proponer otra hora (contraoferta)

`Revisor` · `Alta` · `RF-28, RF-36, RF-41` · `8 pts` · `F2-04`

**Historia:** Como revisor, quiero proponer una nueva hora cuando la original no sirve, para no perder la venta.

**Criterios de aceptación**

- `PATCH /orders/:id/hours` crea la reserva en estado **Propuesta** y el pedido pasa a **En confirmación**.
- Se recalcula la disponibilidad y se notifica por correo a la clienta.
- Si la clienta rechaza la hora, puedo reproponer las veces que sea necesario.

### HU-20 — Confirmar o descartar líneas

`Cliente` · `Alta` · `RF-28, RF-35` · `5 pts` · `F2-04`

**Historia:** Como clienta, quiero aceptar o descartar cada línea de un pedido en confirmación, para tener la última palabra sobre mi pedido.

**Criterios de aceptación**

- `PATCH /orders/:id/client-confirm` opera por línea, no solo por pedido completo.
- Si queda alguna hora rechazada, el pedido permanece **En confirmación** y el revisor puede reproponer.
- Si no quedan líneas activas, el pedido pasa a **Cancelada** y se liberan las reservas.

### HU-21 — Confirmar la entrega

`Bodeguero` · `Alta` · `RF-37, RF-38` · `5 pts` · `F2-04`

**Historia:** Como bodeguero, quiero registrar las cantidades entregadas y cerrar el pedido, para dejar constancia de la entrega.

**Criterios de aceptación**

- `PATCH /orders/:id/confirm` valida el cuerpo, descuenta el stock y cambia el estado a **Entregada**.
- La operación es transaccional, registra auditoría y notifica al cliente.
- **Brecha DT-24 (CP-14 Fallido en la corrida 2026-11-18):** el descuento no generaba el movimiento de bodega correspondiente en `tb_warehouse_movements`. **FIX (2026-11-22)** en `orderDelivery.controller.js:250-275` y **FIX (2026-11-24)** en `order.controller.js:2279-2314`; reejecutado el 2026-11-24: 0→1 movimientos y Aprobado con `/delivery` y con `/confirm`.

### HU-22 — Cancelar una solicitud y liberar la hora

`Cliente` · `Alta` · `RF-27` · `3 pts` · `F2-04`

**Historia:** Como clienta, quiero cancelar mi solicitud antes de la revisión, para liberar el cupo si ya no lo necesito.

**Criterios de aceptación**

- `PATCH /orders/:id/cancel` deja historial, marca la baja lógica y libera la reserva.
- También puedo cancelar un servicio puntual dentro de un pedido con más líneas.

### HU-23 — Registrar el abono de una reserva

`Admin / Bodeguero` · `Alta` · `RF-40` · `5 pts` · `F2-04`

**Historia:** Como personal, quiero registrar manualmente el abono recibido y su medio de pago, para dejar trazabilidad sin integrar una pasarela.

**Criterios de aceptación**

- El abono es el 30 % del precio del servicio (mínimo CLP 1.000, redondeo a centenas) con vencimiento de 24 h.
- El estado **Vencido** se deriva de la fecha límite: no cancela la cita automáticamente.
- `POST /bookings/:id/deposit` guarda monto, método, nota, usuario y fecha, una sola vez, de forma transaccional.
- La clienta visualiza monto, plazo y estado del abono en el detalle de sus pedidos.

---

## 8. Épica 6 — Bodega e inventario

### HU-24 — Registrar movimientos de stock

`Bodeguero` · `Media` · `RF-19, RF-20` · `5 pts` · `F2-02`

**Historia:** Como bodeguero, quiero registrar entradas, salidas e inventarios con motivo, para saber cuánto hay y quién lo movió.

**Criterios de aceptación**

- Cada movimiento actualiza el stock y guarda la cantidad en ese momento en `tb_warehouse_movements`.
- El historial se consulta en `/warehouse-movements` con búsqueda y filtro por tipo.
- La vista prioriza productos activos sin stock o con ≤ 5 unidades (mismo umbral que campana y reportes).

---

## 9. Épica 7 — Notificaciones y métricas

### HU-25 — Ver notificaciones por rol

`Todos` · `Media` · `RF-41` · `5 pts` · `F2-05`

**Historia:** Como usuario, quiero ver avisos según mi rol, para atender lo que me toca sin revisar toda la información.

**Criterios de aceptación**

- Admin y Revisor ven pedidos por autorizar, en confirmación y rechazados por reproponer.
- Admin y Bodeguero ven pedidos por entregar y stock bajo; Admin también ve las reservas de hoy.
- Funcionario y Cliente ven sus últimos 5 pedidos y próximos 3 servicios.
- La campana actualiza cada 60 s y guarda los leídos en `localStorage` por usuario.

### HU-26 — Consultar métricas del negocio

`Administrador` · `Media` · `D-008` · `8 pts` · `F2-06`

**Historia:** Como administrador, quiero ver indicadores agregados en un rango de fechas, para tomar decisiones sin cruzar planillas.

**Criterios de aceptación**

- `GET /reports/summary?days=...` admite 7, 30, 90, 182 o 365 días; cualquier otro valor cae a 90.
- Muestra pedidos por estado, valor entregado, ticket promedio, top 5 productos, clientes con recompra, ocupación de agenda, próximas reservas, tasa de cancelación y stock crítico.
- El rango se calcula en hora local y se envía como instante UTC (MariaDB guarda UTC).

### HU-27 — Aviso por cita cancelada y panel rápido del Funcionario

`Funcionario / Cliente` · `Alta` · `RF-49, RF-50` · `5 pts` · `F2-05`

**Historia:** Como funcionario, quiero enterarme de una cita cancelada y ver mis pendientes en un
solo lugar, para coordinar la entrega de los productos sin revisar todas las órdenes; como clienta,
quiero que la cancelación quede registrada y que mis productos sigan entregables.

**Criterios de aceptación**

- Al cancelar una cita (`PATCH /orders/:id/services/:productId/cancel`) se escribe un mensaje en el
  hilo del pedido con autor, servicio y horario; el pedido sigue `Aprobada` y los productos físicos
  se entregan igual, con el servicio excluido del total del pedido.
- El buzón designado `order.booking_cancelled` recibe el correo y el personal recibe la notificación
  web `booking_cancelled`, cuyo enlace abre `/orders/:id/messages`. Si cancela el personal también se
  avisa a la dueña; el autor queda excluido y un fallo de correo/campana no revierte la cancelación.
- El panel del Funcionario muestra entregas, autorizaciones según permisos y citas canceladas desde
  notificaciones, y ofrece «Crear pedido» (`/orders?tab=create`) y «Todas las órdenes».
- No hay reagendamiento automático: la decisión es avisar y permitir la entrega (D-022).

---

## 10. Cobertura, trazabilidad y brechas

| Épica | RF cubiertos |
|---|---|
| Acceso y cuenta | RF-01–RF-07, RF-41, RN-02, D-012 |
| Roles y permisos | RF-08–RF-12 |
| Catálogo | RF-13–RF-19, RF-43, RF-44, D-010 |
| Agenda y reservas | RF-21–RF-26, RN-04, RF-41 |
| Pedidos y contraoferta | RF-27–RF-40, RF-42, RN-04 |
| Bodega | RF-19, RF-20 |
| Notificaciones y métricas | RF-41, RF-47, RF-49, RF-50, D-008 |

**Deuda vinculada a las historias** (detalle en `docs/contexto/deuda-tecnica.md`):

| Deuda | Historia afectada | Impacto |
|---|---|---|
| DT-24 | HU-21 | CP-14 Fallido en 2026-11-18 con `/confirm`: la entrega descontaba stock pero no registraba el movimiento de bodega. FIX 2026-11-22 en `/delivery` y 2026-11-24 en `/confirm`; verificado el 2026-11-24 con 0→1 movimientos en ambos |
| DT-18 | HU-03 | Sin rate limit en recuperación; token malformado devuelve 500 |
| DT-23 | HU-16 | `updateOrder` / `deleteOrder` sin transacción |
| DT-06 | HU-16 | Validación Zod incompleta en mutaciones de pedidos |

**Fuera de alcance** según la priorización de `docs/requerimientos.md`: pagos en línea, notificaciones push, versión móvil/PWA y facturación electrónica.

---

## 11. Referencias

- `docs/requerimientos.md` — requerimientos funcionales, no funcionales y reglas de negocio.
- `docs/requerimientos-trazabilidad.md` — numeración canónica RF y mapeo con objetivos específicos.
- `docs/backlog.md` — backlog por fases y priorización MoSCoW (ítems F1–F3).
- `docs/sprint-board.md` — tablero Scrum, sprints y definición de Done.
- `docs/casos-de-prueba.md` — casos de prueba y resultados de ejecución (§7).
- `docs/contexto/deuda-tecnica.md` — inventario de bugs y riesgos abiertos.
- `docs/.context/proyecto-indice.md` — índice técnico derivado del código.

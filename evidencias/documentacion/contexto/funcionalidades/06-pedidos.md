# Funcionalidad — Pedidos (ciclo completo)

**RF asociados:** RF-29 a RF-40, RF-45, RF-46, RF-48–RF-50, RN-04 · **Código:** `server/controllers/{order,orderDelivery,orderMessage}.controller.js`, `server/routes/order.routes.js`, `server/utils/orderNotificationActions.js`, `client/src/components/Orders/`, `client/src/context/OrdersContext.jsx`

## Flujo de estados (`tb_order_status`)

```
1 Solicitada ──revisor aprueba──► 2 Aprobada ──estudio atiende / bodega entrega──► 4 Entregada
      │                                │
      │                                └─si cambió hora─► 6 En confirmación ─┐
      │                                                                     │
      └──revisor rechaza──► 3 Rechazada        cliente responde por línea:  │
                                                          todo ok ─► 2 Aprobada
                                                          descartó todo ─► 5 Cancelada
                                                          rechazó hora ─► se queda en 6
1 Solicitada ──clienta cancela──► 5 Cancelada
2 Aprobada ──responsable cancela──► 5 Cancelada
```

- Estados por línea (`tb_order_products.line_status`): `Pendiente` | `Confirmado` | `Descartado`.
- «Listo para retiro» es un **estado derivado** de `tb_order_products.ready_at`, no un `order_status` nuevo; el pedido conserva su estado (normalmente 2 Aprobada) hasta que se entregan/atienden todas las líneas aprobadas.
- Estados de reserva: `Reservada` | `Sugerida` | `Propuesta` | `Rechazada` | `Cancelada`.
- Auditoría: cada cambio escribe en `tb_order_status_history` (`status_id` guarda el **nombre** del estado, `changed_by`, `description`, `changed_at`). Marcar listo para retiro agrega una fila con el estado actual y la descripción «Productos listos para retiro».

## Endpoints

| Método + Ruta | Permiso | Función |
|---|---|---|
| `POST /api/orders` | `order:create` | Crear pedido (`validateSchema(createOrderSchema)` + transacción + reserva de horas) |
| `GET /api/user/orders` | `order:view` | Pedidos propios |
| `PATCH /api/orders/:id/cancel` | `order:view` | La clienta cancela su solicitud antes de revisión; libera la hora y deja historial |
| `GET /api/orders` | `order:view` o `order:view_all` | Todos, filtrados por rol (Admin todo; Revisor 1/6; Bodeguero 2; resto 403) |
| `GET /api/orders/approve` | `order:view` | Historial de gestión del Revisor (deduplicado por pedido) |
| `GET /api/orders/confirm` | `order:view` | Historial de entregas/cancelaciones del Bodeguero |
| `GET /api/orders/:id` | `order:view` | Detalle con usuario, departamento y productos (`image_url`); valida `id`; Cliente solo ve sus órdenes; 404 si está inactiva |
| `GET /api/orders/:id/services/:productId/availability` | `order:approve` | Disponibilidad de aprobación para un servicio de la orden |
| `PUT /api/orders/:id` | `order:update` | Editar pedido propio solo en estado Solicitada (`order_status_id = 1`); escribe `requested_quantity` |
| `DELETE /api/orders/:id` | `order:delete` | Baja lógica (`is_active = 0`) + `releaseBookings` (libera horas); no-admin solo estado Solicitada |
| `PATCH /api/orders/:id/status` | `order:approve` | Revisor aprueba/rechaza (`validateSchema(statusOrderSchema)`) |
| `PATCH /api/orders/:id/client-confirm` | `order:view` | Cliente responde por línea (contra-oferta) |
| `PATCH /api/orders/:id/hours` | `order:approve` | Revisor re-propone horas |
| `PATCH /api/orders/:id/confirm` | `order:confirm` | Estudio registra atención/entrega (`validateSchema(statusOrderSchema)`); transacción; cancela y libera hora si corresponde |
| `PATCH /api/orders/:id/services/:productId/cancel` | `order:view` u `order:view_all` | Cancela el servicio reservado: dueña o personal con `order:view_all`; deja mensaje en el hilo y avisa por correo/campana (§5d) |
| `PATCH /api/orders/:id/ready` | `order:deliver` | Marca líneas físicas pendientes como listas para retiro (`readySchema`, `ready_at`, `ready_by = req.user.id`); responde `{ marked, orderId }` |
| `PATCH /api/orders/:id/ready/:orderProductId` | `order:deliver` | Quita la marca de una línea pendiente (`ready_at`/`ready_by` a NULL); responde `{ unmarked, orderId, orderProductId }`, 409 si ya se entregó o no estaba marcada |
| `PATCH /api/orders/:id/delivery` | `order:deliver` | Registra entrega parcial con `deliverySchema`: descuenta stock, registra movimiento de bodega y actualiza cantidades en una transacción; responde `{ deliveryId, completed, deliveredAt }` |
| `GET /api/orders/:id/messages` | auth | Hilo de mensajes del pedido (dueño o staff con permisos de pedido); `{ messages, canWrite }` |
| `POST /api/orders/:id/messages` | auth + `messageSchema` | Envía mensaje (1–1000 caracteres), notifica por correo y web a los involucrados salvo al autor; 201 |
| `PATCH /api/orders/:id/messages/read` | auth | Marca leídas las notificaciones `message` del pedido |
| `GET /api/business-days` | auth | ¿Estamos en los primeros 9 días hábiles del mes? (1/0) |

`createOrderSchema` valida altas; `statusOrderSchema` valida aprobación, cierre y campos de reserva. El controlador aplica además las reglas que dependen de los datos de la base.

## Numeración visible por clienta (`order_number`)

- `tb_orders.id_order` es un id **global** y sigue siendo la clave técnica: rutas `/orders/:id`, respuestas API, `key` de React y `orderId` de notificaciones/correos.
- El número que ve la persona (`Pedido #N`) es el **ordinal entre los pedidos de su mismo `created_by`**, calculado en lectura con `COUNT(*) + 1` ordenando por `created_at` y desempatando por `id_order`. Lo implementa `server/utils/orderNumber.js` (`ORDER_NUMBER_EXPRESSION` para los SELECT y `getOrderNumber(id)` para avisos puntuales).
- Es estable: el primer pedido de cada clienta es `#1`, y cancelar o dar de baja un pedido no reenumera los demás (el conteo incluye todos los registros, activos o no). No hay columna nueva ni migración.
- Todos los DTOs de pedidos (`user/orders`, `orders`, `approve`, `confirm`, detalle, creación), las reservas (`GET /api/bookings`) y el hilo de mensajes (`GET /api/orders/:id/messages`) exponen `order_number`.
- Frontend: `client/src/utils/orderNumber.js` centraliza la etiqueta y la búsqueda. «Mis pedidos» muestra `Pedido #N`; las vistas del equipo muestran `Pedido #N · Nombre de la clienta` para distinguir `#1` repetidos de distintas dueñas. Las búsquedas por «número de pedido» usan el ordinal, no el id.
- Correos de estado y avisos internos, recordatorios, WhatsApp y notificaciones web traducen `#id` a `#N` antes de mostrarlo.

## 1. Creación (`createOrder`) — transacción

1. Sin `department` → asigna `"Clientes Externos"` automáticamente; valida que el depto exista.
2. Por producto: si trae `scheduled_date`/`scheduled_time` deben ir juntos y el producto debe tener `allows_booking = 1`.
   - Servicio reservable: cantidad exactamente 1 por cita; productos/servicios inactivos y líneas repetidas se rechazan.
3. INSERT `tb_orders` (estado `Solicitada`, `created_by = req.user.id`) e historial inicial.
4. Por línea: INSERT `tb_order_products` (`approved_quantity = 0`, `delivered_quantity = 0`, `unit_price_clp` desde `tb_products.price_clp`). `updateOrder` también congela el precio al editar; las respuestas API calculan `price_clp = COALESCE(unit_price_clp, p.price_clp)`.
5. Si tiene fecha/hora → `reserveSlot` (`server/utils/schedule.js:47`) **dentro de la misma transacción**:
   - fecha pasada → 400;
   - hora no programada en `tb_service_schedule` → 400 (salvo `is_suggestion`, que entra como `Sugerida`);
   - hora de hoy ya pasada → 400;
   - `ER_DUP_ENTRY` en `uk_booking_active_slot` → 409 "acaba de ser reservada".
6. Commit → correo al cliente (`Solicitada`) + `notifyStaff` a roles [1, 4] (Revisor/Admin). 201.

## 2. Aprobación del revisor (`updateOrderStatus`) — transacción

- Solo `'Aprobada' | 'Rechazada'`, solo desde estado 1, solo roles `[4, 1]`.
- **Rechazada:** `description` obligatoria → estado 3, `cancelled_by`, historial y **`releaseBookings`** (libera todas las horas).
- **Aprobada:**
  - valida que cada línea tenga cantidad aprobada entre 0 y lo solicitado, y que al menos una línea quede aprobada;
  - procesa `bookings[] {productId, date, time}`: valida formatos y que no pasen; si la hora **cambia** → reserva queda en `Propuesta` y hay contra-oferta; si se mantiene → `Reservada`; si no existía → INSERT `Reservada`;
  - una línea con cantidad 0 queda descartada y, si es servicio, libera su hora;
  - solo se aprueban servicios con hora dentro del horario configurado;
  - `line_status = hadCounter ? 'Pendiente' : 'Confirmado'` para líneas aprobadas;
  - estado final: **`6 En confirmación`** si hubo cambio de hora, si no **`2 Aprobada`**;
  - historial + correo al dueño + (si fue 2) `notifyStaff` roles [1, 2] (Bodeguero/Admin).

## 3. Contra-oferta: respuesta del cliente (`confirmClientResponses`) — transacción

- Solo estado **6** y solo el dueño o roles `[1, 4]`. Body: `decisions: [{ productId, keep, acceptHour }]`.
- `keep = false` → `approved_quantity = 0`, línea `Descartado`, borra la reserva. La línea se conserva como traza y se muestra etiquetada en el detalle de la clienta («Descartado por ti») y del equipo («Descartado por el cliente»); `line_status` se expone en todos los DTOs de pedido. Las líneas descartadas no cuentan para totales ni para correos de estado.
- Servicio con reserva `Propuesta/Sugerida` sin `acceptHour` → 400 (debe responder).
- `acceptHour = true` → reserva `Reservada` (409 si conflicto), línea `Confirmado`.
- `acceptHour = false` → reserva `Rechazada`, línea `Pendiente`, entra a `pendingHourNames`.
- **Cierre:**
  - ninguna línea activa → estado `5 Cancelada` + `releaseBookings` + historial;
  - hay horas rechazadas → historial `En confirmación` + correo al revisor (`approved_by`), el pedido **queda en 6**;
  - todo confirmado → estado `2 Aprobada` + correo al cliente + `notifyStaff` [1, 2].

## 4. Re-propuesta de horas (`reproposeHours`) — transacción

- Solo estado 6 y roles `[4, 1]`. Recibe `bookings[]`, valida fechas/horas y que la línea no esté `Descartado` ni con `approved_quantity = 0`.
- UPDATE/INSERT de la reserva en `Propuesta`, línea → `Pendiente`, historial, correo al cliente (`En confirmación`).

## 5. Atención / entrega / cancelación (`confirmOrder`) — transacción

- Solo roles `[2, 1]`, solo desde estado `2`. Body: `{ status: 'Entregada'|'Cancelada', description?, products? }`.
- **Entregada:** exige cantidades completadas para todas las líneas aprobadas; valida stock y descuenta solo productos físicos. Los servicios registran atención sin descontar inventario. Cambia a estado 4 dentro de una transacción.
- **Cancelada:** exige motivo, utiliza el estado correcto y libera horas dentro de la misma transacción.
- Correo al cliente y mensajes distinguen atención de servicios y entrega de productos.
- `finalizeShortDelivery` ahora sobrevive a Zod (`statusOrderSchema` lo declara como booleano opcional con valor por defecto `false`): antes era descartado por `validateSchema` y el cierre con entregas parciales nunca llegaba al controlador.

La clienta puede cancelar desde “Mis Pedidos” mientras su solicitud sigue `Solicitada`. Después de la aprobación debe coordinar cambios directamente con el estudio.

## 5b. Retiro y entrega parcial (`orderDelivery.controller.js`)

- Permiso `order:deliver` (id 32), activo para Administrador, Bodeguero y Funcionario; no lo tienen Revisor ni Cliente. El responsable siempre es `req.user.id`.
- **Marcar listo para retiro** (`PATCH /orders/:id/ready`): transacción que setea `ready_at = NOW()` y `ready_by` en líneas físicas (`allows_booking = 0`) con `approved_quantity > 0`, `delivered_quantity < approved_quantity` y `ready_at IS NULL`. Historial con el estado actual; si no hay líneas, responde `marked: 0`. Post-commit: correo al cliente, aviso `order.ready_for_pickup` y notificación web.
- **Quitar listo para retiro** (`PATCH /orders/:id/ready/:orderProductId`): deshace la marca por línea si aún no se entregó; transacción con `FOR UPDATE`, `ready_at`/`ready_by` a NULL e historial «Se quitó "Listo para retiro" de …». No descuenta stock, cambia el estado ni envía correos: es una corrección del paso anterior.
- **Registrar entrega** (`PATCH /orders/:id/delivery`): transacción con `SELECT ... FOR UPDATE` de las líneas; valida pertenencia al pedido, que sean físicas, que al menos un item tenga `quantity > 0` y que `delivered_quantity + quantity <= approved_quantity`. Descuenta stock con `stock >= quantity`, inserta el movimiento de bodega en la **misma transacción** (DT-24 FIXED), graba `tb_order_deliveries`/`tb_order_delivery_items` y actualiza `tb_order_products`, `tb_orders.delivered_by`/`delivered_at` (UTC). Si todas las líneas físicas y servicios aprobados están completos, pasa a estado 4 con historial. Post-commit: correo al cliente, aviso `order.delivered` y notificaciones web.
- Las respuestas de todos los listados y del detalle incluyen `unitPriceClp`, `readyAt`, `readyBy`, el nombre de quien marcó la línea, `deliveredAt`, `deliveredByName` y, en `GET /user/orders`, el array `deliveries` con sus items.

## 5c. Mensajería por pedido (`orderMessage.controller.js`)

- `getOrderAccess` permite al creador del pedido o a roles con `order:view_all`, `order:approve`, `order:confirm` u `order:deliver` activos; 404 si no existe, 403 sin acceso. Los tres endpoints pasan por esa guarda.
- `createOrderMessage` inserta el mensaje y, post-commit, envía correo al cliente (si el autor es staff), a los buzones activos de `tb_order_email_recipients` para la acción según el estado (1→`order.created`, 2→`order.approved`, 3→`order.rejected`, 4→`order.delivered`, 5→`order.cancelled`, 6→`order.counter_proposed`) más `order.message`, y a `approved_by`/`delivered_by`. Dedup por correo, sin incluir al autor; `sendGenericOrderEmail` escapa HTML. Crea notificaciones web `message` para los usuarios encontrados; un fallo de correo/no notificación no revierte el mensaje.
- Al abrir el hilo se llama `PATCH /orders/:id/messages/read`: las notificaciones de mensajes se marcan leídas en `tb_notifications` (no hay tabla de lecturas de mensajes).

## 5d. Cancelación de una cita con aviso interno (RF-49, D-022)

`cancelClientServiceBooking` (`server/controllers/order.controller.js:1674-1797`) atiende el caso
de cancelar **una cita** sin cancelar el pedido ni sus productos:

- **Acceso:** la dueña (`order:view`) o cualquier usuario con `order:view_all` activo; la ruta usa
  `hasAnyPermission(['order:view', 'order:view_all'])` (`order.routes.js:74`) y el controlador
  comprueba permisos desde la sesión (`:1689-1704`). Exige pedido `Aprobada`, cita `Reservada` o
  `Propuesta` y fecha futura (`:1687,1721-1727`).
- **Escritura transaccional:** cita a `Cancelada`, línea de servicio con
  `approved_quantity = delivered_quantity` (0 si no se atendió) y mensaje automático en
  `tb_order_messages` con autor, producto y fecha/hora (`:1729-1753`). El texto distingue si quedan
  productos físicos pendientes y, si no los hay, indica coordinar por mensaje (`:1737-1741`).
  Si falla algo, `rollback`.
  El `order_status_id` no cambia: el pedido sigue **2 Aprobada** y los productos físicos aprobados
  se entregan por `PATCH /orders/:id/delivery` como antes. La UI reemplaza «Hora confirmada» por
  «Cita cancelada · horario liberado» y calcula el total mostrado con `lineQuantity`
  (`client/src/utils/formatPrice.js:24-29`), que devuelve 0 para la línea de servicio cancelada sin
  atención. Si quedan productos físicos pendientes, `OrderCard` y `OrderListAll` lo señalan.
- **Avisos post-commit:** correo al buzón activo `order.booking_cancelled` vía
  `notifyOrderRecipients` (`:1755-1763`), notificación web `booking_cancelled` para los usuarios
  resueltos por `getOrderNotificationTargets` con `link: /orders/:id/messages`
  (`:1765-1781`) y correo adicional a la clienta dueña si cancela el personal (`:1783-1803`). El
  autor queda excluido. Un fallo de SMTP o de la campana se registra pero no revierte la cancelación.
- **Catálogo y siembra:** `order.booking_cancelled` (rol 3, `order:view_all`) está en
  `server/utils/orderNotificationActions.js:14`, en `db_bodega.sql:445` y lo traslada la migración
  idempotente `server/migrations/010_aviso_cita_cancelada.sql`. No se agregó ningún permiso nuevo
  ni se reagenda la cita automáticamente.

## Auditoría y contadores

- `tb_order_status_history` registra cada transición (quién, cuándo, por qué).
- `GET /api/notification/pending-counts` → `{ toApprove }` (estado 1, roles 1/4 o `order:approve`) y `{ toDeliver }` (estado 2, roles 1/2 o `order:deliver`, por lo que el rol 3 también lo recibe) para los badges del Sidebar (`order.controller.js:32-48`).
- `GET /api/business-days` → 1/0 dentro de los primeros 9 días hábiles (lun-vie, sin feriados) del mes.

## Frontend

| Pieza | Ruta/papel |
|---|---|
| `pages/OrdersPages/OrderSystemPage.jsx` | `/orders` — crear (`FormOrder`) y ver "Mis Pedidos" (`OrderList`); respeta `?tab=create\|view\|view-all` para abrir una pestaña concreta (D-022) |
| `components/Orders/FormOrder.jsx` | Selección de productos, departamento (oculto para rol 5), para servicios carga `week-availability` (7 días) y permite **sugerir** fecha/hora (`is_suggestion: true`) |
| `components/Orders/OrderList.jsx` | Estado contextual, historial y cancelación de solicitudes pendientes; si está "En confirmación" monta `ClientConfirmOrder`. Muestra precio unitario/subtotal por línea, el **Total** calculado con precios congelados (D-023), badge de retiro, entregas y `<details>` de mensajes con badge de no leídos |
| `components/Orders/OrderMessages.jsx` | Hilo por pedido: nombre/rol/hora en `America/Santiago`, estilos propio/alieno, textarea de 1000 caracteres, loading/error/vacío y polling 30 s |
| `components/Orders/OrderPickupPanel.jsx` | Cantidades aprobadas/entregadas por línea, «Marcar listo para retiro» con opción «Quitar» por línea, formulario de entrega parcial y última entrega con responsable |
| `pages/OrdersPages/OrderMessagesPage.jsx` | `/orders/:orderId/messages`: hilo directo al que lleva la campana cuando el aviso es un mensaje; accesible para dueño o personal con permisos de pedido |
| `components/Orders/OrderListAll.jsx` | «Todas las órdenes» incluye botón «Mensajes del pedido» por orden (con badge de no leídos) para que el personal pueda responder sin depender de la notificación |
| `components/Orders/ClientConfirmOrder.jsx` | Decisión por línea: mantener/descartar y aceptar/pedir otra hora (bloquea envío si queda un servicio sin decidir) |
| `pages/Processes/AuthorizeOrdersPage.jsx` (`/auth-orders`) | Revisor/Admin: `OrderAuthorizationForm` (aprobar/rechazar, cantidades, gestionar horas) + `AuthorizedOrderList` |
| `components/Orders/AuthorizedOrder/ReproposeHoursPanel.jsx` | Re-propuesta de horas para reservas `Rechazada` |
| `pages/Processes/ConfirmOrdersPage.jsx` (`/confirm-orders`) | Bodeguero/Admin/Funcionario: `ConfirmOrderForm` (registrar atenciones/entregas completas o cancelar, más `OrderPickupPanel`) + `ConfirmedOrderList`; ruta accesible con `order:confirm` u `order:deliver` |
| `components/Orders/OrderListAll.jsx` | Vista global con filtros (texto, estado, departamento, fechas) |
| `components/Orders/OrderCard.jsx` | Badge «Listo para retiro» y texto de última entrega (sin botones nuevos) |
| `utils/orderStatus.js` | Colores y textos por estado, más estilo ámbar/azul del estado derivado y hint si los productos están listos pero la cita es futura |
| `utils/roleOptions.js` | `/confirm-orders` admite también `order:deliver` |
| `context/OrdersContext.jsx` | `addOrder`, `approveOrder`, `confirmOrder`, `confirmClientDecisions`, `reproposeHours`, listados, `insufficientStockProducts` |

## Notas

- El pedido usa `department_id` del creador; para clientes externos siempre es "Clientes Externos".
- Historial N+1: los listados hacen 2-3 queries por pedido (productos, reservas, historial).

# Funcionalidad — Notificaciones, correo y recordatorios

**RF asociados:** RF-41, RF-46, RF-47, RF-49, RF-50 · **Código:** `server/controllers/{notification,notificationRecipient,orderMessage,orderDelivery}.controller.js`, `server/utils/{notifications,webNotifications,emailService,reminders,orderNotificationActions}.js`, `client/src/pages/Administration/NotificationRecipientsPage.jsx`, `client/src/components/NavBar/NotificationBell.jsx`, `client/src/context/{NotificationsContext.jsx,notificationsContext.js}`, `client/src/components/Sidebar/SideBar.jsx`

## 1. Notificaciones in-app (campana del Navbar)

**Endpoint:** `GET /api/notification/role-notifications` (solo `authRequired`).
Genera la lista **en memoria** según el rol (no usa `tb_notifications`; las notificaciones persistidas se describen en el bloque 1b):

| Rol | Notificaciones |
|---|---|
| 1 Admin / 4 Revisor, o cualquier rol con `order:approve` | Pedidos por autorizar (estado 1, urgent), En confirmación (estado 6, warning), Servicios por re-proponer hora (reservas `Rechazada`, urgent) |
| 1 Admin / 2 Bodeguero / 3 Funcionario con `order:deliver` | Pedidos por entregar (estado 2), stock bajo (`stock ≤ 5`) |
| 1 Admin | Servicios agendados para hoy (`booking_date = CURDATE()` y `Reservada`) |
| 3 Funcionario / 5 Cliente | Últimas 5 actualizaciones de **mis** pedidos + próximas 3 reservas futuras |

- Severidades: `urgent` > `warning` > `info`; ordenadas por severidad y fecha; respuesta `{ generatedAt, notifications }`.
- Cada notificación lleva `type` (approval, delivery, review, reproposal, stock, booking, order-update), `severity`, `link` (ruta) y timestamp.
- Los permisos activos del rol se consultan en cada request. `canApprove` usa `[1, 4] || order:approve` y `canDeliver` usa `[1, 2] || order:deliver` (permiso canónico de atención/entrega), tanto en los contadores (`order.controller.js:33-48`) como en la campana (`notification.controller.js:16-42`). Antes la campana restringía `canApprove` a los roles 1 y 4, así que un Funcionario con `order:approve` veía el badge del sidebar y recibía el correo, pero no la notificación en la campana (corregido el 2026-11-25).
- Los textos de pedidos muestran el **número por clienta** (`order_number`), no el id global: la campana derivada consulta la misma expresión de `utils/orderNumber.js` (ej. «El pedido #1 se encuentra: Entregada» para el pedido de id 8). Los correos internos (`notifyOrderRecipients`) y `sendGenericOrderEmail` traducen `#id` a `#N`; los correos de estado y los recordatorios pasan el número a la plantilla de WhatsApp, que antes usaba `String(orderId)`. Ver D-032 y §«Numeración visible por clienta» en `06-pedidos.md`.

**Frontend `NotificationBell.jsx`:**
- La campana lee el estado global del contexto; no hace polling propio. Se sincroniza cada **10 s** desde `useLiveRefresh`, al enfocar la pestaña y al abrir la campana, esté el usuario en cualquier ruta (D-035).
- Leídas persistidas en `localStorage` (`notif.read.<userId>`); no hay endpoint "marcar leída".
- Badge de no leídas (muestra "9+"), máximo 15 items, iconos/estilos por `type`/`severity`, tiempo relativo en español, "Marcar todas como leídas", cierra con Escape/clic externo.

## 1b. Notificaciones web persistentes (RF-47)

- `tb_notifications` es la fuente de verdad de los no leídos: `createWebNotification({ userId, orderId, type, title, message, link })` (`utils/webNotifications.js`) inserta filas con `pool.query` y try/catch; nunca lanza. Se llama **post-commit** junto con el correo, así que un fallo no revierte la entrega ni el mensaje.
- Endpoints (`notification.routes.js`, plural, distinto de `/notification/...` singular): `GET /notifications` → `{ notifications, unreadCount, unreadByOrder }` (últimas 50 propias), `PATCH /notifications/:id/read` (403 si no es propia) y `PATCH /notifications/read-all` (body opcional `{ orderId }`).
- `NotificationsContext.jsx` define el contexto, el hook `useNotifications` y el `NotificationsProvider` registrado en `App.jsx`. Expone `{ notifications, unreadCount, unreadByOrder, roleNotifications, roleError, pendingCounts, countsError, loading, error, refresh, refreshAll, markRead, markAllRead }`. Un único `useLiveRefresh` sincroniza las tres fuentes (`/notifications`, `/notification/role-notifications` y `/notification/pending-counts`) cada 10 s, sin reiniciar el intervalo al navegar; también refresca al enfocar la pestaña (D-035).
- `NotificationBell.jsx` conserva las notificaciones derivadas por rol con sus IDs y `localStorage`, y fusiona las persistidas con prefijo `db-`, usando `isRead` del servidor. Al hacer clic en una persistida llama `markRead(id)` y navega a su `link` (`NotificationBell.jsx:157-173`). Las de tipo `message` con `orderId` usan `FaCommentDots` y van directo a `/orders/:orderId/messages` (`:151-155`).
- Las cancelaciones de cita crean notificaciones `booking_cancelled` con `link: /orders/:id/messages` (`order.controller.js:1765-1781`); por eso el Funcionario cae en el hilo del pedido y no en una lista genérica. No se marcan leídas al abrir el hilo: eso sólo ocurre para el tipo `message`.
- Para mensajes no existe tabla de lecturas: `PATCH /orders/:id/messages/read` marca `is_read = 1` en las notificaciones `type = 'message'` del pedido al abrir `OrderMessages.jsx`.

## 2. Badges del Sidebar (contadores)

**Endpoint:** `GET /api/notification/pending-counts` (solo `authRequired`):
- `{ toApprove }`: COUNT pedidos estado 1 — roles 1 y 4 o permiso `order:approve`.
- `{ toDeliver }`: COUNT pedidos estado 2 — roles 1 y 2 o permiso `order:deliver`; como el rol 3 lo tiene activo, el Funcionario ve el badge de entregas (`order.controller.js:32-48`). Antes se usaba `order:confirm`, permiso que el Funcionario no tiene.
- Sidebar y `FuncionarioDashboard` leen `pendingCounts` del contexto; ya no consultan ni hacen polling por separado (D-035).

## 3. Correos transaccionales (Gmail/Nodemailer)

Servicio: `server/utils/emailService.js` (ver `arquitectura/07-servicios-externos.md`).

Eventos que envían correo:

| Evento | Destinatario |
|---|---|
| Registro de cliente (verificación de email) | Cliente (token en `verification_token`, 24 h) |
| Creación de pedido | Cliente + buzón designado `order.created` (Revisor) |
| Aprobación sin cambio de hora | Cliente + buzón designado `order.approved` (Bodeguero) |
| Aprobación con contra-oferta / re-propuesta | Cliente (estado "En confirmación") + `order.counter_proposed` / `order.hours_reproposed` (Funcionario) |
| Rechazo del revisor | Cliente (con motivo) + `order.rejected` (Funcionario) |
| Respuesta del cliente: horas rechazadas | Buzón designado `order.client_rejected_hour` (Revisor) |
| Respuesta del cliente: todo confirmado | Cliente + buzón designado `order.client_confirmed` (Bodeguero) |
| Entrega / cancelación | Cliente (productos solicitado/aprobado/entregado + reservas) + `order.delivered` / `order.cancelled` (Funcionario) |
| Productos listos para retiro | Cliente + buzón `order.ready_for_pickup` (Bodeguero, permiso `order:deliver`) |
| Mensaje nuevo en un pedido | Clienta (si el autor es staff), buzones `order.message` (Administración) y de la acción según el estado, además de `approved_by`/`delivered_by`; se excluye al autor |
| Cita de servicio cancelada | Buzón designado `order.booking_cancelled` (Funcionario, `order:view_all`); si cancela el personal, también la clienta dueña. Se excluye al autor; mensaje web `booking_cancelled` al mismo destinatario interno |
| Recuperación de contraseña | Dueño del correo (`sendRecoveryEmail`) |

- `notifyOrderRecipients({actionCode, orderId, subject, message, color, excludeEmail})` (`server/utils/notifications.js`): valida el código contra el catálogo, lee `tb_order_email_recipients` filtrando por `action_code` e `is_active = 1`, deduplica direcciones y omite al cliente emisor en la creación del pedido (`excludeEmail`). **No existe el envío masivo por rol** (`notifyStaff` fue eliminado).
- Los buzones internos son configurables (no dependen de que exista un usuario con ese correo); la semilla usa `revisor@example.com`, `bodegero@example.com` y `funcionario@example.com`. El remitente sigue siendo `EMAIL_USER`.
- Catálogo de acciones y su rol/permiso de referencia: `server/utils/orderNotificationActions.js:4-17` (12 acciones; las nuevas respecto al bloque base son `order.ready_for_pickup`, `order.message` y `order.booking_cancelled`). Los permisos reales se validan en las rutas de pedidos; la tabla solo documenta a qué rol corresponde cada aviso. Las filas sembradas por las migraciones 009/010 son placeholder y no reactivan buzones desactivados por el administrador.
- `order.booking_cancelled` (rol 3, `order:view_all`) se siembra en `db_bodega.sql:445`. La migración idempotente 010 (`server/migrations/010_aviso_cita_cancelada.sql`) copia el correo real configurado para `order.cancelled` si existe y no es `@example.com`; si no, siembra el placeholder. No se guardan direcciones personales en el código.
- Configuración desde `/notification-recipients` (Admin, `roles:manage`): `GET/POST/PATCH/DELETE /api/notification-recipients`. `DELETE` hace baja lógica (`is_active = 0`), nunca borra la fila.
- Para designar buzones, el formulario ofrece un buscador de usuarios del sistema con filtros por rol y permiso (`GET /notification-recipients/available-users`, solo campos públicos). Al elegir uno se completan nombre, correo, rol y el permiso compatible con la acción; también se admite un correo personalizado.
- El bloque «Acciones rápidas» permite seleccionar varios usuarios del directorio y aplicarlos a **todas** las acciones de pedido con «Agregar a todas» o «Quitar de todas» (alta / reactivación / baja lógica según el estado actual; los que ya están en el estado elegido se omiten). Reutiliza los endpoints individuales y actualiza solo las filas afectadas, sin recargar ni mover el scroll. Cada usuario muestra su cobertura `activas/total`.
- Las filas del listado tienen checkbox para seleccionar buzones de distintas acciones. La barra en lote aparece solo desde 2 seleccionados y muestra únicamente la acción aplicable según su estado: «Reactivar (n)» si hay inactivos, «Desactivar (n)» si hay activos, ambas si la selección es mixta. Con 1 se muestra una pista para marcar otro, porque el botón individual de la fila ya hace lo mismo.
- Los permisos se presentan con la descripción de `tb_permissions` (p. ej. «Aprobar una orden», «Ver y monitorear todas las órdenes del sistema») en lugar del código `order:approve`; el código se conserva solo como tooltip/valor del formulario.
- El log `SMTP aceptó...` con `messageId` confirma aceptación por Gmail SMTP, no entrega en Inbox. Verificar Spam/Enviados y la dirección real del cliente/personal en BD. En una incidencia observada, los correos sí llegaron, pero Gmail los clasificó como Spam; no era un fallo de autenticación SMTP.
- `emailService.js` registra y propaga errores; los controladores y `notifyOrderRecipients` los capturan después de la operación para evitar revertir la acción de negocio. Revisar el código/mensaje del error además del destinatario.
- `EMAIL_USER` y `EMAIL_PASS` (contraseña de aplicación Gmail) se cargan al iniciar el backend. Tras cambiarlos en `.env`, reiniciar el backend.

## 4. Recordatorios automáticos (scheduler)

`server/utils/reminders.js` → `startReminderScheduler()` (llamado en `server/index.js:25`):
- Intervalo: **1 minuto** (`interval.unref()` no bloquea el proceso).
- Envía `sendBookingReminder` a **24 h** y **2 h** antes de reservas en estado `Reservada`.
- Idempotencia: `tb_booking_reminders` con clave única `(id_booking, reminder_offset_hours)` (`INSERT IGNORE`; si `affectedRows === 0` no reenvía) + precarga de envíos previos en un `Set` al arrancar (sobrevive reinicios).
- Destinatario: el cliente de la reserva.

## 5. WhatsApp transaccional

- Se envía además de las notificaciones por email de estados de pedido y recordatorios 24 h/2 h.
- Solo para clientes que marcaron consentimiento WhatsApp al registrarse (`whatsapp_opt_in`) y guardaron un celular chileno válido (`+569` + 8 dígitos). El celular es opcional desde D-034: sin él no se persiste el consentimiento.
- Usa la plantilla UTILITY aprobada de Meta; configuración y variables están documentadas en `arquitectura/07-servicios-externos.md` y `.env.example`.
- Clientes antiguos sin celular/consentimiento siguen recibiendo email, pero no WhatsApp hasta que esos datos se actualicen.

## Frontend

- `api/notifications.js` → `getRoleNotificationsRequest` (derivadas por rol) y `getNotificationsRequest`/`markNotificationReadRequest`/`markAllNotificationsReadRequest(orderId?)` (persistidas).
- Las notificaciones derivadas por rol guardan el estado "leído" en `localStorage`; las persistentes usan `tb_notifications.is_read` a través de `NotificationsContext`.
- `OrderMessages.jsx` abre el hilo, llama a `markOrderMessagesReadRequest` y hace polling 30 s mientras está montado; `OrderPickupPanel.jsx` expone retiro/entrega parcial según `order:deliver`.
- No hay notificaciones push externas ni WebSocket: todo es polling HTTP (60 s campana/contexto, 30 s hilo de mensajes).

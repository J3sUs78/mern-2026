# Índice de Funcionalidades — Studio Valenur

Módulos del sistema con sus **pantallas (frontend)** y **endpoints (backend)**.

---

## Índice rápido

| # | Funcionalidad | Pantallas | Backend (controllers) |
|---|---|---|---|
| 1 | [Autenticación](#1-autenticación) | Login, Registro, Forgot/Reset, Perfil | `auth.controller.js` |
| 2 | [Catálogo de Productos](#2-catálogo-de-productos) | Products, Categories, Units | `product`, `category`, `unit` |
| 3 | [Departamentos](#3-departamentos) | Departments | `department.controller.js` |
| 4 | [Órdenes y Pedidos](#4-órdenes-y-pedidos) | OrdersSystem | `order.controller.js` |
| 5 | [Autorización de Órdenes](#5-autorización-de-órdenes) | AuthorizeOrders *Revisor* | `order.controller.js` |
| 6 | [Confirmación de Órdenes](#6-confirmación-de-órdenes) | ConfirmOrders *Bodega* | `order.controller.js` |
| 7 | [Agenda y Reservas (Booking)](#7-agenda-y-reservas-booking) | ServiceSchedule, Home *Cliente* | `booking.controller.js` |
| 8 | [Recordatorios por Email](#8-recordatorios-por-email) | — (background) | `utils/reminders.js` |
| 9 | [Movimientos de Stock](#9-movimientos-de-stock) | WarehouseMovements | `product.controller.js` |
| 10 | [Roles y Permisos](#10-roles-y-permisos) | RolesSystem | `roles.controller.js` |
| 11 | [Usuarios](#11-usuarios) | UsersSystem | `auth.controller.js` |
| 12 | [Notificaciones por rol](#12-notificaciones-por-rol-campana) | NotificationBell (Navbar) | `notification.controller.js` |
| 13 | [Métricas del negocio](#13-métricas-del-negocio) | ReportsPage (`/reports`) | `report.controller.js` |

---

## 1. Autenticación

**Pantallas:**
- `pages/AuthPages/LoginPage.jsx` — Login (`/login`)
- `pages/AuthPages/RegisterClientPage.jsx` — Auto-registro cliente (`/registro`)
- `pages/AuthPages/ForgotPassword.jsx` y `ResetPasswordPage.jsx`
- `pages/AuthPages/ProfilePage.jsx`

**Contexto:** `context/AuthContext.jsx` (sesión, `hasPermission`, roles, permisos)

**Endpoints** (`routes/auth.routes.js`):
| Método | Ruta | Permiso |
|---|---|---|
| POST | `/api/login` | Público (rate-limit 5/15 min → 429, JWT 1h en cookie `token`, acepta email o RUT; **bloquea cuentas no verificadas** con 403) |
| POST | `/api/register-client` | Público (rate-limit 5 intentos/1h por IP+email → 429; crea cuenta **inactiva** + envía verificación de email) |
| GET | `/api/verify-email/:token` | Público (verifica token y activa cuenta) |
| POST | `/api/resend-verification` | Público (404 si el correo no existe, 400 si la cuenta ya está activa; solo el mensaje de éxito es genérico, `auth.controller.js:556-606`) |
| POST | `/api/logout` | — |
| GET | `/api/profile` | — |
| GET | `/api/verify` | — (revalida `is_active` del usuario) |
| PATCH | `/api/users/me/profile` | `profile:update` (nombre y RUT propios) |
| POST | `/api/users/me/email-change` | `profile:update` (nuevo correo se aplica al confirmar el enlace) |
| POST | `/api/register` | `user:create` |
| POST | `/api/forgot-password` | Público (respuesta uniforme; sin limitador todavía, DT-18) |
| POST | `/api/reset-password` | Público |
| GET/PUT/PATCH | `/api/users(/:id)` | `user:*` (edición de otras cuentas solo para Administrador) |

`authRequired` también revalida `is_active` en cada request: una cuenta desactivada deja de tener
sesión válida de inmediato (CP-19).

---

## 2. Catálogo de Productos

**Pantallas:**
- `pages/Products/ProductsPage.jsx` → `components/Products/FormProd.jsx`, `ProductList.jsx`
- `pages/Products/CategoryPage.jsx` → `CategoryForm`, `CategoryList`
- `pages/Products/UnitsPage.jsx` → `UnitForm`, `UnitsList`

**Contextos:** `ProductContext`, `CategoryContext`, `UnitContext`

**Endpoints:**
- `/api/products` (GET/POST/PUT, `/:id`, `deactivate`, `activate`) — `product.controller.js`
- `/api/categories`, `/api/units` (CRUD + activate) — `category.controller.js`, `unit.controller.js`

**Particularidades:**
- Subida de imagen a Cloudinary (max 2 MB).
- `allows_booking` habilita reserva del servicio.
- Stock editable vía movimientos de bodega.

---

## 3. Departamentos

**Pantallas:** `pages/Products/DepartmentsPage.jsx` → `DeptsForm`, `DeptsList`

**Contexto:** `DeptsContext`

**Endpoints** (`department.routes.js`): CRUD estándar `/api/departments` + `GET /api/user/departments` (departamentos del logueado).

---

## 4. Órdenes y Pedidos

**Pantallas:** `pages/OrdersPages/OrderSystemPage.jsx` → `FormOrder`, `OrderList`, `OrderListAll`, `OrderCard`, `OrderSearchBar`, `ClientConfirmOrder`

**Contexto:** `OrdersContext` (+ `ProductsProvider`)

**Endpoints** (`order.routes.js`):
| Método | Ruta |
|---|---|
| POST | `/api/orders` |
| GET | `/api/orders`, `/api/user/orders`, `/api/orders/:id` |
| GET | `/api/orders/:id/services/:productId/availability` |
| PATCH | `/api/orders/:id/cancel`, `/api/orders/:id/services/:productId/cancel` |
| GET | `/api/orders/approve`, `/api/orders/confirm` |
| PUT | `/api/orders/:id` |
| PATCH | `/api/orders/:id/status` (aprobar/rechazar, `validateSchema`) |
| PATCH | `/api/orders/:id/confirm` (confirmar, `validateSchema`, transacción) |
| PATCH | `/api/orders/:id/client-confirm` (respuesta cliente) |
| PATCH | `/api/orders/:id/hours` (contraoferta) |
| DELETE | `/api/orders/:id` |
| GET | `/api/notification/role-notifications` (campana por rol) |
| GET | `/api/notification/pending-counts` (badges sidebar) |

Ver flujo de estados en `utils/orderStatus.js` y badges en `OrderStatusUI.jsx`.

---

## 5. Autorización de Órdenes

**Pantallas:** `pages/Processes/AuthorizeOrdersPage.jsx` → `AuthorizedOrderList`, `OrderAuthorizationForm`

**Acceso:** quien tenga `order:approve` (Revisor; no Administrador en la siembra). `routePermissions` exige ese permiso para `/auth-orders`.

**¿Qué hace?**
- `GET /orders/approve` lista el historial revisado (`Aprobada`/`Rechazada`/`En confirmación`, `order.controller.js:697-711`); los pendientes `Solicitada` y `En confirmación` salen de `GET /orders` filtrado en frontend (`AuthorizeOrdersPage.jsx:12,16-21`).
- Aprueba o rechaza (`PATCH /api/orders/:id/status`, permiso `order:approve`).
- Contraoferta de horas en `ReproposeHoursPanel.jsx`.

---

## 6. Confirmación de Órdenes

**Pantallas:** `pages/Processes/ConfirmOrdersPage.jsx` → `ConfirmOrderForm`, `ConfirmedOrderList`, `OrderPickupPanel`

**Acceso:** quien tenga `order:confirm` u `order:deliver` (Bodeguero, Funcionario y Administrador; Revisor y Cliente no). `routePermissions` admite cualquiera de los dos para `/confirm-orders`.

**¿Qué hace?**
- `GET /orders/confirm` lista el historial `Entregada`/`Cancelada` (`order.controller.js:815-838`), no pendientes `Aprobada`; estos salen de `GET /orders` filtrado en frontend (`ConfirmOrdersPage.jsx:24,26-29`).
- Confirma entregas completas (`PATCH /api/orders/:id/confirm`, permiso `order:confirm`).
- Prepara el retiro (`PATCH /api/orders/:id/ready`) y registra entregas parciales (`PATCH /api/orders/:id/delivery`) con `order:deliver`: descuenta stock y escribe el movimiento de bodega en la misma transacción. DT-24 **FIXED (verificado 2026-11-24)**: CP-14 quedó Fallido en 2026-11-18 con `/confirm` y pasó a Aprobado el 2026-11-24 con `/delivery` y `/confirm` (0→1 movimientos en ambas variantes, `order.controller.js:2279-2314`).
- Mensajería por pedido: `GET/POST /api/orders/:id/messages` y `PATCH /api/orders/:id/messages/read` (`OrderMessages.jsx`).

---

## 7. Agenda y Reservas (Booking)

**Pantallas:**
- `pages/Administration/ServiceSchedulePage.jsx` — Programación de franjas por servicio (admin).
- `pages/HomePage.jsx` (dashboard) + widgets en el flujo de reserva del cliente.

**Contexto:** `BookingContext`

**Endpoints** (`booking.routes.js`):
| Método | Ruta | Permiso |
|---|---|---|
| GET | `/api/services/:id/availability` | `product:view` |
| GET | `/api/services/:id/week-availability` | `product:view` |
| GET | `/api/schedule`, `/api/bookings` | `schedule:manage` |
| POST | `/api/bookings/:id/deposit` | `schedule:manage` (abono manual auditado) |
| POST | `/api/schedule` | `schedule:manage` |
| PUT/DELETE | `/api/schedule/:id` | `schedule:manage` |

**Reglas de negocio:** una hora solo se reserva una vez (UK `uk_booking_active_slot (reserved_booking_date, reserved_slot_time)`, sin producto; los triggers la sincronizan para `Reservada`/`Propuesta`, `db_bodega.sql:262,519-543`); validación de días hábiles en `utils/schedule.js`.

---

## 8. Recordatorios por Email

**Archivos backend:**
- `utils/reminders.js` — `startReminderScheduler()` (arranca en `server/index.js`)
- `utils/emailService.js` — envío con nodemailer
- `utils/notifications.js` — notificaciones de cambios de estado

**Tablas:** `tb_service_bookings` → `tb_booking_reminders` (24h / 2h antes, sin duplicados por UK).

**Disparadores:** scheduling automático cada X minuto; envía correo solo al booking si aún no existe el recordatorio.

---

## 9. Movimientos de Stock

**Pantallas:** `pages/Processes/WarehouseMovementsPage.jsx` → `WarehouseProdForm`, `WarehouseProdList`

**Acceso:** roles **Bodeguero** y **Admin**

**Endpoints:**
- `POST /api/warehouse/update-stock` — registrar movimiento y ajustar stock
- `GET /api/warehouse-moves` — historial

**Tipos:** `Agregar Stock`, `Descontar Stock`, `Inventario` (enum en `tb_warehouse_movements`).
Respalda `stock_at_movement` en cada línea para auditoría.

---

## 10. Roles y Permisos

**Pantallas:** `pages/Administration/RolesSystemPage.jsx`

**Acceso:** solo **Admin**

**Endpoints** (`roles.routes.js`):
| Método | Ruta |
|---|---|
| GET | `/api/roles` |
| GET | `/api/roles/permissions` |
| GET | `/api/roles/:roleId/permissions` |
| POST | `/api/roles` (roles:manage, crear con permisos opcionales) |
| PATCH | `/api/roles/:roleId` (roles:manage, renombrar / activar / desactivar) |
| POST | `/api/roles/:roleId/permissions` |
| PUT | `/api/roles/:roleId/permissions/:permissionId` |

**Definición de permisos clave:** `product:*`, `category:*`, `unit:*`, `order:*` (incluye `order:deliver`), `department:*`, `user:*`, `schedule:manage`, `report:view`, `profile:update`. Son 32 permisos; conteos activos por rol: Admin(1) 30, Bodeguero(2) 20, Funcionario(3) 11, Revisor(4) 10, Cliente(5) 4. `user:update` queda reservado a Administrador.

**Rutas por permiso** (`utils/roleOptions.js`): `routePermissions` define permisos por ruta y `canAccessRoute()` solo bypassa `/roles-tools` para el rol 1; Administrador no tiene `order:approve` ni `order:confirm`, por lo que no ve `/auth-orders`, pero sí `/confirm-orders` gracias a `order:deliver`.

---

## 11. Usuarios

**Pantallas:** `pages/Administration/UserSystemPage.jsx` → `UserList`, `ActivateUser`

**Acceso:** solo **Admin**

**Endpoints:** gestionados en `auth.routes.js` (`/api/users`, `/api/users/:id`, `deactivate/:id`, `activate/:id`).

**Particularidades:** RUT chileno (formato `12345678-9`, validado en BD y frontend), desactivación lógica (`is_active`), relación con departamentos (`tb_user_departments`).

---

## 12. Notificaciones por rol (campana)

**Pantallas:** `components/NavBar/NotificationBell.jsx` incluida en `Navbar.jsx` (visible si hay `user`); `components/Orders/OrderMessages.jsx` muestra el hilo por pedido.

**API derivada:** `api/notifications.js#getRoleNotificationsRequest` → `GET /api/notification/role-notifications` (definida en `order.routes.js` → `notification.controller.js#getRoleNotifications`).

**API persistida:** `GET /api/notifications`, `PATCH /api/notifications/:id/read` y `PATCH /api/notifications/read-all` (`notification.routes.js`, plural), con `context/notificationsContext.js` + `NotificationsContext.jsx` (polling 60 s). `tb_notifications.is_read` es la fuente de verdad de los no leídos; los IDs derivados siguen en `localStorage`.

**Comportamiento:** poll cada 60s + refetch al cambiar `location.pathname`; máx 15 visibles; estado leído de las notificaciones derivadas por usuario en `localStorage` (`notif.read.<userId>`); severidad urgent/warning/info. El hilo de mensajes hace polling 30 s y marca leídas sus notificaciones al abrirlo.

**Reglas:** 1/4 por autorizar + en-confirmación + reproponer; 1/2 por entregar + stock bajo (≤5); 1 bookings de hoy; 3/5 últimos 5 pedidos + próximos 3 servicios.

> Nota: `/parameters-tools` ya no está en `roleOptions.js`; solo queda referenciado en `SideBar.jsx` y `canAccessRoute()` devuelve false, así que el enlace nunca se muestra. `App.jsx` no define esa ruta y `ToolsPage.jsx` es código muerto.

---

## 13. Métricas del negocio

**Pantalla:** `pages/Reports/ReportsPage.jsx` → ruta `/reports` (permiso `report:view`).

**API:** `GET /api/reports/summary?days=90` (`report.controller.js`). El parámetro `days` admite
7/30/90/182/365; cualquier otro valor cae a 90.

**Indicadores:** pedidos por estado, valor entregado y ticket promedio, top productos, clientes
(activos/recompra/top), ocupación y próximas reservas, tasa de cancelación y stock crítico (≤ 5).

---

*Actualizado 2026-11-24 a partir del código fuente y de la auditoría QA: correcciones de permisos por
ruta, flujo de estados, historial de `GET /orders/approve` y `/orders/confirm`, UK de reservas,
`/resend-verification`, rutas de páginas y `ToolsPage`; además de entrega parcial, mensajería,
notificaciones persistentes, `order:deliver` y 32 permisos. El resultado histórico de CP-14 se
conserva en `docs/casos-de-prueba.md` §7.2 y su reejecución del 2026-11-24 en §7.5.*
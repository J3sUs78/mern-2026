# Studio Valenur — Contexto General

Proyecto **MERN** (React.js + Node.js/Express + MySQL/MariaDB) de gestión para una
PYME chilena de cuidado personal, manicura y repostería: clientes, catálogo,
agenda/reservas, pedidos, bodega, autorizaciones, métricas y notificaciones.
Monorepo con `client` (frontend) y `server` (backend) ejecutados con pnpm.

---

## Índice

### Arquitectura
1. [Arquitectura de Carpetas](#arquitectura-de-carpetas)
   - [Raíz del proyecto](#1-raíz-del-proyecto)
   - [client/ (Frontend React)](#2-client-frontend-react)
   - [server/ (Backend Node/Express)](#3-server-backend-nodeexpress)
2. [Stack Tecnológico](#stack-tecnológico)
3. [Base de Datos](#base-de-datos)
4. [Rutas del Frontend (React Router)](#rutas-del-frontend)
5. [API Backend (Endpoints)](#api-backend-endpoints)
6. [Contextos de React](#contextos-de-react)

### Funcionalidades
7. [Funcionalidades del Sistema](#funcionalidades-del-sistema)
   - [Autenticación y Gestión de Usuarios](#autenticación-y-gestión-de-usuarios)
   - [Catálogo: Categorías, Unidades, Productos, Departamentos](#catálogo-categorías-unidades-productos-departamentos)
   - [Órdenes de Compra y Pedidos](#órdenes-de-compra-y-pedidos)
   - [Flujo de Autorización / Revisión](#flujo-de-autorización--revisión)
   - [Flujo de Confirmación de Pedidos](#flujo-de-confirmación-de-pedidos)
   - [Entrega parcial, retiro y mensajería por pedido](#entrega-parcial-retiro-y-mensajería-por-pedido)
   - [Cancelación de cita con aviso interno](#cancelación-de-cita-con-aviso-interno)
   - [Agenda de Servicios y Reservas (Booking)](#agenda-de-servicios-y-reservas-booking)
   - [Recordatorios de Reservas (Email 24h / 2h)](#recordatorios-de-reservas-email-24h--2h)
   - [Movimientos de Bodega (Stock)](#movimientos-de-bodega-stock)
   - [Roles y Permisos](#roles-y-permisos)
   - [Sistema de Contraoferta de Horas](#sistema-de-contraoferta-de-horas)
   - [Métricas del Negocio (Reportes)](#métricas-del-negocio-reportes)
   - [Notificaciones por rol (campana)](#notificaciones-por-rol-campana)
   - [Notificaciones web persistentes](#notificaciones-web-persistentes)
   - [Correos internos por acción de pedido](#correos-internos-por-acción-de-pedido)
8. [Notas Clave de Implementación](#notas-clave-de-implementación)

---

## Arquitectura de Carpetas

### 1. Raíz del proyecto

```
/
├── .env                  # Config de conexión BD + credenciales cloud/email (NO commitear)
├── .github/              # CI / copilot-instructions / agents (project-memory, fullstack-architect)
├── client/               # Frontend React + Vite
├── server/               # Backend Node.js + Express
│   └── migrations/       # Migraciones SQL aplicadas sobre la BD (ej. 003_add_email_verification_columns.sql)
├── docs/                 # Documentación técnica e informes
│   └── .context/         # Contexto del proyecto (este índice)
├── uploads/              # Imágenes temporales (subida de productos)
├── package.json          # Script "dev" corre client + server en paralelo
├── docker-compose.yml    # Contenedor MariaDB (bodega-db)
├── db_bodega.sql         # Esquema consolidado y autocontenido (estructura + datos + triggers)
└── db_migracion_*.sql    # Migraciones históricas: solo bases creadas antes del cambio
```

### 2. client/ (Frontend React)

```
client/src/
├── api/                       # Capa de comunicación HTTP (axios)
│   ├── axios.js               # baseURL import.meta.env.VITE_API_URL || 'http://localhost:3000/api' + withCredentials
│   ├── auth.js                   # login/logout/verify/register/perfil propio/cambio de correo/reset
│   ├── booking.js             # availability, week-availability, schedule, bookings
│   ├── order.js product.js category.js department.js unit.js roles.js users.js
│   │                          # order.js: marcar listo, registrar entrega y mensajería por pedido
│   └── notifications.js       # getRoleNotificationsRequest → /notification/role-notifications
│                              # + /notifications persistentes (listar/marcar leída/todas)
├── components/                # Componentes reutilizables por módulo
│   ├── Categories/ CategoryForm, CategoryList
│   ├── Dashboard/ Admin/Bodeguero/Funcionario/Member/Revisor/DashboardUI
│   │                          # FuncionarioDashboard: panel rápido del rol 3 (D-022)
│   ├── Departments/ DeptForm, DeptsList
│   ├── NavBar/ Navbar, NotificationBell # Barra superior + campana por rol (poll 60s, localStorage leídos)
│   ├── Orders/                # FormOrder, OrderList, OrderListAll, OrderCard, OrderSearchBar
│   │                          #   ConfirmOrder/, AuthorizedOrder/, ClientConfirmOrder, ReproposeHoursPanel
│   │                          #   OrderMessages (hilo por pedido), OrderPickupPanel (retiro/entrega parcial)
│   ├── FormReg/ RegisterForm
│   ├── Products/ FormProd, ProductList
│   ├── Sidebar/ SideBar       # Menú lateral según rol
│   ├── Units/ FormProd, UnitsList
│   ├── ViewUsers/ UserList, ActivateUser
│   ├── WarehouseMoves/ WarehouseProdForm, WarehouseProdList
│   └── ui/ InfoCard, Message, OrderStatusUI
├── context/                   # State management global (Context API)
│   ├── AuthContext.jsx        # Sesión, roles, permisos (global)
│   ├── BookingContext.jsx OrdersContext.jsx ProductContext.jsx
│   ├── CategoryContext.jsx UnitContext.jsx UsersContext.jsx DeptsContext.jsx
│   ├── NotificationsContext.jsx # NotificationsProvider: poll 60s, markRead/markAllRead/refresh
│   ├── notificationsContext.js # Context + hook useNotifications (contador y badges por pedido)
├── pages/                     # Vistas (páginas) agrupadas por área
│   │                          # OrdersPages/OrderSystemPage.jsx respeta ?tab=create|view|view-all
│   ├── HomePage.jsx           # Panel de inicio (despacha también FuncionarioDashboard)
│   ├── LandingPage.jsx        # Portada pública (/)
│   ├── NotFound.jsx
│   ├── ToolsPage.jsx          # Sin ruta en App.jsx (huérfana, no usar como referencia)
│   ├── AuthPages/             # Login, Registro cliente, Perfil, Forgot/Reset psw
│   ├── Administration/        # RolesSystem, UserSystem, ServiceSchedule
│   ├── OrdersPages/           # OrdenSystem
│   ├── Processes/             # AuthorizeOrders, ConfirmOrders, WarehouseMovements
│   ├── Products/              # Products, Categories, Units, Departments
│   └── Reports/               # ReportsPage (métricas del negocio, /reports)
├── utils/                     # Helpers JS
│   ├── roleOptions.js         # routePermissions (permisos por ruta), canAccessRoute, ALL_ROUTES
│   ├── orderStatus.js rutUtils.js safeHighlight.js
├── routes.jsx                 # ProtectedRoute (guard de rutas por rol)
├── App.jsx                    # Definición de rutas y proveedores
└── main.jsx                   # Punto de entrada
```

### 3. server/ (Backend Node/Express)

```
server/
├── index.js                # App Express, CORS, rutas /api, scheduler de recordatorios
├── config.js               # Puerto(3000), token, cloudinary, email desde .env
├── db.js                   # Pool mysql2 (timezone 'Z')
├── controllers/            # Lógica de negocio por dominio
│   ├── auth.controller.js  # login/logout/register/usuarios/reset/verificar
│   ├── booking.controller.js # disponibilidad, horarios, reservas
│   ├── order.controller.js # órdenes, estados, confirmación, horas; expone precio histórico y listo para retiro
│   ├── orderDelivery.controller.js # marcar listo para retiro y registrar entregas parciales (transacción)
│   ├── orderMessage.controller.js # hilo de mensajería por pedido y control de acceso
│   ├── product.controller.js category. department. unit. roles.
│   ├── notification.controller.js # getRoleNotifications (campana por rol) + notificaciones persistidas
│   ├── notificationRecipient.controller.js # CRUD de destinatarios de correo por acción
│   ├── report.controller.js # resumen agregado del negocio (métricas, usa precio histórico)
├── middlewares/
│   ├── validateToken.js    # authRequired (JWT)
│   ├── roleMiddleware.js   # hasPermission('permiso')
│   └── validator.middleware.js  # validateSchema (zod)
├── routes/                 # Definición de endpoints REST
│   ├── auth product order category unit department roles booking report notificationRecipient
│   │   ├── order (entrega, retiro y mensajes) y notification (lectura de notificaciones)
├── schemas/                # Validación Zod (auth, booking, category, dept, notificationRecipient, notification, order, product, unit)
├── libs/                   # jwt.js (createAccesToken, expira en 1h)
└── utils/
    ├── cloudinary.js       # Subida de imágenes
    ├── emailService.js     # Envío de correos (nodemailer)
    ├── notifications.js    # notifyOrderRecipients: correo interno a destinatarios fijos por acción
    ├── webNotifications.js # createWebNotification / getOrderNotificationTargets / createWebNotifications
    │                       # filas en tb_notifications (post-commit, nunca lanza)
    ├── orderNotificationActions.js # Catálogo de 12 acciones y rol/permiso asociado
    ├── reminders.js        # Scheduler de recordatorios 24h/2h
    ├── schedule.js         # Lógica de agenda/disponibilidad
    └── loginLimiter.js     # Rate-limit login en memoria (5 intentos / 15 min, bloqueo 15 min)
```

---

## Stack Tecnológico

- **Frontend:** React 18, Vite 5, React Router 6, React Hook Form + @hookform/resolvers, Tailwind CSS 3, axios, js-cookie, react-icons, prop-types.
- **Backend:** Node.js (ESM), Express 4, JWT (sesion 1h), Zod, bcryptjs, nodemailer, cloudinary, multer + express-fileupload (2 MB, `./uploads`), mysql2/promise, morgan, cookie-parser, cors.
- **BD:** MariaDB 10.4 en Docker (`bodega-db`), BD: `bodega_valenur`.
- **Gestión de paquetes:** pnpm (raíz + client con `client/pnpm-workspace.yaml`).

---

## Base de Datos

BD: **`bodega_valenur`** — Collation `utf8mb4_spanish_ci`. Declarada en `docker-compose.yml` con usuario `root`/`root`.

Tablas principales (ver `db_bodega.sql`):

| Tabla | Propósito |
|---|---|
| `tb_users`, `tb_roles`, `tb_permissions`, `tb_role_permissions` | Usuarios, roles, permisos y asignación |
| `tb_user_departments`, `tb_departments` | Relación usuario ↔ departamento |
| `tb_categories`, `tb_units`, `tb_products` | Catálogo de productos (stock, imagen, permite reserva, `price_clp`) |
| `tb_orders`, `tb_order_products`, `tb_order_status`, `tb_order_status_history` | Órdenes, líneas de pedido y estado; `unit_price_clp` (snapshot) y `ready_at`/`ready_by` en líneas; `delivered_at` en pedidos |
| `tb_order_deliveries`, `tb_order_delivery_items` | Entregas parciales y su detalle por línea |
| `tb_order_messages`, `tb_notifications` | Mensajería por pedido y notificaciones web persistentes |
| `tb_order_email_recipients` | Buzones designados por acción de pedido (12 acciones, incluida `order.booking_cancelled`) |
| `tb_service_schedule`, `tb_service_bookings`, `tb_booking_reminders` | Agenda de servicios, reservas y recordatorios |
| `tb_warehouse_movements`, `tb_warehouse_movement_products` | Movimientos de stock |
| `user_credentials` | Credenciales (hash/reset) |

Ojo: el pool usa `timezone: 'Z'` (UTC) y el contenedor guarda `NOW()` en UTC. El esquema consolidado tiene **24 tablas** y **32 permisos**, con `order:deliver` (id 32) activo para los roles 1, 2 y 3; la migración idempotente 009 traslada esos cambios a bases existentes. La migración idempotente 010 (`server/migrations/010_aviso_cita_cancelada.sql`) agrega la fila de `order.booking_cancelled` en `tb_order_email_recipients` (dump: `db_bodega.sql:445`). No crea permisos nuevos. Ver `docs/anexo-c-modelo-bd.md`.

---

## Rutas del Frontend

| Ruta | Página | Acceso |
|---|---|---|
| `/` | LandingPage | Público |
| `/login` | LoginPage | Público |
| `/registro` | RegisterClientPage | Público |
| `/forgot-password` | ForgotPassword | Público |
| `/reset-password` | ResetPassword | Público |
| `/home` | HomePage/Panel por rol | Autenticado |
| `/products`, `/categories`, `/units`, `/departments` | CRUD catálogo | Según permiso (`:view`) |
| `/orders` | OrderSystemPage (`?tab=create\|view\|view-all`) | Según permiso (`order:*`) |
| `/orders/:orderId/messages` | OrderMessagesPage (hilo directo desde la campana) | Autenticado; la API valida dueño o permisos de pedido (`order:view_all`, `order:approve`, `order:confirm`, `order:deliver`) |
| `/auth-orders` | AuthorizeOrdersPage (revisor) | Permiso `order:approve` |
| `/confirm-orders` | ConfirmOrdersPage (bodega/retiro) | Permiso `order:confirm` u `order:deliver` |
| `/warehouse-movements` | WarehouseMovementsPage | Permiso `product:update` |
| `/roles-tools` | Administración de roles | Solo rol 1 |
| `/notification-recipients` | Destinatarios de correos de pedidos | Permiso `roles:manage` (Admin) |
| `/users-tools`, `/service-schedule` | Administración | Según permiso (`user:view`, `schedule:manage`) |
| `/reports` | ReportsPage (métricas del negocio) | Permiso `report:view` |
| `/profile` | ProfilePage | Autenticado |
| `*` | NotFound | Autenticado (dentro de ProtectedRoute) |

> Nota: `/parameters-tools` ya no está en `roleOptions.js`; solo queda referenciado en `SideBar.jsx`.
> `canAccessRoute()` devuelve false para esa ruta, así que el enlace nunca se muestra. `App.jsx` no
> declara `<Route path="/parameters-tools">` y `ToolsPage.jsx` es código muerto. No inventar la ruta.

> `?tab=create` abre directamente el formulario de alta de pedidos en `OrderSystemPage` (D-022),
> usado por el `FuncionarioDashboard` para la acción «Crear pedido». El query se interpreta en el
> montaje: `create` y `view-all` se respetan si el usuario tiene el permiso correspondiente; sin un
> valor válido se usa la pestaña permitida por rol. `/home` despacha el panel `FuncionarioDashboard`
> para el rol 3 (`HomePage.jsx:15`).

El control de acceso se define en `client/src/utils/roleOptions.js` con `routePermissions` (permisos
por ruta) y una excepción para `/roles-tools`, reservada a `role_id === 1`:

| Ruta | Permisos requeridos |
|---|---|
| `/home`, `/profile` | ninguno (autenticado) |
| `/categories`, `/units`, `/products`, `/departments` | `category:view`, `unit:view`, `product:view`, `department:view` |
| `/orders` | `order:view` / `order:view_all` / `order:create` |
| `/warehouse-movements` | `product:update` |
| `/auth-orders` | `order:approve` |
| `/confirm-orders` | `order:confirm` u `order:deliver` |
| `/users-tools` | `user:view` |
| `/service-schedule` | `schedule:manage` |
| `/reports` | `report:view` |
| `/notification-recipients` | `roles:manage` |
| `/roles-tools` | solo rol 1 (Administrador) |

> `canAccessRoute()` (`roleOptions.js:20-24`) usa `hasPermission()` de `AuthContext.jsx:38-39`, que
> solo consulta la lista de permisos de la sesión; el único bypass por rol es `/roles-tools`. La
> siembra no asigna `order:approve` (id 17) ni `order:confirm` (id 18) al rol 1 (`db_bodega.sql:328-402`),
> por lo que Administrador no ve `/auth-orders` y recibe 403 en `PATCH /orders/:id/status` y
> `PATCH /orders/:id/confirm` (`order.routes.js:65,71`). Sí ve `/confirm-orders` y puede marcar retiro y
> registrar entregas gracias a `order:deliver` (id 32, roles 1/2/3).

---

## API Backend (Endpoints)

Prefijo base: `/api`. Todos autenticados (JWT) salvo los marcados como **público**.

### auth.routes.js
| Método | Ruta | Permiso | Descripción |
|---|---|---|---|
| POST | `/register` | user:create | Crear usuario (admin; con `authRequired` + `validateSchema(registerSchema)`) |
| POST | `/register-client` | **Público** | Registro de cliente (autorregistro; rate-limit 5 intentos/1h por IP+email → 429; crea cuenta **inactiva** + envía verificación; `registerClientSchema`) |
| POST | `/resend-verification` | **Público** | Reenviar el correo de verificación de cuenta |
| GET | `/verify-email/:token` | **Público** | Verificar email y activar cuenta (`verifyEmail`) |
| GET | `/user/departments` | — | Departamentos del usuario logueado |
| GET | `/user/permissions` | authRequired | Permisos activos del usuario logueado |
| POST | `/login` | **Público** | Iniciar sesión (email o RUT; rate-limit 5 intentos/15 min por IP+identificador → 429; JWT 1h en cookie `token`; bloquea cuentas `is_active = 0`; acepta email o RUT) |
| POST | `/logout` | — | Cerrar sesión |
| GET | `/profile` | — | Perfil del logueado |
| PATCH | `/users/me/profile` | profile:update | Actualizar nombre y RUT del usuario autenticado; no acepta ID de usuario ni campos administrativos |
| POST | `/users/me/email-change` | profile:update | Solicitar cambio de correo; el nuevo correo se aplica solo al confirmar el enlace enviado a esa dirección |
| GET | `/verify` | — | Verificar token |
| PATCH | `/users/deactivate/:id` | user:delete | Desactivar usuario |
| GET | `/users` | user:view | Listar usuarios |
| GET | `/users/:id` | user:view | Usuario por ID |
| PUT | `/users/:id` | user:update | Actualizar otra cuenta; el permiso activo se reserva al rol Administrador |
| POST | `/forgot-password` | **Público** | Solicitar reset |
| POST | `/reset-password` | **Público** | Restablecer contraseña |
| PATCH | `/users/activate/:id` | user:update | Activar usuario por `id_user` (`auth.controller.js:609-626`) |

### booking.routes.js
| Método | Ruta | Permiso | Descripción |
|---|---|---|---|
| GET | `/services/:id/availability` | product:view | Horas disponibles de un servicio |
| GET | `/services/:id/week-availability` | product:view | Disponibilidad semanal |
| GET | `/schedule` | schedule:manage | Agenda programada |
| GET | `/bookings` | schedule:manage | Reservas existentes |
| POST | `/bookings/:id/deposit` | schedule:manage | Registrar manualmente el abono pendiente de una reserva confirmada |
| POST | `/schedule` | schedule:manage | Crear slot de agenda |
| PUT | `/schedule/:id` | schedule:manage | Actualizar slot |
| DELETE | `/schedule/:id` | schedule:manage | Eliminar slot |

### report.routes.js
| Método | Ruta | Permiso | Descripción |
|---|---|---|---|
| GET | `/reports/summary?days=90` | report:view | Resumen agregado: pedidos por estado, valor entregado y ticket promedio, top productos, clientes (activos/recompra/top), agenda (ocupación, próximas, cancelación) y stock crítico. `days` ∈ {7, 30, 90, 182, 365}; cualquier otro valor cae a 90. |

### order.routes.js
| Método | Ruta | Permiso | Descripción |
|---|---|---|---|
| POST | `/orders` | order:create | Crear orden (`validateSchema(createOrderSchema)`, transacción + reserva de horas) |
| GET | `/user/orders` | order:view | Órdenes del usuario (cada producto incluye `unitPriceClp`, `price_clp = COALESCE(unit_price_clp, p.price_clp)`, `readyAt`/`readyBy` y entregas; la UI calcula el total con esos precios) |
| GET | `/orders` | order:view / order:view_all | Todas las órdenes |
| GET | `/orders/approve` | order:view | Historial revisado (`Aprobada`/`Rechazada`/`En confirmación`); los pendientes salen de `GET /orders` filtrado en frontend (`order.controller.js:697-711`) |
| GET | `/orders/confirm` | order:view | Historial de entregas (`Entregada`/`Cancelada`), no pendientes `Aprobada`; estos salen de `GET /orders` filtrado en frontend (`order.controller.js:815-838`) |
| GET | `/orders/:id/services/:productId/availability` | order:approve | Disponibilidad de aprobación para un servicio |
| PUT | `/orders/:id` | order:update | Actualizar orden (solo estado "Solicitada"; `requested_quantity` + `JOIN tb_order_status`) |
| DELETE | `/orders/:id` | order:delete | Eliminar orden (baja lógica) |
| PATCH | `/orders/:id/status` | order:approve | Aprobar/rechazar (`validateSchema(statusOrderSchema)`) |
| PATCH | `/orders/:id/confirm` | order:confirm | Confirmar entrega/atención (`validateSchema(statusOrderSchema)`, transacción) |
| PATCH | `/orders/:id/client-confirm` | order:view | Cliente responde líneas (contra-oferta) |
| PATCH | `/orders/:id/hours` | order:approve | Contraoferta de horas |
| PATCH | `/orders/:id/cancel` | order:view | Clienta cancela solicitud (pre-review) |
| PATCH | `/orders/:id/services/:productId/cancel` | order:view u order:view_all | Cancela una cita de servicio (dueña o personal con `order:view_all`); escribe mensaje en el hilo, avisa por `order.booking_cancelled`, notificación web `booking_cancelled` con link `/orders/:id/messages` y correo a la dueña si cancela el personal |
| PATCH | `/orders/:id/ready` | order:deliver | Marca líneas físicas pendientes como «Listo para retiro» (`ready_at`/`ready_by`); 200 con `marked: 0` si no hay líneas |
| PATCH | `/orders/:id/ready/:orderProductId` | order:deliver | Quita la marca «Listo para retiro» de una línea pendiente (`ready_at`/`ready_by` a NULL); 404 si la línea no pertenece al pedido, 409 si ya está entregada o no estaba marcada |
| PATCH | `/orders/:id/delivery` | order:deliver | Registra entrega parcial (`validateSchema(deliverySchema)`): cantidades por línea, descuento de stock y movimiento de bodega en la misma transacción |
| GET | `/orders/:id/messages` | authRequired | Hilo del pedido: dueño, roles con permisos de pedido o Administración; 403 sin acceso, 404 si no existe |
| POST | `/orders/:id/messages` | authRequired + `messageSchema` | Envía mensaje (1–1000 caracteres); correo a involucrados salvo el autor y notificaciones web `message` |
| PATCH | `/orders/:id/messages/read` | authRequired | Marca leídas las notificaciones `message` del pedido para el usuario |
| GET | `/orders/:id` | order:view | Orden por ID (JOIN a `tb_order_status`; el rol Cliente solo ve sus propias órdenes) |
| GET | `/notification/pending-counts` | — | Badges pendientes sidebar (poll 60s) |
| GET | `/notification/role-notifications` | — | Campana por rol (ver Notificaciones por rol) |
| GET | `/business-days` | — | Validación días hábiles |

### notification.routes.js (plural; distinto de `/notification/...` singular)
| Método | Ruta | Permiso | Descripción |
|---|---|---|---|
| GET | `/notifications` | authRequired | Últimas 50 propias: `{ notifications, unreadCount, unreadByOrder }` |
| PATCH | `/notifications/:id/read` | authRequired | Marca una notificación propia como leída; 403 si pertenece a otro usuario |
| PATCH | `/notifications/read-all` | authRequired | Marca todas como leídas; body opcional `{ orderId }` para limitarlo a un pedido |

### notificationRecipient.routes.js
| Método | Ruta | Permiso | Descripción |
|---|---|---|---|
| GET | `/notification-recipients` | roles:manage | Catálogo de acciones + destinatarios configurados |
| GET | `/notification-recipients/available-users` | roles:manage | Usuarios del sistema (nombre, correo, rol y permisos activos) + etiquetas legibles de permisos para el selector del panel |
| POST | `/notification-recipients` | roles:manage | Agregar buzón designado (Zod) |
| PATCH | `/notification-recipients/:id` | roles:manage | Editar destinatario (Zod parcial) |
| DELETE | `/notification-recipients/:id` | roles:manage | Baja lógica (`is_active = 0`) |

### product.routes.js
| Método | Ruta | Permiso |
|---|---|---|
| GET | `/products` | product:view |
| GET | `/products/:id` | product:view |
| GET | `/warehouse-moves` | product:view |
| POST | `/products` | product:create |
| PATCH | `/products/deactivate/:id` | product:delete |
| PATCH | `/products/activate/:id` | product:update |
| PATCH | `/products/:id/visibility` | product:update | Actualiza `is_active` sin eliminar la imagen |
| PUT | `/products/:id` | product:update |
| POST | `/warehouse/update-stock` | product:update |

### category.routes.js / unit.routes.js / department.routes.js
Crud estándar (`/categories`, `/units`, `/departments`) con permisos `:view/:create/:update/:delete` y rutas `activate`.

### roles.routes.js
| Método | Ruta | Permiso | Descripción |
|---|---|---|---|
| GET | `/roles` | authRequired | Listar roles con `user_count` (usuarios activos) y permisos activos |
| GET | `/roles/permissions` | authRequired | Todos los permisos |
| GET | `/roles/:roleId/permissions` | authRequired | Permisos de un rol |
| POST | `/roles` | roles:manage | Crear rol (Zod; `permission_ids` opcionales, transacción) |
| PATCH | `/roles/:roleId` | roles:manage | Renombrar / activar / desactivar (Zod; protege rol 1 y el propio) |
| POST | `/roles/:roleId/permissions` | roles:manage | Asignar permiso (rechaza rol inactivo) |
| PUT | `/roles/:roleId/permissions/:permissionId` | roles:manage | Desactivar permiso |

---

## Contextos de React

| Contexto | Archivo | Responsabilidad |
|---|---|---|
| AuthContext | `context/AuthContext.jsx` | Sesión, login/logout, roles, permisos, forgot/reset, depts |
| BookingContext | `context/BookingContext.jsx` | Disponibilidad, reservas, agenda |
| OrdersContext | `context/OrdersContext.jsx` | Órdenes y su flujo |
| NotificationsContext | `context/NotificationsContext.jsx` (contexto, hook y provider) y `hooks/useLiveRefresh.js` | Notificaciones (D-035): `notifications`, `roleNotifications`, `pendingCounts`, `unreadCount`, `unreadByOrder`, `markRead`, `markAllRead(orderId?)`, `refreshAll`; sincronización global cada 10 s, al enfocar y al abrir la campana, sin reinicio por ruta |
| ProductContext | `context/ProductContext.jsx` | CRUD productos y stock |
| CategoryContext | `context/CategoryContext.jsx` | Categorías |
| UnitContext | `context/UnitContext.jsx` | Unidades |
| UsersContext | `context/UsersContext.jsx` | Usuarios |
| DeptsContext | `context/DeptsContext.jsx` | Departamentos |

---

## Funcionalidades del Sistema

Indice de funcionalidades:

- [Autenticación y Gestión de Usuarios](#autenticación-y-gestión-de-usuarios)
- [Catálogo](#catálogo-categorías-unidades-productos-departamentos)
- [Órdenes de Compra y Pedidos](#órdenes-de-compra-y-pedidos)
- [Flujo de Autorización / Revisión](#flujo-de-autorización--revisión)
- [Flujo de Confirmación de Pedidos](#flujo-de-confirmación-de-pedidos)
- [Entrega parcial, retiro y mensajería por pedido](#entrega-parcial-retiro-y-mensajería-por-pedido)
- [Cancelación de cita con aviso interno](#cancelación-de-cita-con-aviso-interno)
- [Agenda de Servicios y Reservas (Booking)](#agenda-de-servicios-y-reservas-booking)
- [Recordatorios de Reservas (Email 24h / 2h)](#recordatorios-de-reservas-email-24h--2h)
- [Movimientos de Bodega (Stock)](#movimientos-de-bodega-stock)
- [Roles y Permisos](#roles-y-permisos)
- [Sistema de Contraoferta de Horas](#sistema-de-contraoferta-de-horas)
- [Notificaciones por rol (campana)](#notificaciones-por-rol-campana)
- [Notificaciones web persistentes](#notificaciones-web-persistentes)

---

### Autenticación y Gestión de Usuarios

- Login/Logout por JWT en cookie `token` (se verifica en `AuthContext` al montar). Token de sesión expira en 1h (`libs/jwt.js`); token de reset también 1h.
- `authRequired` y `GET /api/verify` revalidan `is_active` en cada request: una cuenta desactivada pierde la sesión de inmediato (DT-17 FIXED).
- Rate-limit de login en `utils/loginLimiter.js`: 5 intentos fallidos / 15 min por IP+identificador (email o RUT), bloqueo 15 min → 429. `/forgot-password` y `/reset-password` aún no tienen limitador (DT-18 abierta).
- Login acepta email o RUT chileno (`normalizeRut`); mensajes genéricos para no enumerar usuarios, también cuando falla el SMTP.
- Registro de clientes públicos (`/register-client`) sin autenticación: crea la cuenta **inactiva** y envía un correo de verificación; se activa al confirmar `/verify-email/:token`.
- Recuperación y restablecimiento de contraseña por email (token + expiración); la existencia del correo nunca se revela en la respuesta.
- Perfil, desactivación/activación de usuarios, y CRUD de usuarios por admin.
- `hasPermission` en frontend (`AuthContext`) y `hasPermission` middleware en backend.
- RUT con formato chileno validado (check check `chk_rut_format` en BD y `rutUtils.js`).

### Catálogo: Categorías, Unidades, Productos, Departamentos

- CRUD completo de categorías y unidades con activar/desactivar.
- CRUD de departamentos y asignación usuario ↔ departamento.
- CRUD de productos: nombre, categoría, unidad, stock, descripción, imagen (Cloudinary), activo, y flag `allows_booking` (permite reserva de servicio).
- Subida de imágenes con `express-fileupload` (max 2 MB, carpeta `uploads`).

### Órdenes de Compra y Pedidos

- Creación de pedidos con múltiples líneas (`tb_order_products`), cantidades solicitadas/aprobadas/entregadas.
- Flujo de estados: `Solicitada → Aprobada` (o `→ En confirmación` si hay contraoferta) `→ Aprobada` al confirmar el cliente `→ Entregada` (`order.controller.js:213-226,1078-1081,1769-1786,2007-2008`; `db_bodega.sql:121-127`).
- Solo los productos con `allows_booking=1` se pueden reservar; el resto se gestiona como stock.
- Contadores de pedidos pendientes por estado para badges del sidebar (`/notification/pending-counts`, poll 60s en `SideBar.jsx`).
- Campana por rol (`GET /notification/role-notifications`): ver sección Notificaciones por rol.
- Validación de días hábiles (`/business-days`).

### Flujo de Autorización / Revisión

- Los revisores ven pedidos pendientes (`GET /orders/approve`) en `auth-orders`.
- Aprobar o rechazar una orden (`PATCH /orders/:id/status`, permiso `order:approve`).
- Notificación por email a los buzones designados por acción (`utils/notifications.js` → `notifyOrderRecipients`), además del correo al cliente.

### Flujo de Confirmación de Pedidos

- La bodega ve pedidos por confirmar (`GET /orders/confirm`) en `confirm-orders`.
- Confirmar una orden (`PATCH /orders/:id/confirm`, permiso `order:confirm`).
- El cliente responde por cada línea (`PATCH /orders/:id/client-confirm`, `ClientConfirmOrder.jsx`).
- El revisor contraoferta horas para servicios rechazados (`PATCH /orders/:id/hours`, `ReproposeHoursPanel.jsx`).

### Entrega parcial, retiro y mensajería por pedido

- **Estado derivado:** «Listo para retiro» no es un `order_status` nuevo; se calcula desde `tb_order_products.ready_at` y se muestra como badge. La máquina de estados sigue siendo 1 Solicitada, 2 Aprobada, 3 Rechazada, 4 Entregada, 5 Cancelada, 6 En confirmación.
- `PATCH /orders/:id/ready` (permiso `order:deliver`, roles 1/2/3) marca líneas físicas (`allows_booking = 0`) con `approved_quantity > 0` y entregas pendientes; inserta historial con el estado actual y avisa por correo (`order.ready_for_pickup`) y notificación web. `PATCH /orders/:id/ready/:orderProductId` permite deshacer esa marca por línea antes de entregarla, sin tocar stock ni avisar al cliente.
- `PATCH /orders/:id/delivery` descuenta stock por línea, inserta el movimiento de bodega **dentro de la misma transacción** y acumula `delivered_quantity`. Solo cierra el pedido a estado 4 cuando todas las líneas físicas y servicios aprobados están entregados/atendidos; admite entregas parciales previas. `PATCH /orders/:id/confirm` aplica el mismo patrón (`order.controller.js:2279-2314`): escribe `Descontar Stock` o `Agregar Stock` según el delta, antes del `commit` (DT-24 FIXED en ambos).
- **Snapshot de precios:** `tb_order_products.unit_price_clp` se congela al crear/editar el pedido; la API publica `unitPriceClp` y `price_clp = COALESCE(unit_price_clp, p.price_clp)`. Informes y totales usan ese valor histórico.
- **Mensajería:** `GET/POST /orders/:id/messages` y `PATCH /orders/:id/messages/read`. Participan el dueño del pedido, el encargado según el estado (buzones de `tb_order_email_recipients`) y Administración; el cliente ve solo sus hilos y el staff con permisos de pedido, todos. El emisor siempre sale de `req.user.id`; el correo excluye al autor y no revierte el mensaje si falla.
- Frontend: `OrderPickupPanel.jsx` (retiro/entrega), `OrderMessages.jsx` (hilo con polling 30 s), badges en `OrderList.jsx`/`OrderCard.jsx`, `/confirm-orders` accesible también con `order:deliver`, y `utils/orderStatus.js` con el estilo del estado derivado. La campana abre `/orders/:orderId/messages` (`OrderMessagesPage.jsx`) para avisos `message`; `OrderListAll.jsx` también ofrece «Mensajes del pedido» por orden.

### Cancelación de cita con aviso interno

- `PATCH /orders/:id/services/:productId/cancel` (`order.routes.js:74`) admite a la dueña (`order:view`) y al personal con `order:view_all`; la identidad y los permisos se toman de la sesión (`order.controller.js:1689-1704`). Sólo opera sobre pedidos `Aprobada` con cita `Reservada`/`Propuesta` futura (`order.controller.js:1687,1721-1727`).
- La transición es: cita → `Cancelada`, línea de servicio → `approved_quantity = delivered_quantity` (normalmente 0) y mensaje automático en `tb_order_messages` con autor, servicio y fecha/hora (`order.controller.js:1729-1753`). El pedido **sigue en estado 2 Aprobada**: los productos físicos aprobados se entregan igual (`orderDelivery.controller.js`) y el total de la UI deja de contar ese servicio. No hay reagendamiento automático (D-022).
- Post-commit: correo al buzón activo `order.booking_cancelled` (`server/utils/orderNotificationActions.js:14`, `db_bodega.sql:445`, migración 010), notificación web `booking_cancelled` con `link: /orders/:id/messages` (`order.controller.js:1755-1781`) y correo a la clienta dueña si quien cancela es personal (`:1783-1803`). Un fallo de correo o campana no revierte la cancelación.
- Quien cancela no recibe el aviso (`excludeEmail`/`excludeUserId`). La campana abre el hilo directo porque `NotificationBell.jsx:190` navega al `link` de la notificación persistida; el icono del tipo `booking_cancelled` es `FaBan` (`:33`).
- En la UI, `OrderCard.jsx` y `OrderListAll.jsx` sustituyen la hora del servicio por «Cita cancelada · horario liberado» y avisan si aún quedan productos por entregar. `formatPrice.js:24-29` excluye del total la línea cancelada sin atención.

### Agenda de Servicios y Reservas (Booking)

- Gestión de la programación de la agenda por servicio (día de semana + franja horaria) en `service-schedule`.
- Disponibilidad por servicio para el cliente (`availability` y `week-availability`).
- Reservas en `tb_service_bookings` con clave única `uk_booking_active_slot (reserved_booking_date, reserved_slot_time)`: una sola cita activa por fecha y hora, sincronizada por triggers según el estado.
- Abono calculado en CLP, plazo y estado derivado `Vencido`; registro manual auditado por usuario con permiso `schedule:manage` (`POST /bookings/:id/deposit`).
- Scheduler de recordatorios de reserva (24h y 2h antes) → `utils/reminders.js`.
- Persistencia de recordatorios en `tb_booking_reminders` para no reenviar duplicados.

### Recordatorios de Reservas (Email 24h / 2h)

- `startReminderScheduler()` arranca en `server/index.js`.
- `tb_booking_reminders` guarda `(id_booking, reminder_offset_hours)` con clave única para evitar reenvíos.
- Se disparan correos 24h y 2h antes de la cita vía `emailService.js`.

### Movimientos de Bodega (Stock)

- `WarehouseMovementsPage` registra movimientos: `Agregar Stock`, `Descontar Stock`, `Inventario`.
- Cada movimiento afecta stock de productos y deja respaldo histórico de la cantidad en ese momento.
- Actualización de stock vía `POST /warehouse/update-stock` y consulta por `GET /warehouse-moves`.

### Métricas del Negocio (Reportes)

- `ReportsPage` (`/reports`) consume `GET /reports/summary` (`report.controller.js`), con selector de rango 7/30/90/182/365 días.
- Indicadores: pedidos por estado, valor entregado y ticket promedio (pedidos `Entregada` creados en el periodo), top 5 productos por monto, clientes con pedidos/recompra, ocupación de agenda, próximas reservas, tasa de cancelación y stock crítico (≤ 5 unidades).
- El rango se calcula en hora local (`utils/schedule.js`) y se envía como instante UTC: el contenedor MariaDB guarda los timestamps en UTC.
- La ocupación se calcula como reservas activas (`Reservada`/`Propuesta`) sobre cupos configurados por día de semana en `tb_service_schedule` (hora distinta por día, consistente con `uk_booking_active_slot`).
- Permiso `report:view` (id 30), sembrado para Administrador; otros roles lo reciben desde `roles-tools`.

### Roles y Permisos

- Roles definidos por BD: Administrador, Bodeguero, Funcionario, Revisor, Cliente; se pueden crear otros desde `/roles-tools` (alta con permisos opcionales, edición de nombre y baja lógica por `is_active`). El flag del rol se respeta en login, verificación de sesión y permisos; no se puede desactivar el rol 1 ni el propio. `/register` acepta cualquier rol activo y el selector de usuarios oculta los inactivos.
- Permisos por atributo (`product:view`, `order:approve`, `order:deliver`, `schedule:manage`, `roles:manage`, `report:view`, `profile:update`, etc.) asignables por admin en `roles-tools`. Son **32** en total; con `order:deliver` (roles 1/2/3) la siembra activa asigna 30 a Administrador, 20 a Bodeguero, 11 a Funcionario, 10 a Revisor y 4 a Cliente (`product:view`, `order:view`, `order:create`, `profile:update`). Permiso `user:update` reservado a Administrador; el perfil propio se edita con `profile:update`. Revisar los conteos con la migración 009 aplicada sobre la base scratch `bodega_valenur_qa`.
- `roleOptions.js` controla las rutas visibles según los permisos del usuario (salvo `/roles-tools`, reservado al rol 1); `routes.jsx` (ProtectedRoute) redirige a `/home` si la ruta no está permitida.
- El dashboard (`HomePage` + `Dashboard/*`) se adapta según el rol logueado: Admin, Bodeguero, Revisor, Funcionario (panel rápido D-022) y Member para Cliente.

### Sistema de Contraoferta de Horas

- Cuando el cliente rechaza una hora propuesta, el revisor propone una nueva hora.
- Implementado en `ReproposeHoursPanel.jsx` + `PATCH /orders/:id/hours`.
- Soporta recalcular disponibilidad y notificar al cliente por email.

### Notificaciones por rol (campana)

- Backend: `GET /notification/role-notifications` → `notification.controller.js#getRoleNotifications` (definida en `order.routes.js`).
- Frontend: `Navbar.jsx` incluye `NotificationBell.jsx` (`api/notifications.js`), poll 60s + refetch al cambiar de ruta, máx 15 visibles, leídos en `localStorage` por usuario.
- Reglas por rol: 1/4 ven por autorizar + en-confirmación + rechazadas por reproponer; 1/2 (y cualquier rol con `order:deliver`, hoy 3) ven por entregar + stock bajo (umbral 5); 1 ve bookings de hoy; 3/5 ven últimos 5 pedidos + próximos 3 servicios. Severidad urgent/warning/info con ordenamiento. `notification.controller.js:16-39` consulta los permisos activos del rol en cada request; `order.controller.js:32-48` hace lo mismo para los badges del sidebar (`toApprove`/`toDeliver`).
- Las notificaciones persistentes de tipo `booking_cancelled` llegan al Funcionario con `link: /orders/:id/messages`; su panel de inicio las muestra como citas canceladas.

### Notificaciones web persistentes

- `tb_notifications` es la fuente de verdad de los no leídos: `GET /notifications` devuelve las últimas 50 propias, `unreadCount` y `unreadByOrder`; `PATCH /notifications/:id/read` y `PATCH /notifications/read-all` actualizan `is_read`.
- `NotificationsContext` hace polling 60 s y refresca al cambiar de ruta. `NotificationBell.jsx` fusiona las notificaciones derivadas por rol (IDs actuales, leídos en `localStorage`) con las persistidas (prefijo `db-`, `isRead` del servidor). Los avisos `message` con `orderId` navegan a `/orders/:orderId/messages` (`NotificationBell.jsx:174-196`), al igual que `booking_cancelled`, que lleva su `link` en la fila persistida.
- No hay tabla de lecturas de mensajes: al abrir `OrderMessages` se marca leído el tipo `message` de ese pedido. Correo y notificaciones web se crean **post-commit** y no revierten la operación si fallan.

### Correos internos por acción de pedido

- Los avisos internos **ya no se envían masivamente** a todos los usuarios de un rol: `notifyOrderRecipients` lee `tb_order_email_recipients` y envía solo a los buzones designados para la acción (`action_code`), deduplicados y sin auto-notificación.
- Acciones (12): `order.created`, `order.approved`, `order.rejected`, `order.counter_proposed`, `order.client_confirmed`, `order.client_rejected_hour`, `order.hours_reproposed`, `order.delivered`, `order.cancelled`, **`order.booking_cancelled`** (Funcionario, `order:view_all`, D-022), `order.ready_for_pickup` (Bodeguero, `order:deliver`) y `order.message` (Administrador, `order:view_all`). Cada fila registra el `role_id` y el permiso que motiva la acción (referencia documental; el permiso real se sigue validando en la ruta). Los mensajes destinan además la acción correspondiente al estado del pedido y `order.message`.
- Semilla: Revisor para revisión/rechazo de horas, Bodeguero para aprobación/entrega, Funcionario para seguimiento, rechazo, contraofertas, cierre y cancelación de una sola cita. La migración 010 copia el buzón real configurado para `order.cancelled` cuando existe, o siembra `funcionario@example.com` como placeholder.
- Configuración: panel `/notification-recipients` (solo Admin, `roles:manage`) con `GET/POST/PATCH/DELETE /api/notification-recipients`; baja lógica mediante `is_active`. El formulario permite elegir un usuario del sistema con buscador (nombre/correo/rol) y filtros por rol y permiso (`GET /notification-recipients/available-users`), que completa nombre, correo, rol y permiso sugerido; también acepta correos personalizados.
- Los permisos se muestran con etiquetas legibles de `tb_permissions.description` (p. ej. «Aprobar una orden»), no con el código crudo (`order:approve`); el código queda como tooltip para trazabilidad.
- El correo al cliente (`sendOrderStatusEmail`) y el aviso interno son independientes; un fallo SMTP se registra y no revierte la transacción del pedido.

---

## Notas Clave de Implementación

- **Zona horaria:** MariaDB guarda UTC; el pool pasa `timezone: 'Z'` y Node muestra en local (America/Santiago). No cambiar esta config.
- **Manejo de paquetes:** proyecto usa pnpm; los `node_modules` de raíz y de client deben mantenerse consistentes. Revisar `pnpm-workspace.yaml` antes de instalar.
- **Subida de imágenes:** limitada a 2 MB, temporal en `./uploads`, luego se sube a Cloudinary y se guarda el `image_url`.
- **No hardcodear secretos:** casi toda la config sale de `.env` (ver `server/config.js`); el `.env` no se debe versionar.
- **CORS/API:** `server/index.js` valida orígenes contra `CORS_ORIGINS`/`CLIENT_URL` (`server/config.js:8-12`), con `http://localhost:5173` como default; `client/src/api/axios.js` usa `VITE_API_URL` o `http://localhost:3000/api` como default, con `withCredentials`.
- **Documentación:** ver informes técnicos en `docs/` (`informe-tecnico-fase1.md`, `anexo-b-arquitectura.md`, `anexo-c-modelo-bd.md`, `requerimientos.md`).

---

Archivo de contexto actualizado: `docs/.context/proyecto-indice.md` — 2026-11-23 (aviso `order.booking_cancelled` y notificación `booking_cancelled`, cancelación de cita con trazabilidad y continuidad de entrega, migración 010, panel `FuncionarioDashboard` y query `?tab=`; contadores de campana por `order:deliver`). Versión previa: 2026-11-22 (entrega parcial y retiro, mensajería por pedido, notificaciones web persistentes, snapshot de precios, permiso `order:deliver`, cuatro tablas nuevas y 8 endpoints; además de los destinatarios de correo por acción). Versión previa: 2026-11-22 (destinatarios de correo por acción de pedido, tabla `tb_order_email_recipients`, endpoints y panel `/notification-recipients`). Versión previa: 2026-11-21 (correcciones de permisos por ruta, flujo de estados, rutas `LandingPage`/`Reports`, historial de `GET /orders/approve` y `/orders/confirm`, y configuración de CORS/API). Versión previa: 2026-11-17 (alineación con Studio Valenur, revalidación de `is_active`, anti-enumeración, 31 permisos y conteos por rol, endpoint `/resend-verification`, índice de métricas y notificaciones).
# Funcionalidad — Dashboards y navegación

**Código:** `client/src/pages/HomePage.jsx`, `client/src/components/Dashboard/`, `client/src/pages/OrdersPages/OrderSystemPage.jsx`, `client/src/components/Sidebar/SideBar.jsx`, `client/src/components/NavBar/Navbar.jsx`

## Home: dashboard por rol

`pages/HomePage.jsx` despacha según `user.role_id`:

| Rol | Dashboard |
|---|---|
| 1 Administrador | `AdminDashboard` |
| 2 Bodeguero | `BodegueroDashboard` |
| 4 Revisor | `RevisorDashboard` |
| 3 Funcionario | `FuncionarioDashboard` (RF-50) |
| 5 Cliente | `MemberDashboard` |

### Contenido de cada dashboard

- **Admin:** stats (usuarios activos, productos, pedidos, por aprobar, entregados), panel de departamentos, pedidos pendientes, últimos pedidos, top usuarios y 6 acciones rápidas. Consume `OrdersContext`, `UsersContext`, `ProductContext`, `DeptsContext`.
- **Bodeguero:** por entregar / entregados / cancelados / productos / stock bajo (umbral 5), alertas de stock, entregas recientes y primera hora de servicio por pedido.
- **Revisor:** por aprobar / aprobados / rechazados / gestiones / pedidos propios.
- **Funcionario:** panel de acciones pendientes con entregas (`order:deliver`), autorizaciones cuando el rol tiene `order:approve`, citas canceladas tomadas de las notificaciones `booking_cancelled` y accesos rápidos a «Crear pedido» (`/orders?tab=create`) y «Todas las órdenes». Las entregas y autorizaciones usan los mismos contadores por permiso que la campana y el Sidebar (`order.controller.js:32-48`, `notification.controller.js:16-39`). No reagenda citas: muestra el aviso para que se coordine la entrega de productos (D-022).
- **Member:** contadores desde `user.orders` (total/requested/approved/delivered/rejected), barras de distribución, perfil y acciones rápidas (variante cliente con "Ver Productos").

### Primitivas compartidas (`DashboardUI.jsx`)

`HeroBanner`, `StatCard`, `Panel`, `PanelLink`, `QuickAction`, `OrderStatusBadge`, `EmptyState`, `statusColors`.
⚠ Re define `statusColors` distintos a `client/src/utils/orderStatus.js` → **dos fuentes de verdad** de colores de estado.

## Layout y navegación

- `App.jsx` renderiza siempre `Sidebar` + `Navbar` + `<main>` (también en rutas públicas, aunque el contenido solo se ve autenticado).
- **Sidebar** (`components/Sidebar/SideBar.jsx`):
  - Menús colapsables: *Archivos* (renombrado "PRODUCTOS Y SERVICIOS" para el rol 5), *Procesos*, *Administración*.
  - Filtra ítems con `isRouteAllowed`/`anyRouteAllowed` sobre `roleOptions` (cliente solo ve lo suyo).
  - Badges con pendientes (`/notification/pending-counts`: `toApprove`, `toDeliver`), polling 60 s + al cambiar de ruta.
  - Spinner mientras `userLoading`.
- **Navbar** (`components/NavBar/Navbar.jsx`): barra superior, avatar → `/profile`, monta `NotificationBell` (ver `09-notificaciones-y-correo.md`).

## Rutas por rol / acceso (`client/src/utils/roleOptions.js`)

Acceso actual: matriz por **permisos** (`routePermissions`) en `client/src/utils/roleOptions.js`; `/roles-tools` restringido a rol 1 (Administrador).

| Ruta | Permiso(s) |
|---|---|
| `/home`, `/profile` | autenticado |
| `/categories` | `category:view` |
| `/units` | `unit:view` |
| `/products` | `product:view` |
| `/departments` | `department:view` |
| `/orders` (`?tab=create\|view\|view-all`) | `order:view` / `order:view_all` / `order:create` |
| `/warehouse-movements` | `product:update` |
| `/auth-orders` | `order:approve` |
| `/confirm-orders` | `order:confirm` u `order:deliver` |
| `/users-tools` | `user:view` |
| `/service-schedule` | `schedule:manage` |
| `/roles-tools` | solo rol 1 |

`OrderSystemPage.jsx:14-22` lee el query `?tab=` al montar: respeta `create` y `view-all` cuando el usuario tiene el permiso correspondiente y, si no hay un valor válido, cae en la pestaña permitida por rol. Los efectos posteriores reubican la pestaña si el permiso falta. Así el acceso «Crear pedido» del panel del Funcionario abre directamente `FormOrder` sin pasar por «Mis órdenes» (D-022).

⚠ `/parameters-tools` sigue referenciado en `SideBar.jsx` (menú + `isRouteAllowed`) pero **no tiene `<Route>` en `App.jsx`** → el Sidebar la muestra y cae en 404. `ToolsPage.jsx` es placeholder no enrutado. No inventar esa ruta hasta definirla.

## Estados de pedido en la UI (`client/src/utils/orderStatus.js`)

- `statusColors` / `statusColor`: Solicitada, Aprobada, Rechazada, Entregada, Cancelada, "En confirmación".
- `statusHint` / `statusHintFor`: textos explicativos por estado.
- `formatBookingDate(date, time)` → `"dd/mm/yyyy a las HH:MM"`.
- `components/ui/OrderStatusUI.jsx`: `OrderStatusBadge`, `OrderStatusHint`, `OrderTimeline` (línea de tiempo con `changed_by`, `changed_at`, descripción).
- ⚠ `OrderListAll.jsx` usa un `STATUS_ORDER` con "En Proceso" (estado inexistente en el sistema real).

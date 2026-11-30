# Arquitectura — Frontend (React + Vite)

## Punto de entrada

- `client/index.html` → `client/src/main.jsx` → `client/src/App.jsx`.
- `App.jsx` anida providers globales (`AuthProvider`, `BookingProvider`), `BrowserRouter` y el layout fijo: `Sidebar` + `Navbar` + `<main>` con `<Routes>`.
- Los providers por dominio se montan **por ruta** (anidados en el `<Route element={...}>`), no globalmente.

## Estructura de carpetas (`client/src/`)

| Carpeta | Rol |
|---|---|
| `api/` | Capa HTTP: módulo por recurso (`auth.js`, `order.js`, `product.js`, `booking.js`, `category.js`, `unit.js`, `department.js`, `users.js`, `roles.js`, `notifications.js`) |
| `api/axios.js` | Instancia única: `baseURL: 'http://localhost:3000/api'`, `withCredentials: true`. Sin interceptores (no hay refresh ni manejo centralizado de 401) |
| `context/` | Context API por dominio: `Auth`, `Booking`, `Category`, `Depts`, `Orders`, `Product`, `Unit`, `Users` |
| `pages/` | Una página por vista (Auth, Products, OrdersPages, Processes, Administration, Home, NotFound) |
| `components/` | UI por módulo (`Orders/`, `Products/`, `Dashboard/`, `Sidebar/`, `NavBar/`, `ViewUsers/`, `WarehouseMoves/`, `ui/`) |
| `utils/` | `roleOptions.js` (guard por rol), `orderStatus.js` (colores/textos de estado), `rutUtils.js` (módulo 11), `safeHighlight.js` (resaltado anti-XSS) |
| `routes.jsx` | `ProtectedRoute` (guard) |

## Guard de rutas (`client/src/routes.jsx`)

1. Mientras `loading` → spinner.
2. Si no autenticado → `<Navigate to="/login">`.
3. Normaliza trailing slash y compara contra `ALL_ROUTES`.
4. Si la ruta es conocida pero el usuario no tiene el permiso requerido (`routePermissions`) → redirige a `/home` (distingue "prohibido" de 404).
5. Si no → `<Outlet />`. Las rutas desconocidas caen en `*` → `NotFound`.

Matriz de acceso por permisos en `client/src/utils/roleOptions.js` (`routePermissions`):
- `/home`, `/profile`: abiertos (solo autenticado).
- `/categories` → `category:view`; `/units` → `unit:view`; `/products` → `product:view`; `/departments` → `department:view`.
- `/orders` → `order:view` o `order:view_all` o `order:create` (según la acción).
- `/warehouse-movements` → `product:update`.
- `/auth-orders` → `order:approve`; `/confirm-orders` → `order:confirm`.
- `/users-tools` → `user:view`; `/service-schedule` → `schedule:manage`.
- `/roles-tools` → solo rol `1` (Administrador).
- `ALL_ROUTES` = claves de `routePermissions` + `/roles-tools`.

## Rutas públicas vs protegidas (`App.jsx`)

- Públicas: `/` (LandingPage), `/login`, `/forgot-password`, `/reset-password`, `/registro`.
- Protegidas: `/home`, `/users-tools`, `/roles-tools`, `/categories`, `/units`, `/products`, `/orders`, `/departments`, `/profile`, `/warehouse-movements`, `/auth-orders`, `/confirm-orders`, `/service-schedule`, `*` (404).
- La verificación de email (`/verify-email`) **no tiene ruta** en el frontend todavía (ver `deuda-tecnica.md`).

## Patrón de estado por módulo

Cada `*Context.jsx` expone: datos + `errors` + `success` + funciones CRUD (`getX`, `createX`, `updateX`, `deleteX`, `activateX`). Los errores/éxitos se auto-limpian con timers. El login restaura sesión vía `GET /api/verify` en `useEffect` al montar.

## Formularios

- `react-hook-form` + `zodResolver` en: registro de usuarios, productos, categorías, unidades, departamentos.
- **Schemas Zod compartidos**: los formularios importan desde `../../../../server/schemas/*` (misma fuente de verdad que el backend).
- El resto de formularios usa `useState` manual (p. ej. `FormOrder`, modales de aprobación/entrega).

## UI

- Tailwind CSS 3 (config en `client/tailwind.config.js`), responsive, toda la interfaz en español (fechas `es-ES`).
- Búsquedas con resaltado seguro: `utils/safeHighlight.js` escapa HTML antes de `dangerouslySetInnerHTML`.

Ver también: `funcionalidades/10-dashboards-y-navegacion.md`.

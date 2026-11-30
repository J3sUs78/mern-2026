# Arquitectura — Backend (Express)

## Punto de entrada: `server/index.js`

Orden de middlewares globales:

1. `app.listen(PORT)` (¡se escucha antes de montar middleware, pero funciona porque es asíncrono!).
2. `startReminderScheduler()` — scheduler de recordatorios de reservas.
3. `cors({ origin: 'http://localhost:5173', credentials: true })` — origen único, hardcodeado.
4. `morgan('dev')` — log de peticiones.
5. `express.json()` — body JSON.
6. `cookieParser()` — lee la cookie `token`.
7. Rutas montadas todas en `/api`: `auth`, `product`, `order`, `unit`, `category`, `department`, `roles`, `booking`.

No hay middleware global de errores ni manejador 404 de rutas desconocidas.

## Estructura de carpetas

| Carpeta | Rol |
|---|---|
| `server/routes/` | Definen endpoints y el orden de middlewares: `authRequired → hasPermission → validateSchema → controller` |
| `server/middlewares/` | `validateToken.js` (JWT), `roleMiddleware.js` (RBAC), `validator.middleware.js` (Zod) |
| `server/schemas/` | Schemas Zod por recurso (`auth`, `booking`, `category`, `dept`, `order`, `product`, `unit`) |
| `server/controllers/` | Lógica de negocio y SQL (archivos grandes: `order.controller.js` 2108 líneas, `auth.controller.js` 1354 líneas) |
| `server/libs/jwt.js` | `createAccesToken(payload)` — firma JWT con `expiresIn: '1h'` |
| `server/utils/` | `schedule.js` (reservas), `cloudinary.js`, `emailService.js`, `notifications.js`, `reminders.js`, `loginLimiter.js` |
| `server/db.js` | Pool `mysql2/promise` |
| `server/config.js` | Variables de entorno (dotenv) |

## Módulos de rutas (prefijo `/api`)

| Archivo | Alcance |
|---|---|
| `routes/auth.routes.js` | login, logout, verify, register (interno, con `user:create` + rate limit registro), register-client (público, rate limit registro, con verificación de email), verify-email/:token (público), usuarios (CRUD con `user:*` + `GET /user/permissions`), forgot/reset-password, departamentos del usuario |
| `routes/order.routes.js` | pedidos + transiciones (`/status`, `/confirm`, `/client-confirm`, `/hours`, `/cancel`, `/services/:productId/cancel`), disponibilidad aprobación (`/services/:productId/availability`), listados por rol, notificaciones (`/notification/*`), `/business-days` |
| `routes/product.routes.js` | productos (con `fileUpload` 2 MB), stock (`/warehouse/update-stock`), historial `/warehouse-moves` |
| `routes/booking.routes.js` | disponibilidad de horas, CRUD `/schedule`, `/bookings` |
| `routes/report.routes.js` | `/reports/summary` (permiso `report:view`): métricas agregadas del negocio |
| `routes/category.routes.js`, `unit.routes.js`, `department.routes.js` | mantenedores CRUD con baja/activación lógica |
| `routes/roles.routes.js` | roles y permisos (lectura con `authRequired`; altas, renombrado y baja lógica con `roles:manage` + Zod) |

## Acceso a datos

- `server/db.js:5` — `createPool({... process.env.DB_* , timezone: 'Z'})`. Con `Z`, los `NOW()` de MariaDB (UTC) se interpretan como UTC en Node y se muestran en hora local (America/Santiago).
- SQL siempre parametrizado (`pool.query('... ?', [params])`) → prevención de SQL Injection.
- Transacciones (`pool.getConnection()` + `beginTransaction`/`commit`/`rollback`) usadas en: `createOrder`, `updateOrderStatus`, `confirmClientResponses`, `reproposeHours`, `confirmOrder`. NO se usan en `updateOrder`, `deleteOrder`, `updateStock` (ver `deuda-tecnica.md`).

## Patrones de respuesta

- Éxito: 200/201 con objeto JSON.
- Errores de negocio: `BookingError` (con status HTTP) en `utils/schedule.js`; resto usa `res.status(...).json({ message })`.
- Convención problemática: muchos listados devuelven **404 cuando la tabla está vacía** (el frontend trata 404 como "lista vacía").
- Códigos usados: 400 validación, 401 sin token, 403 token inválido/sin permiso, 404 recurso, 409 conflicto/duplicado, 429 rate limit, 500 error.

## Documentación relacionada

- `funcionalidades/06-pedidos.md` describe el controlador más complejo.
- `deuda-tecnica.md` lista bugs conocidos del backend (p. ej. `getOrderById` con código Mongoose).

# Arquitectura — Vista general

## Stack

| Capa | Tecnología | Puerto |
|---|---|---|
| Frontend | React 18 + Vite + Tailwind CSS + react-router-dom v6 | 5173 |
| Backend | Node.js 20+ / Express 4 (API REST, ESM) | 3000 |
| Base de datos | MariaDB 10.4 (contenedor Docker `bodega-db`) | 3306 |
| Imágenes | Cloudinary | externo |
| Correo | Gmail vía Nodemailer | externo |
| Mensajería | WhatsApp Business Cloud API (Meta) | externo |

Dependencias clave del backend (`package.json`): `express`, `mysql2`, `jsonwebtoken`, `bcryptjs`, `zod`, `cookie-parser`, `cors`, `morgan`, `express-fileupload`, `nodemailer`, `cloudinary`.
Dependencias clave del frontend (`client/package.json`): `react`, `react-router-dom`, `axios`, `js-cookie`, `react-hook-form` + `@hookform/resolvers`, `react-icons`.

## Monorepo

- Raíz: workspace pnpm (`pnpm-workspace.yaml`), scripts con `concurrently` y `nodemon`.
- `server/` corre desde la raíz: `nodemon server/index.js`.
- `client/` es un workspace anidado con su propio `package.json` y lockfile.
- Script único de desarrollo: `pnpm dev` (levanta backend y frontend a la vez).

## Estructura de capas

```
Usuario (navegador)
  → SPA React (rutas protegidas por rol)
    → Context API (estado por dominio)
      → Capa Axios (client/src/api/*, withCredentials)
        → API REST Express (/api/*)
          → Middlewares en orden: authRequired → validateSchema (Zod) → hasPermission (RBAC)
            → Controladores (lógica de negocio)
              → Pool mysql2 (SQL parametrizado) → MariaDB
              → Utilidades: Cloudinary, Nodemailer, agenda
```

## Flujo de una petición autenticada

1. Frontend envía JSON con cookie `token` (httpOnly, no accesible desde JS; `axios` la adjunta por `withCredentials: true`).
2. `authRequired` (`server/middlewares/validateToken.js`) verifica el JWT → 401 sin cookie, 403 inválido.
3. `validateSchema` (`server/middlewares/validator.middleware.js`) parsea `req.body` con Zod → 400 en errores (solo en rutas que lo incluyen).
4. `hasPermission('recurso:accion')` (`server/middlewares/roleMiddleware.js`) consulta permisos activos del rol en BD → 403 si falta.
5. El controlador ejecuta SQL parametrizado sobre el pool y responde JSON.
6. Si aplica, dispara correo (Nodemailer) y notificaciones a personal (`notifyStaff`). Los fallos se registran y propagan hasta el manejo de notificaciones; no revierten la operación de negocio ya confirmada. La aceptación SMTP no garantiza llegada a Inbox (Gmail puede clasificar como Spam).

## Puntos de entrada

- Backend: `server/index.js` (monta CORS, morgan, json, cookie-parser y todas las rutas en `/api`; inicia el scheduler de recordatorios).
- Frontend: `client/src/main.jsx` → `client/src/App.jsx` (BrowserRouter + providers + `<Routes>`).
- Configuración: `server/config.js` (dotenv; `PORT = 3000` fijo).
- Conexión a BD: `server/db.js` (pool `mysql2/promise`, `timezone: 'Z'`).
- Landing page pública: `client/src/pages/LandingPage.jsx` (ruta `/` en `App.jsx`).

Ver también: `02-backend-express.md`, `03-frontend-react.md`, `04-base-de-datos.md`.

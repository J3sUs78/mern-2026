# EV-SIS-01 — Arquitectura y código fuente

**Fecha:** 2026-11-23 · **Estado:** Generada; capturas pendientes.

## 1. Qué demuestra

La existencia de una implementación real, organizada por capas y verificable en el repositorio
público. Cubre el objetivo 3 (“Desarrollar módulos de gestión”) y el criterio de mantenibilidad.

## 2. Fuente

`package.json`, `client/package.json`, estructura de `server/` y `client/src/`, y
`docs/anexo-b-arquitectura.md`.

## 3. Resultado observado

### Stack verificado

| Capa | Tecnología / versión declarada |
|---|---|
| Frontend | React 18.3.1, Vite 5.4.21, React Router 6.30.3, Tailwind 3.4.19, axios 1.13.6 |
| Backend | Node.js ESM, Express 4.22.1, Zod 3.25.76, mysql2 3.20.0, jsonwebtoken 9.0.3, bcryptjs 2.4.3 |
| Base de datos | MariaDB 10.4 en Docker (`bodega-db`), base `bodega_valenur`, puerto 3306 |
| Herramientas | pnpm (monorepo con workspace `client`), nodemon, Nodemailer, Cloudinary, WhatsApp Cloud API |
| Seguridad | JWT en cookie `httpOnly`, hash bcrypt, middleware RBAC, schemas Zod, consultas parametrizadas |

### Estructura real del código

| Ámbito | Conteo verificado | Directorio |
|---|---|---|
| Controladores | 13 | `server/controllers/` |
| Rutas | 11 | `server/routes/` |
| Schemas Zod | 9 | `server/schemas/` |
| Middlewares | 3 | `server/middlewares/` |
| Archivos JS del servidor | 51 | `server/` (incluye `config.js`, `db.js`, `utils/`, `libs/`) |
| Archivos `.jsx` del cliente | 78 | `client/src/` |
| Módulos de API | 13 | `client/src/api/` (puerta única hacia la API) |
| Contextos | 10 | `client/src/context/` |
| Componentes | 39 | `client/src/components/` |
| Páginas | 24 | `client/src/pages/` |
| Utilidades | 5 | `client/src/utils/` |

### Flujo de una petición (verificado en `server/index.js`)

```text
cliente (axios, withCredentials)
  → Express /api/<recurso>
  → authRequired (valida JWT y is_active en BD)
  → hasPermission / hasAnyPermission (consulta permisos por rol)
  → validateSchema (Zod; req.body se reemplaza con el resultado validado)
  → controlador → pool.query(sql, placeholders)
  → respuesta JSON / código HTTP semántico
```

Todas las rutas se montan con prefijo `/api` en `server/index.js`. El endpoint público de salud es
`GET /health` y responde `{"status":"ok"}` (EV-SIS-02).

### Módulos funcionales implementados

Autenticación y verificación de correo; usuarios y perfil propio; roles y 32 permisos; catálogos
(categorías, unidades, departamentos); productos y servicios; pedidos con reserva, contraoferta y
entrega parcial; agenda semanal; bodega y movimientos de stock; métricas; notificaciones web y
correos por buzón designado; modo claro/oscuro.

## 4. Cómo reproducirlo

```bash
find server/controllers server/routes server/schemas server/middlewares -maxdepth 1 -type f \
  | sed 's|/[^/]*$||' | sort | uniq -c
find client/src -name '*.jsx' | wc -l                              # 78
grep -n "app.use('/api" server/index.js
grep -n "app.get('/health'" server/index.js
```

## 5. Capturas asociadas

| Ranura | Contenido esperado | Pie de foto sugerido | Estado |
|---|---|---|---|
| `EV-SIS-01-CAP-01.png` | Árbol de `server/` y `client/src/` en GitHub | “Monorepo pnpm: API Express y SPA React” | **PENDIENTE** |
| `EV-SIS-01-CAP-02.png` | Fragmento de `server/index.js` con middlewares y montaje de rutas | “Flujo de petición y montaje de rutas /api” | **PENDIENTE** |
| `EV-SIS-01-CAP-03.png` | `client/src/api/` y un contexto (por ejemplo `OrdersContext`) | “Capa Axios y contextos de estado compartido” | **PENDIENTE** |
| `EV-SIS-01-CAP-04.png` | Diagrama de capas de `docs/anexo-b-arquitectura.md` | “Arquitectura general de la solución” | **PENDIENTE** |

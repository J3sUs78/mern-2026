# Arquitectura — Validación de datos (Zod)

## Backend

Middleware `validateSchema(schema)` (`server/middlewares/validator.middleware.js`):

```js
schema.parse(req.body);   // valida...
next();                   // ...pero descarta el resultado
```

- Devuelve 400 con `error.errors.map(e => e.message)` (array de strings) si falla.
- **Limitación importante:** como no se hace `req.body = schema.parse(...)`, los campos extra no eliminados por Zod permanecen en `req.body` (Zod por defecto solo valida, no transforma el objeto). Combinado con actualizaciones dinámicas (`for...in` sin whitelist en `updateUser`), puede llegar campos arbitrarios.

## Schemas (`server/schemas/`)

| Archivo | Schemas | Aplicados en |
|---|---|---|
| `auth.schema.js` | `registerSchema`, `loginSchema`, `registerClientSchema`, `updateUserSchema` | `/register`, `/login`, `/register-client`, `PUT /users/:id` |
| `product.schema.js` | `createProductSchema`, `updateProductSchema` | `POST/PUT /products` |
| `category.schema.js` | `categorySchema` (solo letras Unicode + espacios, 4-100) | `POST/PUT /categories` |
| `unit.schema.js` | `unitSchema` | `POST/PUT /units` |
| `dept.schema.js` | `departmentSchema` | `POST/PUT /departments` |
| `booking.schema.js` | `createScheduleSchema`, `updateScheduleSchema` (+ `availableHoursSchema` sin usar) | `POST/PUT /schedule` |
| `order.schema.js` | `createOrderSchema`, `updateOrderSchema`, `statusOrderSchema` | `POST /orders` (create), `PATCH /orders/:id/status` y `PATCH /orders/:id/confirm` (status); el resto (`PUT /orders/:id`, `client-confirm`, `hours`, `cancel`) se valida manualmente |

Reglas destacadas de `auth.schema.js`:
- `loginSchema.identifier` con `refine`: si contiene `@` valida email, si no valida RUT (`^\d{7,8}-[\dkK]$` aceptando puntos).
- `registerSchema.departments`: array numérico no vacío.
- `registerClientSchema.rut` opcional.

Los pedidos (`order.routes.js`) usan `validateSchema` en crear (`createOrderSchema`), aprobar (`statusOrderSchema`) y confirmar (`statusOrderSchema`). Los endpoints restantes (`PUT /orders/:id`, `PATCH /orders/:id/client-confirm`, `PATCH /orders/:id/hours`, `PATCH /orders/:id/cancel`) aplican reglas manuales en el controlador.

## Frontend — misma fuente de verdad

Los formularios React importan los schemas del backend directamente:

```
client/src/components/FormReg/RegisterForm.jsx  → ../../../../server/schemas/auth.schema
client/src/components/Products/FormProd.jsx     → server/schemas/product.schema
Categories/CategoryForm.jsx, Units/UnitForm.jsx, Departments/DeptsForm.jsx → igual
```

Se usan con `react-hook-form` + `zodResolver` (`@hookform/resolvers`), validando en el cliente exactamente las mismas reglas que el servidor.

## Utilidades de sanitización (frontend)

- `client/src/utils/rutUtils.js` — `calculateDV` (módulo 11), `formatRUT`, `validateRUT`, `normalizeRUT`.
- `client/src/utils/safeHighlight.js` — para búsquedas con resaltado: `escapeRegExp`, `escapeHtml`, `sanitizeInput`, lista blanca `\p{L}\p{N}\s.-` y `highlightMatch` que escapa tanto texto como término antes de generar `<mark>` (seguro para `dangerouslySetInnerHTML`).
- El backend también valida `reason` de movimientos de bodega con lista blanca Unicode (`server/controllers/product.controller.js:475`) y `description` de pedidos ≤ 255 caracteres.

## Defensa en profundidad relacionada

- SQL Injection: parametrizado en todo el backend (pool mysql2).
- XSS: escape en resaltados + React escapa por defecto; `description` con lista blanca.
- Cookies: `httpOnly` + `sameSite: strict`.
- Ver `deuda-tecnica.md` para huecos conocidos (updateUser sin whitelist, rutas de roles sin permiso, etc.).

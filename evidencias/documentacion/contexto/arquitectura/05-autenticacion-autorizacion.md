# Arquitectura — Autenticación y autorización

## Autenticación (JWT en cookie httpOnly)

- **Emisión:** `server/libs/jwt.js` → `createAccesToken({ id })` con `TOKEN_SECRET`, `expiresIn: '1h'`.
- **Cookie de sesión:** nombre `token`, `maxAge` 1 h, `httpOnly: true`, `secure` solo en producción, `sameSite: 'strict'` (se setea en `login` y se limpia en `logout`, `server/controllers/auth.controller.js:324`).
- **Verificación:** `authRequired` (`server/middlewares/validateToken.js`) lee `req.cookies.token`:
  - sin cookie → 401 `"No token, authorization denied"`;
  - inválido → 403 `"Invalid Token"`;
  - válido → consulta `tb_users` con `isUserActive()`; si el usuario no existe o está inactivo → 401 `"Unauthorized"`; en caso contrario asigna `req.user = payload` y sigue (2026-11-17).
- **Revalidación en frontend:** `GET /api/verify` (`verifyToken`) aplica la misma regla de sesión y devuelve el usuario + permisos + departamentos; `AuthContext` lo llama al montar para restaurar sesión.
- **Contraseñas:** `bcryptjs` con `hash(password, 10)`; nunca en texto plano. Login acepta email **o** RUT como `identifier`.
- **Cuentas no verificadas:** `POST /api/login` (`auth.controller.js:381`) responde **403** con `"Cuenta no activada. Revisa tu correo electrónico para verificar tu dirección antes de iniciar sesión."` si `tb_users.is_active = 0` (antes de comparar la contraseña).

## Rate limiting (login y registro)

- Login: `server/utils/loginLimiter.js` (en memoria, por proceso):
  - 5 intentos fallidos por `ip|identifier` en ventana de 15 min → bloqueo 15 min (429 con minutos restantes).
  - Éxito → limpia intentos. Solo cubre `POST /api/login` (no forgot/reset-password).
- Registro público de clientes: `server/utils/registerLimiter.js` (en memoria, por proceso):
  - 5 intentos fallidos por `ip|email` en ventana de 1 h → bloqueo de 1 h (429 con minutos restantes).
  - Cubre `POST /api/auth/register-client` vía `registerRateLimiter` montado en la ruta.

## Verificación de email (flujo nuevo)

- `POST /api/auth/register-client` crea la cuenta con `is_active = 0` (inactiva) e inserta `whatsapp_opt_in` desde el body validado por `registerClientSchema`.
- Genera JWT de verificación `{ id, email, type: 'email-verification' }` (expira 24 h), lo persiste en `tb_users.verification_token` / `verification_token_expiry` y envía el correo con enlace `${CLIENT_URL}/verify-email?token=...` (`sendVerificationEmail` en `server/utils/emailService.js`).
- `GET /api/auth/verify-email/:token` (público): valida el JWT de tipo `email-verification`, compara token y expiración, y hace `UPDATE tb_users SET is_active = 1, verification_token = NULL, verification_token_expiry = NULL ...` → 200.
- El frontend aún **no tiene ruta/página** `/verify-email` (ver `deuda-tecnica.md`).

## Autorización RBAC (backend)

Modelo: `tb_users.role_id → tb_roles → tb_role_permissions (is_active) → tb_permissions`.

- Middleware `hasPermission(perm)` (`server/middlewares/roleMiddleware.js`): por cada request consulta el rol del usuario y sus permisos activos, y compara con el requerido → 403 si falta.
- `hasAnyPermission([...])` existe pero no se usa en rutas.
- Orden canónico en rutas: `authRequired` → `validateSchema(schema)` → `hasPermission('x:y')` → controlador.
- Permisos en formato `recurso:accion`: `product:*`, `category:*`, `unit:*`, `department:*`, `user:*`, `order:*` (`create/view/update/delete/approve/confirm`), `schedule:manage`.
- Nota: `hasPermission` hace `console.log(permissions)` en cada request (`roleMiddleware.js:39`) y no cachea la consulta.

## Autorización en frontend

- `ProtectedRoute` (`client/src/routes.jsx`) solo controla **autenticación** + matriz de rutas por rol (`client/src/utils/roleOptions.js`).
- `AuthContext.hasPermission` permite ocultar botones/opciones según permisos.
- La autorización **real** es la del backend; el frontend solo evita mostrar lo que el rol no puede hacer.

## Rutas de usuarios (permisos aplicados)

- `POST /api/register` → `authRequired` + `validateSchema(registerSchema)` + `hasPermission('user:create')`.
- `GET /api/users`, `GET /api/users/:id` → `user:view`.
- `PUT /api/users/:id` → `user:update` (+ `validateSchema(updateUserSchema)`).
- `PATCH /api/users/deactivate/:id` → `user:delete`.
- `PATCH /api/users/activate/:id` → `user:update`.
- `GET /api/user/departments` → `authRequired` (departamentos del logueado).
- `GET /api/user/permissions` → `authRequired` + `getCurrentUserPermissions` (permisos del logueado).

## Recuperación de contraseña

1. `POST /api/forgot-password` → genera JWT de reset (1 h), guarda `reset_token`/`reset_token_expiry` en `tb_users`, envía correo con enlace `http://localhost:5173/reset-password?token=...` (URL hardcodeada). Responde **200 idéntico** haya o no cuenta con ese correo; si el SMTP falla, registra el error y mantiene la misma respuesta (sin enumeración, 2026-11-18).
2. `POST /api/reset-password` → verifica token + expiración, hashea la nueva contraseña y limpia los campos de reset. Sin logs de token, contraseña ni hash.
- Sin schema Zod ni límite de intentos en estos dos endpoints (deuda 18). Un JWT malformado responde 500 (rechazado, pero con código no ideal).

Ver detalle funcional en `funcionalidades/01-autenticacion-y-sesion.md` y `funcionalidades/03-roles-y-permisos.md`.

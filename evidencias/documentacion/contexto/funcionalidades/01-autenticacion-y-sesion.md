# Funcionalidad — Autenticación y sesión

**RF asociados:** RF-02 a RF-06 · **Código:** `server/controllers/auth.controller.js`, `server/routes/auth.routes.js`, `client/src/context/AuthContext.jsx`, `client/src/pages/AuthPages/`

## Flujos

### Login (`POST /api/login`)
- Público, validado con `loginSchema`. Body: `identifier` (email **o** RUT) + `password`.
- Rate limit: 5 fallos / 15 min por IP+identificador → 429 (`server/utils/loginLimiter.js`).
- Si ya existe cookie `token` → 400 ("sesión activa").
- Busca por email o RUT, `bcrypt.compare`; mensaje único "Credenciales incorrectas" (evita enumerar).
- **Bloqueo por cuenta no verificada:** si `tb_users.is_active = 0` → 403 `"Cuenta no activada. Revisa tu correo electrónico para verificar tu dirección antes de iniciar sesión."` (antes de comparar la contraseña).
- Éxito → cookie `token` (httpOnly, 1 h) y respuesta con: usuario, `role`, `role_id`, `permissions[]`, `departments[]`, `orders { total, requested, approved, rejected, delivered }` y fechas formateadas `es-ES`.
- Frontend: `AuthContext.signin` → `loginRequest` y setea cookie con `js-cookie`.

### Verificar email (`GET /api/verify-email/:token`) — público
- Token: JWT con `{ id, email, type: 'email-verification' }` (expira 24 h), guardado en `tb_users.verification_token` / `verification_token_expiry`.
- Valida tipo de token, coincidencia con `verification_token` y expiración → activa la cuenta (`is_active = 1`) y limpia token/expiración.
- Respuestas: 200 (activada / ya activa), 400 (token inválido/expirado/tipo), 404 (usuario no encontrado).

### Autorregistro de cliente (`POST /api/register-client`) — público
- `registerClientSchema`: nombre 3-80, email, password ≥ 8, **RUT y celular opcionales**, `whatsapp_opt_in` opcional. Si se entrega celular, debe ser chileno (`+569` + 8 dígitos).
- El celular se guarda normalizado (sin espacios) o `NULL` si se omite. Sin celular no se persiste consentimiento de WhatsApp; no aceptar no impide crear la cuenta. Teléfono también opcional en `POST /register` (D-034).
- **La cuenta se crea con `is_active = 0`** (inactiva) hasta verificar el correo; el login responde 403 mientras esté inactiva.
- Genera JWT de verificación (24 h), guarda `verification_token`/`verification_token_expiry` en `tb_users`.
- Unicidad de nombre y correo; si viene RUT, se normaliza y valida unicidad.
- Crea el rol `"Cliente"` si no existe (idempotente) y asigna automáticamente al departamento `"Clientes Externos"` (lo crea si falta) con `INSERT IGNORE` en `tb_user_departments`.
- Envía correo de verificación con enlace `${CLIENT_URL}/verify-email?token=...` (`sendVerificationEmail`).
- Rate limit: 5 intentos / 1 h por `ip|email` → bloqueo 1 h (429) (`registerLimiter`); éxito limpia intentos.
- **Consentimiento WhatsApp en UI:** `RegisterClientPage` muestra el checkbox, pero `whatsapp_opt_in` está comentado en el payload de `onSubmit` (`client/src/pages/AuthPages/RegisterClientPage.jsx`), por lo que el registro público no persiste ese consentimiento desde la UI hasta reactivar el envío del campo.
- Frontend: `RegisterClientPage` (`/registro`) con `AuthContext.signupClient`; tras el registro muestra "cuenta creada, verificar correo". La SPA incluye ruta/página `/verify-email` (`VerifyEmailPage`, `client/src/App.jsx`) y `verifyEmailRequest` en `client/src/api/auth.js`.

### Verificar sesión (`GET /api/verify`)
- Requiere cookie. Devuelve el mismo payload enriquecido que login (usuario, rol, permisos, departamentos, contadores).
- Sin cookie → 200 con `false`; JWT inválido, usuario inexistente o usuario inactivo → 401 (misma regla de sesión que `authRequired`, 2026-11-17).
- `AuthContext` lo llama en `useEffect` al montar para restaurar `user`/`isAuthenticated`.

### Logout (`POST /api/logout`)
- Limpia la cookie con `expires: new Date(0)` (mismas flags). 400 si no había cookie.

### Registro interno de usuarios (`POST /api/register`)
- Requiere sesión + `user:create` + `registerSchema` (ver `funcionalidades/02-usuarios-y-perfiles.md`). Celular opcional; si no se envía, se guarda `NULL` (D-034).

### Recuperación de contraseña
1. `POST /api/forgot-password`:
   - Si hay sesión, exige que el correo coincida con la cuenta logueada (403).
   - **Respuesta uniforme:** 200 con el mismo mensaje haya o no cuenta con ese correo; no se registra token, contraseña ni URL en logs (2026-11-18).
   - Genera JWT de reset (1 h), guarda `reset_token`/`reset_token_expiry` en `tb_users`.
   - Envía correo con enlace hardcodeado `http://localhost:5173/reset-password?token=...`. Si el proveedor SMTP falla, se registra el error y la respuesta sigue siendo 200, para no reintroducir enumeración en escenarios degradados.
   - ⚠ Sin límite de intentos (deuda 18).
2. `POST /reset-password` (`ResetPasswordPage`):
   - Body `{ token, newPassword }`: verifica JWT, compara `reset_token`, verifica expiración (400 "Token expirado"), hashea y limpia los campos de reset.
   - Sin logs de secretos. Un JWT malformado responde 500 (rechazado, pero el código no distingue entrada inválida).
   - Sin límite de intentos ni schema Zod (deuda 18).

### Perfil (`GET /api/profile`)
- Devuelve usuario + departamentos + nombre de rol (400 si no existe; debería ser 404).
- `ProfilePage` permite editar datos vía `PUT /api/users/:id`.

## Frontend

| Pieza | Rol |
|---|---|
| `pages/AuthPages/LoginPage.jsx` | Formulario de acceso |
| `pages/AuthPages/RegisterClientPage.jsx` | Autorregistro público |
| `pages/AuthPages/ForgotPassword.jsx` / `ResetPasswordPage.jsx` | Recuperación |
| `pages/AuthPages/ProfilePage.jsx` | Perfil/edición |
| `context/AuthContext.jsx` | Estado global: `signin`, `logout`, `signupClient`, `requestPasswordForgot`, `requestPasswordReset`, `verifyToken`, `hasPermission`, `refreshUser` |

## Detalles

- Contraseñas: `bcrypt.hash(password, 10)` en todos los flujos.
- Sesión = JWT de 1 h en cookie `httpOnly` + `sameSite: strict`; no hay refresh ni persistencia de sesión más allá de la cookie.
- Un usuario desactivado (`is_active = 0`) **es detectado** por `authRequired` y `/api/verify`: ambas rutas consultan `tb_users` en cada request y responden 401 aunque el JWT siga vigente (2026-11-17, CP-19). El token de verificación de correo es distinto y no pasa por esta regla.

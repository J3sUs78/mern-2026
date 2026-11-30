# Funcionalidad — Usuarios y perfiles

**RF asociados:** RF-01, RF-07 · **Código:** `server/controllers/auth.controller.js` (sección usuarios), `client/src/components/FormReg/`, `client/src/components/ViewUsers/`, `client/src/context/UsersContext.jsx`

## Roles del sistema (`tb_roles`, siembra)

`1` Administrador · `2` Bodeguero · `3` Funcionario · `4` Revisor · `5` Cliente.

## Endpoints

| Método + Ruta | Permiso | Función |
|---|---|---|
| `POST /api/register` | `user:create` | Alta de usuario interno (con `authRequired` + `validateSchema(registerSchema)`; solo roles 1-4) |
| `GET /api/users` | `user:view` | Listado con rol, departamentos y contadores de pedidos |
| `GET /api/users/:id` | `user:view` | Detalle |
| `PUT /api/users/:id` | `user:update` | Edición (nombre, RUT, email, rol, departamentos) con `validateSchema(updateUserSchema)` |
| `PATCH /api/users/deactivate/:id` | `user:delete` | Baja lógica (`is_active = FALSE`) |
| `PATCH /api/users/activate/:id` | `user:update` | Reactivación |
| `GET /api/user/departments` | auth | Departamentos del usuario logueado |
| `GET /api/user/permissions` | auth | Permisos activos del usuario logueado (`getCurrentUserPermissions`) |
| `GET /api/profile` | auth | Perfil del usuario logueado |

## Reglas de negocio

- **Alta interna (`register`)**: solo roles `1-4`; **RUT obligatorio** y único; username y email únicos; `bcrypt` + INSERT en `tb_users`; recibe `departments[]` y los inserta en `tb_user_departments` (si no llegan departamentos → 500).
- **Edición (`updateUser`)**: valida unicidad de nombre/RUT/email excluyendo el propio id; reemplaza los departamentos (DELETE + INSERT, **sin transacción**); el rol se valida contra `tb_roles`.
  - **Regla RUT:** si el rol final NO es "cliente", el RUT es obligatorio (400 si falta).
  - ⚠ El UPDATE se construye con `for...in` sobre todos los campos recibidos (sin whitelist) → posible actualización de columnas arbitrarias (ver `deuda-tecnica.md`).
- **Baja/activación:** siempre lógica (`is_active`); el listado distingue `isActive`.
- El login devuelve contadores de pedidos del usuario (`orders`) que alimentan el dashboard de miembros.

## Frontend

| Pieza | Rol |
|---|---|
| `pages/Administration/UserSystemPage.jsx` | Vista de administración de usuarios (ruta `/users-tools`) |
| `components/FormReg/RegisterForm.jsx` | Alta de funcionario: `react-hook-form` + `zodResolver(registerSchema)` **importado de `server/schemas/auth.schema`**, formateo/validación de RUT (`rutUtils`), selección múltiple de departamentos |
| `components/ViewUsers/UserList.jsx` | Tarjetas con búsqueda, badges de rol/departamento, resumen de pedidos, modal de edición, desactivar (doble confirmación)/activar |
| `components/ViewUsers/ActivateUser.jsx` | ⚠ Huérfano: llama `activateUserByRut` (no existe en `UsersContext`) y nadie lo importa |
| `context/UsersContext.jsx` | `signup`, `getUsers`, `updateUser`, `deleteUser`, `activateUserById`, `refreshUsersList` |
| `pages/AuthPages/ProfilePage.jsx` | Perfil propio |

## Visibilidad

- `GET /api/users` exige `user:view` (solo roles con ese permiso: en práctica Administrador).
- Los usuarios internos se crean desde `/users-tools`; los clientes se auto-registran (`/registro`). El teléfono es opcional en ambos registros: si se omite se guarda `NULL`, y si se entrega se valida formato chileno (D-034).

# Funcionalidad — Roles y permisos (RBAC)

**RF asociados:** RF-08 a RF-12 · **Código:** `server/controllers/roles.controller.js`, `server/routes/roles.routes.js`, `server/middlewares/roleMiddleware.js`, `client/src/pages/Administration/RolesSystemPage.jsx`

## Modelo

```
tb_users (role_id) → tb_roles → tb_role_permissions (is_active) → tb_permissions
```

- `tb_permissions`: **32 permisos** sembrados en `db_bodega.sql`: CRUD de producto, categoría, unidad, departamento, usuario y pedido (1–26), `schedule:manage` (27), `order:view_all` (28), `roles:manage` (29), `report:view` (30), `profile:update` (31) y `order:deliver` (32, migración 009).
- `tb_role_permissions` tiene flag `is_active`: se puede desactivar un permiso sin borrar la asignación. `user:update` está desactivado para los roles distintos de Administrador.
- Siembra de roles: Administrador, Bodeguero, Funcionario, Revisor, Cliente. Desde `/roles-tools` se pueden crear roles nuevos, renombrarlos y activarlos/desactivarlos (baja lógica; nunca borrado físico, porque `tb_users`, `tb_role_permissions` y `tb_order_email_recipients` referencian el rol).
- `tb_roles.is_active` se respeta de verdad: `authRequired`/`verifyToken` rechazan la sesión (401) y `login` devuelve 403 cuando el rol está desactivado; `hasPermission`, los permisos de la sesión y la resolución de permisos excluyen los roles inactivos. No se puede desactivar el rol 1 (Administrador) ni el rol propio de la sesión, para evitar bloqueos.
- `register` (interno, con `user:create`) ya no limita a los cinco nombres sembrados: acepta cualquier rol activo. El selector de `/users-tools` tampoco ofrece roles inactivos.
- `profile:update` está activo para los cinco roles y permite modificar solo el perfil propio. `user:update` queda activo solo para Administrador; los roles restantes conservan su asignación histórica desactivada. El cambio está en el dump y en `server/migrations/007_perfil_propio_seguro.sql`.
- `order:deliver` está activo para Administrador, Bodeguero y Funcionario (roles 1, 2 y 3); habilita marcar retiro y registrar entregas parciales (`server/routes/order.routes.js`). Revisor y Cliente no lo tienen.
- Conteo de permisos activos sembrados: Administrador 30, Bodeguero 20, Funcionario 11, Revisor 10 y Cliente 4. El rol Cliente incluye `product:view`, `order:view`, `order:create` y `profile:update`.

## Endpoints

| Método + Ruta | Auth / permiso | Función |
|---|---|---|
| `GET /api/roles` | `authRequired` | Roles con `user_count` (usuarios activos) y sus permisos activos |
| `GET /api/roles/permissions` | `authRequired` | Catálogo completo de permisos |
| `GET /api/roles/:roleId/permissions` | `authRequired` | Permisos de un rol |
| `POST /api/roles` | `authRequired` + `hasPermission('roles:manage')` | Crear rol con `role_name` y `permission_ids` opcionales (Zod, transacción, 409 si el nombre ya existe) |
| `PATCH /api/roles/:roleId` | `authRequired` + `hasPermission('roles:manage')` | Renombrar y/o cambiar `is_active` (Zod; 400 si se intenta desactivar el rol 1 o el propio) |
| `POST /api/roles/:roleId/permissions` | `authRequired` + `hasPermission('roles:manage')` | Asignar permiso: `INSERT ... ON DUPLICATE KEY UPDATE is_active = 1` (idempotente, reactiva; rechaza roles inactivos) |
| `PUT /api/roles/:roleId/permissions/:permissionId` | `authRequired` + `hasPermission('roles:manage')` | Desactivar permiso del rol (`is_active = FALSE`) |

Las mutaciones están protegidas por `roles:manage` (`server/routes/roles.routes.js`) y validadas con Zod (`server/schemas/role.schema.js`). El alta crea el rol y sus asignaciones en una sola transacción; `role_name` es único (collation `utf8mb4_spanish_ci`). La pantalla permite crear, renombrar, activar/desactivar y administrar asignaciones de permisos por rol; `user:update` es un permiso sensible y debe mantenerse exclusivo de Administrador.

## Uso del RBAC

- **Backend:** `hasPermission('order:approve')` etc. en casi todas las rutas; consulta permisos activos por request (`server/middlewares/roleMiddleware.js:34`).
- **Frontend:**
  - `AuthContext` expone `getRoles`, `getPermissionsByRole`, `assignPermissionToRole`, `deactivatePermissionFromRole` y `hasPermission(user)`.
  - `roleOptions` (`client/src/utils/roleOptions.js`) decide qué rutas ve cada rol en el Sidebar y en `ProtectedRoute`.
  - Botones/opciones se ocultan según permiso en listados (p. ej. `canUpdate`/`canDelete` en `ProductList`).
  - `AuthContext` importa `assignPermissionToRoleRequest` (bug corregido el 2026-11-25; antes lanzaba `ReferenceError` al asignar permisos desde la UI).

## Pantalla de administración

- Ruta `/roles-tools` → `pages/Administration/RolesSystemPage.jsx` (solo Administrador según `roleOptions`).
- Flujo: elegir rol → ver permisos activos → activar desde el catálogo / desactivar. El botón «Nuevo rol» abre un modal con nombre y permisos opcionales; cada rol tiene «Editar» y «Activar/Desactivar». Las filas muestran `user_count`; los cambios se reflejan en local sin recargar la página. Desactivar pide confirmación indicando los usuarios afectados y deshabilita el botón mientras se guarda. Con un rol inactivo los interruptores de permisos se deshabilitan y se muestra el aviso de acceso bloqueado. El catálogo y las asignaciones sólo incluyen permisos activos globalmente.

## Visibilidad por rol en pedidos (ejemplo de aplicación)

Definida en `getAllOrders` (`server/controllers/order.controller.js:484`):
- rol 1 (Admin): todos los pedidos;
- rol 4 (Revisor): `Solicitada` y `En confirmación`;
- rol 2 (Bodeguero): `Aprobada`;
- resto: 403.

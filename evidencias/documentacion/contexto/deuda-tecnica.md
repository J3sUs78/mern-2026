# Deuda técnica y riesgos detectados

Inventario de problemas identificados al analizar el código. Útil antes de tocar cualquier módulo. Referencias con `ruta:línea`.

## Gaps de decisiones ya cerrados

- **2026-11-23 — Sin aviso interno al cancelar una sola cita de servicio (último párrafo de D-018) — FIXED.** El hueco existía porque `cancelClientServiceBooking` no cambiaba el estado del pedido y, por eso, no disparaba ningún aviso. Ahora la cancelación escribe un mensaje en `tb_order_messages` dentro de la transacción (`server/controllers/order.controller.js:1729-1753`) y, después del commit, envía correo al buzón designado `order.booking_cancelled` (`:1755-1763`; catálogo en `server/utils/orderNotificationActions.js:14`, siembra en `db_bodega.sql:445` y migración idempotente `server/migrations/010_aviso_cita_cancelada.sql`) y crea la notificación web `booking_cancelled` con `link: /orders/:id/messages` (`:1765-1781`). Si cancela el personal se avisa además a la clienta dueña (`:1783-1803`). No se abre deuda nueva: no reagendar y mantener entregables los productos son decisiones de D-022.

## Bugs funcionales (verificados contra el esquema SQL)

1. **`GET /api/orders/:id` siempre falla** — ~~`server/controllers/order.controller.js:2024` usa `Order.findById(...).populate(...)` (resto de Mongoose, `Order` sin importar) → `ReferenceError` → 500.~~ **→ FIXED (2026-11-13):** reescrito con `pool.query` + JOINs a `tb_order_status`/`tb_users`/`tb_departments` y una segunda consulta para los productos con `p.image_url AS image` (`order.controller.js:2022-2108`). Valida `id` numérico (400), filtra `is_active = 1` (404) y aplica guarda *fail-closed*: si el usuario del token ya no existe → 403; el rol Cliente (5) solo ve sus propias órdenes.
2. **Columna inexistente `order_status`** — ~~`server/controllers/order.controller.js:1273` y `:1355` comparan `order.order_status !== 'Solicitada'`, pero `tb_orders` solo tiene `order_status_id` → `updateOrder` siempre responde 400 y `deleteOrder` de no-admin también.~~ **→ FIXED (2026-11-13):** ambos guards usan ahora `Number(order.order_status_id) !== 1` (`order.controller.js:1271` y `:1354`). Las tres consultas de retorno hacen `JOIN tb_order_status` con alias `os.status_name AS order_status`: `updateOrder` (`:1305`), `updateOrderStatus` (`:1740`, consumido en `:1824` como `updatedOrder.order_status`) y `getOrderById` (`:2027-2044`, expuesto como `status`).
3. **Columna inexistente `quantity`** — ~~`server/controllers/order.controller.js:1274/1280` escribían `tb_order_products.quantity` (las reales son `requested/approved/delivered_quantity`).~~ **→ FIXED (2026-11-13):** `createOrder` inserta las tres columnas (`order.controller.js:243`) y `updateOrder` ahora hace `UPDATE ... SET requested_quantity = ?` (`:1284`) e `INSERT ... (order_id, product_id, requested_quantity, approved_quantity, delivered_quantity) VALUES (?, ?, ?, 0, 0)` (`:1290-1291`).
4. **Cancelación mal codificada** — `order.controller.js:1605`: `confirmOrder('Cancelada')` guardaba `order_status_id = 3` (*Rechazada*) en vez de `5` (Cancelada), inconsistente con `confirmClientResponses`. Además "Cancelada" sin `description` no hacía nada y respondía 200. **→ FIXED:** `confirmOrder` ahora hace lookup del `id_status` por nombre `'Cancelada'` dentro de la transacción y exige `description` obligatorio. Cancelación de solicitudes (pre-review) y de servicio cubiertas por `cancelPendingOrder` (`PATCH /orders/:id/cancel`) y `cancelClientServiceBooking`.
5. **Columna inexistente `p.image`** — ~~`server/controllers/product.controller.js:291` (`getProduct`): la real es `image_url` → error SQL en ese endpoint.~~ **→ FIXED (2026-11-13):** `getProduct` consulta `p.image_url AS image` (`product.controller.js:326`) y responde la clave `image_url` (`:349`); los listados (`:10`, `:244`) devuelven `image`. El frontend no consume el detalle hoy (`ProductContext.getProduct` no se usa en páginas), por lo que la inconsistencia de nombre no rompe UI.
6. **Schemas de pedidos sin conectar** — `server/schemas/order.schema.js` existía pero las rutas no llamaban a `validateSchema`: crear/aprobar/entregar pedidos no pasaba por Zod. **→ PARCIALMENTE CORREGIDO:** `POST /orders` (createOrderSchema), `PATCH /orders/:id/status` y `PATCH /orders/:id/confirm` (statusOrderSchema) ya usan `validateSchema`. Quedan fuera: `PUT /orders/:id` (updateOrder), `PATCH /orders/:id/client-confirm`, `PATCH /orders/:id/hours` y los `/cancel`.
7. **Frontend: asignar permisos roto** — ~~`client/src/context/AuthContext.jsx:77` usa `assignPermissionToRoleRequest` sin importarlo → `ReferenceError`.~~ **→ FIXED (2026-11-25):** el import de `../api/roles` incluye `assignPermissionToRoleRequest`; verificado junto al alta/edición de roles (D-030).
8. **Componente huérfano** — `client/src/components/ViewUsers/ActivateUser.jsx` llama `activateUserByRut` (inexistente en `UsersContext`) y nadie lo importa.
9. **Ruta fantasma** — `/parameters-tools` ya no está en `client/src/utils/roleOptions.js`; solo queda referenciado en `client/src/components/Sidebar/SideBar.jsx:371,423-426` y `canAccessRoute()` devuelve false, así que el enlace nunca se muestra. Sigue sin `<Route>` en `App.jsx` y `pages/ToolsPage.jsx` es un placeholder no enrutado; no marcar FIXED hasta definir la ruta.
10. **Estados inconsistentes en UI** — `client/src/components/Orders/OrderListAll.jsx:12` usa "En Proceso" (inexistente); `DashboardUI.jsx` redefine `statusColors` distintos a `utils/orderStatus.js`.
11. **`checkWithinBusinessDaysTest`** importada en `order.routes.js:14` pero no montada; la lógica de `allowedDays` está comentada en `OrderSystemPage.jsx`.

## Seguridad

12. **`validateSchema` descarta el resultado** — ~~`server/middlewares/validator.middleware.js:6`: `req.body` no se reemplaza ni se eliminan campos extra.~~ **→ FIXED (verificado 2026-11-17, CP-15):** asigna el resultado de `schema.parse(req.body)` a `req.body`, por lo que Zod elimina las claves no declaradas; un campo extra enviado a `POST /api/products` no se persiste y un nombre inválido responde 400.
13. **Actualización de cuentas ajenas** — ~~`updateUser` podía recibir columnas arbitrarias y estaba habilitada por `user:update` para roles internos.~~ **→ FIXED (2026-11-17):** `PUT /users/:id` conserva `user:update` únicamente para Administrador (migración 007); clientes y personal modifican solo su perfil mediante `PATCH /users/me/profile`, que toma el ID de `req.user` y acepta únicamente nombre y RUT. El cambio de correo exige confirmación en la nueva dirección.
14. **Autorización parcial en rutas de roles** — `server/routes/roles.routes.js`: `POST`/`PUT` de asignación/desactivación de permisos ya exigen `roles:manage`; los `GET` (`/roles`, `/roles/permissions`, `/roles/:roleId/permissions`) siguen solo con `authRequired`, por lo que cualquier usuario autenticado puede consultar roles/permisos. Evaluar si esa visibilidad es intencional.
15. **Enumeración de usuarios** — ~~`POST /api/forgot-password` respondía 404 si el correo no existe y hacía `console.log` del **token de reset y la URL**.~~ **→ FIXED (2026-11-18, CP-04/CP-18):** respuesta uniforme 200 con el mismo mensaje para correo existente e inexistente, sin logs de token, contraseña ni URL. `passwordReset` tampoco registra secretos. El envío de correo se ejecuta en `try/catch`: si el SMTP falla se registra el error y la respuesta sigue siendo idéntica, de modo que un proveedor caído no reintroduzca enumeración.
16. **`user_id` del body en movimientos de bodega** — ~~`product.controller.js:463` permitía registrar movimientos a nombre de otro usuario.~~ **→ FIXED (2026-11-17):** `updateStock` toma la identidad de `req.user.id` y ya no exige `user_id` del body; el frontend sigue enviando ese campo de forma inofensiva (compatible).
17. **`is_active` no verificado** — ~~`authRequired` y `verifyToken` no comprobaban si el usuario fue desactivado.~~ **→ FIXED (2026-11-17, CP-19):** nuevo helper `isUserActive()` en `server/middlewares/validateToken.js`; `authRequired` y `/api/verify` revalidan existencia y `is_active` en cada request. Usuario inactivo o inexistente → 401 `{"message":"Unauthorized"}` (token malformado sigue siendo 403 "Invalid Token"). Coste: una consulta adicional por request protegida.
18. **Rate limiting limitado** — **ABIERTA.** `server/utils/loginLimiter.js` es en memoria (por proceso) y solo cubre `/api/login`; `forgot-password`/`reset-password` no tienen límite. CP-03 verificó el bloqueo de login (429 en el sexto intento); CP-04 confirmó la ausencia de límite en recuperación.
19. **URL de reset y CORS hardcodeados** — `server/index.js:29` y `auth.controller.js:1080` fijan `http://localhost:5173`; `client/src/api/axios.js` fija `localhost:3000`. Problema al desplegar.
20. **Sin `helmet`, sin rate-limit global, sin middleware de errores 404** en `server/index.js`.

## Robustez y concurrencia

21. **`confirmOrder` sin transacción** — descuento de stock + updates sueltos → carrera posible entre dos entregas simultáneas. **→ FIXED:** `confirmOrder` ahora usa `pool.getConnection()` + `beginTransaction`/`commit`/`rollback` (mismo patrón que `createOrder`). CP-14 confirmó el descuento transaccional (stock 1→0 con estado `Entregada`).
22. **`updateStock` sin transacción** — ~~UPDATE de stock + 2 INSERT separados.~~ **→ FIXED (2026-11-17):** `getConnection()` + `beginTransaction()` + `SELECT ... FOR UPDATE` + `commit()`/`rollback()` con `release()` en `finally`; la auditoría usa `req.user.id`.
23. **`updateOrder`/`deleteOrder` sin transacción** — **ABIERTA.** `releaseBookings` y UPDATE por separado.
24. **Entrega sin trazabilidad en bodega** — ~~`confirmOrder` descontaba stock sin escribir en `tb_warehouse_movements` (movimientos 0→0 tras entregar; CP-14, 2026-11-18).~~ **→ FIXED (2026-11-22 en `/delivery`, 2026-11-24 en `/confirm`; verificado en ambos):** `registerDelivery` (`server/controllers/orderDelivery.controller.js:163-369`, ruta `order.routes.js:87`) descuenta el stock por línea (`:261-267`) e inserta `tb_warehouse_movements` + `tb_warehouse_movement_products` (`:250-275`) **dentro de la misma transacción**, con `user_id = author.id_user` derivado de `req.user.id` (`:184`, nunca del body). `confirmOrder` (`server/controllers/order.controller.js:2279-2314`) aplica el mismo patrón: calcula el delta entre lo entregado y lo persistido, agrupa por sentido e inserta cabecera y detalle antes del `commit`, con `user_id = user.id_user` de la sesión; un delta negativo registra `Agregar Stock` con motivo «Ajuste de entrega en pedido …». Si falla algo, `rollback`. El responsable y la fecha real quedan en `tb_order_deliveries`/`tb_orders.delivered_at`. CP-14 repetido el 2026-11-24 sobre base scratch: `/delivery` 0→1 y `/confirm` 0→1 movimientos (**Aprobado** en ambas variantes). Ver `docs/casos-de-prueba.md` §7.5 y `aevidencias/sistema/comandos/qa-cp14-resultados.json` (RF-20/RF-45).
25. **Asignación de departamentos sin transacción** en `updateUser` (DELETE + INSERT).

## Rendimiento

26. **Consultas N+1** — `getAllOrders`, `getUserOrders`, `getApprovedOrders`, `getConfirmOrders`, `getAllUsers`, `getRoles`: 1 query de lista + 2-3 por item (productos, historial, departamentos, contadores).
27. **`hasPermission` consulta BD en cada request** sin caché (`roleMiddleware.js`) y hace `console.log(permissions)` en cada request (`roleMiddleware.js:39`).
28. **Logging excesivo** — **PARCIALMENTE CORREGIDO:** ya no se registran tokens de reset, contraseñas ni hashes en `auth.controller.js` (ver 15). Persisten cuerpos completos, queries y resultados (`createOrder` tiene ~15 `console.log`).

## UX / respuestas

29. **404 como "lista vacía"** — `getProducts`, `getBookings`, `getAllUsers`, `getUserOrders`, `getWarehouseMoves` devuelven 404 cuando no hay filas; el frontend debe tratarlo como lista vacía.
30. **Inconsistencia de códigos/mensajes** — `profile` devuelve 400 por recurso no encontrado; mezcla de `{message: string}` y `{message: string[]}`; typos `createAt/updateAt`, `createAccesToken`.
31. **Borrado de imagen en Cloudinary probablemente no funciona** — `product.controller.js:564` deriva el `public_id` del final del URL y omite la subcarpeta `replit/`.
32. **`alert()` y `console.log` residuales** en `FormOrder`, `ProductList`, `WarehouseProdForm`, etc.

## Código duplicado / mantenibilidad

33. `formatDate` (es-ES) duplicado ~10 veces; `CLIENT_DEPARTMENT` duplicado en `auth.controller.js:12` y `order.controller.js:7`.
34. Controladores muy grandes (`order.controller.js` 2108 líneas, `auth.controller.js` 1354 líneas) → candidatos a dividir.
35. Sin tests automatizados ni manejo global de errores.

## Flujo de verificación de email (estado actual)

- Backend: `POST /api/register-client` crea cuenta `is_active = 0` + JWT de verificación (24 h) → `GET /api/verify-email/:token` activa cuenta.
- Frontend: existe ruta `/verify-email` en `client/src/App.jsx` con `VerifyEmailPage`, y `verifyEmailRequest` en `client/src/api/auth.js`. Verificar periódicamente que el flujo end-to-end (enlace de correo → SPA → activación) y el manejo de estados/error/reenvío sigan completos.

## Priorización sugerida

1. **Alto (seguridad/rotura):** 18 y 20 (14 mitigado parcialmente: mutaciones de roles con `roles:manage`; revisar visibilidad de `GET`). Los ítems 7, 12, 13, 15, 16 y 17 están **FIXED** (7 el 2026-11-25; el resto al 2026-11-18) y fueron verificados en CP-04, CP-15 y CP-19.
2. **Medio (integridad):** 6 y 23. Los ítems 1, 2, 3, 5, 21 y 24 están FIXED (24 al 2026-11-22 en `/delivery` y al 2026-11-24 en `/confirm`, verificado en ambos; 22 ya está FIXED al 2026-11-17). CP-14 fue reejecutado el 2026-11-24 (casos de prueba §7.5) y quedó Aprobado en las dos variantes.
3. **Bajo (calidad):** el resto (logging parcial, N+1, duplicación, UX de códigos).

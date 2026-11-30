# Estado actual — Studio Valenur

> Actualizado: 2026-11-26. Mantener ≤ 60 líneas. Historial en `archive/2026.md`.

## Foco actual

- Auditoría de título documentada: 19/19 casos ejecutados sobre base scratch, anexo Git real y deuda conciliada (D-013).
- Contexto documental alineado con código y auditoría: backlog/tablero, índice `.context`, presentación y Anexo D (D-014).
- Dump `db_bodega.sql` importado en MariaDB 10.4 aislado; instalación limpia verificada.
- Perfil propio con `profile:update`; cambio de correo solo tras confirmar enlace; 31 permisos, `user:update` para Administrador.
- Panel `/reports`, abono manual de reservas e inventario visual con prioridad de stock bajo.
- Estilos de pedidos e inventario alineados con la paleta cálida; resumen de inicio derivado de pedidos actuales.
- Historias de usuario documentadas en `docs/historias-de-usuario.md`: 27 HU / 137 pts con trazabilidad RF, backlog y deuda.
- "Total estimado" en "Nuevo pedido" antes de enviar; "Total" en cada tarjeta de "Mis pedidos" (D-016/D-017/D-023).
- Correos internos de pedidos dirigidos a buzones designados por acción, no a todos los usuarios del rol (D-018/D-022).
- Entrega parcial por producto con fecha/hora y responsable; "Listo para retiro" derivado de `ready_at`, sin nuevo estado (D-020).
- Hilo de mensajes por pedido con campana persistente y correo a involucrados; precios congelados por línea (D-020).
- Esquema consolidado: 24 tablas, 36 FKs, 32 permisos; migraciones 009 y 010 aplicadas; 12 acciones de aviso.
- Modo claro/oscuro global con tokens semánticos; campana de notificaciones integrada a la paleta del tema (D-021).
- Cancelar una cita avisa al funcionario por campana/correo y deja traza en el hilo; los productos siguen entregables. Home del rol 3 con acciones pendientes y creación directa (D-022, RF-49/RF-50).
- Historial de `/confirm-orders` se precarga al entrar: badge y lista ya poblados sin visitar la pestaña; "Actualizar" refresca ambas listas.
- Correos de estado del pedido con precio unitario, subtotal y total por línea, calculados como en «Mis pedidos» (D-024).
- Panel `/notification-recipients`: alta/edición/cambio de estado sin recargar ni saltar arriba; la fila se actualiza en local (D-025).
- Acciones rápidas para agregar o quitar usuarios de las 12 acciones de pedido y selección múltiple de filas (D-026).
- Carpeta `aevidencias/` creada para la comisión: 11 fichas (documentación y sistema), ranuras de capturas y script de verificación reproducible.
- DT-24 FIXED en `/delivery` y `/confirm`: CP-14 Aprobado el 2026-11-24 en ambas variantes (0→1 movimientos), conservando el Fallido histórico (D-028/D-029).
- Roles del sistema con alta, edición de nombre y activación/desactivación desde `/roles-tools`; `is_active` bloquea sesión/login/permisos, con guardas para Administrador y el rol propio (D-030).
- La campana de aprobación usa `order:approve` (no sólo roles 1/4), alineada con el badge y las rutas (D-031).
- Numeración visible por clienta: `Pedido #N` correlativo por `created_by` y fecha de creación; vistas del equipo muestran `Pedido #N · Cliente`. El id BD sigue siendo la clave técnica (D-032).
- Las líneas descartadas se muestran con etiqueta propia en el detalle (clienta y equipo) y no suman al total ni a los correos (D-033).
- Teléfono opcional en ambos registros de usuarios; si se entrega se valida y normaliza, y sin él no se persiste consentimiento WhatsApp (D-034).
- Notificaciones sincronizadas globalmente cada 10 s y al enfocar la pestaña, sin depender de la ruta (D-035).

## Hecho recientemente

- 2026-11-26: Sincronización viva de notificaciones (D-035): nuevo `client/src/hooks/useLiveRefresh.js` con intervalo estable de 10 s, refresco al enfocar la pestaña y al abrir la campana, sin reinicio por navegación. `NotificationsContext` centraliza `/notifications`, `/notification/role-notifications` y `/notification/pending-counts`; la campana, el sidebar y el dashboard consumen ese estado y perdieron sus fetch/intervalos propios. Tras QA: generación por sesión para descartar respuestas en vuelo, `refreshAll` deduplicado y eventos de foco agrupados. Build OK (226 módulos); lint 69/28 sin cambios. Sin commit ni push.
- 2026-11-26: Teléfono opcional en registros (D-034): `registerClientSchema` y `registerSchema` normalizan vacío/`null` a `undefined` y validan `+569` + 8 dígitos sólo si hay valor; `RegisterClientPage` ya no lo marca obligatorio y valida formato sólo con contenido. Los controladores guardan `NULL` y no persisten `whatsapp_opt_in` sin celular. Verificado en scratch `bodega_valenur_phone_qa` con API en `:3002`: `/register-client` sin campo y con `""` → 201 con `phone_number = NULL`, inválido → 400, válido → `+56933487239`; `/register` interno sin teléfono → 200 con `NULL`. Build OK (225 módulos); lint 69/28 sin cambios. Sin commit ni push.
- 2026-11-26: Visibilidad de líneas descartadas (D-033): `getUserOrders` y `getConfirmOrders` ya devuelven `line_status`; los demás DTOs lo tenían. Nuevo helper `client/src/utils/lineStatus.js` y badge `DiscardedLineBadge` («Descartado por ti» / «Descartado por el cliente») en Mis pedidos, confirmación de la clienta, todas las órdenes, autorización y entrega. `formatPrice.js` y `sendOrderStatusEmail` dejan las líneas descartadas fuera de cantidad/subtotal/total y el correo las marca como referencia; los hints ya no tratan un servicio descartado como confirmado. Verificado en BD local sobre el pedido 8 (clienta 6): «Manitas» con `Descartado` en `/user/orders`, `/orders`, `/orders/confirm` y `/orders/:id` (200), y total del helper $43.000 → $8.000. Build OK (225 módulos); lint 69/28 sin cambios. Sin commit ni push.
- 2026-11-26: Numeración correlativa por clienta (D-032): el id global `tb_orders.id_order` dejó de mostrarse como «Pedido #N». Nuevo helper `server/utils/orderNumber.js` calcula el ordinal con `COUNT(*)+1` sobre `created_by`, `created_at` e `id_order` (estable: cancelar o desactivar no reenumera). Se expone `order_number` en todos los DTOs de pedidos (`user/orders`, `orders`, `approve`, `confirm`, detalle, creación), reservas y mensajes; se propagó a correos (estado, genérico, recordatorio), WhatsApp, campana y notificaciones web, que ahora traducen `#id` a `#N`. Frontend: helper `client/src/utils/orderNumber.js` y etiquetas `Pedido #N · Cliente` en dashboards y listados del equipo; búsquedas por número visible; `id` intacto en rutas, `key` y `orderId`. Verificado en BD local (usuario 4: ids 1–7 → #1–#7; usuario 6: id 8 → #1) y con API en `:3001` (200 en listas, detalle, mensajes, reservas y campana con «Pedido #1»). Build OK (223 módulos); lint 69/28 sin cambios. Sin commit ni push.
- 2026-11-25: Valeria Núñez (Funcionario con `order:approve`) recibía el correo de pedido por revisar pero no veía el aviso en la campana: `getRoleNotifications` restringía `canApprove` a los roles 1/4 (D-031). Ahora usa `[1, 4] || order:approve`, igual que los contadores y las rutas; cubre «Pedidos por autorizar» y «Pedidos en confirmación» con enlace `/auth-orders`. Verificado en scratch con usuario de rol 3 (avisos presentes, count 1) y cliente sin permiso (sin avisos), 401 sin sesión; sin cambio de esquema ni frontend. Sin commit ni push.
- 2026-11-25: CRUD de roles (D-030): `POST /api/roles` crea rol + permisos opcionales en transacción y `PATCH /api/roles/:roleId` renombra/activa/desactiva (Zod + `roles:manage`); sin cambios de esquema. `tb_roles.is_active` ahora es efectivo: `authRequired`/`verifyToken` 401, login 403 y `hasPermission` fail-closed; bloqueada la baja del rol 1 y del rol propio. `register` acepta cualquier rol activo y el selector de usuarios oculta los inactivos. Modal `RoleFormModal` con permisos iniciales (ahora los 32, se agregaron módulos roles/report/profile), edición rápida y toggle en la fila sin recargar; se corrigió el import faltante en `AuthContext` (deuda 7 FIXED). Verificado en scratch `bodega_valenur_roles_qa` con 24 comprobaciones HTTP (201/200/409/400, 401/403, baja 401/403 y reactivación 200, register 200). QA sin bloqueantes: se añadió confirmación al desactivar con conteo de usuarios, estado «Guardando…», filtro de roles inactivos en `UserList` y coherencia del filtro de permisos inactivos (4 comprobaciones extra OK). Build OK (222 módulos); lint 69/28 (bajó de 75/28). Sin commit ni push.
## Pendiente / próximos pasos sugeridos
1. Probar pedido mixto (productos + cita futura): entrega parcial no debe cerrar el pedido; el cierre lo hace `confirmOrder`.
2. Extender el rate limit a `forgot-password`/`reset-password` (DT-18) y devolver 400, no 500, ante token de reset malformado.
3. Completar las capturas pendientes de `aevidencias/` (incluye `EV-DOC-04-CAP-05` con el movimiento de bodega de CP-14).
Prioridad media: transacciones en `updateOrder`/`deleteOrder` (DT-23) y Zod en mutaciones de pedidos (DT-06).
Calidad: lint del cliente falla con 69 errores/28 warnings preexistentes; no hay tests automatizados.

## Bloqueos / riesgos

- Sin runner de tests: la verificación es manual + build + lint (comparar con línea base).
- El lint no es una puerta limpia; no arreglar todo el baseline sin pedido explícito.
- Las migraciones históricas no son idempotentes: nunca aplicarlas sobre una base creada con el dump.
- Los buzones `@example.com` del dump son placeholders; la migración 010 hereda el correo real solo si `order.cancelled` ya tiene uno activo.

## Últimas sesiones

- 2026-11-26 — Notificaciones sincronizadas en cualquier ruta cada 10 s y al enfocar; build OK y lint 69/28. Sin commit ni push.
- 2026-11-26 — Numeración por clienta en UI, correos, WhatsApp y campana; id BD intacto como clave técnica. Verificado en BD local y API `:3001`; build OK y lint 69/28. Sin commit ni push.
- 2026-11-26 — Teléfono opcional en ambos registros; verificado en scratch con 201/400 y `NULL` en BD. Build OK y lint 69/28. Sin commit ni push.

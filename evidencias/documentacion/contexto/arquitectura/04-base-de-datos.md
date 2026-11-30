# Arquitectura — Base de datos (MariaDB en Docker)

## Despliegue

- Contenedor `bodega-db` definido en `docker-compose.yml`: imagen `mariadb:10.4`, base `bodega_valenur`, puerto `3306`, volumen persistente `mariadb_data`, password root por defecto `root` (solo desarrollo).
- El backend es el **único** que toca la BD (vía pool `server/db.js`), siempre con SQL parametrizado.
- Charset: `utf8mb4_spanish_ci`, motor `InnoDB` (transacciones y FK).

## Archivos de esquema (raíz del repo)

`db_bodega.sql` es **autocontenido**: define las 24 tablas, los datos de siembra (roles, permisos, estados, categorías, unidades, departamentos, destinatarios de correo por acción de pedido), los índices y los triggers de reservas. Una instalación limpia importa **solo** ese archivo; el dump actual consolida 24 tablas y 36 claves foráneas (conteo verificado por inspección de `db_bodega.sql` el 2026-11-22).

> **Atención:** el dump ejecuta `DROP DATABASE IF EXISTS bodega_valenur` y recrea esa base. Importarlo destruye todos los datos existentes de `bodega_valenur`; úsalo solo en una instalación nueva o después de respaldar y confirmar el reinicio.

Migraciones versionadas que existen hoy (todas **ya consolidadas** en el dump; solo se aplican sobre bases creadas antes del cambio):

| Archivo | Cambio que introdujo | Estado |
|---|---|---|
| `db_migracion_order_view_all.sql` | Permiso `order:view_all` + asignación a Administrador/Funcionario | Consolidada |
| `db_migracion_precio_productos_clp.sql` | Columna `price_clp` en `tb_products` | Consolidada |
| `db_migracion_reservas_coherentes.sql` | `uk_booking_active_slot`, columnas `reserved_booking_date`/`reserved_slot_time` y triggers | Consolidada |
| `db_migracion_whatsapp_clientes.sql` | `phone_number` y `whatsapp_opt_in` en `tb_users` | Consolidada |
| `server/migrations/003_add_email_verification_columns.sql` | `verification_token`, `verification_token_expiry` + índice | Consolidada |
| `server/migrations/004_permisos_rol_cliente.sql` | 3 permisos del rol Cliente (`product:view`, `order:view`, `order:create`) | Idempotente |
| `server/migrations/005_permiso_reporte_metricas.sql` | Permiso `report:view` | Idempotente |
| `server/migrations/006_abono_reservas.sql` | Campos de abono y registro de usuario en `tb_service_bookings` | Idempotente |
| `server/migrations/007_perfil_propio_seguro.sql` | `pending_email`, `profile:update` en todos los roles y `user:update` solo para Administrador | Idempotente |
| `server/migrations/008_destinatarios_correo_pedidos.sql` | `tb_order_email_recipients` con 9 destinatarios por acción de pedido | Idempotente |
| `server/migrations/009_entrega_mensajeria_precios.sql` | `order:deliver`, `unit_price_clp`, `ready_at`/`ready_by`, entregas parciales, mensajería/notificaciones y 2 acciones de correo nuevas | Idempotente |
| `docs/bodega_backup_*.sql` | Backup puntual | — |

**Las migraciones históricas no son idempotentes:** usan `ALTER TABLE ... ADD COLUMN`, `DROP INDEX` y `CREATE INDEX` sin guardas, por lo que re-ejecutarlas sobre el dump consolidado falla con «duplicate column/key/trigger». No las apliques en una base nueva.

Notas de esquema que el dump ya incluye y conviene no volver a migrar:

- Índice `idx_tb_users_verification_token` sobre `tb_users.verification_token`.
- Permisos `schedule:manage` (27), `order:view_all` (28), `roles:manage` (29), `report:view` (30), `profile:update` (31) y `order:deliver` (32, migración 009).
- Siembra de `tb_role_permissions` para el rol `Cliente`: `product:view`, `order:view` y `order:create` (más `profile:update`). Antes del seed de 2026-11-13, un import limpio dejaba al Cliente sin permisos y sus rutas respondían 403.
- `profile:update` está asignado a los cinco roles; `user:update` solo está activo para Administrador. `order:deliver` (32, migración 009) está activo para Administrador, Bodeguero y Funcionario. El dump actual deja permisos activos por rol: Administrador 30, Bodeguero 20, Funcionario 11, Revisor 10 y Cliente 4 (conteo sobre `tb_role_permissions`).
- La migración 008 agrega `tb_order_email_recipients`: un buzón designado por `action_code`, con `role_id`/`permission_name` como referencia documental. Reemplaza el correo masivo por roles de `notifyStaff`; el backend resuelve el destinatario por acción y `is_active = 1`. La migración 009 amplía el catálogo a 11 acciones con `order.ready_for_pickup` y `order.message`.

## Grupos de tablas

**Seguridad/acceso:** `tb_users` (incluye `phone_number`, `whatsapp_opt_in`, `verification_token`, `verification_token_expiry`, `pending_email`), `tb_roles`, `tb_permissions`, `tb_role_permissions`.
**Organización:** `tb_departments`, `tb_user_departments`.
**Catálogo:** `tb_categories`, `tb_units`, `tb_products` (incluye `stock`, `image_url`, `allows_booking`, `price_clp`).
**Pedidos:** `tb_orders` (con `is_active` para borrado lógico y `delivered_at`), `tb_order_status` (6 estados), `tb_order_products` (cantidades, `unit_price_clp`, `ready_at`/`ready_by` y `line_status`), `tb_order_status_history` (auditoría; `status_id` es VARCHAR con el **nombre** del estado), `tb_order_deliveries`/`tb_order_delivery_items` (entregas parciales), `tb_order_email_recipients` (destinatario designado por acción; FK a `tb_roles` y referencia documental a permisos), `tb_order_messages` (hilos por pedido), `tb_notifications` (campana persistente).
**Agenda:** `tb_service_schedule`, `tb_service_bookings` (incluye monto, estado, vencimiento y auditoría del abono manual), `tb_booking_reminders`.
**Bodega:** `tb_warehouse_movements`, `tb_warehouse_movement_products`.
**Heredada sin uso:** `user_credentials`.

Diccionario completo: `docs/anexo-c-modelo-bd.md`.

## Estados

- Pedido (`tb_order_status`): `1 Solicitada`, `2 Aprobada`, `3 Rechazada`, `4 Entregada`, `5 Cancelada`, `6 En confirmación`.
- Línea (`tb_order_products.line_status`): `Pendiente` | `Confirmado` | `Descartado`.
- Reserva (`tb_service_bookings.status`): `Reservada` | `Sugerida` | `Propuesta` | `Rechazada` | `Cancelada`.

## Claves únicas (integridad/concurrencia)

- `tb_service_bookings`: `uk_booking_active_slot (reserved_booking_date, reserved_slot_time)` → una sola cita activa por fecha y hora en el estudio, sin importar el tratamiento. Triggers sincronizan estas columnas con los estados `Reservada` y `Propuesta`; sugerencias y horas rechazadas no bloquean horario.
- `tb_service_schedule`: `uk_schedule (product_id, day_of_week, slot_time)` → agenda sin duplicados.
- `tb_booking_reminders`: `(id_booking, reminder_offset_hours)` → recordatorios idempotentes.
- `tb_order_email_recipients`: `uk_action_email (action_code, email)` → un mismo buzón no se repite para una acción.
- `tb_order_delivery_items`: `uk_delivery_line (delivery_id, order_product_id)` → una línea no se repite dentro de la misma entrega.
- `tb_users.email`, `tb_users.rut_user`, `tb_roles.role_name`, `tb_permissions.permission_name` únicos.

## Zona horaria

El contenedor corre en UTC y guarda `NOW()` como UTC. El pool usa `timezone: 'Z'` (`server/db.js:15`) para que mysql2 trate esos valores como UTC y Node los muestre en America/Santiago. Las utilidades de agenda (`server/utils/schedule.js`) calculan fechas/horas en hora **local** para evitar desfases (`localDateStr`, `toMinutes`, `dayIndexFromDate`).

## Bajas lógicas

`is_active` en usuarios, productos, categorías, unidades, departamentos, roles y permisos: nunca se borran filas en uso; la "eliminación" es `is_active = 0` y la reactivación es PATCH.

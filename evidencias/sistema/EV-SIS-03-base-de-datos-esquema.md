# EV-SIS-03 — Base de datos: esquema e integridad

**Fecha de verificación:** 2026-11-23 · **Estado:** Generada con consultas reales; capturas pendientes.

## 1. Qué demuestra

La existencia de un modelo relacional implementado, con integridad referencial, índices de
unicidad, permisos, detonadores y configuración horaria coherente. Cubre el objetivo 2 y RF-08…RF-12.

## 2. Fuente

Consultas de solo lectura a la base local `bodega_valenur` a través del contenedor `bodega-db`,
además de `db_bodega.sql` y `docs/anexo-c-modelo-bd.md`. La credencial de desarrollo se referencia
como variable de entorno; no se incluye ningún secreto.

## 3. Resultado observado

```text
tablas            fks   idx_reserva   permisos_activos   triggers
24                36    2             32                 2

acciones_aviso    roles
12                5
```

### Tablas implementadas (24)

`tb_booking_reminders`, `tb_categories`, `tb_departments`, `tb_notifications`, `tb_orders`,
`tb_order_deliveries`, `tb_order_delivery_items`, `tb_order_email_recipients`,
`tb_order_messages`, `tb_order_products`, `tb_order_status`, `tb_order_status_history`,
`tb_permissions`, `tb_products`, `tb_roles`, `tb_role_permissions`, `tb_service_bookings`,
`tb_service_schedule`, `tb_units`, `tb_users`, `tb_user_departments`, `tb_warehouse_movements`,
`tb_warehouse_movement_products`, `user_credentials`.

### Propiedades verificadas

| Propiedad | Resultado | Por qué importa |
|---|---|---|
| Claves foráneas | 36 | Integridad referencial entre pedidos, líneas, entregas, mensajes, roles y permisos |
| Índice único `uk_booking_active_slot` | 2 entradas (una por columna) | Impide doble reserva activa del mismo servicio/fecha/hora |
| Permisos activos | 32 | RBAC granular por rol |
| Triggers | 2 | Sincronizan el índice de reserva al insertar/actualizar (`trg_service_booking_slot_insert`, `trg_service_booking_slot_update`) |
| Acciones de aviso | 12 códigos distintos en `tb_order_email_recipients` | Buzones designados por acción, sin correo masivo por rol |
| Roles | 5 | Administrador, Bodeguero, Funcionario, Revisor, Cliente |
| Zona horaria | MariaDB guarda UTC; pool con `timezone: 'Z'` | Evita desfase en reservas y recordatorios (RN-03) |
| Borrado lógico | `is_active` en productos, usuarios, órdenes y permisos | Conserva historial sin exponer registros dados de baja |

### Convenciones que conviene recordar

- No existe `orders.order_status`: el campo es `order_status_id`.
- No existe `order_products.quantity`: son `requested_quantity`, `approved_quantity` y
  `delivered_quantity`.
- En los DTOs, `id` es el id del catálogo y `orderProductId` es la PK de `tb_order_products`; para
  entregas y mensajería se usa `orderProductId`.

## 4. Cómo reproducirlo

```bash
export DB_ROOT_PASSWORD='<credencial de desarrollo>'

docker exec -i bodega-db mariadb -uroot -p"$DB_ROOT_PASSWORD" bodega_valenur -e "
SELECT
  (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='bodega_valenur') AS tablas,
  (SELECT COUNT(*) FROM information_schema.table_constraints
    WHERE constraint_schema='bodega_valenur' AND constraint_type='FOREIGN KEY') AS fks,
  (SELECT COUNT(*) FROM information_schema.statistics
    WHERE table_schema='bodega_valenur' AND index_name='uk_booking_active_slot') AS idx_reserva,
  (SELECT COUNT(*) FROM tb_permissions WHERE is_active=1) AS permisos_activos,
  (SELECT COUNT(*) FROM information_schema.triggers WHERE trigger_schema='bodega_valenur') AS triggers;
SELECT COUNT(DISTINCT action_code) AS acciones_aviso FROM tb_order_email_recipients;
SELECT COUNT(*) AS roles FROM tb_roles;
SELECT TABLE_NAME FROM information_schema.tables
 WHERE table_schema='bodega_valenur' ORDER BY TABLE_NAME;"
```

En este entorno usar `docker exec -i bodega-db …`; `docker compose exec -T` falla aunque el
contenedor esté activo. `db_bodega.sql` es el dump autocontenido y es la fuente de una instalación
limpia; **`DROP DATABASE IF EXISTS bodega_valenur`**, por lo que sólo debe importarse en una base
scratch si se quiere conservar la base de desarrollo.

## 5. Capturas asociadas

| Ranura | Contenido esperado | Pie de foto sugerido | Estado |
|---|---|---|---|
| `EV-SIS-03-CAP-01.png` | Salida de `SHOW TABLES;` (24 tablas) | “Esquema implementado en MariaDB 10.4” | **PENDIENTE** |
| `EV-SIS-03-CAP-02.png` | Consulta `information_schema` con conteos | “24 tablas, 36 FKs, 32 permisos y 2 triggers” | **PENDIENTE** |
| `EV-SIS-03-CAP-03.png` | `SHOW INDEX FROM tb_service_bookings` | “Índice único que evita doble reserva de hora” | **PENDIENTE** |
| `EV-SIS-03-CAP-04.png` | `SHOW TRIGGERS` | “Disparadores de sincronización de reservas” | **PENDIENTE** |
| `EV-SIS-03-CAP-05.png` | `docs/img/diagrama-er.png` | “Modelo entidad-relación documentado” | **PENDIENTE** |

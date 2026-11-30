# ANEXO C — MODELO ENTIDAD-RELACIÓN DE LA BASE DE DATOS

**Proyecto:** Studio Valenur — Plataforma Web de Gestión para PYME de Cuidado Personal, Manicura y Repostería

**SGBD:** MySQL/MariaDB 10.4 (contenedor Docker) — Base de datos: `bodega_valenur`

Este anexo documenta el modelo entidad-relación de la base de datos implementada (24 tablas), derivado directamente de `db_bodega.sql`, que es **autocontenido**: incluye las columnas, índices y triggers que alguna vez se agregaron mediante `db_migracion_*.sql` y `server/migrations/003_*`. Esas migraciones se conservan solo para bases creadas antes de cada cambio y no son idempotentes. Las tablas de entrega, mensajería y notificaciones web (migración idempotente 009) también están consolidadas en el dump.

---

## C.1 Diagrama entidad-relación

**Leyenda:** campos en rojo `*` = clave primaria (PK) · azul `~` = clave foránea (FK) · verde `=` = único (UQ).

<p align="center">
  <img src="img/diagrama-er.png" alt="Diagrama entidad-relación de la base de datos bodega_valenur" width="100%" />
</p>

---

## C.2 Diagrama de relaciones (Resumen)

<p align="center">
  <img src="img/diagrama-resumen.png" alt="Diagrama resumen de relaciones de la base de datos" width="80%" />
</p>

---

## C.3 Diccionario de datos

Convenciones: **FK** = clave foránea; **UQ** = único; **N** = columna NOT NULL.

### C.3.1 Tablas de seguridad y acceso

**`tb_users`** — Usuarios del sistema (administradores, bodegueros, funcionarios, revisores y clientes).

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_user` | INT | PK, AUTO_INCREMENT,N | Identificador del usuario |
| `user_name` | VARCHAR(100) | N | Nombre del usuario |
| `rut_user` | VARCHAR(10) | UQ, NULL, CHECK RUT | RUT chileno (opcional, formato `^[0-9]{7,8}-[0-9kK]$`) |
| `role_id` | INT | FK→`tb_roles`, N | Rol asignado |
| `email` | VARCHAR(150) | UQ, N | Correo (usado para login y notificaciones) |
| `pending_email` | VARCHAR(150) | NULL | Nuevo correo pendiente de confirmación; no reemplaza `email` hasta verificar |
| `phone_number` | VARCHAR(16) | NULL | Celular chileno para notificaciones WhatsApp |
| `whatsapp_opt_in` | TINYINT(1) | N, DEFAULT 0 | Consentimiento para mensajes por WhatsApp |
| `hashed_password` | VARCHAR(255) | N | Contraseña con hash bcrypt |
| `reset_token` | VARCHAR(255) | NULL | Token de restablecimiento de contraseña |
| `reset_token_expiry` | DATETIME | NULL | Expiración del token |
| `verification_token` | VARCHAR(512) | NULL, IDX | JWT de verificación de correo |
| `verification_token_expiry` | DATETIME | NULL | Expiración del token de verificación |
| `is_active` | TINYINT(1) | DEFAULT 1 | Estado activo/inactivo |
| `created_at` / `updated_at` | TIMESTAMP | — | Sellos de tiempo |

Índice: `idx_tb_users_verification_token (verification_token)` acelera la verificación de correo.

**`tb_roles`** — Roles del sistema (siembra: Administrador, Bodeguero, Funcionario, Revisor, Cliente).

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_role` | INT | PK, N | Identificador del rol |
| `role_name` | VARCHAR(50) | UQ, N | Nombre del rol |
| `is_active` | TINYINT(1) | DEFAULT 1 | Estado activo; en falso bloquea login, sesión y permisos de sus usuarios (no se puede desactivar el rol 1 ni el propio) |
| `created_at` / `updated_at` | TIMESTAMP | — | Sellos de tiempo |

**`tb_permissions`** — Permisos granulares (siembra: **32 permisos**). Del 1 al 26 cubren `*:view/create/update/delete` de producto, categoría, unidad, pedido, departamento y usuario; además `schedule:manage` (27), `order:view_all` (28), `roles:manage` (29), `report:view` (30), `profile:update` (31), que solo autoriza cambios al perfil propio, y `order:deliver` (32), «Registrar entrega y retiro de productos de una orden».

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_permission` | INT | PK, N | Identificador del permiso |
| `permission_name` | VARCHAR(100) | UQ, N | Nombre del permiso (ej. `order:approve`) |
| `description` | VARCHAR(255) | NULL | Descripción |
| `is_active` | TINYINT(1) | DEFAULT 1 | Estado activo |
| `created_at` / `updated_at` | TIMESTAMP | — | Sellos de tiempo |

**`tb_role_permissions`** — Asignación de permisos a roles (tabla puente N:M con flag `is_active`). La siembra incluye `profile:update` para todos los roles. `user:update` queda activo solo para Administrador; las asignaciones históricas de otros roles se conservan desactivadas. `order:deliver` (32) queda activo para Administrador (1), Bodeguero (2) y Funcionario (3), y no se asigna a Revisor (4) ni Cliente (5).

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_role_permission` | INT | PK, N | Identificador |
| `role_id` | INT | FK→`tb_roles`, UQ(role,permission), N | Rol |
| `permission_id` | INT | FK→`tb_permissions`, N | Permiso |
| `is_active` | TINYINT(1) | DEFAULT 1 | Permiso activo para el rol |
| `created_at` / `updated_at` | TIMESTAMP | — | Sellos de tiempo |

### C.3.2 Organización

**`tb_departments`** — Departamentos de la organización (incluye "Clientes Externos", creado automáticamente para clientes). Siembra: Administración, Recepción, Spa y Terapias, Clientes Externos.

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_dept` | INT | PK, N | Identificador |
| `department_name` | VARCHAR(100) | UQ, N | Nombre del departamento |
| `is_active` | TINYINT(1) | N, DEFAULT 1 | Estado activo |

**`tb_user_departments`** — Relación usuarios ↔ departamentos (N:M).

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_user_dept` | INT | PK, N | Identificador |
| `user_id` | INT | FK→`tb_users`, N | Usuario |
| `department_id` | INT | FK→`tb_departments`, N | Departamento |

### C.3.3 Catálogo de productos y servicios

**`tb_categories`** — Categorías de servicios/productos (siembra: Depilación Estética, Cuidado de Manos, Cuidado Facial, Terapias de Relajación).

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_category` | INT | PK, N | Identificador |
| `category_name` | VARCHAR(100) | UQ, N | Nombre de la categoría |
| `is_active` | TINYINT(1) | N, DEFAULT 1 | Estado activo |

**`tb_units`** — Unidades de medida (siembra: Paquete, Sesión, Kit, Botella, Caja, Bolsa, Unidad).

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_unit` | INT | PK, N | Identificador |
| `unit_name` | VARCHAR(50) | UQ, N | Nombre de la unidad |

**`tb_products`** — Productos y servicios ofrecidos (un producto puede admitir reserva de hora si `allows_booking = 1`).

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_prod` | INT | PK, N | Identificador |
| `prod_name` | VARCHAR(150) | N | Nombre del producto/servicio |
| `category_id` | INT | FK→`tb_categories`, N | Categoría |
| `unit_id` | INT | FK→`tb_units`, N | Unidad de medida |
| `stock` | INT | N, DEFAULT 0 | Stock disponible |
| `price_clp` | INT UNSIGNED | NULL | Precio en pesos chilenos (opcional) |
| `description` | VARCHAR(255) | NULL | Descripción |
| `image_url` | VARCHAR(255) | NULL | URL de imagen (Cloudinary) |
| `is_active` | TINYINT(1) | N, DEFAULT 1 | Estado activo |
| `allows_booking` | TINYINT(1) | N, DEFAULT 0 | Indica si admite reserva de hora |

### C.3.4 Pedidos

**`tb_orders`** — Pedidos realizados, con flujo de estados gestionado por roles.

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_order` | INT | PK, N | Identificador |
| `created_by` | INT | FK→`tb_users`, N | Usuario que crea el pedido |
| `department_id` | INT | FK→`tb_departments`, N | Departamento solicitante |
| `order_status_id` | INT | FK→`tb_order_status`, N | Estado actual |
| `approved_by` | INT | FK→`tb_users`, NULL | Revisor que aprobó |
| `delivered_by` | INT | FK→`tb_users`, NULL | Usuario que entregó (última entrega registrada) |
| `delivered_at` | DATETIME | NULL | Fecha/hora UTC de la última entrega registrada |
| `cancelled_by` | INT | FK→`tb_users`, NULL | Usuario que canceló |
| `description` | VARCHAR(255) | NULL | Motivo o comentario |
| `is_active` | TINYINT(1) | DEFAULT 1 | Estado activo |

**`tb_order_status`** — Estados posibles (siembra: Solicitada, Aprobada, Rechazada, Entregada, Cancelada; migración agrega **En confirmación**).

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_status` | INT | PK, N | Identificador |
| `status_name` | VARCHAR(50) | UQ, N | Nombre del estado |

**`tb_order_products`** — Líneas de productos de cada pedido (tabla puente N:M con cantidades y estado por línea).

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_order_products` | INT | PK, N | Identificador |
| `order_id` | INT | FK→`tb_orders`, N | Pedido |
| `product_id` | INT | FK→`tb_products`, N | Producto/servicio |
| `requested_quantity` | INT | N | Cantidad solicitada |
| `approved_quantity` | INT | N | Cantidad aprobada |
| `delivered_quantity` | INT | N, DEFAULT 0 | Cantidad entregada acumulada |
| `unit_price_clp` | INT UNSIGNED | NULL | Precio unitario congelado al crear/editar el pedido (snapshot); la API expone `price_clp = COALESCE(unit_price_clp, p.price_clp)` |
| `line_status` | VARCHAR(30) | N, DEFAULT 'Confirmado' | `Pendiente` / `Confirmado` / `Descartado` (flujo de contra-oferta) |
| `ready_at` | DATETIME | NULL | Marca de «Listo para retiro» de la línea física (UTC); estado derivado, no cambia `order_status_id` |
| `ready_by` | INT | FK→`tb_users`, NULL, ON DELETE SET NULL | Usuario que marcó la línea como lista para retiro |

La migración 009 inicializa `unit_price_clp` con `tb_products.price_clp` en las líneas existentes; a partir de entonces el precio histórico no cambia aunque cambie el catálogo. Las respuestas de API incluyen `unitPriceClp`, `price_clp`, `readyAt`, `readyBy` y el nombre de quien marcó la línea como lista. La FK de `ready_by` se llama `fk_order_products_ready_by` (`ON DELETE SET NULL`) y el índice asociado `ready_by`.

**`tb_order_deliveries`** — Entrega parcial registrada de un pedido (puede haber varias por pedido).

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_delivery` | INT | PK, AUTO_INCREMENT, N | Identificador de la entrega |
| `order_id` | INT | FK→`tb_orders`, IDX, N | Pedido entregado; `ON DELETE CASCADE` |
| `delivered_by` | INT | FK→`tb_users`, IDX, N | Responsable de la entrega (`req.user.id`); `ON DELETE RESTRICT` |
| `delivered_at` | DATETIME | N, DEFAULT now | Fecha/hora real de la entrega (UTC) |
| `notes` | VARCHAR(255) | NULL | Notas opcionales de la entrega |
| `created_at` | TIMESTAMP | N, DEFAULT now | Sello de creación |

**`tb_order_delivery_items`** — Detalle por línea del pedido de cada entrega parcial.

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_delivery_item` | INT | PK, AUTO_INCREMENT, N | Identificador |
| `delivery_id` | INT | FK→`tb_order_deliveries`, N, UQ(delivery,line) | Entrega; `ON DELETE CASCADE` |
| `order_product_id` | INT | FK→`tb_order_products`, IDX, N, UQ(delivery,line) | Línea del pedido; `ON DELETE CASCADE` |
| `quantity` | INT | N | Unidades entregadas en esta entrega (acumulado ≤ `approved_quantity`) |

Clave única `uk_delivery_line (delivery_id, order_product_id)`: una línea no se repite dentro de la misma entrega.

**`tb_order_messages`** — Hilo de mensajería interna por pedido (cliente, encargado y Administración).

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_message` | INT | PK, AUTO_INCREMENT, N | Identificador |
| `order_id` | INT | FK→`tb_orders`, IDX, N | Pedido del hilo; `ON DELETE CASCADE` |
| `sender_id` | INT | FK→`tb_users`, IDX, N | Autor del mensaje (siempre `req.user.id`); `ON DELETE CASCADE` |
| `body` | TEXT | N | Texto del mensaje (1–1000 caracteres en la API) |
| `created_at` | DATETIME | N, DEFAULT now | Sello de creación (UTC) |

Índice `idx_order_created (order_id, created_at)` para listar el hilo en orden cronológico. No hay tabla de lecturas: al abrir el hilo se marcan leídas las notificaciones `message` de ese pedido.

**`tb_notifications`** — Notificaciones web persistentes (fuente de verdad del contador de no leídos).

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_notification` | INT | PK, AUTO_INCREMENT, N | Identificador |
| `user_id` | INT | FK→`tb_users`, N | Destinatario; `ON DELETE CASCADE` |
| `order_id` | INT | FK→`tb_orders`, IDX, NULL | Pedido relacionado; `ON DELETE CASCADE` |
| `type` | VARCHAR(40) | N | Tipo: `message`, entrega, listo para retiro, etc. |
| `title` | VARCHAR(150) | N | Título corto |
| `message` | VARCHAR(255) | N | Texto de la notificación |
| `link` | VARCHAR(255) | NULL | Ruta de destino en la SPA |
| `is_read` | TINYINT(1) | N, DEFAULT 0 | Estado de lectura |
| `created_at` | DATETIME | N, DEFAULT now | Sello de creación (UTC) |

Índice `idx_user_unread (user_id, is_read, created_at)` para el contador y el listado de las últimas 50 notificaciones propias.

**`tb_order_status_history`** — Auditoría del historial de cambios de estado de cada pedido.

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_status_history` | INT | PK, N | Identificador |
| `order_id` | INT | FK→`tb_orders`, N | Pedido |
| `status_id` | VARCHAR(50) | N | Estado registrado |
| `changed_by` | INT | FK→`tb_users`, N | Usuario que cambió el estado |
| `description` | TEXT | NULL | Detalle del cambio |
| `changed_at` | TIMESTAMP | DEFAULT now | Fecha del cambio |

**`tb_order_email_recipients`** — Destinatario designado para cada acción de pedido. **Reemplaza al correo masivo por roles** (`notifyStaff` consultaba todos los usuarios activos de ciertos roles): `role_id` y `permission_name` son solo referencia documental del área/permiso responsable; el envío se resuelve por `action_code` y `is_active`, no por pertenencia a un rol.

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_recipient` | INT | PK, AUTO_INCREMENT, N | Identificador del destinatario configurado |
| `action_code` | VARCHAR(50) | N, UQ(action,email) | Acción de pedido (11): `order.created`, `order.approved`, `order.rejected`, `order.counter_proposed`, `order.client_confirmed`, `order.client_rejected_hour`, `order.hours_reproposed`, `order.delivered`, `order.cancelled`, `order.ready_for_pickup`, `order.message` |
| `action_label` | VARCHAR(100) | N | Etiqueta legible de la acción |
| `role_id` | INT | FK→`tb_roles`, IDX, N | Referencia documental del rol responsable; **no** implica envío a todos sus usuarios |
| `permission_name` | VARCHAR(100) | NULL | Permiso que habilita la acción; referencia documental, sin FK |
| `recipient_name` | VARCHAR(100) | N | Nombre de la persona o buzón designado |
| `email` | VARCHAR(150) | N, UQ(action,email) | Correo del destinatario designado |
| `is_active` | TINYINT(1) | N, DEFAULT 1 | Borrado lógico de la configuración |
| `created_at` / `updated_at` | TIMESTAMP | N, DEFAULT now / ON UPDATE now | Sellos de tiempo (UTC) |

Índices: `PRIMARY KEY (id_recipient)`, `UNIQUE KEY uk_action_email (action_code, email)` y `KEY role_id (role_id)`. FK: `tb_order_email_recipients_ibfk_1 (role_id) → tb_roles(id_role) ON DELETE CASCADE`.

Siembra inicial (9 filas; `created_at`/`updated_at` = `2026-11-22 00:00:00`, `is_active = 1`) más dos acciones nuevas de la migración 009 (11 en total):

| id | action_code | action_label | role_id | permission_name | recipient_name | email |
|---|---|---|---|---|---|---|
| 1 | `order.created` | Nuevo pedido por revisar | 4 (Revisor) | `order:approve` | Revisor de turno | `revisor@example.com` |
| 2 | `order.approved` | Pedido aprobado pendiente de entrega | 2 (Bodeguero) | `order:confirm` | Bodeguero de turno | `bodegero@example.com` |
| 3 | `order.rejected` | Pedido rechazado: seguimiento con la clienta | 3 (Funcionario) | `order:view_all` | Funcionario de seguimiento | `funcionario@example.com` |
| 4 | `order.counter_proposed` | Pedido en confirmación (contraoferta del revisor) | 3 (Funcionario) | `order:view_all` | Funcionario de seguimiento | `funcionario@example.com` |
| 5 | `order.client_confirmed` | Cliente confirmó el pedido y sus horas | 2 (Bodeguero) | `order:confirm` | Bodeguero de turno | `bodegero@example.com` |
| 6 | `order.client_rejected_hour` | Cliente rechazó la hora propuesta | 4 (Revisor) | `order:approve` | Revisor de turno | `revisor@example.com` |
| 7 | `order.hours_reproposed` | Revisor propuso una nueva hora al cliente | 3 (Funcionario) | `order:view_all` | Funcionario de seguimiento | `funcionario@example.com` |
| 8 | `order.delivered` | Pedido entregado | 3 (Funcionario) | `order:view_all` | Funcionario de seguimiento | `funcionario@example.com` |
| 9 | `order.cancelled` | Pedido cancelado | 3 (Funcionario) | `order:view_all` | Funcionario de seguimiento | `funcionario@example.com` |
| 10 | `order.ready_for_pickup` | Productos listos para retiro | 2 (Bodeguero) | `order:deliver` | Bodeguero de turno | `bodegero@example.com` |
| 11 | `order.message` | Mensaje nuevo en un pedido | 1 (Administrador) | `order:view_all` | Administración | `admin@example.com` |

Las filas 10 y 11 se siembran solo si la acción no existe (`INSERT ... WHERE NOT EXISTS`); la migración **no reactiva** buzones que el administrador haya desactivado.

### C.3.5 Agenda de servicios

**`tb_service_schedule`** — Programación semanal de horas ofrecidas por servicio.

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_schedule` | INT | PK, N | Identificador |
| `product_id` | INT | FK→`tb_products`, N | Servicio |
| `day_of_week` | TINYINT(1) | N | Día de la semana (convención JS: 0=Dom … 6=Sáb) |
| `slot_time` | TIME | N, UQ(product, day, slot) | Hora del bloque |
| `is_active` | TINYINT(1) | N, DEFAULT 1 | Bloque activo |

**`tb_service_bookings`** — Reservas de horas realizadas por los clientes. Liberadas al cancelar/rechazar el pedido.

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_booking` | INT | PK, N | Identificador |
| `product_id` | INT | FK→`tb_products`, N | Servicio reservado |
| `order_id` | INT | FK→`tb_orders`, N | Pedido asociado |
| `client_id` | INT | FK→`tb_users`, N | Cliente que reserva |
| `booking_date` | DATE | N | Fecha de la reserva |
| `slot_time` | TIME | N | Hora reservada |
| `status` | VARCHAR(20) | N, DEFAULT 'Reservada' | `Sugerida` · `Propuesta` · `Rechazada` · `Reservada` · `Cancelada` |
| `deposit_amount` | INT UNSIGNED | NULL | Monto del abono requerido en CLP |
| `deposit_status` | VARCHAR(20) | N, DEFAULT 'Exento' | `Pendiente` · `Pagado` · `Reembolsado` · `Exento`; `Vencido` se calcula en la API |
| `deposit_due_at` | DATETIME | NULL | Fecha límite de pago, almacenada en UTC |
| `deposit_paid_at` | DATETIME | NULL | Fecha/hora de recepción manual del abono, en UTC |
| `deposit_method` | VARCHAR(30) | NULL | Medio de pago registrado manualmente |
| `deposit_registered_by` | INT | FK→`tb_users`, NULL | Usuario que registró el pago |
| `deposit_notes` | VARCHAR(255) | NULL | Nota o referencia del comprobante |
| `reserved_booking_date` | DATE | NULL, UQ(con `reserved_slot_time`) | Copia de `booking_date` mientras la reserva está activa |
| `reserved_slot_time` | TIME | NULL, UQ(con `reserved_booking_date`) | Copia de `slot_time` mientras la reserva está activa |

**Clave única real:** `uk_booking_active_slot (reserved_booking_date, reserved_slot_time)` — una sola cita activa por fecha y hora en el estudio, sin importar el servicio. Los triggers `trg_service_booking_slot_insert` y `trg_service_booking_slot_update` copian `booking_date`/`slot_time` a las columnas `reserved_*` cuando `status` es `Reservada` o `Propuesta`, y las dejan en `NULL` en cualquier otro estado; así las sugerencias y horas rechazadas no bloquean la agenda.

**`tb_booking_reminders`** — Registro de recordatorios enviados (evita reenvíos).

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_reminder` | INT | PK, N | Identificador |
| `id_booking` | INT | FK→`tb_service_bookings`, N | Reserva |
| `reminder_offset_hours` | INT | N, UQ(con `id_booking`) | Antelación del aviso (24 o 2 horas) |
| `sent_at` | TIMESTAMP | N, DEFAULT now | Momento del envío |

### C.3.6 Bodega / stock

**`tb_warehouse_movements`** — Movimientos de stock (Agregar, Descontar, Inventario).

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id_movement` | INT | PK, N | Identificador |
| `user_id` | INT | FK→`tb_users`, N | Usuario que realizó el movimiento |
| `movement_type` | ENUM | N | `Agregar Stock` · `Descontar Stock` · `Inventario` |
| `reason` | VARCHAR(255) | N | Motivo del movimiento |

**`tb_warehouse_movement_products`** — Productos incluidos en cada movimiento.

| Campo | Tipo | Restricción | Descripción |
|---|---|---|---|
| `id` | INT | PK, N | Identificador |
| `movement_id` | INT | FK→`tb_warehouse_movements`, N | Movimiento |
| `product_id` | INT | FK→`tb_products`, N | Producto |
| `quantity` | INT | N | Cantidad |
| `stock_at_movement` | INT | N | Stock **previo** al movimiento (no el resultante): `product.controller.js:542` lee el stock, `:558` lo actualiza y `:570` guarda el valor leído |

---

## C.4 Reglas de integridad y cardinalidades principales

1. **Usuarios–Roles:** un usuario posee exactamente un rol; un rol puede tener N usuarios (1:N).
2. **Roles–Permisos:** relación N:M mediante `tb_role_permissions`; la autorización (RBAC) consulta solo los permisos activos.
3. **Usuarios–Departamentos:** N:M mediante `tb_user_departments`.
4. **Pedidos:** un pedido pertenece a 1 usuario creador y 1 departamento; su estado evoluciona en `tb_order_status_history` (auditoría 1:N).
5. **Líneas de pedido:** N:M entre pedidos y productos con cantidades solicitadas/aprobadas/entregadas, precio unitario histórico, marca de listo para retiro (`ready_at`/`ready_by`) y estado por línea (contra-oferta).
6. **Entregas:** un pedido tiene N entregas (`tb_order_deliveries`), cada una registrada por 1 usuario y desglosada en N líneas (`tb_order_delivery_items`); el acumulado entregado por línea no supera la cantidad aprobada. Cada entrega descuenta stock y registra el movimiento de bodega en la misma transacción.
7. **Mensajería y notificaciones:** un pedido tiene N mensajes (`tb_order_messages`, uno por remitente) y N notificaciones (`tb_notifications`) dirigidas a 1 usuario; las notificaciones de mensajes no tienen tabla de lecturas separada.
8. **Productos–Catálogo:** cada producto pertenece a 1 categoría y usa 1 unidad (1:N).
9. **Agenda:** cada producto con reserva ofrece N bloques (`tb_service_schedule`, único por `product_id, day_of_week, slot_time`); cada bloque ocupado genera 1 reserva (`tb_service_bookings`) con índice único `uk_booking_active_slot (reserved_booking_date, reserved_slot_time)` que impide dos citas activas a la misma fecha y hora, sin importar el servicio.
10. **Bodega:** cada movimiento es registrado por 1 usuario y agrupa N productos (`tb_warehouse_movement_products`).
11. **Notificaciones de pedidos:** cada acción tiene un destinatario designado activo en `tb_order_email_recipients`; el rol y el permiso son referencias documentales, no destinatarios múltiples. La UK `(action_code, email)` evita repetir el mismo buzón para una acción.

## C.5 Notas

- La tabla **`user_credentials`** corresponde a una estructura heredada/previa, sin relaciones funcionales en la aplicación actual; se mantiene en el esquema pero no se utiliza en la lógica de negocio.
- Todas las tablas usan `ENGINE=InnoDB` (soporte de transacciones y claves foráneas) con `utf8mb4_spanish_ci`.
- Las migraciones históricas (`db_migracion_*.sql`, `server/migrations/003_*`) están **consolidadas** en `db_bodega.sql` y **no son idempotentes**: se aplican solo en bases creadas antes del cambio y fallan si se re-ejecutan. Las migraciones idempotentes 004–009 actualizan bases existentes: la 008 crea `tb_order_email_recipients` y siembra los 9 destinatarios sin sobrescribir configuraciones ya editadas; la 009 agrega `order:deliver`, las columnas de precio histórico/listo para retiro/entrega, las cuatro tablas nuevas y los buzones de las acciones `order.ready_for_pickup` y `order.message`, sin reactivar filas desactivadas. Una instalación nueva importa solo el dump; este contiene `DROP DATABASE IF EXISTS bodega_valenur`, así que elimina la base objetivo y sus datos antes de recrearla.
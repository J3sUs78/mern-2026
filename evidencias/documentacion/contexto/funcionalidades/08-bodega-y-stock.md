# Funcionalidad — Bodega y stock

**RF asociados:** RF-19, RF-20, RF-45, RF-48 · **Código:** `server/controllers/{product,orderDelivery}.controller.js`, `server/routes/{product,order}.routes.js`, `client/src/components/WarehouseMoves/`, `client/src/pages/Processes/WarehouseMovementsPage.jsx`

## Endpoints

| Método + Ruta | Permiso | Función |
|---|---|---|
| `POST /api/warehouse/update-stock` | `product:update` | Registrar movimiento y ajustar stock |
| `GET /api/warehouse-moves` | `product:view` | Historial de movimientos (más recientes primero) |
| `PATCH /api/orders/:id/ready` | `order:deliver` | Prepara líneas físicas pendientes para retiro (`ready_at`/`ready_by`) sin descontar stock todavía |
| `PATCH /api/orders/:id/ready/:orderProductId` | `order:deliver` | Deshace la marca de retiro de una línea; tampoco descuenta stock ni crea movimientos |
| `PATCH /api/orders/:id/delivery` | `order:deliver` | Descuenta stock por línea y registra el movimiento de bodega dentro de la transacción de entrega |

## Tipos de movimiento (`tb_warehouse_movements.movement_type`, ENUM)

| Tipo | Efecto sobre `tb_products.stock` |
|---|---|
| `Agregar Stock` | `stock + quantity` |
| `Descontar Stock` | `stock − quantity` con **piso en 0** (nunca baja de 0) |
| `Inventario` | reemplaza el stock por `quantity` (conteo físico) |

## Reglas de negocio (`updateStock`, `product.controller.js:462`)

- Campos requeridos: `product_id`, `quantity`, `movement_type`, `reason` → 400 si falta alguno. El `user_id` del body es inofensivo y se ignora.
- El responsable sale siempre de `req.user.id` (`product.controller.js:514-515`); DT-16 FIXED evita registrar movimientos a nombre de otro usuario.
- `reason`: ≤ 255 caracteres y lista blanca Unicode `^[\p{L}\p{N}\s.,;:!¡¿?-]*$`.
- Registra en dos tablas: `tb_warehouse_movements` (usuario, tipo, motivo) y `tb_warehouse_movement_products` (`movement_id`, `product_id`, `quantity`, `stock_at_movement` = stock previo al movimiento).
- Transaccional desde 2026-11-17 (DT-22 FIXED): `getConnection()` + `SELECT ... FOR UPDATE` + `commit`/`rollback` + `release()` (`product.controller.js:537`); el UPDATE de stock y los dos INSERT son atómicos.

## Stock en el flujo de pedidos

- Los productos se crean con `stock = 0`.
- Marcar **listo para retiro** (`PATCH /orders/:id/ready`) solo setea `ready_at`/`ready_by` en líneas físicas pendientes; **no** descuenta stock ni cambia el `order_status_id`. Es un estado derivado visible como badge.
- Cada **entrega parcial** (`PATCH /orders/:id/delivery`) bloquea las líneas con `SELECT ... FOR UPDATE`, valida `delivered_quantity + quantity <= approved_quantity` y descuenta con `UPDATE tb_products SET stock = stock - ? WHERE id_prod = ? AND stock >= ?` (verifica `affectedRows`). En la **misma transacción** inserta `tb_order_deliveries`, `tb_order_delivery_items` y el movimiento de bodega con `user_id = req.user.id` (DT-24 FIXED); si algo falla, rollback de stock y entrega. El pedido solo pasa a estado 4 cuando todas las líneas aprobadas (físicas y servicios) están completas.
- `confirmOrder` mantiene su flujo transaccional para el cierre completo y la cancelación; además de descontar el stock, inserta el movimiento de bodega en la misma transacción (`order.controller.js:2279-2314`, DT-24 FIXED), con `user_id` de la sesión y `stock_at_movement` previo. Las entregas parciales usan `orderDelivery.controller.js`.
- Pre-validación: si falta stock, responde 400 con `[{productId, productName, currentStock, deliveredQuantity}]`; el frontend lo muestra vía `insufficientStockProducts`.
- Umbral de stock bajo: **5** (`LOW_STOCK_THRESHOLD`) → alertas en campana de notificaciones y dashboard del Bodeguero.
- El precio unitario congelado por línea (`tb_order_products.unit_price_clp`, RF-48) no altera el stock: el histórico de bodega guarda cantidades y `stock_at_movement`, mientras que los importes se calculan con `COALESCE(unit_price_clp, p.price_clp)`.

## Historial (`GET /api/warehouse-moves`)

JOIN: `tb_warehouse_movements` + `tb_warehouse_movement_products` + `tb_users` + `tb_products` + categoría + unidad, ordenado por `created_at DESC`. 404 si está vacío.

## Frontend

| Pieza | Rol |
|---|---|
| `pages/Processes/WarehouseMovementsPage.jsx` | Ruta `/warehouse-movements` (Admin y Bodeguero) |
| `components/WarehouseMoves/WarehouseProdForm.jsx` | Tres tipos de movimiento; "Descontar" valida no bajar de 0; razón sanitizada; envía `user_id` del usuario logueado |
| `components/WarehouseMoves/WarehouseProdList.jsx` | Historial con búsqueda y resaltado (producto, motivo, usuario, tipo) |
| `context/ProductContext.jsx` | Expone `updateStock` |

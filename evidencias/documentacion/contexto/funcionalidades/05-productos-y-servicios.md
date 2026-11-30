# Funcionalidad — Productos y servicios

**RF asociados:** RF-13, RF-17 a RF-19 · **Código:** `server/controllers/product.controller.js`, `server/routes/product.routes.js`, `client/src/components/Products/`, `client/src/context/ProductContext.jsx`

## Conceptos

- Un ítem del catálogo es **producto o servicio** según `tb_products.allows_booking` (1 = admite reserva de hora → se agenda junto al pedido).
- Campos clave: `prod_name`, `category_id`, `unit_id`, `stock`, `description`, `image_url` (Cloudinary), `is_active`, `allows_booking`.
- El rol Cliente solo ve productos **activos**; el resto ve todos (con filtro `is_active = TRUE` cuando `role === 'cliente'`).

## Endpoints

| Método + Ruta | Permiso | Detalle |
|---|---|---|
| `GET /api/products` | `product:view` | JOIN categoría + unidad; 404 si vacío |
| `GET /api/products/:id` | `product:view` | JOIN categoría + unidad; responde `image_url`; 404 si no existe |
| `POST /api/products` | `product:create` | `fileUpload` (2 MB) + `createProductSchema` |
| `PUT /api/products/:id` | `product:update` | `fileUpload` + `updateProductSchema` |
| `PATCH /api/products/deactivate/:id` | `product:delete` | Baja lógica + intenta borrar imagen de Cloudinary |
| `PATCH /api/products/activate/:id` | `product:update` | Reactivación (404 si ya activo) |

## Reglas de negocio en creación/edición

- `stock` inicia siempre en **0** (se fuerza al crear; el stock real llega por movimientos de bodega o entregas).
- `allows_booking` se parsea de string/boolean a 0/1.
- Valida existencia numérica de `category_id` y `unit_id` (400).
- Unicidad por `prod_name + unit_id`: si existe desactivado → lo reactiva; si existe activo → 400.
- Imagen opcional: sube a Cloudinary (`folder: 'replit'`), borra el temporal y guarda `secure_url`.
- `PUT` acepta alias legacy `prod_name → name` y usa whitelist de campos.

## Frontend

| Pieza | Rol |
|---|---|
| `pages/Products/ProductsPage.jsx` (ruta `/products`) | `FormProd` + `ProductList` |
| `components/Products/FormProd.jsx` | Alta con `createProductSchema`, `FormData` con imagen (preview con `URL.createObjectURL`), checkbox "admite reserva" |
| `components/Products/ProductList.jsx` | Búsqueda con resaltado seguro, edición en modal, desactivar/activar según permiso (`canUpdate`/`canDelete`) |
| `context/ProductContext.jsx` | CRUD + `updateStock` + `activateProduct`/`deleteProduct` |

## Relación con otras funcionalidades

- **Pedidos:** `FormOrder` lista productos activos; si `allows_booking = 1` carga la disponibilidad de horas (`funcionalidades/06-pedidos.md`, `07-agenda-y-reservas.md`).
- **Stock:** ver `funcionalidades/08-bodega-y-stock.md` (movimientos). Desde el FIX de DT-24, la entrega descuenta stock **y registra el movimiento de bodega en la misma transacción**, tanto en `orderDelivery.controller.js:250-275` (`/delivery`) como en `order.controller.js:2279-2314` (`/confirm`). **CP-14 reejecutado el 2026-11-24:** 0→1 movimientos y Aprobado en ambas variantes.
- **Notificaciones:** umbral de stock bajo = 5 (`LOW_STOCK_THRESHOLD`) alimenta la campana y los dashboards.
- **Imágenes:** ver `arquitectura/07-servicios-externos.md`.

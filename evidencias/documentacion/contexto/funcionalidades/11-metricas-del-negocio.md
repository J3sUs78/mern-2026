# Funcionalidad — Métricas del negocio

**Código:** `server/controllers/report.controller.js`, `server/routes/report.routes.js`, `client/src/api/reports.js`, `client/src/pages/Reports/ReportsPage.jsx`

## Objetivo

Dar a la administración una lectura del negocio con datos reales del sistema (pedidos, ventas, agenda, clientes y stock) para decidir precios, promociones y capacidad sin exportar planillas.

## Endpoint

| Método + Ruta | Permiso | Función |
|---|---|---|
| `GET /api/reports/summary?days=90` | `report:view` | Resumen agregado del rango |

- `days` acepta `7`, `30`, `90`, `182`, `365`; cualquier otro valor cae a `90` (sin error, para no romper el frontend).
- Un solo request: las consultas corren en paralelo con `Promise.all` y la respuesta se arma en un objeto único.

## Contrato de respuesta

```json
{
  "range": { "days": 90, "from": "YYYY-MM-DD", "to": "YYYY-MM-DD" },
  "generatedAt": "ISO-8601",
  "orders": { "total", "pending", "approved", "delivered", "cancelled", "rejected", "statusBreakdown": [{ "status", "count" }] },
  "sales": { "deliveredAmount", "deliveredOrders", "averageTicket", "topProducts": [{ "id", "name", "units", "amount" }] },
  "clients": { "active", "repeat", "repeatRate", "top": [{ "id", "name", "orders", "amount" }] },
  "bookings": { "total", "upcoming", "cancelled", "cancellationRate", "capacity", "booked", "occupancyRate", "statusBreakdown": [{ "status", "count" }] },
  "stock": { "lowStockThreshold", "lowStockCount", "lowStock": [{ "id", "name", "stock", "unit" }] }
}
```

`occupancyRate` es `null` cuando no hay cupos configurados (no se inventa un 0%).

## Definiciones de cálculo

- **Valor entregado** (`sales.deliveredAmount`): `SUM(delivered_quantity × price_clp)` de los pedidos en estado `Entregada` **creados** dentro del rango. Usa el precio actual del catálogo, porque el esquema no guarda precio histórico por línea.
- **Ticket promedio**: valor entregado ÷ pedidos entregados con monto > 0.
- **Clientes con pedidos** (`clients.active`): usuarios con al menos un pedido no `Cancelada`/`Rechazada` en el rango.
- **Recompra**: clientes del rango con 2 o más pedidos ÷ clientes con pedidos.
- **Ocupación de agenda**: reservas `Reservada`/`Propuesta` ÷ cupos configurados en `tb_service_schedule` para los días del rango. Los cupos se cuentan por **hora distinta por día de semana**, consistente con `uk_booking_active_slot` (una cita activa por fecha y hora en todo el estudio). Se topa en 100%.
- **Stock crítico**: productos activos con `stock <= 5` (mismo umbral que la campana de notificaciones).

## Zona horaria

El contenedor MariaDB guarda los timestamps en UTC. El rango se calcula en **hora local** con `utils/schedule.js` (`localDateStr`, `localDatePlus`) y se envía a SQL como instante UTC para `created_at`; las columnas `DATE` (`booking_date`) se comparan con las fechas locales. No cambiar el pool ni `timezone: 'Z'`.

## Frontend

- `ReportsPage` (`/reports`) con selector 7/30/90/182/365 días, botón de recarga y estados **loading / error / vacío** explícitos.
- Tarjetas: valor entregado, ticket promedio, pedidos entregados, ocupación, clientes con pedidos y recompra.
- Paneles: top de productos por monto, pedidos por estado, agenda y reservas, clientes de mayor valor y stock crítico con enlaces a catálogo, pedidos, agenda y bodega.
- Acceso: `routePermissions['/reports'] = ['report:view']` en `roleOptions.js` + entrada «Métricas del Negocio» en el submenú Administración del sidebar.

## Limitaciones conocidas

- No existe estado de pago en pedidos, por lo que **no** hay métrica de "aprobado sin cobrar" (requiere agregar el concepto de pago al esquema).
- El valor entregado usa el precio actual, no el precio al momento de la entrega.
- La ocupación asume capacidad compartida por hora de inicio (misma regla que la agenda).

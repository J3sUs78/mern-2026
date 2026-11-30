# EV-SIS-05 — Flujo de pedidos y notificaciones

**Fecha:** 2026-11-24 (reejecución de CP-14) · **Estado:** Generada; capturas pendientes.

## 1. Qué demuestra

El ciclo completo de negocio de la PYME implementado de punta a punta: solicitud con reserva,
aprobación y contraoferta, confirmación del cliente, entrega parcial con trazabilidad, hilo de
mensajes, campana persistente y correos a buzones designados. Cubre RF-23…RF-50 y RN-03/RN-04.

## 2. Fuente

`server/controllers/`, `server/routes/order.routes.js`, `server/utils/emailService.js`,
`client/src/pages/OrdersPages/`, `client/src/components/Orders/`, `docs/contexto/funcionalidades/06-pedidos.md`,
`docs/contexto/funcionalidades/09-notificaciones-y-correo.md` y decisiones D-018…D-026.

## 3. Resultado observado

### Etapas del flujo

| Etapa | Implementación verificable | Evidencia de apoyo |
|---|---|---|
| Nuevo pedido | Total estimado calculado antes de enviar; misma regla que “Mis pedidos” | D-016, D-017, D-023 |
| Creación con reserva | Transacción atómica; índice único evita doble hora; 409 en conflicto | CP-11, CP-09; EV-SIS-03 |
| Aprobación / rechazo | Cambio de estado, historial y correo al cliente | CP-12 |
| Contraoferta de hora | Proponer → descartar → reproponer → aceptar, con liberación de la hora anterior | CP-13 |
| Listo para retiro | `ready_at` / `ready_by` por línea; se puede deshacer sin tocar stock | D-020 |
| Entrega parcial | `tb_order_deliveries` / `tb_order_delivery_items`, descuento de stock y movimiento en la misma transacción | D-020; CP-14 reejecutado el 2026-11-24: `/delivery` y `/confirm` Aprobados (0→1 movimientos) |
| Mensajería | Hilo por pedido en `tb_order_messages`; campana con destino `/orders/:id/messages` | D-020; verificado con roles 2 y 3 sobre pedido #5 |
| Cancelación de cita | Traza en el hilo, aviso web y correo `order.booking_cancelled`; los productos siguen entregables | D-022; verificado 200/403/401 en scratch |
| Correos de estado | Precio unitario, subtotal y total por línea con `COALESCE(op.unit_price_clp, p.price_clp)` | D-024; pedido #6: $35.000 + $8.000 = $43.000 con SMTP simulado |
| Buzones internos | 12 acciones en `tb_order_email_recipients`; alta, baja y cambios rápidos sin recargar el panel | D-018, D-019, D-025, D-026; EV-SIS-03 |

### Tablas y endpoints relacionados

- Tablas: `tb_orders`, `tb_order_products`, `tb_order_status_history`, `tb_service_bookings`,
  `tb_order_deliveries`, `tb_order_delivery_items`, `tb_order_messages`, `tb_notifications`,
  `tb_order_email_recipients`, `tb_warehouse_movements`.
- Endpoints: `POST /api/orders`, `PATCH /api/orders/:id/status`,
  `PATCH /api/orders/:id/ready`, `PATCH /api/orders/:id/ready/:orderProductId`,
  `PATCH /api/orders/:id/delivery`, `GET|POST /api/orders/:id/messages`,
  `PATCH /api/orders/:id/messages/read`, `GET /api/notifications` (plural),
  `GET|POST|PATCH|DELETE /api/notification-recipients`.
- El panel `/notification-recipients` permite seleccionar usuarios y agregarlos o quitarlos de las
  12 acciones (“Agregar a todas” / “Quitar de todas”), con cobertura `activas/total` por usuario y
  selección múltiple de filas para activar/desactivar buzones en lote.

### Verificación realizada: CP-14 (2026-11-24)

- Reejecutado sobre `bodega_valenur_cp14` con `comandos/qa-cp14.mjs`: `/delivery` → **Aprobado**
  (stock 1→0, movimientos 0→1) y variante histórica `/confirm` → **Aprobado** (stock 1→0,
  movimientos 0→1) tras completar el FIX en `order.controller.js:2279-2314`. Detalle en
  `comandos/qa-cp14-resultados.json` y `docs/casos-de-prueba.md` §7.5.
- DT-24 quedó cerrada en ambos endpoints. Controles adicionales sobre `/confirm`: 401 sin sesión,
  403 sin permiso y 400 con cantidad superior a la aprobada; una devolución 1→0 registró
  `Agregar Stock` y restauró el inventario 1→2.

### Verificaciones pendientes (no presentar como hechas)

- Probar pedido mixto (productos + cita futura): la entrega parcial no debe cerrar el pedido; el
  cierre lo hace `confirmOrder`.
- Completar las capturas `EV-SIS-05-CAP-*` y sustituir las marcas `PENDIENTE`.

## 4. Cómo reproducirlo (flujo manual sugerido)

1. Levantar API y BD (`docker compose up -d`, `pnpm dev`) sobre base scratch.
2. Ingresar como Cliente y crear pedido con producto + servicio reservable; observar el total estimado.
3. Ingresar como Revisor, aprobar y, si corresponde, proponer otra hora.
4. Como Cliente, confirmar la línea; como Bodeguero, marcar listo para retiro y registrar entrega parcial.
5. Verificar en BD el descuento de stock y el movimiento de bodega (EV-SIS-03).
6. Enviar un mensaje y comprobar la campana y el correo en el buzón designado.

## 5. Capturas asociadas

| Ranura | Contenido esperado | Pie de foto sugerido | Estado |
|---|---|---|---|
| `EV-SIS-05-CAP-01.png` | “Nuevo pedido” con total estimado visible | “Total estimado antes de enviar el pedido” | **PENDIENTE** |
| `EV-SIS-05-CAP-02.png` | “Mis pedidos” con precio y estado por tarjeta | “Seguimiento del pedido con total y estado” | **PENDIENTE** |
| `EV-SIS-05-CAP-03.png` | Panel de aprobación / contraoferta | “Aprobación y contraoferta de horas” | **PENDIENTE** |
| `EV-SIS-05-CAP-04.png` | Panel de retiro con entregas parciales | “Entrega parcial con responsable y trazabilidad” | **PENDIENTE** |
| `EV-SIS-05-CAP-05.png` | Hilo de mensajes del pedido | “Hilo de mensajes por pedido” | **PENDIENTE** |
| `EV-SIS-05-CAP-06.png` | Campana de notificaciones abierta | “Notificaciones web persistentes” | **PENDIENTE** |
| `EV-SIS-05-CAP-07.png` | Panel `/notification-recipients` con acciones rápidas | “Buzones por acción de pedido y cambios en lote” | **PENDIENTE** |
| `EV-SIS-05-CAP-08.png` | Correo de estado con desglose de precios | “Detalle de precios en correo de pedido” | **PENDIENTE** |
| `EV-SIS-05-CAP-09.png` | Home del Funcionario con citas canceladas y pendientes | “Panel del Funcionario: acciones pendientes” | **PENDIENTE** |

La trazabilidad de bodega verificada el 2026-11-24 también consta en
[`comandos/qa-cp14-resultados.json`](comandos/qa-cp14-resultados.json), con fecha y códigos HTTP
reales de las dos variantes de CP-14.

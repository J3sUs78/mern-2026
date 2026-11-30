# Funcionalidad — Agenda y reservas de servicios

**RF asociados:** RF-21 a RF-28 · **Código:** `server/controllers/booking.controller.js`, `server/utils/schedule.js`, `server/routes/booking.routes.js`, `client/src/context/BookingContext.jsx`, `client/src/pages/Administration/ServiceSchedulePage.jsx`

## Modelo

- **Programación semanal** (`tb_service_schedule`): cada servicio (`allows_booking = 1`) ofrece bloques por día de la semana (`day_of_week` 0=Dom…6=Sáb, convención JS `getDay()`) y hora (`slot_time`). Clave única `(product_id, day_of_week, slot_time)`.
- **Reservas** (`tb_service_bookings`): fecha concreta + hora, ligada a un pedido y a una clienta. Solo `Reservada` y `Propuesta` ocupan agenda; la sugerencia de la clienta y una hora rechazada no bloquean horario.
- La clave única `uk_booking_active_slot` evita que dos tratamientos ocupen la misma fecha y hora. Se asume una capacidad compartida del estudio por hora de inicio.
- Estados de reserva: `Reservada` (confirmada), `Sugerida` (clienta propone; pendiente de aprobación), `Propuesta` (estudio propone; bloquea mientras espera respuesta), `Rechazada` (libre), `Cancelada`.

## Endpoints

| Método + Ruta | Permiso | Función |
|---|---|---|
| `GET /api/services/:id/availability?date=YYYY-MM-DD` | `product:view` | Horas libres de un servicio en una fecha |
| `GET /api/services/:id/week-availability?from&days` | `product:view` | Disponibilidad por día (1-14 días, default 7) para `FormOrder` |
| `GET /api/schedule` | `schedule:manage` | Toda la programación (admin) |
| `GET /api/bookings` | `schedule:manage` | Reservas existentes, con estado y auditoría del abono |
| `POST /api/bookings/:id/deposit` | `schedule:manage` | Registrar una sola vez el abono completo recibido (medio y nota opcional); requiere reserva confirmada con abono pendiente |
| `POST /api/schedule` | `schedule:manage` | Crear bloque (solo servicios `allows_booking = 1`; 409 si duplicado) |
| `PUT /api/schedule/:id` | `schedule:manage` | Editar bloque |
| `DELETE /api/schedule/:id` | `schedule:manage` | Borrado **físico** |

## Cálculo de disponibilidad (`computeAvailableHours`, `booking.controller.js:6`)

```
slots programados del servicio (is_active = 1)
  − horas 'Reservada' o 'Propuesta' ocupadas por cualquier servicio
  − horas ≤ ahora si la fecha es hoy
= horas disponibles
```
- Fecha pasada → `[]` en week-availability.
- Validaciones del endpoint: id entero > 0, formato de fecha (400); producto debe existir, estar activo y ser reservable (404/400).

## Reglas de reserva (`reserveSlot`, `server/utils/schedule.js:47`)

Se ejecuta dentro de la transacción de `createOrder`:
1. Fecha pasada → `BookingError(400)`.
2. Hora no programada para ese día → 400 (salvo `allowUnscheduled`, usado para horas **sugeridas** por la clienta; la sugerencia no bloquea disponibilidad y debe ser confirmada dentro del horario por el estudio).
3. Si es hoy y la hora ya pasó → 400.
4. Conflicto (`ER_DUP_ENTRY`) → `BookingError(409)`, incluso si otra clienta reservó simultáneamente otro tratamiento para esa hora.

## Liberación de horas (`releaseBookings`, `schedule.js:90`)

`DELETE FROM tb_service_bookings WHERE order_id = ?` — se invoca al:
- rechazar un pedido (revisor),
- cancelar un pedido desde la respuesta del cliente (sin líneas activas),
- cancelar desde bodega,
- cancelar una solicitud desde la acción de la clienta,
- eliminar un pedido.

## Contra-oferta de horas (resumen; detalle en `06-pedidos.md`)

1. Revisor aprueba cambiando la hora → valida el horario del servicio; la reserva queda `Propuesta`, pedido `En confirmación` y el horario se retiene mientras responde la clienta.
2. Cliente acepta (`Reservada`) o rechaza (`Rechazada`, línea `Pendiente`).
3. Revisor **re-propone** (`ReproposeHoursPanel` / `PATCH /orders/:id/hours`) → `Propuesta` otra vez; el ciclo puede repetirse.

Una solicitud de servicio corresponde a una cita y, por ahora, su cantidad debe ser 1. El modelo no tiene duración por tratamiento: evita inicios simultáneos, pero no puede calcular solapamientos entre citas con duraciones distintas.

## Abono manual

- Al crear una reserva confirmada se calcula el abono como porcentaje configurable (`DEPOSIT_RATE`, por defecto 30%) del precio del servicio, redondeado a centenas y con mínimo configurable (`DEPOSIT_MIN_AMOUNT`, por defecto $1.000 CLP). Servicios sin precio quedan exentos.
- El pago queda pendiente con plazo configurable (`DEPOSIT_HOLD_HOURS`, por defecto 24 horas). La API etiqueta como `Vencido` un pendiente fuera de plazo, sin persistir ese estado ni cancelar automáticamente la reserva.
- En **Reservas (Calendario)**, el personal con `schedule:manage` puede registrar el abono completo recibido, indicando medio (transferencia, efectivo, débito, crédito u otro) y una nota opcional. Se audita usuario y fecha UTC. No se admiten pagos parciales ni se conecta una pasarela.

## Frontend

| Pieza | Rol |
|---|---|
| `pages/Administration/ServiceSchedulePage.jsx` | Ruta `/service-schedule` (permiso `schedule:manage`): pestañas **Programación de Horas** / **Reservas (Calendario)** — alta/edición/activación/eliminación de bloques y consulta de abonos con registro manual |
| `context/BookingContext.jsx` | Disponibilidad, `schedule`, reservas y registro manual del abono |
| `components/Orders/FormOrder.jsx` | Al elegir un servicio, pide `week-availability` y muestra horas libres o permite sugerir fecha/hora |
| `components/Orders/OrderList.jsx` | El cliente consulta monto, estado y plazo del abono; se le indica coordinar el pago fuera de línea |
| `components/Orders/AuthorizedOrder/OrderAuthorizationForm.jsx` | El revisor confirma la hora sugerida o ajusta fecha/hora (valida fecha futura) |

## Consistencia

- Idempotencia y atomicidad: todo el alta de pedido + reservas va en una transacción MySQL.
- Índice único es la defensa final contra concurrencia (dos clientes para la misma hora): el segundo recibe 409.
- Utilidades de fecha local en `schedule.js` (`localDateStr`, `toMinutes`, `dayIndexFromDate`) evitan desfases UTC↔Santiago.

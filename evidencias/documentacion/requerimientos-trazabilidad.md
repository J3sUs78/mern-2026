# Requerimientos y trazabilidad (canónica)

> Fuente primaria: `docs/requerimientos.md`. Este archivo consolida la lista oficial para evitar ambigüedad por una inconsistencia de numeración en RF del documento base (RF-40 duplicado). Fecha: 2026-11-16.

## Objetivos específicos (trazabilidad directa)

| Objetivo específico | Requerimientos / notas |
|---|---|
| 1. Analizar procesos y requerimientos de la PYME | `docs/requerimientos.md` §§1–2 (actores, contexto). |
| 2. Diseñar arquitectura y modelo de datos relacional | `docs/anexo-b-arquitectura.md`, `docs/anexo-c-modelo-bd.md`. |
| 3. Desarrollar módulos de gestión | RF-13–RF-40 (incluye abono de reserva confirmada), RF-45–RF-48 (entrega parcial, mensajería, notificaciones web y precios históricos) y RF-49–RF-50 (aviso por cancelación de cita y panel del Funcionario). |
| 4. Implementar autenticación, autorización y validación | RF-01–RF-12 y RNF-01–RNF-05. |
| 5. Integrar Gmail y Cloudinary | RF-41–RF-44 (notificaciones y gestión de imágenes). |
| 6. Validar mediante pruebas funcionales y técnicas | Casos en `docs/casos-de-prueba.md` asociados a RF críticos. |

## 50 Requerimientos Funcionales (RF-01–RF-50 en la lista canónica; el enunciado original declara 43 por el RF-40 duplicado)

### Auth y seguridad de acceso (RF-01–RF-08)
1. **RF-01 (Alta, Implementado):** Registro de usuarios internos solo por usuario con permiso `user:create`.
2. **RF-02 (Alta, Implementado):** Autorregistro público de clientes, RUT opcional y validación de formato si se ingresa.
3. **RF-03 (Alta, Implementado):** Inicio y cierre de sesión con correo y contraseña.
4. **RF-04 (Alta, Implementado):** Contraseñas con bcrypt, nunca en texto plano.
5. **RF-05 (Alta, Implementado):** Sesión vía JWT en cookie `httpOnly`.
6. **RF-06 (Alta, Implementado):** Recuperación de contraseña con enlace y token con expiración.
7. **RF-07 (Alta, Implementado):** Admin lista, edita, activa y desactiva usuarios.
8. **RF-08 (Alta, Implementado):** Permisos por rol (RBAC) verificados en cada operación protegida.

### Roles y permisos (RF-09–RF-12)
9. **RF-09 (Alta, Implementado):** Administración de roles (Administrador, Bodeguero, Funcionario, Revisor, Cliente).
10. **RF-10 (Alta, Implementado):** Permisos granulares por recurso/operación (ver, crear, actualizar, eliminar).
11. **RF-11 (Media, Implementado):** Asignar y activar/desactivar permisos por rol.
12. **RF-12 (Alta, Implementado):** UI restringe/oculta rutas y opciones según rol.

### Productos, servicios y catálogos (RF-13–RF-20)
13. **RF-13 (Alta, Implementado):** CRUD/estado de productos/servicios (crear, listar, actualizar, activar, desactivar).
14. **RF-14 (Alta, Implementado):** Producto/servicio con categoría y unidad de medida.
15. **RF-15 (Media, Implementado):** Mantenedores de categorías y unidades.
16. **RF-16 (Media, Implementado):** Departamentos y asignación de usuarios a departamentos.
17. **RF-17 (Alta, Implementado, Cloudinary):** Producto/servicio puede asociar imagen.
18. **RF-18 (Alta, Implementado):** Campo `allows_booking` para servicios con reserva de hora.
19. **RF-19 (Media, Implementado):** Control de stock.
20. **RF-20 (Media, Implementado):** Movimientos de bodega (agregar, descontar, inventario) con razón y usuario.

### Reservas y agenda (RF-21–RF-28)
21. **RF-21 (Alta, Implementado):** Configuración semanal de horarios ofrecidos por servicio.
22. **RF-22 (Alta, Implementado):** Evitar agendas duplicadas (servicio, día, hora).
23. **RF-23 (Alta, Implementado):** Cliente consulta horas disponibles por servicio y fecha.
24. **RF-24 (Alta, Implementado):** Reserva de hora al crear pedido; hora deja de estar disponible.
25. **RF-25 (Alta, Implementado):** Rechazar fechas pasadas, horas vencidas hoy o no programadas.
26. **RF-26 (Alta, Implementado):** Evitar doble reserva del mismo horario (concurrencia).
27. **RF-27 (Alta, Implementado):** Liberar horas al cancelar/rechazar/eliminar pedido.
28. **RF-28 (Alta, Implementado):** Contra-oferta: proponer hora (Propuesta), cliente confirma/sugiere/descarta.

### Pedidos y abonos (RF-29–RF-40)
29. **RF-29 (Alta, Implementado):** Cliente crea pedido con uno o más ítems y cantidades solicitadas.
30. **RF-30 (Alta, Implementado):** Reservar hora de servicios incluidos en el pedido.
31. **RF-31 (Alta, Implementado):** Cliente consulta listado y detalle de sus pedidos.
32. **RF-32 (Alta, Implementado):** Flujo: Solicitada → Aprobada/Rechazada → En confirmación → Entregada/Cancelada.
33. **RF-33 (Alta, Implementado):** Revisor aprueba/rechaza con cantidades aprobadas y comentarios.
34. **RF-34 (Alta, Implementado):** Si revisor cambia hora, pedido pasa a “En confirmación” y notifica al cliente.
35. **RF-35 (Alta, Implementado):** Cliente confirma o descarta cada línea en “En confirmación”.
36. **RF-36 (Alta, Implementado):** Revisor re-propone hora a líneas rechazadas por el cliente.
37. **RF-37 (Alta, Implementado):** Bodeguero confirma entrega (cantidades entregadas).
38. **RF-38 (Alta, Implementado):** Historial de cambios de estado (auditoría).
39. **RF-39 (Alta, Implementado):** Admin ve todos los pedidos y estados.
40. **RF-40 (Alta, Implementado):** Calcular abono de reserva confirmada y permitir registrar manualmente recepción y medio de pago.

### Integración externa (RF-41–RF-44)
41. **RF-41 (Alta, Implementado):** Notificaciones por correo ante cambios de estado y recuperación de contraseña (Gmail/Nodemailer).
42. **RF-42 (Media, Implementado):** Correo de estado incluye detalle de productos, reservas de horas y departamento.
43. **RF-43 (Media, Implementado):** Imágenes en Cloudinary (almacenamiento/servicio).
44. **RF-44 (Media, Implementado):** Límite de imagen 2 MB y gestión de eliminación cuando corresponda.

> Si se requiere el conteo estricto “RF-01 a RF-43” del enunciado original, trate RF-41–RF-43 del bloque anterior como el mapeo de Obj.5 y documente RF-44 como ajuste editorial; este archivo refleja la traza funcional completa.

### Entrega, mensajería y precios históricos (RF-45–RF-48)

> El spec de entrega/mensajería (2026-11-22) numera estos requisitos como RF-41–RF-44; esa numeración ya está ocupada por integraciones externas, por lo que se registran como RF-45–RF-48.

45. **RF-45 (Alta, Implementado):** Entrega parcial por producto (cantidad, fecha/hora real y responsable), marca derivada «Listo para retiro» desde `ready_at` sin nuevo `order_status`, y cierre del pedido cuando todas las líneas aprobadas están entregadas/atendidas.
46. **RF-46 (Alta, Implementado):** Mensajería por pedido entre clienta dueña, encargado según estado y Administración; acceso restringido por propiedad/permisos e identidad del emisor tomada de la sesión.
47. **RF-47 (Media, Implementado):** Notificaciones web persistentes en `tb_notifications` con contador global y por pedido más correo a los involucrados salvo el autor; fallos de canales externos post-commit no revierten la operación.
48. **RF-48 (Alta, Implementado):** Snapshot de `unit_price_clp` por línea y exposición de `price_clp = COALESCE(unit_price_clp, p.price_clp)` para totales, listados e informes históricos.

### Aviso por cancelación de cita y panel del funcionario (RF-49–RF-50)

> Numeración continua desde RF-48, según D-022 (2026-11-23). La cancelación de una cita no reagenda ni cancela el pedido: sólo libera el horario, deja traza y permite seguir entregando productos.

49. **RF-49 (Alta, Implementado):** Aviso interno al cancelar una cita de servicio: notificación web persistente `booking_cancelled` con enlace `/orders/:id/messages`, correo al buzón designado `order.booking_cancelled` y mensaje automático en el hilo del pedido con autor y cita afectada. Válido también para personal con `order:view_all`; si cancela el personal se avisa además a la clienta dueña. El pedido permanece `Aprobada`, la línea de servicio pasa a `approved_quantity = 0` y los productos físicos siguen entregables; el total del pedido deja de contar ese servicio.
50. **RF-50 (Media, Implementado):** Panel rápido del Funcionario (rol 3) con entregas y autorizaciones pendientes según permisos, citas canceladas desde notificaciones, alta directa de pedidos mediante `/orders?tab=create` y acceso a todas las órdenes.

## 4 Reglas de negocio (RN-01–RN-04)

- **RN-01 (Alta):** Correo y nombre de usuario únicos.
- **RN-02 (Alta):** RUT chileno `12345678-K` si se ingresa (nulo permitido para clientes).
- **RN-03 (Alta):** Normalización de zona horaria BD (UTC) vs America/Santiago.
- **RN-04 (Alta):** Operaciones de pedido con reserva de hora en transacción atómica.

## 14 Requerimientos no funcionales (RNF-01–RNF-14)

- **RNF-01 Seguridad:** Consultas parametrizadas (sin SQL Injection).
- **RNF-02 Seguridad:** Bcrypt y verificación JWT en cada petición protegida.
- **RNF-03 Seguridad:** RBAC en backend y rutas protegidas en frontend.
- **RNF-04 Seguridad:** Validación con Zod en entradas.
- **RNF-05 Seguridad:** CORS restringido al origen frontend; token en cookie `httpOnly`.
- **RNF-06 Rendimiento:** Pool `mysql2/promise` e índices.
- **RNF-07 Escalabilidad:** Arquitectura desacoplada React + API REST + MySQL.
- **RNF-08 Escalabilidad:** Cloudinary para imágenes y Gmail para correos.
- **RNF-09 Mantenibilidad:** Separación rutas/middlewares/schemas/controladores/datos.
- **RNF-10 Mantenibilidad:** Git/GitHub.
- **RNF-11 Usabilidad:** UI responsive en español, validaciones y notificaciones claras.
- **RNF-12 Confiabilidad:** Historial de estados (auditoría) y errores HTTP (400,401,403,409,500).
- **RNF-13 Portabilidad:** MariaDB 10.4 en Docker.
- **RNF-14 Disponibilidad:** Fallos de Gmail/Cloudinary no detienen el núcleo de la app.
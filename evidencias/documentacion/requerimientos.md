# LEVANTAMIENTO Y ANÁLISIS DE REQUERIMIENTOS

**Proyecto:** Studio Valenur — Plataforma Web de Gestión para PYME de Cuidado Personal, Manicura y Repostería

**Versión:** 1.0 (Informe de avance — Fase 1)

Este documento define los requerimientos funcionales (RF) y no funcionales (RNF) de la plataforma, identificados a partir del análisis de los procesos de la PYME y contrastados con los módulos ya implementados en el repositorio. Incluye la priorización según su importancia para el negocio y el estado de implementación a la fecha de este informe.

---

## 1. Contexto y fuentes del levantamiento

La plataforma centraliza los procesos que actualmente se gestionan mediante distintos canales de comunicación (redes sociales y mensajería), donde la información de clientes, reservas, servicios y pedidos se encuentra distribuida. Los requerimientos se levantaron considerando:

- Análisis de los procesos actuales de la PYME (reservas de horas, solicitud de servicios y pedidos de productos).
- Entrevistas y coordinación con los administradores del negocio (cliente).
- Revisión de la base de desarrollo existente (módulos, base de datos y reglas de negocio ya implementadas).

## 2. Actores del sistema

| Actor | Rol | Responsabilidades principales |
|---|---|---|
| **Cliente** | Rol `Cliente` (autorregistro, RUT opcional) | Registrarse, iniciar sesión, consultar servicios y productos, crear pedidos, reservar horas, confirmar/descartar líneas de contra-oferta, dar seguimiento a sus pedidos |
| **Administrador** | Rol `Administrador` (permisos completos) | Gestionar usuarios, roles y permisos, productos, categorías, unidades, departamentos, agenda de servicios y supervisar operaciones |
| **Bodeguero** | Rol `Bodeguero` | Gestionar productos, stock y movimientos de bodega, confirmar entregas |
| **Funcionario** | Rol `Funcionario` | Consultar productos, servicios y catálogos; crear pedidos internos |
| **Revisor** | Rol `Revisor` | Aprobar o rechazar pedidos, proponer nuevas horas (contra-oferta), validar solicitudes |
| **Administrador del negocio / Sistemas** | Usuario con permisos administrativos | Mantener configuración general y agenda de disponibilidad |

---

## 3. Requerimientos funcionales (RF)

Prioridad: **Alta** (esencial para la problemática) · **Media** (importante) · **Baja** (secundaria).

### 3.1 Módulo de autenticación y seguridad

| ID | Requerimiento | Prioridad | Estado |
|---|---|---|---|
| RF-01 | El sistema debe permitir el registro de usuarios internos (administrador, bodeguero, funcionario, revisor) sólo por un usuario con permiso `user:create`. | Alta | Implementado |
| RF-02 | El sistema debe permitir el autorregistro público de clientes, con RUT opcional y validación de su formato cuando sea ingresado. | Alta | Implementado |
| RF-03 | El sistema debe permitir el inicio y cierre de sesión mediante correo electrónico y contraseña. | Alta | Implementado |
| RF-04 | Las contraseñas deben almacenarse cifradas (bcrypt) y nunca en texto plano. | Alta | Implementado |
| RF-05 | La sesión debe mantenerse mediante un token JWT válido almacenado en cookie `httpOnly`. | Alta | Implementado |
| RF-06 | El sistema debe recuperar la contraseña mediante envío de un enlace de restablecimiento con token con expiración. | Alta | Implementado |
| RF-07 | El sistema debe permitir a los administradores listar, editar, activar y desactivar usuarios. | Alta | Implementado |
| RF-08 | El sistema debe distinguir los permisos por rol (RBAC) y verificar el permiso requerido en cada operación protegida. | Alta | Implementado |

### 3.2 Módulo de roles y permisos

| ID | Requerimiento | Prioridad | Estado |
|---|---|---|---|
| RF-09 | El sistema debe administrar roles (Administrador, Bodeguero, Funcionario, Revisor, Cliente). | Alta | Implementado |
| RF-10 | El sistema debe administrar permisos granulares por recurso y operación (ver, crear, actualizar, eliminar). | Alta | Implementado |
| RF-11 | El sistema debe permitir asignar y activar/desactivar permisos por rol. | Media | Implementado |
| RF-12 | La interfaz debe ocultar o restringir rutas y opciones según el rol del usuario conectado. | Alta | Implementado |

### 3.3 Módulo de productos, servicios y catálogos

| ID | Requerimiento | Prioridad | Estado |
|---|---|---|---|
| RF-13 | El sistema debe permitir crear, listar, actualizar, activar y desactivar productos/servicios. | Alta | Implementado |
| RF-14 | Cada producto/servicio debe pertenecer a una categoría y poseer una unidad de medida. | Alta | Implementado |
| RF-15 | El sistema debe administrar categorías (ej. Cuidado de Manos, Cuidado Facial) y unidades (ej. Sesión, Kit, Caja). | Media | Implementado |
| RF-16 | El sistema debe administrar departamentos y la asignación de usuarios a departamentos. | Media | Implementado |
| RF-17 | Cada producto/servicio debe poder asociar una imagen. | Alta | Implementado (Cloudinary) |
| RF-18 | Un producto puede marcarse como servicio con reserva de hora (`allows_booking`). | Alta | Implementado |
| RF-19 | El sistema debe controlar el stock de productos. | Media | Implementado |
| RF-20 | El sistema debe registrar movimientos de bodega (agregar, descontar, inventario) con razones y usuario responsable. | Media | Implementado |

### 3.4 Módulo de reservas y agenda de servicios

| ID | Requerimiento | Prioridad | Estado |
|---|---|---|---|
| RF-21 | El administrador debe poder configurar la programación semanal de horas ofrecidas por cada servicio (día de la semana y horario). | Alta | Implementado |
| RF-22 | El sistema debe impedir agendas duplicadas para un mismo servicio, día y hora. | Alta | Implementado |
| RF-23 | El cliente debe poder consultar las horas disponibles de un servicio para una fecha. | Alta | Implementado |
| RF-24 | El cliente debe poder reservar una hora al crear su pedido; la hora reservada deja de estar disponible para otros clientes. | Alta | Implementado |
| RF-25 | El sistema debe rechazar reservas en fecha pasada, en horas ya vencidas del día actual u horas no programadas. | Alta | Implementado |
| RF-26 | El sistema debe impedir la doble reserva de un mismo horario (conflicto de concurrencia). | Alta | Implementado |
| RF-27 | Al cancelar, rechazar o eliminar un pedido, el sistema debe liberar las horas reservadas. | Alta | Implementado |
| RF-28 | El sistema debe permitir la gestión de contra-oferta: el revisor propone una nueva hora ("Propuesta") y el cliente la confirma, sugiere o descarta. | Alta | Implementado |

### 3.5 Módulo de pedidos

| ID | Requerimiento | Prioridad | Estado |
|---|---|---|---|
| RF-29 | El cliente debe poder crear un pedido con uno o más productos/servicios y cantidades solicitadas. | Alta | Implementado |
| RF-30 | El pedido debe permitir reservar la hora de los servicios incluidos. | Alta | Implementado |
| RF-31 | El cliente debe poder consultar el listado y detalle de sus propios pedidos. | Alta | Implementado |
| RF-32 | El sistema debe administrar el flujo de estados: Solicitada → Aprobada/Rechazada → En confirmación → Entregada/Cancelada. | Alta | Implementado |
| RF-33 | El revisor debe poder aprobar o rechazar un pedido, con cantidades aprobadas y comentarios. | Alta | Implementado |
| RF-34 | Cuando el revisor cambia la hora de un servicio, el pedido debe pasar a "En confirmación" y notificar al cliente. | Alta | Implementado |
| RF-35 | El cliente debe poder confirmar o descartar cada línea de un pedido "En confirmación". | Alta | Implementado |
| RF-36 | El revisor debe poder re-proponer una nueva hora a los servicios cuya hora fue rechazada por el cliente. | Alta | Implementado |
| RF-37 | El bodeguero debe poder confirmar la entrega del pedido (cantidades entregadas). | Alta | Implementado |
| RF-38 | El sistema debe registrar el historial de cambios de estado de cada pedido (auditoría). | Alta | Implementado |
| RF-39 | El administrador debe poder ver todos los pedidos y su estado. | Alta | Implementado |
| RF-40 | El sistema debe calcular el abono de una reserva confirmada y permitir al personal registrar manualmente su recepción y medio de pago. | Alta | Implementado |

### 3.6 Integración con servicios externos

> La numeración de esta sección se alinea con `docs/requerimientos-trazabilidad.md`: el RF-40 duplicado del documento base se resolvió dejando el abono de reserva en RF-40 (§3.5) y las integraciones en RF-41–RF-44.

| ID | Requerimiento | Prioridad | Estado |
|---|---|---|---|
| RF-41 | El sistema debe enviar notificaciones por correo ante cambios de estado de los pedidos y la recuperación de contraseña (Gmail/Nodemailer). | Alta | Implementado |
| RF-42 | El correo de estado debe incluir detalle de productos, reservas de horas y departamento. | Media | Implementado |
| RF-43 | El sistema debe almacenar y servir las imágenes de productos/servicios mediante Cloudinary. | Media | Implementado |
| RF-44 | El sistema debe restringir el tamaño máximo de imagen cargada (2 MB) y gestionar su eliminación cuando corresponda. | Media | Implementado |

### 3.7 Reglas de negocio transversales

| ID | Regla de negocio | Prioridad | Estado |
|---|---|---|---|
| RN-01 | El correo y el nombre de usuario deben ser únicos en el sistema. | Alta | Implementado |
| RN-02 | El RUT chileno debe cumplir el formato `12345678-K` cuando sea ingresado (puede ser nulo para clientes). | Alta | Implementado |
| RN-03 | La zona horaria de los sellos de tiempo debe normalizarse entre la base de datos (UTC) y la zona local (America/Santiago). | Alta | Implementado |
| RN-04 | Las operaciones de pedido con reserva de hora deben ejecutarse de forma atómica (transacción). | Alta | Implementado |

### 3.8 Trazabilidad de entrega, mensajería y precios históricos

> El spec de entrega/mensajería (2026-11-22) enumera estos cuatro requisitos como RF-41 a RF-44. Como RF-41–RF-44 ya están asignados a integraciones externas en la numeración canónica (`docs/requerimientos-trazabilidad.md`), se registran aquí como **RF-45–RF-48** sin alterar la trazabilidad existente.

| ID | Equivalencia en el spec | Requerimiento | Prioridad | Estado |
|---|---|---|---|---|
| RF-45 | RF-41 | El sistema debe permitir la entrega parcial por producto, registrando cantidad entregada, fecha/hora real y responsable; los productos pueden marcarse «Listo para retiro» antes de la cita y el pedido se cierra cuando todo lo aprobado (productos y servicios) está entregado/atendido, sin crear un estado de pedido nuevo. | Alta | Implementado |
| RF-46 | RF-42 | El sistema debe permitir la mensajería por pedido entre la clienta dueña, el encargado según el estado y Administración; la clienta ve solo sus hilos y el personal con permisos de pedido ve todos. El emisor y el responsable de entrega se toman de la sesión, nunca del cuerpo de la petición. | Alta | Implementado |
| RF-47 | RF-43 | El sistema debe mostrar notificaciones web persistentes en BD con contador global y badges por pedido, e informar por correo a cada involucrado salvo al autor, sin que el fallo del correo o de la notificación revierta la operación. | Media | Implementado |
| RF-48 | RF-44 | El sistema debe congelar el precio unitario de cada línea al crear/editar el pedido y exponer `unit_price_clp` y `price_clp = COALESCE(unit_price_clp, p.price_clp)` para que el historial y los informes no cambien si varía el catálogo. | Alta | Implementado |

### 3.9 Aviso por cancelación de cita y panel del funcionario

> Numeración continua desde RF-48 (D-022, 2026-11-23). No se reagenda automáticamente: el alcance es avisar y permitir la entrega de los productos restantes.

| ID | Requerimiento | Prioridad | Estado |
|---|---|---|---|
| RF-49 | El sistema debe avisar internamente cuando se cancela una cita de servicio de un pedido aprobado: campana persistente con enlace al hilo del pedido, correo al buzón designado para la acción y mensaje automático en el hilo que deje constancia de quién canceló y qué cita se liberó. La cancelación no cambia el estado del pedido ni cancela sus productos físicos: éstos siguen entregables y el total del pedido debe excluir el servicio cancelado. El personal con `order:view_all` también puede cancelar citas ajenas. | Alta | Implementado |
| RF-50 | El sistema debe ofrecer al Funcionario un panel rápido con sus acciones pendientes (entregas, autorizaciones según permiso y citas canceladas desde notificaciones), y accesos directos para crear un pedido y consultar todas las órdenes. | Media | Implementado |

---

## 4. Requerimientos no funcionales (RNF)

| ID | Categoría | Requerimiento |
|---|---|---|
| RNF-01 | Seguridad | Prevenir SQL Injection mediante consultas parametrizadas (prepared statements) en todo acceso a datos. |
| RNF-02 | Seguridad | Proteger contraseñas con hash bcrypt y verificar tokens JWT en cada petición protegida. |
| RNF-03 | Seguridad | Controlar accesos mediante roles y permisos (autorización) tanto en backend (middleware) como en frontend (rutas protegidas). |
| RNF-04 | Seguridad | Validar los datos de entrada mediante schemas (Zod) antes de procesar cada operación. |
| RNF-05 | Seguridad | Restringir CORS al origen del frontend y almacenar el token en cookie `httpOnly`. |
| RNF-06 | Rendimiento | Utilizar pool de conexiones (`mysql2/promise`) y consultas eficientes con índices. |
| RNF-07 | Escalabilidad | Mantener una arquitectura cliente-servidor desacoplada (React + API REST + MySQL) que permita crecer en usuarios, funcionalidades y volumen de datos. |
| RNF-08 | Escalabilidad | Delegar el almacenamiento de imágenes a Cloudinary y el envío de correos a Gmail para no sobrecargar el servidor. |
| RNF-09 | Mantenibilidad | Separación de responsabilidades: rutas, middlewares, schemas, controladores y capa de datos claramente diferenciados. |
| RNF-10 | Mantenibilidad | Historial de versiones y control de cambios mediante Git/GitHub. |
| RNF-11 | Usabilidad | Interfaz responsive y en español, con validaciones visibles de formularios y notificaciones claras al usuario. |
| RNF-12 | Confiabilidad | Registro de historial de estados de pedidos (auditoría) y manejo de errores con códigos HTTP apropiados (400, 401, 403, 409, 500). |
| RNF-13 | Portabilidad | Base de datos desplegable mediante contenedor Docker (MariaDB 10.4). |
| RNF-14 | Disponibilidad | Las integraciones externas (Gmail, Cloudinary) deben aislarse para que su fallo no detenga el funcionamiento principal de la aplicación. |

---

## 5. Priorización de funcionalidades

**Núcleo esencial (prioridad Alta — imprescindible para resolver la problemática):**
1. Autenticación y autorización (RF-01 a RF-12).
2. Gestión de clientes, usuarios, roles y permisos.
3. Catálogo de productos y servicios con imágenes.
4. Reserva de horas y agenda de servicios.
5. Ciclo completo de pedidos (crear, aprobar, confirmar, entregar) con contra-oferta.
6. Notificaciones por correo electrónico.
7. Aviso interno y trazabilidad al cancelar una cita de servicio (RF-49).

**Importante pero postergable (Media):**
- Mantenedores avanzados de catálogos y departamentos.
- Reportes de movimientos de bodega y seguimiento de stock.
- Panel rápido de acciones para el Funcionario (RF-50).

**Secundario / diferido a etapas posteriores (Baja):**
- Pagos en línea y pasarelas de pago.
- Notificaciones **push** externas (las notificaciones web persistentes y la mensajería interna por pedido sí están implementadas: RF-46/RF-47).
- Versión móvil o PWA.
- Módulos de facturación electrónica.

---

## 6. Trazabilidad con los objetivos específicos

| Objetivo específico | Requerimientos que lo cumplen |
|---|---|
| 1. Analizar los procesos y requerimientos de la PYME | Presente documento (secciones 1-2) |
| 2. Diseñar la arquitectura y el modelo de datos relacional | Ver `docs/anexo-b-arquitectura.md` y `docs/anexo-c-modelo-bd.md` |
| 3. Desarrollar los módulos de gestión | RF-13 a RF-40 (usuarios, servicios, reservas, productos, pedidos y abonos), RF-45 a RF-48 (entrega, mensajería y precios históricos) y RF-49 a RF-50 (aviso por cancelación de cita y panel del Funcionario) |
| 4. Implementar autenticación, autorización y validación | RF-01 a RF-12, RNF-01 a RNF-05 |
| 5. Integrar Gmail y Cloudinary | RF-41 a RF-44 |
| 6. Validar mediante pruebas funcionales y técnicas | Casos de prueba asociados a RF críticos (ver plan de pruebas) |

---

## 7. Próximos pasos

- Consolidar los requerimientos con el cliente (validación final de prioridades).
- Definir casos de prueba y criterios de aceptación por requerimiento (ver `docs/casos-de-prueba.md`, ya generado en Fase 2).
- Registrar cambios y versiones de este documento mediante Git/GitHub.
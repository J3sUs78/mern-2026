# MODELOS DE DATOS — STUDIO VALENUR (VERSIÓN SIMPLIFICADA)

**Proyecto:** Studio Valenur — Plataforma Web de Gestión para PYME de Cuidado Personal, Manicura y Repostería

**SGBD:** MySQL/MariaDB 10.4

Versión simplificada de los modelos de datos, lista para presentar. Incluye la **versión aún más amigable** con lenguaje de negocio (sección 4).

---

## 1. Diagrama entidad-relación (simplificado)

```mermaid
erDiagram
    TB_USERS {
        int id_user PK
    }
    TB_ROLES {
        int id_role PK
    }
    TB_PERMISSIONS {
        int id_permission PK
    }
    TB_PRODUCTS {
        int id_prod PK
    }
    TB_ORDERS {
        int id_order PK
    }
    TB_ORDER_STATUS {
        int id_status PK
    }
    TB_ORDER_PRODUCTS {
        int id_order_products PK
    }
    TB_SERVICE_BOOKINGS {
        int id_booking PK
    }
    TB_SERVICE_SCHEDULE {
        int id_schedule PK
    }

    TB_USERS ||--|| TB_ROLES : "tiene"
    TB_ROLES ||--o{ TB_PERMISSIONS : "incluye"
    TB_PRODUCTS ||--o{ TB_ORDER_PRODUCTS : "en pedidos"
    TB_PRODUCTS ||--o{ TB_SERVICE_BOOKINGS : "reserva"
    TB_PRODUCTS ||--o{ TB_SERVICE_SCHEDULE : "agenda"
    TB_ORDERS ||--o{ TB_ORDER_PRODUCTS : "contiene"
    TB_ORDERS ||--o{ TB_SERVICE_BOOKINGS : "genera"
    TB_ORDERS ||--o| TB_ORDER_STATUS : "estado"
```

---

## 2. Entidades del núcleo

| Módulo | Entidades |
|---|---|
| Seguridad | Usuarios, Roles, Permisos |
| Ventas / Pedidos | Pedidos, Detalle de pedidos, Estados de pedido |
| Servicios / Reservas | Productos (servicios), Agenda, Reservas |

---

## 3. Relaciones clave (en palabras)

- Un usuario tiene un rol; un rol tiene permisos.
- Un pedido contiene varios productos y genera reservas de horario.
- Un producto puede estar agendado (slots) y reservado.
- Un pedido tiene un estado que se registra en historial.

---

## 4. Versión aún más amigable — lenguaje de negocio (para no técnicos)

Misma información, redactada con los nombres y conceptos que usa el día a día del estudio. Lista para compartir con clientes, colaboradores o personas del equipo que no trabajan con bases de datos.

### 4.1 Conceptos en lenguaje cotidiano

| Concepto | Nombre técnico | Qué significa en el negocio |
|---|---|---|
| Personas del negocio | `tb_users` | Clientes y miembros del equipo (administradores, bodegueros, funcionarios, revisores). |
| Perfiles de acceso | `tb_roles` / `tb_permissions` | Perfiles que definen qué puede hacer cada persona: ver, crear, editar o aprobar. |
| Servicios / productos | `tb_products` | Lo que se ofrece: manicura, cuidado de manos, cuidado facial, terapias, repostería. |
| Pedidos | `tb_orders` | Solicitud de un servicio hecha por un cliente (o por el equipo). |
| Estados del pedido | `tb_order_status` | Flujo del pedido: Solicitado → Aprobado → Rechazada / Entregada / Cancelada. |
| Agenda de horarios | `tb_service_schedule` | Bloques de tiempo en los que el servicio está disponible. |
| Reservas | `tb_service_bookings` | Horas concretas reservadas por un cliente para un servicio. |

### 4.2 Relaciones en palabras sencillas

- Un **cliente** o el **equipo** realiza un **pedido** de un servicio.
- El pedido avanza por distintos **estados** hasta resolverse.
- Al **aprobar** el pedido se **reserva** un horario del servicio.
- Si el pedido se **rechaza** o **cancela**, la reserva se **libera**.
- Si se **entrega**, se registra el servicio y se actualiza el **stock**.

### 4.3 Ejemplo en lenguaje cotidiano

> **Escenario:** María agenda una manicura. El equipo revisa el pedido, lo aprueba, reserva el horario (viernes 15:00) y, al entregar el servicio, lo registra.

### 4.4 Diagrama entidad-relación (versión amigable)

```mermaid
erDiagram
    PERSONAS ||--o{ PEDIDOS : "realiza"
    PERSONAS ||--o{ RESERVAS : "agenda"
    PEDIDOS ||--o{ RESERVAS : "genera"
    PEDIDOS ||--|| ESTADO_PEDIDO : "estado"
    SERVICIOS ||--o{ PEDIDOS : "incluye"

    PERSONAS {
        int id_persona PK
    }
    PEDIDOS {
        int id_pedido PK
    }
    RESERVAS {
        int id_reserva PK
    }
    ESTADO_PEDIDO {
        int id_estado PK
    }
    SERVICIOS {
        int id_servicio PK
    }
```

---

**Detalle completo:** ver `docs/anexo-c-modelo-bd.md` (diccionario de datos y diagramas completos).

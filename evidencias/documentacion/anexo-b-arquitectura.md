# ANEXO B — ESQUEMA DE ARQUITECTURA DE LA SOLUCIÓN

**Proyecto:** Studio Valenur — Plataforma Web de Gestión para PYME de Cuidado Personal, Manicura y Repostería

Este anexo documenta la arquitectura de la solución implementada, basada en la estructura real del repositorio (`/client` y `/server`).

---

## B.1 Diagrama general de arquitectura

```mermaid
%%{init: {"theme": "base", "themeVariables": {"background": "#ffffff", "lineColor": "#2563eb", "fontColor": "#111827", "textColor": "#111827", "primaryTextColor": "#111827", "edgeLabelBackground": "#dbeafe", "clusterBkg": "#f8fafc", "clusterBorder": "#94a3b8"}}}%%
flowchart TB
    subgraph Usuario["USUARIO (Navegador)"]
        U1["Administrador"]
        U2["Bodeguero<br/>Funcionario<br/>Revisor"]
        U3["Cliente"]
    end

    subgraph Frontend["FRONTEND - React + Vite (puerto 5173)"]
        FW["React 18 SPA - Tailwind + react-router-dom v6"]
        CTX["Context API - Auth, Booking, Category, Depts, Orders, Product, Unit, Users"]
        API["Capas de API Axios - auth, booking, category, department, order, product, roles, unit, users"]
        RUT["Páginas y rutas protegidas por rol"]
    end

    subgraph Backend["BACKEND - API REST Node.js + Express (puerto 3000)"]
        ROUT["Rutas bajo /api - auth, product, order, category, unit, department, roles, booking"]
        MID["Middlewares - validateToken (JWT), hasPermission (RBAC), validateSchema (Zod), fileUpload"]
        SCHE["Schemas de validacion (Zod)"]
        CTL["Controladores - auth, product, order, booking, roles y catalogos"]
        UTIL["Utilidades - jwt.js, cloudinary.js, emailService.js, schedule.js"]
        POOL["Pool de conexiones mysql2"]
    end

    subgraph Datos["DATOS - Base de datos relacional"]
        MDB[("MySQL / MariaDB 10.4 - Docker - bodega_valenur")]
    end

    subgraph Ext["SERVICIOS EXTERNOS"]
        CL["Cloudinary - imagenes de productos y servicios"]
        GM["Gmail + Nodemailer - notificaciones transaccionales"]
    end

    U1 --> FW
    U2 --> FW
    U3 --> FW
    FW --> CTX
    CTX --> API
    API -->|"HTTP / JSON - cookie JWT httpOnly"| ROUT
    ROUT --> MID
    MID --> SCHE
    SCHE --> CTL
    CTL --> UTIL
    CTL --> POOL
    POOL -->|"SQL parametrizado (prepared statements)"| MDB
    CTL -->|"sube / elimina imagenes"| CL
    CTL -->|"envio de correos"| GM
```

---

## B.2 Diagrama de capas (separación de responsabilidades)

```mermaid
%%{init: {"theme": "base", "themeVariables": {"background": "#ffffff", "lineColor": "#2563eb", "fontColor": "#111827", "textColor": "#111827", "primaryTextColor": "#111827", "edgeLabelBackground": "#dbeafe", "clusterBkg": "#f8fafc", "clusterBorder": "#94a3b8"}}}%%
flowchart LR
    subgraph Capa_Presentacion["Capa de Presentación"]
        P1["Componentes React (JSX) - Sidebar, Navbar, Dashboards"]
        P2["Context API + Axios"]
    end

    subgraph Capa_Logica["Capa de Lógica de Negocio"]
        L1["Controladores"]
        L2["Reglas: estados de pedido, reserva de horas, contra-oferta"]
        L3["Utilidades: agenda, correo, imagenes"]
    end

    subgraph Capa_Acceso_Datos["Capa de Acceso a Datos"]
        D1["Pool mysql2 - prepared statements"]
        D2["Consultas SQL parametrizadas"]
    end

    subgraph Ext_Serv["Servicios externos"]
        E1["Cloudinary"]
        E2["Gmail"]
    end

    Capa_Presentacion -->|"API REST (JSON)"| Capa_Logica
    Capa_Logica -->|"DML / consultas"| Capa_Acceso_Datos
    Capa_Logica -->|"integración"| Ext_Serv
```

---

## B.3 Flujo de una solicitud con autenticación y autorización

```mermaid
%%{init: {"theme": "base", "themeVariables": {"background": "#ffffff", "actorBkg": "#eff6ff", "actorBorder": "#2563eb", "actorTextColor": "#111827", "signalColor": "#2563eb", "signalTextColor": "#6b7280", "activationBkgColor": "#dbeafe", "activationBorderColor": "#2563eb"}}}%%
sequenceDiagram
    participant C as "Cliente (React)"
    participant R as "Router Express /api"
    participant M as "Middlewares"
    participant CT as "Controlador"
    participant DB as "MySQL (Docker)"

    C->>R: POST /api/orders (JSON + cookie JWT)
    R->>M: authRequired - valida JWT
    M-->>R: 401/403 si el token falta o es inválido
    R->>M: validateSchema (Zod)
    M-->>R: 400 si el cuerpo no cumple el schema
    R->>M: hasPermission (RBAC)
    M-->>R: 403 si el rol no tiene el permiso
    R->>CT: createOrder()
    CT->>DB: INSERT tb_orders y tb_order_products - transacción
    CT->>DB: reserva de hora - tb_service_bookings
    CT->>C: 200 - respuesta JSON
```

---

## B.4 Descripción de los componentes

### B.4.1 Frontend (React + Vite, puerto 5173)

| Componente | Descripción |
|---|---|
| **SPA React 18 + Vite** | Interfaz de usuario de una sola página, construida con Tailwind CSS. |
| **react-router-dom v6** | Enrutamiento del lado del cliente; `ProtectedRoute` valida autenticación y restringe rutas según el rol del usuario (`roleOptions`). |
| **Context API** | Estado global separado por dominio: `AuthContext`, `BookingContext`, `CategoryContext`, `DeptsContext`, `OrdersContext`, `ProductContext`, `UnitContext`, `UsersContext`. |
| **Capas Axios** | Módulos centralizados por recurso en `client/src/api/`: `auth.js`, `booking.js`, `category.js`, `department.js`, `order.js`, `product.js`, `roles.js`, `unit.js`, `users.js`. |
| **Páginas** | `AuthPages` (Login, Registro de cliente, Recuperación de contraseña, Perfil), `Products` (Productos, Categorías, Unidades, Departamentos), `OrdersPages`, `Processes` (Autorizar pedidos, Confirmar pedidos, Movimientos de bodega), `Administration` (Usuarios, Roles y permisos, Agenda de servicios), `HomePage`. |
| **Autenticación** | JWT almacenado en cookie `httpOnly`; el token viaja en cada petición (credentials: true). |

### B.4.2 Backend (Node.js + Express, puerto 3000)

| Componente | Descripción |
|---|---|
| **Rutas (`/server/routes`)** | Definen los endpoints de la API REST bajo `/api`, agregando los middlewares en orden: autenticación → validación de schema → autorización por permiso → controlador. |
| **Middlewares** | `validateToken.js` (verifica y decodifica el JWT), `roleMiddleware.js` (consulta permisos activos del rol y valida `hasPermission` / `hasAnyPermission`), `validator.middleware.js` (ejecuta schemas Zod sobre el cuerpo de la solicitud). |
| **Schemas (Zod)** | Definen y validan datos de entrada: `auth`, `booking`, `category`, `dept`, `order`, `product`, `unit`. |
| **Controladores** | Implementan la lógica de negocio. Destaca `order.controller.js`, que gestiona el flujo de pedidos con transacciones, estados, reserva de horas y contra-oferta. |
| **Utilidades** | `jwt.js` (firma/verificación de tokens), `schedule.js` (reglas de reserva/liberación de horas), `cloudinary.js` (subida/eliminación de imágenes), `emailService.js` (plantillas HTML de correos vía Nodemailer). |
| **Conexión a datos** | `db.js` crea un pool `mysql2/promise` con `timezone: 'Z'` para normalizar horas UTC/America-Santiago. |
| **Configuración** | `config.js` lee las variables de entorno; `index.js` monta CORS (origen `http://localhost:5173`), `express.json()`, `cookie-parser`, `morgan` y las rutas. |

### B.4.3 Base de datos (MySQL/MariaDB 10.4, Docker)

| Componente | Descripción |
|---|---|
| **Contenedor `bodega-db`** | Definido en `docker-compose.yml`; MariaDB 10.4, base de datos `bodega_valenur`, puerto 3306, volumen persistente `mariadb_data`. |
| **Acceso** | Únicamente a través del backend mediante consultas SQL parametrizadas (prepared statements), lo que previene SQL Injection. |

### B.4.4 Servicios externos

| Servicio | Uso en la solución |
|---|---|
| **Cloudinary** | Almacenamiento y entrega de imágenes de productos/servicios. El backend sube el archivo (límite 2 MB, `express-fileupload`) y guarda la URL en `tb_products.image_url`. |
| **Gmail (Nodemailer)** | Envío de correos transaccionales: recuperación de contraseña, notificación de estados de pedido (Solicitada, Aprobada, Rechazada, En confirmación, Entregada, Cancelada), detalle de reservas de horas y confirmación de contra-oferta. |

---

## B.5 Mecanismos de seguridad implementados

| Capa | Mecanismo |
|---|---|
| Autenticación | Contraseñas con `bcryptjs`; JWT firmado (`TOKEN_SECRET`) en cookie `httpOnly`. |
| Autorización | RBAC: permisos por rol en `tb_roles`/`tb_permissions`/`tb_role_permissions`; middlewares `hasPermission` en cada ruta protegida y control de rutas por rol en el frontend. |
| Validación de entradas | Schemas Zod aplicados como middleware antes del controlador (evita datos malformados). |
| Prevención SQL Injection | Consultas parametrizadas con `mysql2` (prepared statements). |
| Recuperación de contraseña | Token de restablecimiento con expiración (`reset_token`, `reset_token_expiry`). |
| CORS | Origen restringido a `http://localhost:5173` con `credentials: true`. |
| Manejo de consistencia | Transacciones y claves únicas (índice único en horarios y reservas) para evitar dobles reservas. |

---

## B.6 Tabla de módulos y endpoints principales

| Módulo | Endpoint | Permiso requerido | Función principal |
|---|---|---|---|
| Autenticación | `POST /api/register-client` | Público | Autorregistro de clientes (RUT opcional) |
| Autenticación | `POST /api/login` / `POST /api/logout` | Público | Inicio/cierre de sesión |
| Autenticación | `POST /api/forgot-password` / `POST /api/reset-password` | Público | Recuperación de contraseña |
| Usuarios | `GET/PUT /api/users*` | `user:view/update/delete` | Gestión de usuarios (CRUD) |
| Productos | `GET/POST/PUT /api/products` | `product:*` | Gestión de productos y servicios |
| Stock | `POST /api/warehouse/update-stock` | `product:update` | Actualización de stock |
| Pedidos | `POST /api/orders`, `GET /api/orders` | `order:create/view` | Creación y listado de pedidos |
| Pedidos | `PATCH /api/orders/:id/status` | `order:approve` | Aprobar/rechazar pedido (revisor) |
| Pedidos | `PATCH /api/orders/:id/confirm` | `order:confirm` | Confirmación de entrega |
| Pedidos | `PATCH /api/orders/:id/client-confirm` | `order:view` | Cliente confirma/descarta líneas (contra-oferta) |
| Pedidos | `PATCH /api/orders/:id/hours` | `order:approve` | Revisor re-propone horas de servicio |
| Agenda | `GET /api/services/:id/availability` | `product:view` | Horas disponibles de un servicio |
| Agenda | `GET/POST/PUT/DELETE /api/schedule` | `schedule:manage` | Programación semanal de la agenda |
| Agenda | `GET /api/bookings` | `schedule:manage` | Listado de reservas |
| Roles | `GET /api/roles` (authRequired); `POST /api/roles`, `PATCH /api/roles/:roleId`, `POST/PUT /api/roles/:roleId/permissions` | `roles:manage` | Alta, edición, baja lógica y permisos de roles |
| Catálogos | `GET/POST/PUT /api/categories`, `/units`, `/departments` | catálogo:* | Mantenedores de categorías, unidades y departamentos |
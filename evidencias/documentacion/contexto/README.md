# Contexto del proyecto — Studio Valenur

Carpeta de contexto para agentes/IA y desarrolladores: un archivo por pieza de arquitectura y por funcionalidad. Todo está derivado del código real del repositorio.

**Proyecto:** plataforma web de gestión para PYME de cuidado personal, manicura y repostería.
**Stack:** React 18 + Vite (puerto 5173) · Node.js/Express (puerto 3000) · MySQL/MariaDB 10.4 en Docker (3306) · Cloudinary · Gmail/Nodemailer · WhatsApp Business Cloud API (Meta).
**Estructura:** monorepo pnpm (`server/` en raíz, `client/` como workspace).

## Cómo usar esta carpeta

- ¿Necesitas entender **cómo está armado** el sistema? → `arquitectura/`.
- ¿Necesitas entender **qué hace una funcionalidad**? → `funcionalidades/`.
- ¿Vas a tocar código? → revisa también `deuda-tecnica.md` (bugs conocidos y riesgos).

## Índice

### Arquitectura (piezas del sistema)

| Archivo | Contenido |
|---|---|
| [arquitectura/01-vista-general.md](arquitectura/01-vista-general.md) | Stack, monorepo, puertos, capas y flujo de una petición |
| [arquitectura/02-backend-express.md](arquitectura/02-backend-express.md) | API REST: `server/`, rutas, middlewares, controladores, pool MySQL |
| [arquitectura/03-frontend-react.md](arquitectura/03-frontend-react.md) | SPA React: rutas, Context API, capa Axios, estructura de carpetas |
| [arquitectura/04-base-de-datos.md](arquitectura/04-base-de-datos.md) | Esquema MariaDB en Docker, tablas, claves únicas, migraciones, zonas horarias |
| [arquitectura/05-autenticacion-autorizacion.md](arquitectura/05-autenticacion-autorizacion.md) | JWT en cookie httpOnly, bcrypt, RBAC (`hasPermission`), guard de rutas |
| [arquitectura/06-validacion-y-schemas.md](arquitectura/06-validacion-y-schemas.md) | Schemas Zod compartidos cliente/servidor y utilidades de sanitización |
| [arquitectura/07-servicios-externos.md](arquitectura/07-servicios-externos.md) | Cloudinary (imágenes), Gmail/Nodemailer (correos) y WhatsApp Business Cloud API, aislamiento de fallos |
| [arquitectura/08-infraestructura-y-configuracion.md](arquitectura/08-infraestructura-y-configuracion.md) | Docker Compose, variables `.env`, scripts, workspaces, Git/GitHub |

### Funcionalidades (módulos de negocio)

| Archivo | Contenido |
|---|---|
| [funcionalidades/01-autenticacion-y-sesion.md](funcionalidades/01-autenticacion-y-sesion.md) | Login, logout, verify, autorregistro de clientes, recuperación de contraseña |
| [funcionalidades/02-usuarios-y-perfiles.md](funcionalidades/02-usuarios-y-perfiles.md) | CRUD de usuarios, alta de funcionarios, activar/desactivar, perfil |
| [funcionalidades/03-roles-y-permisos.md](funcionalidades/03-roles-y-permisos.md) | RBAC: roles, permisos granulares, asignación por rol |
| [funcionalidades/04-catalogos.md](funcionalidades/04-catalogos.md) | Categorías, unidades y departamentos (mantenedores) |
| [funcionalidades/05-productos-y-servicios.md](funcionalidades/05-productos-y-servicios.md) | CRUD de productos/servicios, imágenes, `allows_booking`, stock |
| [funcionalidades/06-pedidos.md](funcionalidades/06-pedidos.md) | Ciclo completo de pedidos: estados, aprobación, contra-oferta, entrega |
| [funcionalidades/07-agenda-y-reservas.md](funcionalidades/07-agenda-y-reservas.md) | Programación semanal, disponibilidad de horas, reservas y liberación |
| [funcionalidades/08-bodega-y-stock.md](funcionalidades/08-bodega-y-stock.md) | Movimientos de bodega (agregar/descontar/inventario) e historial |
| [funcionalidades/09-notificaciones-y-correo.md](funcionalidades/09-notificaciones-y-correo.md) | Campana de notificaciones, badges, correos transaccionales y recordatorios |
| [funcionalidades/10-dashboards-y-navegacion.md](funcionalidades/10-dashboards-y-navegacion.md) | Dashboards por rol, Sidebar, Navbar, colores/estados de pedidos |

### Notas transversales

| Archivo | Contenido |
|---|---|
| [deuda-tecnica.md](deuda-tecnica.md) | Bugs funcionales, riesgos de seguridad, rendimiento y limpieza detectados |

## Documentación oficial del proyecto (fuera de esta carpeta)

- `docs/requerimientos.md` — requerimientos funcionales/no funcionales (RF/RN/RNF).
- `docs/anexo-b-arquitectura.md` — diagramas de arquitectura (Mermaid).
- `docs/anexo-c-modelo-bd.md` — diccionario de datos completo.
- `docs/informe-tecnico-fase1.md` — informe técnico del Proyecto APT.

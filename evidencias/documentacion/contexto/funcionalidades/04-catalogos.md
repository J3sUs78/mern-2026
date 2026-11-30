# Funcionalidad — Catálogos (categorías, unidades, departamentos)

**RF asociados:** RF-14 a RF-16 · **Código:** `server/controllers/{category,unit,department}.controller.js`, `client/src/pages/Products/`, `client/src/context/{Category,Unit,Depts}Context.jsx`

## Patrón común (los tres mantenedores)

- CRUD completo con **baja lógica** (`is_active`) y activación por PATCH.
- Permiso por recurso: `category:view/create/update/delete`, `unit:*`, `department:*`.
- Validación Zod en POST/PUT (`categorySchema`, `unitSchema`, `departmentSchema`): solo letras Unicode + espacios, largos 3-100.
- Nombre formateado con mayúscula inicial al crear.
- Unicidad de nombre: duplicado activo → 409/400; duplicado **desactivado** → lo reactiva y responde 200.
- `ER_DUP_ENTRY` se traduce a 409.

## Endpoints

| Recurso | Endpoints |
|---|---|
| Categorías | `GET /api/categories`, `GET /api/categories/:id`, `POST`, `PUT /:id`, `PATCH /:id` (baja), `PATCH /activate/:id` |
| Unidades | `GET /api/units`, `GET /api/units/:id`, `POST`, `PUT /:id`, `PATCH /:id`, `PATCH /activate/:id` |
| Departamentos | `GET /api/departments`, `GET /api/departments/:id`, `POST`, `PUT /:id`, `PATCH /:id`, `PATCH /activate/:id` |

## Datos de siembra

- **Categorías:** Depilación Estética, Cuidado de Manos, Cuidado Facial, Terapias de Relajación.
- **Unidades:** Paquete, Sesión, Kit, Botella, Caja, Bolsa, Unidad.
- **Departamentos:** Administración, Recepción, Spa y Terapias, **Clientes Externos** (clave: el autorregistro de clientes y los pedidos sin departamento usan este; ver `auth.controller.js:12`).

## Relaciones

- `tb_products.category_id` → `tb_categories` (1:N); `tb_products.unit_id` → `tb_units` (1:N).
- `tb_user_departments` es la relación N:M usuario ↔ departamento.
- `tb_orders.department_id` → `tb_departments` (departamento solicitante del pedido).

## Frontend

| Ruta | Página | Componentes |
|---|---|---|
| `/categories` | `pages/Products/CategoryPage.jsx` | `Categories/CategoryForm.jsx` + `CategoryList.jsx` |
| `/units` | `pages/Products/UnitsPage.jsx` | `Units/UnitForm.jsx` + `UnitsList.jsx` |
| `/departments` | `pages/Products/DepartmentsPage.jsx` | `Departments/DeptsForm.jsx` + `DeptsList.jsx` |

- Formularios con `react-hook-form` + `zodResolver` importando los schemas de `server/schemas/`.
- Contextos: `CategoryContext`, `UnitContext`, `DeptsContext` (patrón idéntico: CRUD + `success`/`errors` con auto-limpieza).

## Notas

- Departamentos se asignan a usuarios en el alta/edición de usuarios (no hay pantalla propia de asignación).
- Para el rol Cliente, el departamento del pedido se resuelve automáticamente como "Clientes Externos".

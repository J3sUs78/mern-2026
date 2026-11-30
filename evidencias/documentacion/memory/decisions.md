# Decisiones técnicas

Registro append-only. Formato: `D-NNN — fecha — título`, luego contexto, decisión y consecuencias.
No edites entradas pasadas; si algo se revierte, agrega una entrada nueva.

---

## D-001 — 2026-11-13 — `AGENTS.md` como fuente única de instrucciones

**Contexto:** OpenCode usa `AGENTS.md`; Claude Code usa `CLAUDE.md`. Mantener dos documentos divergía.

**Decisión:** `AGENTS.md` contiene las instrucciones canónicas. `CLAUDE.md` solo importa
`@AGENTS.md` y agrega notas específicas de Claude Code.

**Consecuencias:** Cualquier cambio de convenciones se hace en `AGENTS.md`. No ejecutar `/init`
para regenerarlo.

---

## D-002 — 2026-11-13 — Skills compartidas en `.claude/skills/`

**Contexto:** OpenCode descubre `.opencode/skills` y, por compatibilidad, `.claude/skills`.
Claude Code solo descubre `.claude/skills`.

**Decisión:** Las skills viven únicamente en `.claude/skills/<id>/SKILL.md` para evitar duplicación
y deriva. Los agentes sí se duplican porque cada herramienta usa un formato/frontmatter distinto.

**Consecuencias:** Si se migra a otra herramienta que no lea `.claude/skills`, habrá que enlazar o
copiar las skills.

---

## D-003 — 2026-11-13 — Memoria basada en archivos, sin servidor MCP

**Contexto:** Se pidió memoria persistente compatible con OpenCode y Claude Code.

**Decisión:** Usar `docs/memory/` versionado (`state.md`, `decisions.md`, `gotchas.md`, `archive/`)
en lugar de un MCP de memoria o un plugin de terceros.

**Consecuencias:** Funciona sin red ni dependencias, es auditable y compartida por el equipo.
`state.md` se inyecta en OpenCode vía `instructions` y en Claude vía `CLAUDE.md`. Requiere disciplina
para actualizarlo; los comandos `/remember` y la skill `project-memory` lo facilitan.

---

## D-004 — 2026-11-13 — Subagentes por dominio

**Contexto:** El repo tiene áreas bien separadas (backend Express, frontend React, SQL, docs) y
varios bugs conocidos que se repiten.

**Decisión:** Definir cinco subagentes (`backend-api`, `frontend-react`, `database-sql`,
`qa-reviewer`, `docs-writer`) con permisos acotados. `qa-reviewer` es read-only.

**Consecuencias:** Las tareas se delegan con menos contexto contaminado. Los prompts deben
actualizarse si cambian las convenciones; ambos formatos (`.opencode/agents` y `.claude/agents`)
deben mantenerse alineados.

---

## D-005 — 2026-11-13 — No arrastrar el baseline de lint

**Contexto:** `pnpm --prefix client run lint` termina con ~108 errores preexistentes.

**Decisión:** No corregir todo el baseline como parte de tareas funcionales. Solo evitar errores
nuevos; una limpieza masiva requiere una tarea dedicada.

**Consecuencias:** El lint no puede usarse como gate absoluto. En verificación, comparar el número
de errores antes/después del cambio.

---

## D-006 — 2026-11-13 — `db_bodega.sql` autocontenido; migraciones solo históricas

**Contexto:** El esquema se construyó sumando migraciones (`db_migracion_*.sql`,
`server/migrations/003_*`) que no son idempotentes (`ALTER TABLE ADD COLUMN`, `DROP INDEX`,
`CREATE INDEX`/`CREATE TRIGGER` sin guardas). La documentación seguía indicando aplicarlas después
del dump, lo que rompía cualquier instalación limpia y dejaba al rol Cliente sin permisos.

**Decisión:** `db_bodega.sql` es la única fuente para una base nueva (19 tablas, siembra, índices y
triggers consolidados). Las migraciones existentes se conservan solo para bases creadas antes del
cambio y no se re-ejecutan. Las migraciones nuevas deben ser idempotentes, como
`server/migrations/004_permisos_rol_cliente.sql` (`INSERT IGNORE`).

**Consecuencias:** Toda modificación de esquema debe reflejarse también en el dump y en
`docs/anexo-c-modelo-bd.md`. Cualquier seed nuevo (por ejemplo permisos por rol) debe entrar en el
dump **y** en una migración idempotente para bases existentes. La instalación documentada es
`docker compose up -d` → importar solo `db_bodega.sql`.

---

## D-007 — 2026-11-13 — Renombre de marca y base de datos: `valerinur` → `valenur`

**Contexto:** El repositorio mezclaba dos grafías. El frontend, el servicio de correo y `.env`
(`DB_DATABASE=bodega_valenur`) ya usaban `Valenur` / `bodega_valenur`, mientras que el dump,
`docker-compose.yml`, los agentes y la documentación seguían con `valerinur`. Esa divergencia hacía que
una instalación limpia creara una base distinta de la que consumía la API.

**Decisión:** Se reemplaza `valerinur` por `valenur` en todo el repositorio (preservando mayúsculas y
minúsculas), incluido el identificador de base de datos `bodega_valenur`. No se toca el nombre del
directorio del repo (`mern-valerin`).

**Consecuencias:** Las bases locales creadas antes del cambio siguen llamándose `bodega_valerinur`.
MariaDB 10.4 no soporta renombrar bases: hay que recrear el volumen (`docker compose down -v` +
`up -d`) e importar `db_bodega.sql`, o volcar/restaurar en una base nueva. La grafía canónica es
**Studio Valenur** / `bodega_valenur`.

---

## D-008 — 2026-11-13 — Panel de métricas del negocio (permiso `report:view`)

**Contexto:** El sistema no tenía ninguna vista agregada: los tableros existentes (`Dashboard/*`)
calculan contadores en el cliente a partir de listas completas (pedidos, usuarios, productos), lo
que no sirve para ticket promedio, ocupación de agenda ni márgenes. Tampoco existía un estado de
pago en pedidos, así que la métrica "aprobado sin cobrar" no era posible.

**Decisión:** Endpoint único de solo lectura `GET /api/reports/summary?days=...` con permiso nuevo
`report:view` (id 30, asignado a Administrador en el dump + migración idempotente 005) y página
`/reports` con selector de rango. Las métricas se agregan en SQL y la ocupación se calcula en Node,
porque depende de la programación semanal. El rango se calcula en hora local y se envía como
instante UTC (el contenedor MariaDB guarda UTC).

**Consecuencias:** Se agregó el permiso 30 al dump (70 filas en `tb_role_permissions`, 30 permisos);
otros roles lo reciben desde `roles-tools` sin cambios de código. El valor entregado usa el
`price_clp` actual porque el esquema no guarda precio histórico por línea: si se requiere exactitud
contable hay que agregar precio por línea al pedido. Queda pendiente el estado de pago para medir
cuentas por cobrar.

---

## D-009 — 2026-11-13 — Abono manual para reservas confirmadas

**Contexto:** Las reservas no distinguían el monto a abonar ni su recepción. Se necesitaba habilitar
el pago fuera de línea sin integrar una pasarela, con trazabilidad para el equipo y visibilidad para
la clienta.

**Decisión:** Calcular un abono configurable sobre el precio del servicio (30% por defecto, mínimo
CLP 1.000 y redondeo a centenas), con vencimiento a 24 horas por defecto. El estado `Vencido` se
deriva de la fecha límite sin persistirlo ni cancelar la cita automáticamente. El personal puede
registrar una sola vez el abono completo, método, nota, usuario y fecha mediante una operación
transaccional protegida por `schedule:manage`; la clienta ve el monto, estado y plazo en sus pedidos.

**Consecuencias:** El flujo no admite pagos parciales ni procesa cobros; el equipo confirma
manualmente transferencia, efectivo u otro medio. Los cambios de esquema están en el dump y en la
migración idempotente `006_abono_reservas.sql` para bases existentes.

## D-010 — 2026-11-16 — Visibilidad de productos separada de eliminación

**Contexto:** El personal necesita activar u ocultar productos del catálogo público al editarlos.
La ruta de desactivación existente exige `product:delete` y también elimina la imagen del producto.

**Decisión:** Agregar una ruta de visibilidad protegida por `product:update` que solo actualiza
`is_active`; el catálogo público ya filtra por ese campo. Mantener aparte el flujo legado de
eliminación para no cambiar su permiso ni su comportamiento.

**Consecuencias:** No requiere cambios de esquema; las imágenes se conservan al ocultar o volver
a publicar un producto.

## D-011 — 2026-11-17 — Resumen del inicio derivado de pedidos actuales

**Contexto:** El dashboard combinaba conteos guardados en el objeto de usuario de la sesión con
pedidos recientes consultados al entrar a la página, por lo que estados nuevos como una cancelación
podían no reflejarse correctamente.

**Decisión:** Calcular tarjetas y distribución desde la lista actual que devuelve `getUserOrders`,
incluyendo los estados `Cancelada` y `En confirmación`.

**Consecuencias:** El total y el gráfico comparten fuente de datos y se actualizan con los pedidos
recargados al abrir el inicio; no requiere cambios de API ni de base de datos.

## D-012 — 2026-11-17 — Edición propia separada de administración de usuarios

**Contexto:** El formulario de perfil reutilizaba `PUT /users/:id`, que combina edición de datos con
administración de cuentas. Dar a un cliente o al personal acceso a esa ruta podría permitir cambios
sobre otros usuarios o atributos administrativos.

**Decisión:** Crear `PATCH /users/me/profile` con `profile:update`, que deriva la identidad de
`req.user` y acepta solo nombre y RUT; el correo se solicita en un endpoint separado y solo cambia
después de confirmar un enlace enviado a la nueva dirección. Asignar `profile:update` a todos los
roles y mantener `user:update` activo solo para Administrador.

**Consecuencias:** Se agrega `pending_email` y la migración idempotente
`server/migrations/007_perfil_propio_seguro.sql`. El formulario de perfil deja de editar rol o
departamentos; otros roles pueden usar sus propios datos sin acceder a gestión de cuentas ajenas.

---

## D-013 — 2026-11-18 — Auditoría de título sobre base scratch y cierre de riesgos cortos

**Contexto:** Había que ejecutar y documentar los 19 casos de prueba sin tocar la base de desarrollo,
regenerar el anexo Git con datos reales y cerrar los riesgos de `is_active`, logs de reset,
`updateStock` y enumeración en `forgot-password`.

**Decisión:** Crear `bodega_valenur_qa` desde `db_bodega.sql` (nombre sustituido con `sed`) y levantar
la API con `DB_DATABASE=bodega_valenur_qa`; CP-18 usa una segunda API en `:3001` con SMTP/Cloudinary
inválidos. La autoría Git se documenta con una sola identidad real y la acreditación del informe se
explica como evidencia documental, sin inventar commits ni trailers. Un fallo de SMTP en
`forgot-password` se envuelve en `try/catch` para que la respuesta siga siendo 200 idéntica y no
reintroduzca enumeración.

**Consecuencias:** Los 19 casos quedan registrados en `docs/casos-de-prueba.md` §7 (CP-14 fallido por
DT-24); deuda técnica y funcionalidad de autenticación actualizadas. Quedan abiertos DT-18, DT-23 y
DT-24. La base scratch sigue disponible; la base de desarrollo no se modificó.

---

## D-014 — 2026-11-18 — Documentos vivos alineados con la auditoría

**Contexto:** Después de la auditoría, `docs/backlog.md`, `docs/sprint-board.md`, los índices de
`docs/.context/`, `docs/presentacion.md` y el Anexo D conservaban estados
«Pendiente», cifras de 23/83 commits, 30 permisos y la expresión «contexto académico individual»,
en contradicción con los 19 casos ejecutados, el commit `6ef4886` y la acreditación a dos
estudiantes.

**Decisión:** Actualizar documentación viva y de gestión: estados reales de Fase 3, metodología
académica con dos estudiantes, 31 permisos con conteos verificados (29/19/10/10/4) y cifras Git
reales (84 en `main`, 119 con `--all`, worktree limpio). Los informes históricos de Fase 1 y Fase 2
se dejan intactos como entregables de su momento; la discrepancia de autoría Git sigue explicada en
el Anexo D. No se crea un documento paralelo de Scrum/Kanban porque `sprint-board.md` ya cumple ese
rol.

**Consecuencias:** El tablero distingue deuda abierta (DT-24, DT-18, DT-23, DT-06) de trabajo
completado; los índices corrigen el registro de clientes inactivos, el endpoint
`/resend-verification`, el abono de reservas y el módulo de reportes. Los cambios quedan sin
commitear ni hacer push, a la espera de revisión.

---

## D-015 — 2026-11-21 — Contexto verificado contra código y Git real

**Contexto:** Los índices `.context` describían permisos y flujos que el código ya no tiene;
`docs/ANEXO_D_Evidencias_Control_Versiones.md` y `docs/presentacion.md` citaban el HEAD anterior
(`6ef4886`, 84/119 commits) y la memoria afirmaba que ese trabajo seguía sin commitear. Además,
`--all` suma 35 checkpoints de `refs/agents/*` que no son historia del proyecto, y el documento de
historias de usuario tenía 42 puntos en la épica 5 cuando sus historias suman 44.

**Decisión:** Actualizar documentación viva y memoria con el estado verificado: 85 commits en
`HEAD` y 120 en `--all` (explicando los checkpoints), `origin/deploy/titulacion-vercel-vps` como
ancestro de `main`, correcciones de permisos/rutas/flujo contra `client/src` y `server/`, RF
canónico RF-41–RF-44 y puntos de épica cuadrados. D-014 se conserva como registro histórico.

**Consecuencias:** Las cifras académicas deben tomarse de `git rev-list --count HEAD`; `--all` es
solo un dato técnico. Los archivos de documentación siguen sin commitear: no se ejecutó `commit`
ni `push` en esta sesión. El código no cambió.

---

## D-016 — 2026-11-21 — Total estimado del pedido calculado en el cliente

**Contexto:** El formulario "Nuevo pedido" mostraba cantidades y horarios, pero ningún monto:
`price_clp` llegaba en el catálogo y solo se usaba en el servidor para calcular abonos. Guardar un
total implicaría migrar `tb_order_products` (hoy no persiste precio por línea) y el schema Zod
de creación descarta cualquier campo `total` que envíe el cliente.

**Decisión:** Calcular el monto en `FormOrder.jsx` con un `useMemo` sobre las líneas agregadas,
guardando `price_clp` como snapshot por línea, y mostrarlo como "Total estimado" en el resumen
previo al envío, con subtotal por fila. Los artículos sin precio se excluyen del monto y se avisa
por separado. Centralizar el formato CLP en `client/src/utils/formatPrice.js`.

**Consecuencias:** Es un estimado no vinculante: usa precios vigentes, no incluye abonos y el
equipo puede ajustar cantidades al aprobar. No se tocó BD, schema ni controladores. Si mañana se
requiere un total auditable, habrá que persistir precio por línea con migración idempotente.

---

## D-017 — 2026-11-21 — Total estimado en el listado "Mis pedidos"

**Contexto:** Tras enviar la solicitud, el listado mostraba cantidades y estados pero ningún monto.
`getUserOrders` ya hace JOIN con `tb_products`, pero no seleccionaba `price_clp`, así que el
cliente no tenía con qué calcularlo.

**Decisión:** Exponer `price_clp` por producto en `GET /api/user/orders` (cambio aditivo y de solo
lectura, sin migración ni Zod) y calcular el monto en `OrderList.jsx` con el mismo criterio del
formulario: precio vigente × cantidad solicitada, una cita por servicio. Los artículos sin precio
se marcan como «+ por consultar». Se reutiliza `formatClp` de `utils/formatPrice.js`.

**Consecuencias:** El mismo número aparece antes y después del envío. Sigue siendo un estimado no
vinculante (precios vigentes, sin abonos, sujeto a la aprobación), por eso se muestra con tooltip
explicativo. El contrato quedó registrado en `docs/.context/proyecto-indice.md`.

---

## D-018 — 2026-11-22 — Avisos internos de pedido por buzón designado (sin correo masivo)

**Contexto:** `notifyStaff` enviaba correo a **todos** los usuarios activos de los roles `[1,4]` al crear
un pedido y de `[1,2]` al aprobarlo, sin consultar permisos ni distinguir quién debía actuar. Además,
el Administrador no tiene `order:approve` ni `order:confirm` en la siembra, así que recibía avisos de
acciones que no puede ejecutar. No existía ningún lugar para configurar un destinatario puntual.

**Decisión:** Crear `tb_order_email_recipients` (20.ª tabla; migración idempotente 008) con un buzón
designado por `action_code`, más `role_id`/`permission_name` como referencia del área responsable.
`notifyOrderRecipients` consulta solo las filas activas de esa acción, deduplica direcciones, omite al
emisor y envía con `sendGenericOrderEmail`; `notifyStaff` desaparece. El catálogo de 9 acciones vive en
`server/utils/orderNotificationActions.js` y se dispara tras el commit en creación, aprobación,
rechazo, contraoferta, confirmación del cliente, reposición de horas, entrega y cancelación. El panel
`/notification-recipients` (permiso `roles:manage`, solo Admin) permite alta, edición, desactivación y
reactivación; el borrado es lógico. El correo al cliente no cambia.

**Consecuencias:** Un fallo SMTP o de BD en el aviso interno se registra pero nunca revierte la
operación del pedido. Los buzones sembrados (`revisor@`, `bodegero@`, `funcionario@example.com`) son
placeholders: hay que reemplazarlos en producción desde el panel. Las notificaciones in-app siguen
calculándose por rol (no hay tabla de notificaciones). No se creó un permiso nuevo ni se cambiaron los
permisos de pedidos; la configuración de destinatarios no sustituye a la autorización en la API.
Queda sin aviso interno la cancelación de una sola cita de servicio (`cancelClientServiceBooking`),
porque no cambia el estado del pedido.

---

## D-019 — 2026-11-22 — Designación de buzones desde usuarios del sistema y permisos legibles

**Contexto:** El panel pedía escribir a mano nombre, correo, rol y un código como `order:approve`.
Era incómodo y poco claro para quien administra los avisos.

**Decisión:** Agregar `GET /api/notification-recipients/available-users` (solo `roles:manage`) que
devuelve usuarios con `id_user`, nombre, correo, estado, rol y los permisos de pedido activos de ese
rol, más `{ name, label }` con las descripciones de `tb_permissions`. No expone hash, RUT ni teléfono.
El formulario ofrece un buscador por nombre/correo/rol y filtros por rol y permiso; al elegir un
usuario se completan los campos y se sugiere el permiso que ese rol realmente tiene activo para la
acción. Se mantiene la opción de escribir un correo personalizado. Toda la UI (formulario, tarjetas,
filtros) muestra la descripción del permiso; el código queda como tooltip/valor interno.

**Consecuencias:** No cambia el contrato de alta/edición ni las validaciones del backend: el rol
seguía teniendo que poseer el permiso indicado. Los usuarios inactivos aparecen marcados como tales y
pueden filtrarse; el administrador decide igualmente si los designa. El formulario se presenta como
modal centrado (fondo oscuro, cierre con Escape/clic fuera, cabecera fija, scroll interno, `max-w-3xl`
y columnas en `md`) para que "Agregar" funcione desde cualquier tarjeta sin volver arriba; los avisos
son un toast flotante visible aunque la página esté desplazada. Build y lint sin cambios frente al
baseline; endpoint verificado con 401/403 y alta 201.

---

## D-020 — 2026-11-22 — Entrega parcial, hilo por pedido y precios congelados

**Contexto:** Un pedido puede incluir productos y una cita futura. El flujo previo sólo acumulaba
`delivered_quantity` desde `confirmOrder`, sin fecha/hora propia ni responsable por evento, no
permitía dejar productos listos antes de la cita, no había comunicación escrita por pedido (sólo
correos unidireccionales) y el precio mostrado se leía en vivo desde `tb_products`, así que el
historial cambiaba al editar el catálogo.

**Decisión:** Migración 009 con permiso `order:deliver` (roles 1/2/3), `unit_price_clp` por línea
(congelado al crear/editar, con backfill desde el catálogo), `ready_at`/`ready_by` y `delivered_at`,
más cuatro tablas: entregas + ítems, mensajes y notificaciones persistentes. "Listo para retiro" es un
estado **derivado** de `ready_at`, no un `order_status` nuevo, para no reescribir la máquina de
estados. `PATCH /orders/:id/ready` y `/delivery` son transaccionales: descuento de stock y movimiento
de bodega en la misma transacción (DT-24 FIXED), con `delivered_by` desde `req.user.id`. La campana
usa `/api/notifications` (plural) con `tb_notifications` como fuente de no leídos; el hilo
`/orders/:id/messages` valida dueño o staff con permisos de pedido y notifica por correo a clientes,
buzones del estado vigente y `order.message`, más notificaciones web a usuarios equivalentes.

**Consecuencias:** Los pedidos mixtos no se cierran con la entrega de productos si queda una cita
pendiente; el cierre lo sigue haciendo `confirmOrder` (incluido `finalizeShortDelivery`, que ahora
llega a Zod en vez de ser descartado). El backfill de `unit_price_clp` usa el precio vigente, así que
en pedidos antiguos el snapshot es aproximado. Los buzones sembrados para las dos acciones nuevas son
placeholders `@example.com` configurables en `/notification-recipients`. El correo y las
notificaciones son post-commit: un fallo SMTP no revierte la entrega ni el mensaje. Verificado con
build OK, lint 101/29 sin cambios, migración dos veces en scratch y flujo extremo a extremo con
entrega parcial/final, stock, movimientos, 401/403/409/400 y precio congelado. Queda reejecutar
CP-14 y probar el caso mixto completo.

---

## D-021 — 2026-11-23 — Modo claro/oscuro con tokens semánticos

**Contexto:** El popup de notificaciones tenía colores gris oscuro fijos (`bg-gray-800`, `text-white`)
y aparecía como isla oscura dentro de una UI cálida clara. No existía ningún mecanismo de tema ni
opción para alternar modo claro/oscuro; ~62 archivos `.jsx` usaban hex hardcodeados.

**Decisión:** Tailwind `darkMode: 'class'` con tokens semánticos (`canvas`, `surface`,
`surface-muted`, `surface-strong`, `brand`, `brand-hover`, `ink`, `ink-soft`, `muted`, `accent`,
`line`, `line-strong`) definidos como canales RGB en `client/src/index.css` y expuestos en
`tailwind.config.js` con `<alpha-value>`. `ThemeProvider` alterna la clase `dark` en
`document.documentElement`, persiste en `localStorage` (`studio-valenur-theme`) y respeta
`prefers-color-scheme` cuando no hay preferencia guardada; un script en `index.html` aplica el tema
antes del primer render para evitar destello. `brand`/`brand-hover` se mantienen marrones en ambos
temas para conservar contraste con texto blanco. El popup de notificaciones y la barra lateral se
migraron a tokens, y el toggle (`ThemeToggle`) aparece en la navbar y, flotante, en páginas públicas.
El resto de la UI se migró por lotes a los mismos tokens, con variantes `dark:` para avisos de
estado de la paleta Tailwind.

**Consecuencias:** No hay dependencias nuevas ni cambios de API/backend. La preferencia es por
navegador/dispositivo (localStorage), no por usuario, y no se sincroniza con el perfil. Los hex
decorativos de gradientes de marca se conservan con contraparte `dark:` cuando afectan legibilidad.

---

## D-022 — 2026-11-23 — Aviso por cancelación de cita y panel del Funcionario

**Contexto:** D-018 cerró los avisos por cambio de estado de pedido, pero dejó un hueco: cancelar una
sola cita de servicio no cambiaba el estado del pedido y, por tanto, el equipo no recibía ningún
aviso. Tampoco había forma de enterarse de esa cancelación desde la campana ni de actuar rápido
desde el panel del Funcionario: suspendía la atención, pero los productos físicos del pedido
seguían pendientes de entrega.

**Decisión:** Extender `cancelClientServiceBooking` para que el personal con `order:view_all`
también pueda cancelar citas ajenas, dejar un mensaje automático en el hilo del pedido dentro de la
misma transacción y avisar después del commit por correo al buzón designado con la nueva acción
`order.booking_cancelled` y por notificación web `booking_cancelled` con destino
`/orders/:id/messages`. Si cancela el personal, se envía además un correo a la dueña del pedido.
Se reutiliza `order:view_all` en vez de crear un permiso nuevo porque la autorización ya existe
para ver y gestionar pedidos ajenos; la fila de destinatario (rol 3, `order:view_all`) es solo
referencia documental, el envío resuelve por `action_code`. Para no versionar direcciones
personales, la migración idempotente 010 copia el correo real del destinatario activo de
`order.cancelled` y solo usa un placeholder si no existe. La cancelación **no reagenda** la cita:
el usuario eligió avisar y ofrecer la entrega de los productos, no reprogramar automáticamente.
El pedido permanece `Aprobada`, la línea de servicio pasa a `approved_quantity = 0`, los productos
físicos siguen entregables y el total estimado excluye ese servicio. `getPendingCounts` y la
campana usan `order:deliver` como permiso canónico de entrega (antes roles 1/2 o `order:confirm`),
y se agrega un `FuncionarioDashboard` con entregas, autorizaciones según permiso, citas canceladas
y accesos a `/orders?tab=create` y a todas las órdenes.

**Consecuencias:** El catálogo pasa a 12 acciones y el dump/migración 010 incorporan la nueva fila
de `tb_order_email_recipients` sin permisos nuevos (32 permisos y 24 tablas). Correo, notificación
web y aviso a la dueña son post-commit: un fallo de SMTP o de campana no revierte la cancelación,
pero tampoco hay reintento automático. La trazabilidad queda en `tb_order_messages` y en el hilo
del pedido; el destinatario se configura en `/notification-recipients`. RF-49/RF-50 y HU-27
documentan el alcance; el gap final de D-018 queda cerrado en `docs/contexto/deuda-tecnica.md`.

---

## D-023 — 2026-11-23 — Etiqueta «Total» en el listado «Mis pedidos»

**Contexto:** D-017 presentó el monto de cada tarjeta como «Total estimado» y con un tooltip que
advertía que podía diferir del monto final. Desde D-020 cada línea guarda `unit_price_clp` como
snapshot y `price_clp = COALESCE(unit_price_clp, p.price_clp)` es el precio congelado del pedido,
así que el número mostrado después del envío ya no es una proyección.

**Decisión:** Mostrar «Total:» (sin «estimado») en `OrderList.jsx` y cambiar el tooltip a «Total
calculado con el precio congelado de cada línea del pedido». Mantener «Total estimado» en
`FormOrder.jsx` porque allí el monto se calcula con precios vigentes antes de crear el pedido.
No se cambia el cálculo, la API ni la BD; D-016/D-017 siguen siendo la historia de cómo se
introdujeron ambos montos.

**Consecuencias:** La etiqueta de la tarjeta coincide con el precio histórico ya persistido. La
documentación de contexto y RF-49/HU-27 pasan a hablar de «total del pedido» cuando se refieren al
listado; el formulario de alta conserva la palabra «estimado» por diseño.

---

## D-024 — 2026-11-23 — Precios y total en los correos de estado del pedido

**Contexto:** Los correos de `sendOrderStatusEmail` mostraban cantidades pero no montos, y varios
estados (confirmación del cliente, nueva hora, cancelación) no enviaban la tabla de productos.
La UI ya calcula el total desde `unit_price_clp` congelado por línea (`formatPrice.js`).

**Decisión:** Unificar el cálculo en `server/utils/emailService.js` con las mismas reglas del
frontend: precio de la línea o precio vigente, cantidad aprobada (o solicitada si aún no se
aprueba), un servicio = una atención y citas canceladas sin atención fuera del total. La función
consulta `tb_order_products` tras el commit y muestra «Precio unit.», «Subtotal» y «Total del
pedido»; las líneas sin precio se marcan «Por consultar» y se excluyen con un aviso. Los nombres
se escapan al interpolarlos en HTML.

**Consecuencias:** Todos los correos de estado incluyen el mismo desglose, sin tocar los seis
call sites ni el contrato de la API. Una falla de la consulta hace dejar el detalle que el
controlador haya pasado (comportamiento anterior), por lo que el envío no se rompe. Se agregó
una consulta por correo; el pedido #6 se verificó con SMTP simulado ($35.000 + $8.000 = $43.000).
Sin cambios de esquema, build y lint sin regresiones.

---

## D-025 — 2026-11-23 — Guardar buzones sin recargar el panel ni mover el scroll

**Contexto:** En `/notification-recipients`, alta, edición y cambio de estado incrementaban
`reloadKey`; el efecto volvía a activar el spinner y reemplazaba toda la lista. Al colapsar la
altura de la página, el navegador devolvía el scroll al inicio, obligando a buscar de nuevo el
bloque que se estaba editando.

**Decisión:** Usar la respuesta de la API para actualizar solo la fila afectada (`upsertRecipient`
para alta, edición y reactivación; `is_active: 0` en local para la baja lógica). `reloadKey` queda
reservado para la carga inicial y «Reintentar».

**Consecuencias:** El guardado es fluido y conserva la posición de lectura. No cambia el contrato
de la API ni el orden de las acciones: si la petición falla, el estado local queda intacto y se
muestra el error. Build OK; lint 75 errores/28 warnings, sin regresiones frente a la línea base.

---

## D-026 — 2026-11-23 — Alta y baja masiva de buzones por usuario

**Contexto:** Designar a una persona en las 12 acciones de pedido obligaba a repetir el formulario
doce veces. El panel ya evitaba recargar la lista al guardar (D-025), pero faltaba una acción
rápida para aplicar o retirar a un usuario de todas las acciones a la vez.

**Decisión:** Agregar el bloque «Acciones rápidas» en `/notification-recipients`: selección
múltiple de usuarios del directorio (con buscador y filtros propios) y dos botones, «Agregar a
todas» y «Quitar de todas». Se reutilizan `POST`/`PATCH`/`DELETE /notification-recipients` en
paralelo: se omite lo que ya está en el estado pedido, se reactiva la fila inactiva en vez de
repetir el alta y se interpretan los 409 como «ya configurado». El permiso por acción se toma del
directorio cuando el usuario lo tiene; si no, se envía `null` (la API lo permite). Además, las
filas del listado tienen checkbox para activar/desactivar varias a la vez.

**Consecuencias:** No hay nuevo endpoint ni esquema; la unicidad `(action_code, email)` de la BD
sigue siendo la guarda. Las llamadas van en paralelo pero no son transaccionales: un fallo parcial
se resume en el toast y el resto queda aplicado. Las filas se actualizan en local, así que no
aparece el spinner ni se pierde el scroll. Build OK; lint 75 errores/28 warnings sin cambios.

## D-027 — 2026-11-23 — Carpeta de evidencias para la comisión

**Contexto:** El informe de Fase 2 conserva un marcador `[COMPLETAR: insertar capturas…]` y la
evaluación final requiere evidencias de documentación, de aplicación y de base de datos en un
repositorio público.

**Decisión:** Crear `aevidencias/` con dos áreas (`documentacion/` y `sistema/`), 11 fichas
`EV-DOC-*`/`EV-SIS-*`, índices con 50 ranuras de captura y el script de solo lectura
`comandos/verificar-entorno.sh`. Los datos verificables (health 200, 401 sin token, 24 tablas,
36 FKs, 32 permisos, build OK, lint 75/28) se transcriben con fecha; los resultados históricos se
citan con su fecha y CP-14 sigue marcado como pendiente de reejecución (estado superado el
2026-11-24 por D-028 y D-029).

**Consecuencias:** El autor debe completar las capturas, reemplazar las marcas `PENDIENTE` y
commitear la carpeta; no se agregaron secretos ni datos personales. No se modificó código de la
aplicación ni el esquema; build y lint se ejecutaron sólo para verificar el estado documentado.

## D-028 — 2026-11-24 — CP-14 redefinido al flujo vigente y brecha de `/confirm`

**Contexto:** La reejecución de CP-14 sobre `bodega_valenur_cp14` confirmó dos realidades distintas:
`PATCH /orders/:id/delivery` registra el movimiento de bodega (stock 1→0, movimientos 0→1,
**Aprobado**), pero el endpoint histórico `PATCH /orders/:id/confirm` sigue sin escribir en
`tb_warehouse_movements` (stock 1→0, movimientos 0→0, **Fallido**).

**Decisión:** Redefinir CP-14 al flujo vigente (`/delivery`) y marcarlo **Aprobado** con fecha
2026-11-24, conservando el resultado Fallido del 2026-11-18 como registro histórico. DT-24 pasa a
**FIX parcial**: corregido y verificado en `registerDelivery`, con brecha abierta en `confirmOrder`.
El registro reproducible vive en `aevidencias/sistema/comandos/qa-cp14.mjs` y su resultado en
`qa-cp14-resultados.json`.

**Consecuencias:** Los documentos de casos de prueba, backlog, tablero, deuda, memoria y fichas de
evidencia quedan actualizados sin ocultar la variante fallida. Esta decisión deja sin efecto la nota
de «reejecución pendiente» registrada en D-027. No se modificó código ni esquema; la API de prueba
se levantó en `:3001` contra la base scratch y ya fue detenida. Build OK y lint 75/28 sin cambios.
Sin commit ni push.

**Actualización (D-029):** la brecha de `/confirm` se cerró el 2026-11-24; CP-14 quedó Aprobado en las dos variantes y DT-24 pasó a FIXED. Esta decisión conserva su valor histórico.

## D-029 — 2026-11-24 — DT-24 cerrada en `confirmOrder`

**Contexto:** D-028 dejó abierta la trazabilidad de bodega en `PATCH /api/orders/:id/confirm`:
`confirmOrder` descontaba stock dentro de una transacción pero no escribía en
`tb_warehouse_movements`, mientras `registerDelivery` ya lo hacía desde 2026-11-22.

**Decisión:** Replicar en `confirmOrder` el patrón de `registerDelivery`: calcular el delta entre la
cantidad entregada informada y la persistida, filtrar líneas físicas con delta distinto de cero e
insertar cabecera (`user_id` de la sesión, `movement_type` y motivo) más detalle (`product_id`,
`quantity`, `stock_at_movement`) **dentro de la misma transacción**, antes del `commit`. Un delta
negativo (devolución) registra `Agregar Stock` con motivo «Ajuste de entrega en pedido …».

**Consecuencias:** CP-14 quedó **Aprobado** en las dos variantes (0→1 movimientos) en la corrida
del 2026-11-24 (`qa-cp14-resultados.json`, 13:03:20Z). Controles adicionales: 401 sin sesión, 403
sin `order:confirm`, 400 con cantidad superior a la aprobada y devolución 1→0 con `Agregar Stock`
que restaura stock 1→2. Sin cambio de esquema; la base de desarrollo no se tocó. La API de prueba
en `:3001` fue detenida. Build OK y lint 75/28 sin cambios. Sin commit ni push.

## D-030 — 2026-11-25 — Alta, edición y baja lógica de roles con desactivación efectiva

**Contexto:** `/roles-tools` sólo permitía asignar o quitar permisos a los cinco roles sembrados.
El flag `tb_roles.is_active` se mostraba en la UI pero nadie lo gestionaba ni lo respetaba en la
autorización; además `register` sólo aceptaba cinco nombres concretos.

**Decisión:** Agregar `POST /api/roles` (nombre + `permission_ids` opcionales, transacción) y
`PATCH /api/roles/:roleId` (nombre y/o `is_active`), ambos con `roles:manage` + Zod, sin cambios de
esquema ni migración. Un rol desactivado bloquea sesión (`authRequired`/`verifyToken` 401), permisos
de la sesión y login (403); no se puede desactivar el rol 1 ni el rol propio. `register` acepta
cualquier rol activo y el selector de usuarios oculta los inactivos. El panel crea/edita/activa con
modal propio y actualiza la fila en local, sin recargar ni mover el scroll. Se corrigió el import
faltante de `assignPermissionToRoleRequest` en `AuthContext` (deuda 7).

**Consecuencias:** No hay borrado físico (las FKs de usuarios, permisos y buzones apuntan al rol).
`GET /roles` incorpora `user_count` de usuarios activos; el alta devuelve 409 por nombre duplicado y
400 por permisos inexistentes/inactivos. Se mantuvo el formato de error Zod como array para no romper
otros módulos; la UI de roles normaliza array y `{ message }`. Riesgo aceptado: `register` permite
asignar cualquier rol activo, incluidos los creados por un administrador; la creación de roles sigue
exigiendo `roles:manage`, por lo que un usuario con sólo `user:create` no puede inventarse un rol con
más privilegios. La baja desde la UI pide confirmación y muestra cuántos usuarios se verán afectados;
el botón queda deshabilitado mientras se guarda. QA recomendó además filtrar los permisos globalmente
inactivos del catálogo y de las asignaciones, coherente con el fail-closed de autorización.
Verificado en scratch `bodega_valenur_roles_qa` (API en `:3001`): 24 comprobaciones HTTP, incluidos
201/200/409/400, 401/403, baja que deja `verify`/permisos en 401 y login en 403, reactivación 200 y
`register` con rol nuevo 200. Build OK (222 módulos) y lint 69/28 (bajó de 75/28). Sin commit ni push.

## D-031 — 2026-11-25 — Campana de aprobación por permiso, no por rol

**Contexto:** Valeria Núñez (usuario 5, rol 3 Funcionario) tiene `order:approve` activo y recibía el
correo de «pedido por revisar» del buzón `order.created`, pero no veía el aviso en la campana del
sistema. `getRoleNotifications` calculaba `canApprove` sólo con `[1, 4]`, mientras los contadores del
sidebar (`order.controller.js`) y las rutas de aprobación ya usaban el permiso. Resultado: badge y
correo sí, notificación de campana no.

**Decisión:** Alinear la campana con la autorización real: `canApprove = [1, 4] || order:approve`
en `server/controllers/notification.controller.js`. No se cambió el modelo de correos (buzones
designados por acción) ni se agregaron notificaciones persistentes nuevas: la campana derivada ya
publica «Pedidos por autorizar» (estado 1) y «Pedidos en confirmación» (estado 6) con enlace
`/auth-orders`, ruta permitida por `order:approve`.

**Consecuencias:** Cualquier rol con `order:approve` activo ve ahora esos avisos; los usuarios sin el
permiso no los ven. Verificado en scratch `bodega_valenur_roles_qa` con API en `:3001`: Funcionario
con el permiso obtuvo `toApprove` (count 1, link `/auth-orders`) y `needReview`, el cliente sin
permiso no los vio y la ruta sin sesión respondió 401. Documentado en
`docs/contexto/funcionalidades/09-notificaciones-y-correo.md`. Sin commit ni push.

## D-032 — 2026-11-26 — Numeración de pedidos por clienta, no por id global

**Contexto:** la UI, los correos, WhatsApp y la campana mostraban `#${id_order}` como número de
pedido. Ese id es correlativo global de `tb_orders`, así que una clienta con dos pedidos veía, por
ejemplo, `#1` y `#5`, mientras otra veía `#8`. La numeración debía ser propia de cada dueña, por
orden de creación y estable ante cancelaciones.

**Decisión:** calcular el ordinal en lectura con `COUNT(*)+1` sobre los pedidos del mismo
`created_by`, ordenando por `created_at` y desempatando con `id_order`. Helper compartido
`server/utils/orderNumber.js` (expresión SQL reutilizable + `getOrderNumber`), sin columna nueva ni
migración: cancelar o desactivar pedidos no reenumera porque el conteo incluye todos los registros.
Cada DTO de pedido (y el de reservas y mensajes) expone `order_number`; se propagó a correos de
estado/genérico/recordatorio, WhatsApp y notificaciones web, traduciendo los textos `#id` a `#N`.
El id global sigue siendo la clave técnica en rutas, API, `key` de React y `orderId` de notificaciones.
En vistas del equipo el rótulo es `Pedido #N · Nombre de la clienta` para evitar ambigüedad entre
`#1` repetidos; en «Mis pedidos» basta `Pedido #N`.

**Consecuencias:** el ordinal se deriva de los datos y no está persistido; una eliminación física
de un pedido antiguo sí desplazaría la numeración (la baja del sistema es lógica, así que no ocurre).
No se cambió el esquema. Verificado en BD local (usuario 4: ids 1–7 → #1–#7; usuario 6: id 8 → #1)
y con API en `:3001`: listas, detalle, mensajes, reservas y campana devuelven el número visible
(«Pedido #1» en la notificación del pedido 8). Build OK (223 módulos); lint 69/28 sin cambios.
Sin commit ni push.

## D-033 — 2026-11-26 — Líneas descartadas visibles y fuera del total

**Contexto:** cuando la clienta descartaba una línea en la contra-oferta (por ejemplo el servicio
«Manitas»), `tb_order_products.line_status` quedaba en `Descartado`, pero `GET /user/orders` y
`/orders/confirm` no devolvían ese campo. La línea seguía apareciendo en el detalle sin ninguna
señal y, al no tener reserva, el frontend la seguía contando como una atención en el total.
El equipo sí veía una etiqueta en el formulario de autorización, pero no en el resto de vistas.

**Decisión:** conservar la línea como traza y hacer explícito el descarte en todas las vistas de
detalle. Los DTOs `getUserOrders` y `getConfirmOrders` ahora exponen `line_status` (los demás ya lo
hacían). Helper `client/src/utils/lineStatus.js` y badge reutilizable `DiscardedLineBadge` con
texto «Descartado por ti» (clienta) / «Descartado por el cliente» (equipo), usados en Mis pedidos,
confirmación de la clienta, todas las órdenes, autorización y confirmación de entrega.
`formatPrice.js` y `sendOrderStatusEmail` excluyen las líneas descartadas de cantidad, subtotal y
total, y el correo las marca como referencia; los hints de estado ya no cuentan servicios
descartados como confirmados.

**Consecuencias:** sin cambios de esquema ni migración; una línea descartada no se cobra, no se
atiende y no ofrece «Cancelar cita», pero permanece visible con su motivo para ambas partes.
Verificado en BD local con el pedido 8 (usuario 6, entregado): `Manitas` aparece como `Descartado`
en `/user/orders`, `/orders`, `/orders/confirm` y `/orders/:id` (200); el total del pedido pasa de
$43.000 a $8.000 en el helper del cliente. Build OK (225 módulos); lint 69/28 sin cambios.
Sin commit ni push.

## D-034 — 2026-11-26 — Teléfono opcional en el registro de usuarios

**Contexto:** `tb_users.phone_number` ya era `NULL` en el esquema, pero `registerClientSchema`
exigía un celular chileno y `RegisterClientPage` lo marcaba como obligatorio. El registro interno
ya lo trataba como opcional, aunque guardaba `whatsapp_opt_in = 1` aunque no hubiera celular.

**Decisión:** hacer opcional el teléfono en ambos flujos de registro. Los dos schemas normalizan
vacío/`null` a `undefined` y validan `+569` + 8 dígitos sólo si se entrega. El formulario público
muestra «Celular (opcional)» y valida el formato únicamente cuando hay contenido. Los controladores
guardan `NULL` cuando no hay teléfono y no persisten consentimiento de WhatsApp sin él.

**Consecuencias:** sin cambios de esquema ni migración. Verificado en scratch
`bodega_valenur_phone_qa` con API en `:3002`: `POST /register-client` sin campo y con `""` → 201 y
`phone_number = NULL`; con `"12345678"` → 400; con `+569 33487239` → 201 y valor normalizado.
`POST /register` interno sin teléfono → 200 y `NULL`. Build OK (225 módulos); lint 69/28 sin cambios.
Sin commit ni push.

## D-035 — 2026-11-26 — Notificaciones sincronizadas globalmente

**Contexto:** los tres refrescos de notificaciones vivían en componentes distintos (`NotificationsContext`,
`NotificationBell` y `SideBar`) con intervalos de 60 s que se recreaban en cada cambio de ruta.
Si el usuario navegaba antes de que venciera el minuto, el intervalo nunca disparaba: los avisos
sólo se actualizaban al volver al home. `FuncionarioDashboard` cargaba los contadores una sola vez.

**Decisión:** centralizar las tres fuentes en `NotificationsContext` y crear
`client/src/hooks/useLiveRefresh.js`: un único ciclo de 10 s independiente de la ruta, con
refresco al enfocar la pestaña (`focus`/`visibilitychange`) y al abrir la campana. El hook guarda
el callback en un ref para no reiniciar el intervalo, evita ejecuciones solapadas y agrupa los
eventos de foco en un solo refresco. La campana, el sidebar y el dashboard consumen
`roleNotifications`, `pendingCounts`, `countsError` y `roleError` del contexto; se eliminaron sus
fetch e intervalos propios. Tras la revisión QA se añadió una generación por sesión que descarta
respuestas en vuelo al cerrar sesión o cambiar de cuenta, una promesa compartida que deduplica
`refreshAll` y un borrado parcial ante un 404 de una sola fuente.

**Consecuencias:** sin cambios de backend ni de esquema; las tres fuentes se consultan una sola vez
por ciclo. El estado de lectura en `localStorage` y los permisos de los endpoints no cambiaron.
Build OK (226 módulos); lint 69/28 sin cambios. Sin commit ni push.
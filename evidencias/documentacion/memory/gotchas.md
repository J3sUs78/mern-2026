# Gotchas del proyecto

Trampas de entorno, comandos y configuración que cuestan tiempo redescubrir. Append-only; si algo
cambia, agrega una corrección con fecha en lugar de borrar.

## Entorno y comandos

- **pnpm, no npm.** La raíz tiene dependencias de servidor y `client/` es workspace. Instala desde
  la raíz con `pnpm install`; usar `npm install` dentro de `client/` rompe el lockfile.
- **Docker primero.** La API falla al conectar si MariaDB no está arriba: `docker compose up -d`.
  Contenedor `bodega-db`, usuario `root`, password `root`, base `bodega_valenur`.
- **`pnpm dev` usa `concurrently`** y lanza nodemon + Vite. Si el puerto 3000/5173 está ocupado,
  revisa procesos previos antes de cambiar puertos (CORS y axios están fijados a los defaults).
- **`pnpm --prefix client run lint` ya falla** con ~108 errores. No es un gate limpio; compara con
  el baseline y no agregues errores nuevos.
- **No hay tests.** Verifica con build, arranque y flujo manual.
- **2026-11-22 — CRLF en el repo:** varios archivos (`db_bodega.sql`, controladores, rutas) son
  CRLF y `git diff --check` marca cada línea nueva como «trailing whitespace». Usa
  `git -c core.whitespace=cr-at-eol diff --check` para ver sólo los espacios finales reales.
- **2026-11-22 — zsh:** no uses `path` como variable de bucle (`for path in ...`): en zsh está ligada
  a `PATH` y rompe la búsqueda de comandos (`curl: command not found`). Usa otro nombre.

## Configuración

- **`.env` existe y no se commitea.** Nunca lo leas ni imprimas. Usa `.env.example`.
- `TOKEN_SECRET` es obligatorio; sin él los JWT fallan.
- `server/config.js` lee también `SMTP_HOST`, `SMTP_PORT` y `SMTP_SECURE`, aunque no estén en
  `.env.example`. `emailService.js` puede usarlos.
- `CORS_ORIGINS` acepta lista separada por comas; se normaliza sin slash final.
- `COOKIE_SAME_SITE=strict` por defecto; para dominios separados requiere `none` + HTTPS.
- `client/src/api/axios.js` fija `http://localhost:3000/api`; `server/index.js` valida orígenes
  desde `CORS_ORIGINS`. Al desplegar hay que ajustar ambos.

## Base de datos

- **UTC en todas partes:** MariaDB guarda UTC y el pool usa `timezone: 'Z'`. No cambies esa opción;
  el desfase horario aparece de inmediato en reservas y recordatorios.
- **No existe `orders.order_status`** (es `order_status_id`) ni `order_products.quantity`
  (son `requested_quantity`, `approved_quantity`, `delivered_quantity`).
- **2026-11-22 — Dos ids distintos por línea de pedido:** en los DTOs `id` es `id_prod` (catálogo) y
  `orderProductId` es `id_order_products` (PK de `tb_order_products`). Para entregas, listo para
  retiro y ítems de mensajería usa siempre `orderProductId`; enviar `id` entrega el producto equivocado.
- **2026-11-22 — Campana plural vs singular:** `/api/notifications` es la tabla persistida
  (`tb_notifications`); `/api/notification/pending-counts` y `/notification/role-notifications` son
  los contadores derivados por rol. No son intercambiables.
- **2026-11-22 — Esquema local desactualizado:** si `GET /api/notifications` da 500 por tabla
  `tb_notifications` inexistente o `GET /api/user/orders`/`/api/orders` fallan con
  `Unknown column 'o.delivered_at'`, la BD local sigue en 20 tablas. Aplica la migración 009 con
  `docker exec -i bodega-db mysql -uroot -proot bodega_valenur < server/migrations/009_entrega_mensajeria_precios.sql`
  (no hace falta reiniciar la API). Verifica 24 tablas/36 FKs/32 permisos; una segunda ejecución es
  no-op. En este entorno `docker compose exec -T bodega-db ...` falla aunque el contenedor esté activo:
  usa `docker exec -i bodega-db ...`.
- **Migraciones son sensibles al orden.** `db_migracion_reservas_coherentes.sql` tiene instrucciones
  y posibles conflictos en su encabezado; leerlas antes de ejecutar.
- **Corrección 2026-11-13:** `db_bodega.sql` es **autocontenido** y ya incluye todo lo de las
  migraciones históricas. En una base nueva se importa solo ese archivo; aplicar
  `db_migracion_*.sql` o `server/migrations/003_*.sql` falla con «duplicate column/key/trigger»
  porque **no son idempotentes**. Las migraciones posteriores 004–007 son idempotentes y solo se
  aplican en bases existentes a las que aún les falte cada cambio.
- **Corrección 2026-11-22:** las migraciones idempotentes llegan hasta la **009**. En una base creada
  con el dump actual (24 tablas, 32 permisos) no hace falta aplicarla; sobre una base anterior,
  aplica la 009 después de la 008 y verifica dos veces.
- Varias migraciones históricas están en `.gitignore`; solo las nuevas se versionan. No renombres
  las existentes.
- Endpoints que devuelven **404 cuando la lista está vacía**: productos, bookings, usuarios,
  órdenes del usuario y movimientos de bodega. En el frontend trátalo como lista vacía.
- **Corrección 2026-11-17:** además de la migración 004, existen migraciones idempotentes 005–007.
  La 007 añade `pending_email`, habilita `profile:update` en todos los roles y desactiva
  `user:update` para roles distintos de Administrador. En este entorno puede faltar el cliente
  `mysql`; aplicar/verificar desde el contenedor `bodega-db` con `docker exec` y la CLI `mariadb`.
- **2026-11-17 — Dump destructivo:** `db_bodega.sql` incluye `DROP DATABASE IF EXISTS bodega_valenur`.
  Para probarlo sin tocar la base local, crea una BD scratch, sustituye el nombre en el flujo de
  entrada y ejecuta el dump contra el scratch; nunca lo importes sobre datos que deban conservarse.
- **2026-11-18 — Scratch de QA:** `sed 's/bodega_valenur/bodega_valenur_qa/g' db_bodega.sql | docker exec -i bodega-db mariadb -uroot -proot`
  crea la base aislada; levanta la API con `DB_DATABASE=bodega_valenur_qa` (dotenv no sobrescribe variables ya definidas).
- **2026-11-18 — Here-doc denegado en el sandbox:** `docker exec ... <<SQL` falla con
  `can't create temp file for here document: permission denied`. Genera el SQL desde Node con
  `execFileSync`/`console.log` y pípelo a `docker exec -i`, o usa `mariadb -e`. Además, en
  `docker exec ... mariadb` sin base seleccionada, toda consulta falla con `ERROR 1046 (3D000)`;
  pasa el nombre de la BD como argumento antes de `-e`.
- **2026-11-22 — Tabla de destinatarios:** los avisos internos de pedidos leen `tb_order_email_recipients`
  (migración 008, 20 tablas/27 FKs en el dump). Si la tabla no existe, `GET /api/notification-recipients`
  responde 500 y el resolver solo loguea el error; el pedido igual se crea. Los correos sembrados son
  placeholders y se cambian en `/notification-recipients` (Admin).
- **2026-11-22 — Scripts Node sueltos y dotenv:** `server/db.js` no importa `server/config.js`, así que un
  `node -e` que importe `db.js` o `utils/notifications.js` sin importar antes `./server/config.js` conecta
  con usuario vacío (`Access denied for user ''`). Importa `config.js` primero en ese tipo de prueba.
- **2026-11-21 — `--all` cuenta checkpoints de agentes:** `git rev-list --count --all` incluye
  20 refs `refs/agents/*/checkpoints/turn/*` (`Agent host session … - turn N`) que aportan 35
  commits en total; usa `git rev-list --count HEAD` para citar commits del proyecto (86).
  `origin/deploy/titulacion-vercel-vps` no diverge:
  `git rev-list --count HEAD..origin/deploy/titulacion-vercel-vps` → 0. Verifica también
  `git status --short`: el estado del working tree cambia al commitear la documentación.

## Autenticación

- JWT en cookie `token`, expira en 1 h. `AuthContext` verifica la sesión al montar.
- **2026-11-17:** `authRequired` y `/api/verify` sí revalidan `is_active` en cada request mediante
  `isUserActive()` (`server/middlewares/validateToken.js`). Inactivo o inexistente → 401; token
  malformado → 403. Deuda #17 cerrada (CP-19).
- `forgot-password` responde 200 idéntico con o sin cuenta, incluido si el SMTP falla; no se registran
  tokens en logs. Aun así no tiene rate limit (deuda #18) y un JWT malformado en reset responde 500.
- Rate limit de login en memoria por proceso (5/15 min). Se reinicia al reiniciar el servidor.
- `hasPermission` consulta la BD en cada request y hace `console.log` de permisos.

## OpenCode / Claude Code

- Instrucciones canónicas: `AGENTS.md`. Claude las importa desde `CLAUDE.md`.
- Skills compartidas: `.claude/skills/` (OpenCode las descubre por compatibilidad).
- Agentes duplicados: `.opencode/agents/` y `.claude/agents/`. Si cambias uno, actualiza el otro.
- `.opencode/opencode.json` inyecta `docs/memory/state.md` como instrucción: mantenlo corto.
- Los cambios de configuración de OpenCode se recargan solos; no hace falta reiniciar.

## Frontend / verificación

- **2026-11-23:** `pnpm --prefix client run dev -- --host 127.0.0.1 --port 5178` pasa un `--` extra
  a Vite y éste ignora las banderas (sirve en 5173). Para otro puerto usa
  `pnpm --prefix client exec vite --host 127.0.0.1 --port 5178`.
- **2026-11-23:** `chromium --headless` no puede iniciar dentro del sandbox nono: falla al crear el
  directorio de usuario y crashpad (`Failed to create headless user data directory container`),
  aunque se pasen `--no-sandbox` y `--user-data-dir`. No confiar en capturas headless aquí; verificar
  el tema con build + CSS generado + revisión de clases.

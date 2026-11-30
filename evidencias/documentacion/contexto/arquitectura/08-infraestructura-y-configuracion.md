# Arquitectura — Infraestructura y configuración

## Docker

`docker-compose.yml` (solo la BD; la app corre en el host):

```yaml
db: mariadb:10.4, container bodega-db, puerto 3306, volumen mariadb_data
     MYSQL_DATABASE: bodega_valenur, MYSQL_ROOT_PASSWORD: root
```

Levantar: `docker compose up -d`. Después importar **solo** `db_bodega.sql`: es autocontenido (19 tablas, siembra, índices y triggers) e incluye todo lo que aportaron las migraciones 003–007. La importación se verificó completa sobre MariaDB 10.4 (19 tablas, 26 claves foráneas).

> **Importación destructiva:** `db_bodega.sql` contiene `DROP DATABASE IF EXISTS bodega_valenur`; elimina y recrea esa base. No lo ejecutes sobre una base con datos que se deban conservar.

Las migraciones `db_migracion_*.sql` y `server/migrations/003_*.sql` son **históricas y no idempotentes** (`ALTER TABLE ... ADD COLUMN`, `DROP INDEX`, `CREATE INDEX` / `CREATE TRIGGER` sin guardas): solo se aplican sobre bases creadas antes del cambio y fallan si se re-ejecutan sobre el dump consolidado. Las migraciones 004–007 son idempotentes para actualizar bases existentes que aún no tienen esos cambios. En una instalación nueva, no ejecutes migraciones después del dump.

## Scripts (`package.json` raíz)

| Script | Acción |
|---|---|
| `pnpm dev` | `concurrently "nodemon server/index.js" "pnpm --prefix client run dev"` |
| `pnpm start` | Inicia la API para despliegues (`node server/index.js`) |
| `pnpm --prefix client run build` | Build de producción con Vite |
| `pnpm --prefix client run lint` | ESLint (`client/.eslintrc.cjs`) |

- Node 20+ (gestión con `nvm use`), gestor de paquetes **pnpm** (`.npmrc` y `pnpm-workspace.yaml` en raíz; `client/` tiene su propio workspace/lockfile).
- ESM en toda la app (`"type": "module"`, imports con `.js`).

## Variables de entorno (`.env`, `.env.example`)

| Grupo | Variables |
|---|---|
| Seguridad | `TOKEN_SECRET` (mín. 256 bits: `openssl rand -hex 32`) |
| BD | `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_DATABASE` |
| Cloudinary | `CLOUDINARY_NAME`, `CLOUD_API_KEY`, `CLOUD_API_SECRET` |
| Correo | `EMAIL_USER`, `EMAIL_PASS` |
| WhatsApp Business Cloud API | `WHATSAPP_ACCESS_TOKEN`, `WHATSAPP_PHONE_NUMBER_ID`, `WHATSAPP_TEMPLATE_NAME`, `WHATSAPP_TEMPLATE_LANGUAGE`, `WHATSAPP_API_VERSION` |
| App | `PORT`, `CLIENT_URL`, `CORS_ORIGINS`, `COOKIE_SAME_SITE`, `NODE_ENV` (`development`/`production`) |
| Frontend publicado | `VITE_API_URL` (variable de build de Vite, en `client/.env`) |

- `server/config.js` carga dotenv; `PORT` toma el valor del entorno y usa `3000` localmente.
- `CLIENT_URL` define el origen de los enlaces de verificación y recuperación. `CORS_ORIGINS` acepta una lista separada por comas y, por defecto, permite el frontend local.
- `COOKIE_SAME_SITE` usa `strict` por defecto. Si frontend y API se sirven desde sitios distintos, puede configurarse como `none` junto con HTTPS; para una demo conviene preferir un proxy del frontend o subdominios del mismo dominio cuando sea posible.
- `client/src/api/axios.js` lee `VITE_API_URL`; en ausencia de esa variable mantiene `http://localhost:3000/api`.
- `.env` está en `.gitignore`; no commitear secretos.

## Control de versiones

- Repositorio Git local con GitHub (`.github/`), ver `docs/ANEXO_D_Evidencias_Control_Versiones.md`.
- Documentación del proyecto en `docs/`.

## Comandos típicos de desarrollo

```bash
nvm use                      # Node 20+
pnpm install
docker compose up -d         # BD
mysql -u root -p bodega_valenur < db_bodega.sql
pnpm dev                     # backend :3000 + frontend :5173
```

## Seguridad operativa (estado actual)

- CORS restringido a un origen con `credentials: true`.
- Sin `helmet`, sin `express-rate-limit` global (rate limiting propio solo en login), sin middleware global de errores.
- Ver `deuda-tecnica.md` para la lista completa de riesgos.

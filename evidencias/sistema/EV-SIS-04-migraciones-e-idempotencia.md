# EV-SIS-04 — Migraciones e idempotencia

**Fecha:** 2026-11-23 · **Estado:** Generada; capturas pendientes.

## 1. Qué demuestra

Que la evolución del esquema está versionada, documentada y probada contra bases existentes, sin
reintroducir cambios ya consolidados en el dump. Cubre la propiedad de mantenibilidad y la
integridad de datos.

## 2. Fuente

`db_bodega.sql`, `server/migrations/*.sql`, `docs/memory/state.md`, `docs/memory/gotchas.md` y
`AGENTS.md` §2 (“Base de datos desde cero”).

## 3. Resultado observado

### Regla de instalación verificada

- `db_bodega.sql` es **autocontenido**: 24 tablas, datos de siembra, triggers, índices y 32 permisos.
- En una base nueva se importa **solo** ese archivo.
- El dump ejecuta `DROP DATABASE IF EXISTS bodega_valenur`: usarlo sobre una base con datos
  conservados es destructivo. Para QA se creó `bodega_valenur_qa` sustituyendo el nombre en el
  flujo de entrada.
- Las migraciones históricas (`db_migracion_*.sql`, `003`) **no** se aplican sobre una base creada
  con el dump: sus cambios ya están consolidados y fallan por columnas/índices/triggers duplicados.

### Migraciones versionadas en `server/migrations/`

| Archivo | Propósito | Verificación documentada |
|---|---|---|
| `003_add_email_verification_columns.sql` | Columnas de verificación de correo | Histórica; consolidada en el dump |
| `004_permisos_rol_cliente.sql` | Permisos mínimos del portal del cliente | Idempotente en bases existentes |
| `005_permiso_reporte_metricas.sql` | Permiso `report:view` | Idempotente en bases existentes |
| `006_abono_reservas.sql` | Abono manual de reservas | Idempotente en bases existentes |
| `007_perfil_propio_seguro.sql` | Perfil propio y `user:update` solo para Administrador | Idempotente en bases existentes |
| `008_destinatarios_correo_pedidos.sql` | Tabla `tb_order_email_recipients` | Aplicada dos veces en scratch y en local; 12 acciones |
| `009_entrega_mensajeria_precios.sql` | Entregas, mensajes, notificaciones y precios históricos | Aplicada dos veces: segunda ejecución no-op; 20 → 24 tablas |
| `010_aviso_cita_cancelada.sql` | Acción `order.booking_cancelled` y buzón del funcionario | Aplicada dos veces en scratch y en local |

### Casos verificados

1. **Instalación limpia:** importar `db_bodega.sql` en MariaDB 10.4 aislado → 24 tablas, 36 FKs,
   32 permisos, base lista para arrancar la API sin migraciones adicionales.
2. **Base antigua (20 tablas):** aplicar 008 → 009 → 010; desaparecieron los 500 de
   `GET /api/notifications` y `GET /api/orders` por tablas/columnas faltantes.
3. **Idempotencia:** segunda ejecución de 008, 009 y 010 como no-op; sin columnas, índices ni
   triggers duplicados.
4. **Aislamiento:** la corrida QA de 19 casos usó `bodega_valenur_qa`, sin tocar la base de
   desarrollo.

## 4. Cómo reproducirlo

```bash
export DB_ROOT_PASSWORD='<credencial de desarrollo>'

# Base scratch aislada (NUNCA sobre la base de desarrollo):
sed 's/bodega_valenur/bodega_valenur_qa/g' db_bodega.sql \
  | docker exec -i bodega-db mariadb -uroot -p"$DB_ROOT_PASSWORD"

# Migración sobre una base existente que aún no la incorpora:
docker exec -i bodega-db mariadb -uroot -p"$DB_ROOT_PASSWORD" bodega_valenur \
  < server/migrations/010_aviso_cita_cancelada.sql

# Repetir el comando: debe ser no-op. Verificar conteos con EV-SIS-03.
```

Precaución: en este entorno los here-doc con `docker exec` fallan por permisos del sandbox; generar
el SQL desde Node o usar `-e`. Además, en `mariadb` sin base seleccionada, toda consulta falla con
`ERROR 1046 (3D000)`.

## 5. Capturas asociadas

| Ranura | Contenido esperado | Pie de foto sugerido | Estado |
|---|---|---|---|
| `EV-SIS-04-CAP-01.png` | `ls server/migrations/` en terminal | “Migraciones versionadas del esquema” | **PENDIENTE** |
| `EV-SIS-04-CAP-02.png` | Creación de `bodega_valenur_qa` desde el dump | “Instalación limpia sobre base scratch aislada” | **PENDIENTE** |
| `EV-SIS-04-CAP-03.png` | Aplicación de la migración 010 dos veces | “Migración 010 idempotente: segunda ejecución sin cambios” | **PENDIENTE** |
| `EV-SIS-04-CAP-04.png` | Conteos 24/36/32 antes y después de la segunda ejecución | “Esquema estable tras la doble aplicación” | **PENDIENTE** |

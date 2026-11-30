# EV-SIS-02 — Salud de la API y control de acceso

**Fecha de verificación:** 2026-11-23 · **Estado:** Generada con respuestas reales; capturas pendientes.

## 1. Qué demuestra

Que la API está operativa y que los endpoints protegidos rechazan solicitudes sin autenticación.
Cubre RNF-02 (seguridad), RNF-03 (control de acceso) y los RF-01…RF-12.

## 2. Fuente

`curl` sobre `http://localhost:3000` con API y MariaDB en ejecución, más el registro de QA de
`docs/casos-de-prueba.md` §7.2 para los casos con sesión.

## 3. Resultado observado

### Salud del servicio (respuesta real)

```http
curl -i http://localhost:3000/health

HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8
Content-Length: 15

{"status":"ok"}
```

### Endpoints protegidos sin token (respuestas reales)

| Solicitud | Código | Cuerpo |
|---|---|---|
| `GET /api/products` | `401 Unauthorized` | `{"message":"No token, authorization denied"}` |
| `GET /api/orders` | `401 Unauthorized` | `{"message":"No token, authorization denied"}` |
| `GET /api/notifications` | `401 Unauthorized` | `{"message":"No token, authorization denied"}` |
| `GET /api/notification-recipients` | `401 Unauthorized` | `{"message":"No token, authorization denied"}` |
| `GET /api/auth/users` | `404 Not Found` | Ruta inexistente: el prefijo correcto es `/api/users` |

> Nota documental: CP-06 del registro QA cita originalmente `/api/auth/users`; el resultado
> aprobado se obtuvo con `/api/users`, porque `auth.routes.js` ya se monta bajo `/api`.

### Controles verificados en código y en QA

| Control | Implementación | Evidencia |
|---|---|---|
| Sesión | JWT en cookie `token`, `httpOnly`, expiración 1 h | CP-01: `exp - iat = 3600 s` |
| Revalidación de usuario | `authRequired` consulta `is_active` en cada request | CP-19: usuario desactivado → 401 |
| Autorización por rol | `hasPermission('dominio:accion')` / `hasAnyPermission` | CP-06: Cliente → 403 en ruta admin |
| Validez de entradas | `validateSchema` con Zod, `req.body` reemplazado | CP-15: campo extra no persistido; `<script>` → 400 |
| Protección SQLi | `pool.query(sql, params)` con placeholders | CP-16: `' OR '1'='1` neutralizado |
| Límite de intentos | 5 intentos fallidos / 15 min en login | CP-03: 6.º intento → 429 |
| Respuesta uniforme | Recuperación no enumera correos, con SMTP normal o caído | CP-04, CP-18 |
| Cabeceras | CORS restringido por `CORS_ORIGINS`, `Access-Control-Allow-Credentials: true` | Respuestas `curl -i` |

**Hallazgos abiertos declarados:** el limitador no cubre `forgot-password` / `reset-password`
(DT-18) y un JWT malformado en reset responde 500 en vez de 400. Se documentan, no se ocultan.

## 4. Cómo reproducirlo

```bash
curl -i http://localhost:3000/health
curl -i http://localhost:3000/api/products
curl -i http://localhost:3000/api/orders
curl -i http://localhost:3000/api/notifications
curl -i http://localhost:3000/api/notification-recipients
```

El script [`comandos/verificar-entorno.sh`](comandos/verificar-entorno.sh) ejecuta estas
verificaciones y las de esquema en un solo paso. Para probar 403/429 se necesita una sesión válida
y credenciales de prueba; no incluir tokens en las capturas.

## 5. Capturas asociadas

| Ranura | Contenido esperado | Pie de foto sugerido | Estado |
|---|---|---|---|
| `EV-SIS-02-CAP-01.png` | `curl -i /health` en terminal | “Health check de la API: 200 / status ok” | **PENDIENTE** |
| `EV-SIS-02-CAP-02.png` | `curl -i /api/products` sin token | “Endpoint protegido rechaza acceso sin JWT (401)” | **PENDIENTE** |
| `EV-SIS-02-CAP-03.png` | Respuesta 403 con sesión de Cliente | “CP-06: autorización por rol en backend” | **PENDIENTE** |
| `EV-SIS-02-CAP-04.png` | DevTools: cookie `token` HttpOnly (valor oculto) | “Sesión JWT en cookie HttpOnly” | **PENDIENTE** |
| `EV-SIS-02-CAP-05.png` | Sexto intento de login → 429 | “CP-03: límite de intentos fallidos” | **PENDIENTE** |

# Capturas pendientes — Evidencias del sistema

> Completar con capturas reales del entorno local o scratch. No incluir secretos ni datos personales.

## Convención de nombres

`EV-SIS-<ficha>-CAP-<n>.png`, guardadas en esta carpeta. En la ficha correspondiente, reemplazar
la marca `PENDIENTE` por:

```markdown
![Descripción](capturas/EV-SIS-02-CAP-01.png)
```

(Esa ruta es relativa al archivo `EV-SIS-*.md`, que está un nivel arriba.)

## Listado de ranuras

| Archivo esperado | Ficha | Contenido | Prioridad |
|---|---|---|---|
| `EV-SIS-01-CAP-01.png` | EV-SIS-01 | Árbol de `server/` y `client/src/` | Media |
| `EV-SIS-01-CAP-02.png` | EV-SIS-01 | Middlewares y rutas en `server/index.js` | Alta |
| `EV-SIS-01-CAP-03.png` | EV-SIS-01 | Capa `api/` y un contexto React | Media |
| `EV-SIS-01-CAP-04.png` | EV-SIS-01 | Diagrama de capas del Anexo B | Alta |
| `EV-SIS-02-CAP-01.png` | EV-SIS-02 | `curl -i /health` → 200 | Alta |
| `EV-SIS-02-CAP-02.png` | EV-SIS-02 | `GET /api/products` sin token → 401 | Alta |
| `EV-SIS-02-CAP-03.png` | EV-SIS-02 | Cliente accede a ruta admin → 403 | Alta |
| `EV-SIS-02-CAP-04.png` | EV-SIS-02 | Cookie `token` HttpOnly en DevTools | Alta |
| `EV-SIS-02-CAP-05.png` | EV-SIS-02 | Sexto intento de login → 429 | Media |
| `EV-SIS-03-CAP-01.png` | EV-SIS-03 | `SHOW TABLES;` (24) | Alta |
| `EV-SIS-03-CAP-02.png` | EV-SIS-03 | Conteos de `information_schema` | Alta |
| `EV-SIS-03-CAP-03.png` | EV-SIS-03 | `SHOW INDEX FROM tb_service_bookings` | Alta |
| `EV-SIS-03-CAP-04.png` | EV-SIS-03 | `SHOW TRIGGERS` | Media |
| `EV-SIS-03-CAP-05.png` | EV-SIS-03 | Diagrama ER | Alta |
| `EV-SIS-04-CAP-01.png` | EV-SIS-04 | `ls server/migrations/` | Media |
| `EV-SIS-04-CAP-02.png` | EV-SIS-04 | Creación de base scratch desde el dump | Alta |
| `EV-SIS-04-CAP-03.png` | EV-SIS-04 | Migración 010 aplicada dos veces | Alta |
| `EV-SIS-04-CAP-04.png` | EV-SIS-04 | Conteos antes/después de la doble aplicación | Media |
| `EV-SIS-05-CAP-01.png` | EV-SIS-05 | Total estimado en “Nuevo pedido” | Alta |
| `EV-SIS-05-CAP-02.png` | EV-SIS-05 | “Mis pedidos” con total y estado | Alta |
| `EV-SIS-05-CAP-03.png` | EV-SIS-05 | Aprobación / contraoferta | Alta |
| `EV-SIS-05-CAP-04.png` | EV-SIS-05 | Entrega parcial y “Listo para retiro” | Alta |
| `EV-SIS-05-CAP-05.png` | EV-SIS-05 | Hilo de mensajes del pedido | Alta |
| `EV-SIS-05-CAP-06.png` | EV-SIS-05 | Campana de notificaciones | Alta |
| `EV-SIS-05-CAP-07.png` | EV-SIS-05 | Panel `/notification-recipients` | Alta |
| `EV-SIS-05-CAP-08.png` | EV-SIS-05 | Correo con detalle de precios | Alta |
| `EV-SIS-05-CAP-09.png` | EV-SIS-05 | Home del Funcionario | Media |
| `EV-SIS-06-CAP-01.png` | EV-SIS-06 | Build de producción exitoso | Alta |
| `EV-SIS-06-CAP-02.png` | EV-SIS-06 | Resumen de lint 75/28 | Alta |
| `EV-SIS-06-CAP-03.png` | EV-SIS-06 | `dist/` o preview del build | Media |

## Grabación sugerida (opcional)

Además de las capturas, un GIF o video corto (30–60 s) del flujo
**crear pedido → aprobar → entrega parcial → mensaje → campana** refuerza la evidencia de sistema.
Guardarlo como `EV-SIS-05-DEMO.mp4` y citarlo en la ficha EV-SIS-05.

## Checklist antes de subir

- [ ] La URL y el código de estado son legibles.
- [ ] No aparecen tokens, contraseñas ni correos personales.
- [ ] Cada imagen está citada desde su ficha `EV-*.md`.
- [ ] Los estados “PENDIENTE” que no se puedan completar se dejaron como pendientes reales.
- [ ] CP-14 se presenta como Aprobado con `/delivery` y `/confirm` (reejecutados el 2026-11-24, 0→1 movimientos); el Fallido histórico del 2026-11-18 se conserva con su fecha.

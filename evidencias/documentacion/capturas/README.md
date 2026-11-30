# Capturas pendientes — Evidencias documentales

> Completar con imágenes reales. No generar capturas falsas ni inventar resultados.

## Convención de nombres

`EV-DOC-<ficha>-CAP-<n>.png`, por ejemplo `EV-DOC-03-CAP-02.png`.
Guardar los archivos **en esta misma carpeta**. Luego reemplazar la marca `PENDIENTE` en la tabla
“Capturas asociadas” de la ficha correspondiente por:

```markdown
![Descripción](capturas/EV-DOC-03-CAP-02.png)
```

(Esa ruta es relativa al archivo `EV-DOC-*.md`, que está un nivel arriba.)

## Listado de ranuras

| Archivo esperado | Ficha | Contenido | Prioridad |
|---|---|---|---|
| `EV-DOC-01-CAP-01.png` | EV-DOC-01 | `requerimientos.md` renderizado | Alta |
| `EV-DOC-01-CAP-02.png` | EV-DOC-01 | Lista canónica de 50 RF | Alta |
| `EV-DOC-01-CAP-03.png` | EV-DOC-01 | Resumen 27 HU / 137 pts | Alta |
| `EV-DOC-01-CAP-04.png` | EV-DOC-01 | Tabla de casos de prueba | Media |
| `EV-DOC-02-CAP-01.png` | EV-DOC-02 | Árbol de `docs/` en GitHub | Media |
| `EV-DOC-02-CAP-02.png` | EV-DOC-02 | Índice `.context/proyecto-indice.md` | Alta |
| `EV-DOC-02-CAP-03.png` | EV-DOC-02 | Diagrama ER (`docs/img/diagrama-er.png`) | Alta |
| `EV-DOC-02-CAP-04.png` | EV-DOC-02 | `docs/contexto/README.md` | Media |
| `EV-DOC-03-CAP-01.png` | EV-DOC-03 | `git log --graph` en terminal | Alta |
| `EV-DOC-03-CAP-02.png` | EV-DOC-03 | Página de commits en GitHub | Alta |
| `EV-DOC-03-CAP-03.png` | EV-DOC-03 | `git shortlog -sne HEAD` | Media |
| `EV-DOC-03-CAP-04.png` | EV-DOC-03 | `git status -sb` y `git remote -v` | Media |
| `EV-DOC-04-CAP-01.png` | EV-DOC-04 | `curl -i /health` durante la corrida | Alta |
| `EV-DOC-04-CAP-02.png` | EV-DOC-04 | Login con cookie `httpOnly` (token oculto) | Alta |
| `EV-DOC-04-CAP-03.png` | EV-DOC-04 | Respuestas 201 / 409 de CP-09 | Alta |
| `EV-DOC-04-CAP-04.png` | EV-DOC-04 | Respuesta 413 de CP-17 | Media |
| `EV-DOC-04-CAP-05.png` | EV-DOC-04 | CP-14 revertificado (movimiento de bodega) | Alta — reejecución hecha el 2026-11-24; falta la captura |
| `EV-DOC-05-CAP-01.png` | EV-DOC-05 | Decisiones D-020…D-026 | Media |
| `EV-DOC-05-CAP-02.png` | EV-DOC-05 | Inventario de deuda técnica | Alta |
| `EV-DOC-05-CAP-03.png` | EV-DOC-05 | Correo simulado con desglose de precios | Alta |

## Recomendaciones

- Capturar con el navegador en tema claro para uniformidad; si se muestra modo oscuro, indicarlo
  en el pie de foto.
- En respuestas HTTP, conservar el código de estado y el cuerpo. Ocultar tokens, correos personales
  y cualquier dato de `.env`.
- No subir `qa-results.json` completo si contiene datos personales de prueba sin anonimizar.

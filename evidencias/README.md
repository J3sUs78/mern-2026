# Evidencias del proyecto — Studio Valenur

> Carpeta: `aevidencias/` · Fecha de recopilación: **2026-11-23** · Repositorio: `mern-valerin`

## Propósito

Reunir, en un solo lugar y con formato apto para un repositorio público, las evidencias que
sustentan la evaluación del proyecto: documentación producida, control de versiones, ejecución de
pruebas, funcionamiento de la aplicación y estado de la base de datos.

Cada archivo `EV-*.md` sigue la misma estructura:

1. **Qué demuestra**: enunciado breve y requerimientos/área asociada.
2. **Fuente**: ruta del repositorio, comando ejecutado o documento de origen.
3. **Resultado observado**: datos reales verificados, sin inventar resultados.
4. **Capturas asociadas**: ranuras pendientes que el autor completará con imágenes.
5. **Cómo reproducirlo**: comandos de solo lectura cuando corresponde.

## Estructura

```text
aevidencias/
├── README.md                         # este índice general
├── documentacion/
│   ├── README.md                     # índice de evidencias documentales
│   ├── EV-DOC-01-trazabilidad-requerimientos.md
│   ├── EV-DOC-02-entregables-documentales.md
│   ├── EV-DOC-03-control-versiones.md
│   ├── EV-DOC-04-ejecucion-casos-prueba.md
│   ├── EV-DOC-05-decisiones-deuda-calidad.md
│   └── capturas/README.md            # ranuras para capturas de documentación
└── sistema/
    ├── README.md                     # índice de evidencias del sistema
    ├── EV-SIS-01-arquitectura-y-codigo.md
    ├── EV-SIS-02-salud-api-y-acceso.md
    ├── EV-SIS-03-base-de-datos-esquema.md
    ├── EV-SIS-04-migraciones-e-idempotencia.md
    ├── EV-SIS-05-pedidos-y-notificaciones.md
    ├── EV-SIS-06-build-y-calidad.md
    ├── comandos/verificar-entorno.sh  # verificación reproducible, sin secretos
    └── capturas/README.md            # ranuras para capturas de pantalla
```

## Inventario de evidencias

| ID | Evidencia | Tipo | Estado |
|---|---|---|---|
| EV-DOC-01 | Trazabilidad RF/RN/RNF → HU → casos de prueba | Documental | Generada; capturas pendientes |
| EV-DOC-02 | Entregables y estructura de documentación | Documental | Generada; capturas pendientes |
| EV-DOC-03 | Control de versiones (Git/GitHub) | Documental | Generada; capturas pendientes |
| EV-DOC-04 | Ejecución de los 19 casos de prueba | Documental | Generada; capturas pendientes |
| EV-DOC-05 | Decisiones, deuda técnica y calidad | Documental | Generada; capturas pendientes |
| EV-SIS-01 | Arquitectura y código fuente | Sistema | Generada; capturas pendientes |
| EV-SIS-02 | Salud de la API y control de acceso | Sistema | Generada con datos reales; capturas pendientes |
| EV-SIS-03 | Esquema e integridad de la base de datos | Sistema | Generada con datos reales; capturas pendientes |
| EV-SIS-04 | Migraciones e idempotencia | Sistema | Generada; capturas pendientes |
| EV-SIS-05 | Flujo de pedidos y notificaciones | Sistema | Generada; capturas pendientes |
| EV-SIS-06 | Build, lint y calidad verificable | Sistema | Generada con datos reales; capturas pendientes |

## Convenciones para completar las capturas

- Guardarlas en `documentacion/capturas/` o `sistema/capturas/`, según corresponda, con el nombre
  exacto indicado en el `README.md` de esa carpeta: `EV-DOC-01-CAP-01.png`, `EV-SIS-03-CAP-02.png`, …
- Usar PNG (o JPG si es una foto) y una resolución legible en pantalla completa. No recortar
  información relevante como la URL, el código de estado o la fecha.
- Reemplazar en cada archivo `EV-*.md` la marca `PENDIENTE` por el nombre real del archivo de
  imagen, por ejemplo `![Health check](capturas/EV-SIS-02-CAP-01.png)`.
- Toda captura debe poder explicarse con el comando o los pasos indicados en la misma ficha.
- Si un ítem no se pudo ejecutar, dejarlo como **Pendiente**; no simular una respuesta HTTP ni un
  resultado de prueba.

## Privacidad y honestidad

- No se incluye `.env`, tokens, contraseñas reales ni correos de personas reales. La credencial de
  MariaDB mostrada en los procedimientos es la de desarrollo definida en `docker-compose.yml` y se
  referencia mediante una variable de entorno.
- Las verificaciones de base de datos se hicieron sobre la base local de desarrollo; el registro de
  casos de prueba de 2026-11-18 se ejecutó sobre la base aislada `bodega_valenur_qa`.
- Los conteos de Git, build y lint se recalcularon el 2026-11-23. Los valores históricos se citan
  con su fecha para evitar confundirlos con el estado actual.
- CP-14 se reejecutó el 2026-11-24 (`qa-cp14.mjs`): tras cerrar DT-24 en `confirmOrder`, quedó
  **Aprobado** con `/delivery` y con el endpoint histórico `/confirm` (0→1 movimientos en ambas
  variantes). El resultado Fallido del 2026-11-18 se conserva con su fecha y no se reescribe.
  Ver `docs/casos-de-prueba.md` §7.5.

## Estado del repositorio al generar estas evidencias

- HEAD: `6967e4b` (`feat emails details`, 2026-11-23).
- Commits en `HEAD`: **95** (una identidad de autor: `J3sUs78`).
- Archivos versionados: **258**.
- `git status --short` presentaba 5 archivos modificados pertenecientes al trabajo en curso;
  esta carpeta quedó sin commitear, a la espera de que el autor la incluya en un commit.

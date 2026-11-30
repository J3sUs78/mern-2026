# Evidencias del sistema — Studio Valenur

> Fecha de verificación: **2026-11-23** · Estado: fichas generadas; capturas a cargo del autor.

## Índice

| ID | Ficha | Qué demuestra | Estado de los datos |
|---|---|---|---|
| EV-SIS-01 | [Arquitectura y código](EV-SIS-01-arquitectura-y-codigo.md) | Stack, capas y estructura real del monorepo | Conteos verificados en el repositorio |
| EV-SIS-02 | [Salud de la API y control de acceso](EV-SIS-02-salud-api-y-acceso.md) | `/health`, autenticación, RBAC y validación | Respuestas HTTP reales capturadas el 2026-11-23 |
| EV-SIS-03 | [Base de datos y esquema](EV-SIS-03-base-de-datos-esquema.md) | 24 tablas, 36 FKs, 32 permisos, triggers e índices | Consultas reales a MariaDB local |
| EV-SIS-04 | [Migraciones e idempotencia](EV-SIS-04-migraciones-e-idempotencia.md) | Evolución controlada del esquema y doble aplicación | Procedimientos verificados en registros anteriores |
| EV-SIS-05 | [Pedidos y notificaciones](EV-SIS-05-pedidos-y-notificaciones.md) | Flujo de negocio, buzones, campana y correos; CP-14 reejecutado el 2026-11-24 | Documentado en código, BD, `qa-cp14-resultados.json` y memory; capturas pendientes |
| EV-SIS-06 | [Build y calidad](EV-SIS-06-build-y-calidad.md) | Compilación, lint y verificaciones repetibles | Salidas reales de `pnpm build` y `pnpm lint` |

## Material de apoyo

- [`comandos/verificar-entorno.sh`](comandos/verificar-entorno.sh): verificación reproducible de
  salud de la API, Git y esquema de BD. No modifica datos ni imprime secretos.
- [`capturas/README.md`](capturas/README.md): ranuras exactas para las capturas de pantalla que
  faltan, con pie de foto sugerido.

## Reglas para las capturas de sistema

1. Usar el entorno local (`http://localhost:3000` y `http://localhost:5173`) o la base scratch;
   nunca datos reales de la PYME.
2. Mostrar la URL completa y, cuando aplique, el código de estado HTTP.
3. Ocultar tokens, correos personales y credenciales antes de subir la imagen.
4. Una captura por comportamiento que se quiera probar; evitar pantallas con información irrelevante.
5. Si la evidencia es una respuesta HTTP, pegarla también como bloque de texto en la ficha para que
   sea legible sin abrir la imagen.

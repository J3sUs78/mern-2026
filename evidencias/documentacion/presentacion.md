# Studio Valenur

## Plataforma Web de Gestión para PYME — Proyecto de Título PTY4614

**Autor:** Jesús Castro
**Tecnologías:** React · Node.js · Express · MySQL

---

## El Problema

- PYME chilena de **cuidado personal, manicura y repostería**.
- Información **dispersa** en redes sociales y mensajería.
- Dificultad para dar seguimiento a **clientes, reservas, servicios y pedidos**.
- Riesgo de **errores de coordinación, pérdida y duplicidad de datos**.

### Resultado: procesos manuales y fragmentados, alta carga administrativa.

---

## La Solución

Plataforma web integral que **centraliza y digitaliza** la gestión del negocio:

- 🧑‍🤝‍🧑 Gestión de usuarios y clientes
- 📅 Reservas de horas con disponibilidad
- 🛍️ Productos y pedidos con seguimiento
- 📧 Notificaciones por correo
- 🖼️ Gestión multimedia en la nube

**Núcleo:** autenticación segura y control de acceso por roles y permisos (RBAC).

---

## Arquitectura (MERN + MySQL)

```
┌──────────────┐      REST API       ┌──────────────┐
│   REACT      │ ──────────────────▶ │  NODE/EXPRESS │
│  + Vite      │ ◀────────────────── │   (Backend)   │
│ Tailwind CSS │                     └──────┬───────┘
└──────────────┘                            │
                                            ▼
                              ┌──────────────────────┐
                              │   MySQL / MariaDB    │
                              │      (Docker)        │
                              └──────────────────────┘
                                   ▲         ▲
                     ┌─────────────┘         └──────────┐
              ┌──────┴───────┐                 ┌─────────┴──────┐
              │  CLOUDINARY  │                 │     GMAIL      │
              │ (multimedia) │                 │ (notificaciones)│
              └──────────────┘                 └────────────────┘
```

**Frontend:** React (Vite) + Tailwind · **Backend:** Node.js + Express · **BD:** MySQL/Docker

---

## Funcionalidades Destacadas

- **Registro y roles del sistema** — autenticación JWT + control de acceso.
- **Reserva de horas** con manejo de disponibilidad y zona horaria.
- **Pedidos** con flujo de autorización y confirmación.
- **Contraoferta y reproposición de horas** en reservas.
- **Perfil de clientes** — edición sanitizada y campos opcionales.
- **Dashboard por rol**: Administrador, Bodeguero, Revisor y Miembro.

---

## Seguridad y Buenas Prácticas

- 🔐 **Autenticación** con JWT en cookie y middleware de validación de token.
- 🛡️ **Autorización basada en roles y permisos (RBAC)**.
- ✅ **Validación de datos** con esquemas Zod.
- 🔒 Protección frente a **SQL Injection** (consultas parametrizadas).
- 🧱 Arquitectura **modular** — separación frontend/backend y responsabilidades.
- ⚙️ Middlewares, controladores, manejo de errores y separación de capas.

---

## Metodología

**Ágil basada en Scrum**, adaptada al contexto académico (dos estudiantes acreditados en el informe final):

1. Levantamiento y análisis de requerimientos
2. Planificación y priorización
3. Diseño de la solución
4. Desarrollo iterativo
5. Integración de servicios externos
6. Pruebas y validación
7. Documentación y cierre

---

## Control de Versiones (Git/GitHub)

- **86 commits** en `main` (121 contando todas las refs: 20 refs de checkpoint de agentes aportan 35 commits) entre 2026-08-01 y 2026-11-21; verificado 2026-11-21.
- Rama principal `main` sincronizada con **GitHub**.
- Trazabilidad completa de la evolución del código.

```
https://github.com/J3sUs78/mern-valerin
```

**Ver Anexo D** — Evidencias de control de versiones.

---

## Resultados y Aportes

✅ Procesos centralizados y digitalizados.

✅ Seguimiento ordenado de clientes, reservas y pedidos.

✅ Seguridad desde el diseño (RBAC, validación, JWT).

✅ Integración con servicios cloud (Cloudinary, Gmail).

✅ Base **escalable y mantenible** (arquitectura modular).

✅ Validación documentada: 19/19 casos ejecutados (15 aprobados, 3 con observación, 1 fallido por deuda conocida).

> Solución funcional, segura y alineada con las necesidades reales del negocio.

---

## Conclusiones

- Se integraron las competencias del **perfil de egreso** en un caso real.
- Metodología ágil demostró valor: menos riesgos, mejoras continuas.
- Profundización en **full-stack**, bases de datos y seguridad.
- Reconocimiento de la importancia de **entender el negocio** antes de programar.

### Líneas futuras
Rate limiting, colas de correos, caché y desacoplamiento de módulos.

---

## Contacto

**Jesús Castro**
Desarrollo Full-Stack · Ingeniería en Informática

Repositorio: **https://github.com/J3sUs78/mern-valerin**

*¡Gracias por su atención!*

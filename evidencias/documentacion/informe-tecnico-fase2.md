# INFORME TÉCNICO — DESARROLLO PROYECTO APT (FASE 2)

## Informe de avance — Semana 9

### Studio Valenur: Plataforma Web de Gestión para PYME de Cuidado Personal, Manicura y Repostería

---

> **Nota previa a la entrega (eliminar antes de presentar):** los campos marcados como `[COMPLETAR: ...]` deben personalizarse (datos de portada, retroalimentación efectiva del docente y capturas de pantalla en anexos). Al exportar a Word/PDF aplicar: fuente Arial, Verdana o Calibri 11–12 pt, interlineado 1,5, y numeración de páginas.

---

## PORTADA

- **Institución:** [COMPLETAR: institución y sede]
- **Carrera:** Ingeniería en Informática
- **Asignatura:** Proyecto de Título / Capstone (PTY4614)
- **Título del proyecto:** Studio Valenur — Plataforma Web de Gestión para PYME de Cuidado Personal, Manicura y Repostería
- **Tipo de entrega:** Informe de avance del Proyecto APT — Fase 2 (Semana 9)
- **Estudiante:** Jesús Castro
- **Docente:** [COMPLETAR: nombre del docente]
- **Fecha de entrega:** [COMPLETAR: fecha]

---

## ÍNDICE

1. Abstract / Resumen
2. Resumen de avance del Proyecto APT
   - 2.1 Actividades realizadas y objetivos específicos cumplidos
   - 2.2 Objetivos (versión ajustada)
   - 2.3 Metodología (versión ajustada)
   - 2.4 Evidencias de avance y resguardo de la calidad
3. Monitoreo del Plan de Trabajo
   - 3.1 Plan de trabajo con estado de avance y ajustes
   - 3.2 Factores que han facilitado y/o dificultado el desarrollo
   - 3.3 Actividades no iniciadas o retrasadas
   - 3.4 Actividades ajustadas o eliminadas
4. Ajustes a partir del monitoreo
   - 4.1 Análisis de las observaciones del plan de trabajo
   - 4.2 Ajustes propuestos y su justificación
   - 4.3 Incorporación de la retroalimentación del docente
5. Conclusiones individuales (English)
6. Reflexión (English)
7. Fuentes y referencias
8. Anexos

---

## 1. ABSTRACT / RESUMEN

### 1.1 Resumen (Español)

El presente informe técnico documenta el estado de avance del Proyecto APT **Studio Valenur**, una plataforma web destinada a centralizar y digitalizar la gestión de clientes, servicios, reservas de horas, productos y pedidos de una PYME chilena de cuidado personal, manicura y repostería. A la semana 9 se han completado las actividades de levantamiento y análisis de requerimientos (43 requerimientos funcionales, 4 reglas de negocio y 14 requerimientos no funcionales documentados), la planificación y priorización del backlog, y el diseño de la solución (arquitectura cliente-servidor, API REST y modelo relacional normalizado). Paralelamente, el desarrollo iterativo presenta un avance adelantado respecto de la planificación: se encuentran implementados los módulos de autenticación y autorización basada en roles y permisos (RBAC), catálogo de productos y servicios con imágenes en Cloudinary, agenda y reserva de horas con control de concurrencia, ciclo completo de pedidos con contra-oferta, movimientos de bodega y notificaciones transaccionales por correo electrónico.

El informe presenta el monitoreo del plan de trabajo, los factores facilitadores y dificultadores del período, y los ajustes realizados a la propuesta —incorporación de los módulos de contra-oferta, autorregistro de clientes y recordatorios, refuerzo de los controles de seguridad y versionamiento de migraciones de base de datos—, cada uno justificado por dificultades técnicas, facilitadores del entorno y retroalimentación recibida. La metodología aplicada corresponde a un enfoque ágil basado en Scrum adaptado al contexto académico, con iteraciones verificables, control de versiones en Git/GitHub (43 commits a la fecha) y aplicación de estándares de la industria: validación de datos con schemas Zod, contraseñas con hash bcrypt, sesiones mediante JWT en cookie httpOnly, consultas parametrizadas, limitación de tasa en autenticación y aislamiento de servicios externos.

**Palabras clave:** plataforma web, API REST, RBAC, reserva de horas, ciclo de pedidos, MySQL/MariaDB, migraciones, seguridad informática, Scrum, control de versiones.

### 1.2 Abstract (English)

This technical report documents the progress status of the Capstone Project **Studio Valenur**, a web platform designed to centralize and digitize the management of clients, services, appointment bookings, products, and orders for a Chilean SME in the personal care, manicure, and pastry business. As of week 9, the requirements elicitation and analysis activities have been completed (43 functional requirements, 4 business rules, and 14 non-functional requirements documented), along with backlog planning and prioritization, and the solution design (client-server architecture, REST API, and a normalized relational model). In parallel, iterative development is ahead of schedule: the following modules are already implemented — authentication and role- and permission-based authorization (RBAC), product and service catalog with Cloudinary-hosted images, service scheduling and appointment booking with concurrency control, a complete order lifecycle with counter-offer negotiation, warehouse stock movements, and transactional email notifications.

The report presents the monitoring of the work plan, the facilitating and hindering factors of the period, and the adjustments made to the proposal — the incorporation of counter-offer, customer self-registration, and reminder modules, the reinforcement of security controls, and versioned database migrations — each justified by technical difficulties, environmental facilitators, and received feedback. The applied methodology is an agile approach based on Scrum adapted to the academic context, with verifiable iterations, version control on Git/GitHub (43 commits to date), and the application of industry standards: data validation with Zod schemas, bcrypt password hashing, JWT sessions in httpOnly cookies, parameterized queries, authentication rate limiting, and isolation of external services.

**Keywords:** web platform, REST API, RBAC, appointment booking, order lifecycle, MySQL/MariaDB, migrations, information security, Scrum, version control.

---

## 2. RESUMEN DE AVANCE DEL PROYECTO APT

### 2.1 Actividades realizadas y objetivos específicos cumplidos

Durante el período comprendido entre la semana 1 y la semana 9 se ejecutaron las actividades correspondientes a la Fase 1 (Análisis y Diseño) y se adelantó parte sustantiva de la Fase 2 (Desarrollo), tal como se detalla a continuación.

**Actividades realizadas:**

1. **Levantamiento y análisis de requerimientos (completada):** se analizaron los procesos actuales de la PYME (reservas, solicitudes de servicios y pedidos gestionados por redes sociales y mensajería) y se formalizaron en el documento `docs/requerimientos.md`: 43 requerimientos funcionales (RF-01 a RF-43), 4 reglas de negocio (RN-01 a RN-04) y 14 requerimientos no funcionales (RNF-01 a RNF-14), con priorización Alta/Media/Baja y trazabilidad hacia los objetivos específicos.
2. **Planificación y priorización (completada):** se definió el backlog priorizado, el plan de trabajo por competencias y la carta Gantt de 18 semanas (Fase 1: S1–S6; Fase 2: S7–S12; Fase 3: S13–S18).
3. **Diseño de la solución (completada, adelantada):** arquitectura cliente-servidor documentada en `docs/anexo-b-arquitectura.md` (diagramas Mermaid) y modelo relacional con diccionario de datos en `docs/anexo-c-modelo-bd.md`.
4. **Desarrollo iterativo (en curso, adelantada):** implementación de los módulos centrales en el monorepo pnpm: backend Node.js/Express (`server/`: 9 controladores, 8 archivos de rutas, 3 middlewares, 7 schemas Zod) y frontend React 18 + Vite (`client/`: páginas de administración, autenticación, pedidos, procesos y productos; Context API; capa Axios).
5. **Integración de servicios externos (en curso, adelantada):** Cloudinary para imágenes de productos/servicios y Gmail/Nodemailer para correos transaccionales (cambios de estado de pedidos, recuperación de contraseña y recordatorios), con aislamiento de fallos conforme a RNF-14.

**Cumplimiento de objetivos específicos:**

| Objetivo específico | Estado | Cómo se cumplió |
|---|---|---|
| 1. Analizar los procesos actuales de la PYME e identificar requerimientos | **Cumplido** | Documento de requerimientos con actores, RF/RN/RNF, priorización y trazabilidad (`docs/requerimientos.md`) |
| 2. Diseñar la arquitectura de software y el modelo de datos relacional | **Cumplido** | Anexo B (arquitectura por capas: rutas → middlewares → schemas → controladores → pool MySQL) y Anexo C (modelo E-R y diccionario de datos) |
| 3. Desarrollar los módulos de gestión de usuarios, servicios, reservas, productos y pedidos | **En curso (avance mayoritario)** | Módulos implementados y versionados: usuarios/roles/permisos, catálogos, productos/servicios, agenda y reservas, pedidos con contra-oferta, bodega y notificaciones |
| 4. Implementar autenticación, autorización y validación de datos | **Cumplido en lo esencial** | JWT en cookie httpOnly con expiración de 1 hora, bcrypt, RBAC con middleware `hasPermission`, schemas Zod, rate limiting en login y CORS restringido |
| 5. Integrar Gmail y Cloudinary | **Cumplido** | RF-40 a RF-43 implementados; credenciales gestionadas por variables de entorno (`.env`, `.env.example`) |
| 6. Realizar pruebas funcionales y técnicas | **En curso (diseño)** | Ejecución planificada para S16–S18; el diseño ya está completo: 19 casos de prueba trazables a RF y deuda técnica (`docs/casos-de-prueba.md`) |

### 2.2 Objetivos (versión ajustada)

Como consecuencia del levantamiento con el cliente y del monitoreo del plan, el alcance se amplió con tres capacidades no explícitas en la propuesta inicial. Los objetivos ajustados quedan como sigue (los cambios se marcan en negrita):

**Objetivo general (sin cambios):**
Desarrollar una plataforma web integral que permita centralizar y digitalizar la gestión de clientes, servicios, reservas y pedidos de una PYME dedicada a servicios de cuidado personal, manicura y comercialización de productos de repostería, mejorando la organización de la información y la gestión de las solicitudes de sus clientes.

**Objetivos específicos:**

1. Analizar los procesos actuales de gestión de clientes, servicios, reservas y pedidos de la PYME para identificar sus necesidades y requerimientos.
2. Diseñar la arquitectura de software y el modelo de datos relacional necesarios para la implementación de la plataforma web.
3. Desarrollar los módulos de gestión de usuarios, servicios, reservas, productos y pedidos de acuerdo con los requerimientos definidos, **incluyendo el autorregistro de clientes, el mecanismo de contra-oferta de horas y los recordatorios por correo electrónico**.
4. Implementar mecanismos de autenticación, autorización y validación de datos para proteger la información y controlar el acceso a las funcionalidades del sistema, **incorporando limitación de tasa en autenticación y expiración de sesión de corta duración**.
5. Integrar los servicios de Gmail y Cloudinary para gestionar las comunicaciones y los recursos multimedia asociados a la plataforma.
6. Realizar pruebas funcionales y técnicas para verificar el correcto funcionamiento de la plataforma y el cumplimiento de los requerimientos establecidos, **dando tratamiento prioritario a la deuda técnica registrada (seguridad e integridad transaccional)**.

### 2.3 Metodología (versión ajustada)

Se mantiene la **metodología ágil basada en Scrum, adaptada al contexto académico individual**, definida en la Fase 1, con los siguientes ajustes metodológicos derivados del monitoreo:

- **Iteraciones solapadas con el diseño:** dado que existía una base de desarrollo previa, el desarrollo iterativo se inició en paralelo al cierre formal del diseño. Para no comprometer la disciplina del proceso, cada incremento de código quedó condicionado a su trazabilidad con un requerimiento documentado y a su registro en Git.
- **Registro formal de deuda técnica:** se incorporó como práctica permanente el documento `docs/contexto/deuda-tecnica.md`, que inventaría hallazgos (bugs, riesgos de seguridad, concurrencia, rendimiento) con priorización Alta/Media/Baja, alimentando la planificación de las iteraciones siguientes y la fase de pruebas.
- **Documentación viva por funcionalidad:** se incorporó la carpeta `docs/contexto/` (8 documentos de arquitectura y 10 de funcionalidades), que mantiene la documentación sincronizada con el código real, facilitando la mantenibilidad y la evaluación del proyecto.

El resto de las etapas metodológicas (levantamiento, planificación, diseño, desarrollo iterativo, integración, pruebas y validación, evaluación y mejora, documentación y cierre) se mantiene según lo definido en la Fase 1.

### 2.4 Evidencias de avance y resguardo de la calidad

**Descripción y justificación de las evidencias:**

| ID | Evidencia | Ubicación en el repositorio | Cómo da cuenta del desarrollo |
|---|---|---|---|
| E1 | Documento de requerimientos (43 RF, 4 RN, 14 RNF) con priorización y estado | `docs/requerimientos.md` | Demuestra la ingeniería de requisitos y la trazabilidad con los objetivos |
| E2 | Diagramas de arquitectura (capas, flujo de petición, despliegue) | `docs/anexo-b-arquitectura.md` | Evidencia el diseño de la solución antes y durante la implementación |
| E3 | Modelo entidad-relación y diccionario de datos | `docs/anexo-c-modelo-bd.md`, `docs/img/diagrama-er.png` | Evidencia el diseño del almacenamiento de datos |
| E4 | Código fuente backend (API REST: rutas, middlewares, controladores, schemas) | `server/` (9 controladores, 8 rutas, 3 middlewares, 7 schemas) | Evidencia la programación del servidor y los estándares aplicados |
| E5 | Código fuente frontend (SPA React: páginas, componentes, Context API, capa Axios) | `client/src/` | Evidencia la programación del cliente y la separación de responsabilidades |
| E6 | Esquema de base de datos y migraciones versionadas | `db_bodega.sql`, `db_migracion_agenda_servicios.sql`, `db_migracion_cliente_autorregistro.sql`, `db_migracion_contraoferta.sql`, `db_migracion_recordatorios.sql`, `docker-compose.yml` | Evidencia el almacenamiento de datos y la evolución controlada del esquema |
| E7 | Historial de control de versiones | Repositorio Git/GitHub, 43 commits (2026-08-01 a 2026-09-22), `docs/ANEXO_D_Evidencias_Control_Versiones.md` | Evidencia la trazabilidad, continuidad y gestión del desarrollo |
| E8 | Registro de deuda técnica priorizado | `docs/contexto/deuda-tecnica.md` | Evidencia la evaluación y mejora continua y prepara la fase de pruebas |
| E9 | Casos de prueba diseñados (19 casos trazables a RF y a deuda técnica) | `docs/casos-de-prueba.md` | Evidencia el diseño de la validación con estándares de la disciplina y prepara la ejecución de S16–S18 |

**Resguardo de la calidad (aspectos propios de la disciplina):**

La calidad del proyecto se resguarda mediante estándares de desarrollo vigentes en la industria, aplicados de forma transversal y verificables en el código:

- **Seguridad:** hash de contraseñas con bcrypt; sesión con JWT en cookie `httpOnly` y expiración de 1 hora; autorización RBAC verificada por middleware en cada operación protegida; validación de entradas con schemas Zod compartidos entre cliente y servidor; consultas parametrizadas (prepared statements) que previenen SQL Injection; CORS restringido al origen del frontend; limitación de tasa (rate limiting) en el endpoint de autenticación; secretos fuera del repositorio (`.env` con `.env.example` de referencia).
- **Integridad de datos:** claves únicas para impedir duplicidad (correo, agenda por servicio/día/hora); transacciones en operaciones de pedido con reserva de hora (RN-04); liberación automática de horas al cancelar o rechazar pedidos (RF-27); historial de estados de pedidos como auditoría (RF-38); normalización de zona horaria UTC ↔ America/Santiago (RN-03).
- **Mantenibilidad:** arquitectura por capas con separación de responsabilidades (rutas, middlewares, schemas, controladores, capa de datos); monorepo pnpm con workspaces; documentación técnica viva por pieza de arquitectura y funcionalidad (`docs/contexto/`).
- **Confiabilidad:** aislamiento de servicios externos (Gmail, Cloudinary) de modo que su fallo no detiene el funcionamiento principal (RNF-14); manejo de errores con códigos HTTP semánticos (400, 401, 403, 409, 500).
- **Gestión:** control de versiones Git con remoto en GitHub, commits frecuentes y descriptivos, y anexo formal de evidencias de versionamiento.

**Adjunto de evidencias:** las evidencias E1 a E8 se adjuntan en la sección de Anexos (sección 8), mediante los documentos referenciados y capturas de la aplicación en funcionamiento. `[COMPLETAR: insertar capturas de pantalla de las principales vistas: login, catálogo, reserva de horas, flujo de pedido y panel de administración]`

---

## 3. MONITOREO DEL PLAN DE TRABAJO

### 3.1 Plan de trabajo con estado de avance y ajustes

Estados posibles: **Completado / En curso / Con retraso / No iniciado / Ajustada**.

| Competencia | Actividad | Recursos | Duración | Responsable | Observaciones | Estado de avance | Ajustes |
|---|---|---|---|---|---|---|---|
| Diseñar y adaptar procesos de ingeniería de requisitos | 1. Levantamiento y análisis de requerimientos | Reuniones con el cliente, documentación, gestión de tareas | S1–S4 | Jesús Castro | Facilitador: acceso directo al cliente real | **Completado** | Se amplió el alcance con contra-oferta, autorregistro y recordatorios |
| Evaluar y gestionar proyectos durante todo su ciclo de vida | 2. Planificación y priorización | Git/GitHub, gestión de tareas, carta Gantt | S5–S8 | Jesús Castro | Priorización Alta/Media/Baja aplicada al backlog | **Completado** | Sin ajustes |
| Diseñar y generar soluciones de software de calidad | 3. Diseño de la solución | VS Code, diagramación Mermaid, MySQL/MariaDB | S8–S11 | Jesús Castro | Facilitador: base de desarrollo previa aceleró el diseño | **Completado (adelantado)** | Se adelantó; arquitectura y modelo E-R documentados en Anexos B y C |
| Diseñar y generar soluciones de software de calidad | 4. Desarrollo iterativo | React, Node.js/Express, MySQL, VS Code, Git | S11–S17 | Jesús Castro | Dificultad: zonas horarias y concurrencia en reservas; restos de código legado (Mongoose) en controlador de pedidos | **En curso (iniciada adelantada)** | Inicio anticipado por base previa; se condicionó cada incremento a trazabilidad con requerimientos |
| Diseñar y generar soluciones de software de calidad | 5. Integración de servicios externos | Cloudinary, Gmail/Nodemailer, credenciales `.env` | S13–S18 | Jesús Castro | Dificultad: gestión segura de credenciales de correo | **En curso (adelantada)** | Se integró antes de lo previsto; credenciales cifradas y excluidas del repositorio |
| Diseñar soluciones con foco en calidad, seguridad y sostenibilidad | 6. Pruebas y validación | Casos de prueba, herramientas de API, MySQL | S16–S18 | Jesús Castro | La deuda técnica registrada alimentó el diseño de los casos de prueba | **En curso (diseño completado; ejecución S16–S18)** | Se enriquece con el registro de deuda técnica y 19 casos de prueba diseñados (`docs/casos-de-prueba.md`) |
| Evaluar y gestionar proyectos durante todo su ciclo de vida | 7. Evaluación y mejora | Registro de deuda técnica, rúbricas | S17–S18 | Jesús Castro | Práctica ya incorporada de forma continua | **No iniciado** | Se institucionalizó `deuda-tecnica.md` como práctica permanente |
| Evaluar y gestionar proyectos durante todo su ciclo de vida | 8. Documentación y cierre | Documentación técnica, Git/GitHub | S18 | Jesús Castro | Documentación viva ya en curso (`docs/contexto/`) | **No iniciado** | Se adelantó parcialmente con documentación viva por funcionalidad |

### 3.2 Factores que han facilitado y/o dificultado el desarrollo del plan de trabajo

**Facilitadores:**

1. **Base de desarrollo previa funcional:** la existencia de una plataforma base con autenticación, validaciones y conexión a base de datos permitió adelantar el desarrollo iterativo y concentrar el esfuerzo en completar y consolidar módulos de negocio.
2. **Acceso directo al cliente real:** las reuniones con los administradores de la PYME permitieron validar requerimientos y detectar necesidades no previstas (contra-oferta de horas, autorregistro de clientes, recordatorios).
3. **Stack tecnológico con amplio soporte:** React, Node.js/Express y MySQL/MariaDB cuentan con documentación extensa, lo que redujo los tiempos de resolución de problemas.
4. **Infraestructura reproducible:** la base de datos MariaDB 10.4 se despliega con Docker Compose, eliminando diferencias de entorno y facilitando la recuperación ante errores.
5. **Control de versiones disciplinado:** el historial Git (43 commits) permitió revertir errores, auditar cambios y evidenciar la continuidad del trabajo.

**Dificultades y acciones tomadas:**

| Dificultad | Acción tomada / por tomar |
|---|---|
| Inconsistencias de zona horaria entre la base de datos (UTC) y la zona local (America/Santiago), que generaban horas de reserva desplazadas | Se normalizó la conversión de sellos de tiempo entre backend y base de datos (RN-03); verificado con casos de reserva en distintos horarios (commits `timezone arreglado`, `manejo de horas reservas fix`) |
| Riesgo de doble reserva de un mismo horario por concurrencia | Se implementó control de conflicto a nivel de base de datos (clave única) y rechazo de reservas vencidas o no programadas (RF-25, RF-26) |
| Restos de código legado (referencias a Mongoose y columnas inexistentes) en el controlador de pedidos | Se registraron en `docs/contexto/deuda-tecnica.md` con prioridad alta; su corrección está planificada para la fase de pruebas |
| Gestión segura de credenciales de correo (Gmail) | Migración a variables de entorno con `.env.example` cifrado de referencia; el archivo `.env` quedó excluido por `.gitignore` |
| Crecimiento del alcance por nuevos requerimientos del cliente | Se priorizó el núcleo (autenticación, catálogo, reservas, pedidos) y se difirieron funcionalidades secundarias (pagos en línea, PWA, facturación) |

### 3.3 Actividades no iniciadas o retrasadas

| Actividad | Estado | Motivo | Estrategia para no afectar el proyecto |
|---|---|---|---|
| 6. Pruebas y validación (S16–S18) | En curso (diseño de casos completado; ejecución pendiente) | La ejecución corresponde a Fase 3 según la planificación | Ya se diseñaron 19 casos de prueba trazables a los RF de prioridad Alta y a los hallazgos de deuda técnica (`docs/casos-de-prueba.md`), con criterios de aceptación por módulo; la ejecución se documentará en la sección 7 de dicho documento |
| 7. Evaluación y mejora (S17–S18) | No iniciado | Depende de los resultados de las pruebas | La evaluación continua ya opera mediante el registro de deuda técnica, lo que reducirá la carga de la fase formal |
| 8. Documentación y cierre (S18) | No iniciado | Es la actividad de cierre del proyecto | La documentación viva (`docs/contexto/`) y los anexos técnicos ya están adelantados, por lo que el cierre consistirá en consolidar y revisar, no en producir desde cero |

Ninguna actividad planificada para el período S1–S9 presenta retraso; por el contrario, las actividades 3, 4 y 5 se adelantaron.

### 3.4 Actividades ajustadas o eliminadas

| Actividad | Ajuste realizado | Justificación |
|---|---|---|
| 4. Desarrollo iterativo | **Ajustada:** inicio anticipado (solapado con el diseño) en lugar de esperar a S11 | Facilitador: la base de desarrollo previa hizo innecesario esperar; para mantener el rigor se condicionó cada incremento a trazabilidad con requerimientos y registro en Git |
| 5. Integración de servicios externos | **Ajustada:** integración temprana de Cloudinary y Gmail | Dificultad mitigada preventivamente: la Fase 1 identificaba el riesgo de problemas de configuración de servicios externos; integrarlos temprano permitió detectar y resolver la gestión de credenciales con tiempo |
| 6. Pruebas y validación | **Ajustada:** se enriquece con el registro de deuda técnica como insumo | Retroalimentación del proceso: la revisión del código detectó hallazgos que deben tratarse sistemáticamente y no de forma informal |
| 8. Documentación y cierre | **Ajustada:** documentación viva continua en lugar de documentación solo al final | Facilitador: documentar por funcionalidad a medida que se desarrolla reduce el riesgo de documentación desactualizada y mejora la mantenibilidad |
| — | **Actividades eliminadas:** ninguna | El alcance planificado sigue vigente; solo se amplió con los módulos indicados en la sección 2.2 |

---

## 4. AJUSTES A PARTIR DEL MONITOREO

### 4.1 Análisis de las observaciones del plan de trabajo

El monitoreo del plan evidencia un cumplimiento favorable de la Fase 1 y un avance adelantado en la Fase 2. Los aspectos que **facilitaron** la ejecución fueron la base de desarrollo previa, el acceso directo al cliente y la infraestructura reproducible con Docker. Los aspectos que **obstaculizaron** la ejecución fueron de naturaleza principalmente técnica: la gestión de zonas horarias, el control de concurrencia en reservas, la presencia de código legado en el módulo de pedidos y la necesidad de endurecer los controles de seguridad detectados durante la revisión del código.

Estos obstáculos se abordaron con acciones concretas ya ejecutadas (normalización de zonas horarias, claves únicas contra doble reserva, migración de credenciales a variables de entorno, implementación de rate limiting y expiración de sesión de 1 hora) y con acciones planificadas (corrección priorizada de la deuda técnica durante la fase de pruebas).

### 4.2 Ajustes propuestos y su justificación

| N° | Ajuste realizado o por realizar | Justificación (dificultad / facilitador / retroalimentación) |
|---|---|---|
| A1 | **Ampliación de alcance:** incorporación de los módulos de contra-oferta de horas, autorregistro de clientes y recordatorios por correo (con sus migraciones: `db_migracion_contraoferta.sql`, `db_migracion_cliente_autorregistro.sql`, `db_migracion_recordatorios.sql`) | *Retroalimentación del cliente:* surgieron como necesidades reales durante el levantamiento; *facilitador:* la arquitectura modular permitió incorporarlos sin rediseñar |
| A2 | **Refuerzo de seguridad:** rate limiting en login, expiración de sesión a 1 hora, corrección del cierre de sesión (cookie), sanitización de edición de perfil y credenciales de correo cifradas | *Retroalimentación del docente:* [COMPLETAR: precisar la observación recibida en la revisión de la Fase 1, p. ej., "profundizar en los controles de seguridad"]; *dificultad:* los hallazgos de seguridad detectados en la revisión propia del código |
| A3 | **Normalización de zonas horarias (RN-03)** entre MariaDB (UTC) y la aplicación (America/Santiago) | *Dificultad:* bug real que desplazaba las horas reservadas; resuelto y verificado |
| A4 | **Versionamiento de migraciones de base de datos** integradas en `db_bodega.sql` | *Dificultad:* los cambios de esquema sin control generaban divergencias entre entornos; *facilitador:* Docker Compose permitió validar cada migración desde cero |
| A5 | **Regla de negocio ajustada:** RUT opcional en el autorregistro de clientes (con validación de formato cuando se ingresa) | *Retroalimentación del cliente:* exigir RUT reducía la conversión de registros; se mantuvo la validación de formato para resguardar la calidad del dato |
| A6 | **Práctica metodológica nueva:** registro permanente de deuda técnica priorizado (35 hallazgos) como insumo de la fase de pruebas | *Dificultad:* hallazgos dispersos corrían riesgo de olvidarse; *facilitador:* la documentación viva permite tratarlos sistemáticamente |
| A7 | **Plan de tratamiento de deuda técnica (por realizar, S16–S18):** corrección prioritaria de seguridad e integridad transaccional (schemas de pedidos por conectar a validación, transacciones en confirmación de pedidos, verificación de usuario activo en el middleware de autenticación) | *Dificultad:* detectada en la revisión del código; *retroalimentación del docente:* [COMPLETAR: vincular con la observación recibida] |

### 4.3 Incorporación de la retroalimentación del docente

`[COMPLETAR: transcribir aquí la retroalimentación efectiva entregada por el docente en la presentación de la Fase 1 y en la revisión de este avance, e indicar para cada observación cómo fue incorporada. Estructura sugerida:]`

| Observación del docente | Cómo se incorporó en el proyecto |
|---|---|
| [Observación 1] | [Acción concreta y evidencia asociada] |
| [Observación 2] | [Acción concreta y evidencia asociada] |
| [Observación 3] | [Acción concreta y evidencia asociada] |

---

## 5. CONCLUSIONES INDIVIDUALES (ENGLISH)

### Individual Conclusions — Jesús Castro

Reaching this progress milestone of the Capstone project allowed me to verify, with concrete evidence, that the decisions made during the design phase were sound. The requirements engineering work proved to be the most valuable asset of the project: having 43 functional requirements documented, prioritized, and traceable made it possible to absorb scope changes — such as the counter-offer mechanism, customer self-registration, and email reminders — without losing control of the plan. I learned that an adjustment to a project is not a failure of planning but a managed response to real stakeholder needs, as long as every change is justified and traceable.

From a technical standpoint, this phase consolidated my full-stack and security competencies. Implementing role-based access control, JWT sessions in httpOnly cookies, bcrypt hashing, Zod validation, rate limiting, and parameterized queries showed me how industry standards are applied as an integrated set of layers rather than isolated features. The hardest challenges — timezone normalization between UTC and America/Santiago, and concurrency control for appointment booking — taught me that data integrity problems must be solved at the database level first, and only then refined in the application layer. Keeping a prioritized technical debt register also changed the way I work: instead of fixing issues informally, I now treat quality as a managed backlog that feeds the testing phase.

Finally, applying an adapted Scrum methodology with verifiable iterations and disciplined version control (43 commits) demonstrated that the plan is not only being followed but is ahead of schedule, with all Phase 1 objectives achieved and development already in progress. The main pending work — automated testing and the treatment of the registered technical debt — is clearly delimited and scheduled, so the project remains feasible within the academic timeframe.

---

## 6. REFLEXIÓN (ENGLISH)

### Personal Reflection — Jesús Castro

This phase of the project confronted me with an important professional lesson: real software does not evolve in a straight line. The original plan had to be adjusted because the client expressed new needs, because technical difficulties appeared where I did not expect them (timezones, concurrency, legacy code), and because the review of my own code revealed security gaps. Accepting these adjustments as a natural part of engineering — and documenting them rigorously instead of hiding them — is, in my view, what separates a professional deliverable from an academic exercise.

I also reflected on the value of evidence. In a thesis-level project, claims must be demonstrable: every statement in this report is backed by an artifact in the repository, whether it is a requirements document, a migration script, a diagram, or a commit. Building this traceability discipline made me a better engineer, because it forced me to keep the documentation alive and synchronized with the actual code, and because it will allow any professional reviewer — my teacher, an examiner, or a future employer — to audit the project without needing my verbal explanation.

Looking ahead to the final phase, my main commitment is to raise the quality bar: connect the remaining validation schemas, wrap critical operations in database transactions, add automated tests, and resolve the prioritized technical debt. This project confirmed my interest in backend and full-stack development with a focus on security, and it showed me that the true value of an informatics engineer lies in transforming the real processes of an organization into reliable, maintainable, and secure software.

---

## 7. FUENTES Y REFERENCIAS

- Duoc UC. (s. f.). *Guía Estudiante — Desarrollo Proyecto APT, Fase 2. Programa PTY4614.* Documento interno de la asignatura.
- Duoc UC. (s. f.). *Pauta de Evaluación — Informe de avance del Proyecto APT.* Documento interno de la asignatura.
- Schwaber, K., & Sutherland, J. (2020). *The Scrum Guide.* https://scrumguides.org
- Sitio oficial de React. https://react.dev
- Documentación de Node.js. https://nodejs.org
- Documentación de Express. https://expressjs.com
- Documentación de MySQL / MariaDB. https://dev.mysql.com / https://mariadb.org
- Documentación de Zod. https://zod.dev
- Documentación de Cloudinary. https://cloudinary.com/documentation
- Documentación de Nodemailer. https://nodemailer.com
- OWASP. *OWASP Top 10 — Web Application Security Risks.* https://owasp.org/www-project-top-ten/

---

## 8. ANEXOS

- **Anexo A:** Levantamiento y análisis de requerimientos — `docs/requerimientos.md`.
- **Anexo B:** Arquitectura de la solución (diagramas) — `docs/anexo-b-arquitectura.md`.
- **Anexo C:** Modelo entidad-relación y diccionario de datos — `docs/anexo-c-modelo-bd.md`, `docs/img/diagrama-er.png`, `docs/img/diagrama-resumen.png`.
- **Anexo D:** Evidencias de control de versiones — `docs/ANEXO_D_Evidencias_Control_Versiones.md` (43 commits, 2026-08-01 a 2026-09-22).
- **Anexo E:** Documentación técnica viva (arquitectura y funcionalidades) — `docs/contexto/`.
- **Anexo F:** Registro de deuda técnica priorizado — `docs/contexto/deuda-tecnica.md`.
- **Anexo G:** Esquema de base de datos y migraciones — `db_bodega.sql`, `db_migracion_*.sql`, `docker-compose.yml`.
- **Anexo H:** Capturas de la aplicación en funcionamiento. `[COMPLETAR: insertar capturas: inicio de sesión, catálogo de productos/servicios, reserva de horas, creación y aprobación de pedido, contra-oferta, panel de administración, notificación por correo]`
- **Anexo I:** Casos de prueba diseñados — `docs/casos-de-prueba.md`.

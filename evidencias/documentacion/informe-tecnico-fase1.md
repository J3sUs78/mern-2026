# INFORME TÉCNICO — DEFINICIÓN PROYECTO APT

## Studio Valenur: Plataforma Web de Gestión para PYME de Cuidado Personal, Manicura y Repostería

---

**Asignatura:** Proyecto de Título / Capstone (PTY4614)

**Sigla:** PTY4614

**Unidad de competencia:** Diseñar y generar soluciones de software de calidad; ingeniería de requisitos; gestión del ciclo de vida del proyecto; soluciones con foco en calidad, seguridad y sostenibilidad.

**Nombre del estudiante:** Jesús Castro

**Fecha:** Semana 4 — Presentación del diseño del Proyecto APT

---

## ÍNDICE

1. Resumen (Abstract) — Español e Inglés
2. Descripción breve del Proyecto APT y justificación de su relevancia
3. Relación del Proyecto APT con las competencias del perfil de egreso
4. Relación del Proyecto APT con los intereses profesionales
5. Factibilidad del Proyecto APT en el marco de la asignatura
6. Objetivos
7. Metodología de trabajo
8. Plan de trabajo y Carta Gantt
9. Evidencias del Proyecto APT y su justificación
10. Conclusiones individuales
11. Reflexión
12. Fuentes y referencias
13. Anexos

---

## 1. RESUMEN O ABSTRACT

### 1.1 Resumen (Español)

El presente informe técnico describe el diseño de una solución de software destinada a la digitalización y centralización de los procesos de gestión de una PYME chilena dedicada a servicios de cuidado personal, manicura y comercialización de productos de repostería y similares. La problemática identificada corresponde a la dispersión de la información en distintos canales de comunicación (redes sociales y mensajería), lo que dificulta el seguimiento de clientes, reservas, servicios y pedidos.

La solución propuesta, denominada **Studio Valenur**, consiste en una plataforma web con arquitectura cliente-servidor compuesta por un frontend desarrollado en React (Vite) y un backend basado en Node.js y Express que expone una API REST. La información será administrada mediante una base de datos relacional MySQL/MariaDB, desplegada a través de contenedores Docker. La plataforma contempla gestión de usuarios, clientes, servicios, disponibilidad de horarios, reservas, productos y pedidos, incorporando mecanismos de autenticación y autorización basados en roles y permisos (RBAC), validación de datos mediante schemas (Zod), middlewares, controladores y manejo de errores. Se integran servicios externos como Cloudinary para el almacenamiento de recursos multimedia y Gmail para el envío de notificaciones transaccionales.

El desarrollo se realizará mediante una metodología ágil basada en Scrum, adaptada al contexto académico individual, organizada en ciclos iterativos que van desde el levantamiento de requerimientos hasta las pruebas, la documentación y la preparación para el despliegue. El objetivo es entregar una solución funcional, segura, mantenible y alineada con las necesidades reales del negocio, aplicando las competencias propias de la Ingeniería Informática y buenas prácticas de la industria.

**Palabras clave:** plataforma web, digitalización, gestión de servicios, reservas, pedidos, base de datos relacional, seguridad informática, React, Node.js, MySQL.

### 1.2 Abstract (English)

This technical report describes the design of a software solution aimed at digitizing and centralizing the management processes of a Chilean SME dedicated to personal care services, manicure, and the commercialization of pastry and similar products. The identified problem corresponds to the dispersion of information across different communication channels (social media and messaging), which hinders the tracking of clients, bookings, services, and orders.

The proposed solution, named **Studio Valenur**, is a web platform based on a client-server architecture consisting of a frontend developed in React (Vite) and a backend based on Node.js and Express that exposes a REST API. The information will be managed through a relational database MySQL/MariaDB, deployed through Docker containers. The platform includes management of users, clients, services, schedule availability, bookings, products, and orders, incorporating authentication and authorization mechanisms based on roles and permissions (RBAC), data validation through schemas (Zod), middlewares, controllers, and error handling. External services such as Cloudinary for multimedia storage and Gmail for transactional email notifications are integrated.

Development will follow an agile methodology based on Scrum, adapted to the individual academic context and organized in iterative cycles ranging from requirements gathering to testing, documentation, and deployment preparation. The goal is to deliver a functional, secure, maintainable solution aligned with the real needs of the business, applying the competencies of Software Engineering and industry best practices.

**Keywords:** web platform, digitalization, service management, bookings, orders, relational database, information security, React, Node.js, MySQL.

---

## 2. DESCRIPCIÓN BREVE DEL PROYECTO APT Y JUSTIFICACIÓN DE SU RELEVANCIA

### 2.1 Descripción del Proyecto APT

Studio Valenur es una plataforma web integral destinada a una PYME dedicada a la prestación de servicios de cuidado personal, manicura y la comercialización de productos de repostería y similares. La plataforma permitirá centralizar y digitalizar la gestión de clientes, usuarios, servicios, reservas y pedidos, facilitando la interacción de los clientes con la organización y mejorando la organización interna del negocio.

El sistema contempla funcionalidades de registro e inicio de sesión, gestión de roles y permisos, reserva de horas, generación y seguimiento de pedidos, administración de productos y servicios, y notificación mediante correo electrónico. La arquitectura considerada es una arquitectura web escalable compuesta por:

- **Frontend:** React con Vite y Tailwind CSS.
- **Backend:** Node.js con Express y una API REST.
- **Base de datos:** MySQL/MariaDB levantada mediante contenedor Docker.
- **Integraciones externas:** Cloudinary (recursos multimedia) y Gmail (notificaciones por correo).

La solución incorpora buenas prácticas de ingeniería de software tales como separación de responsabilidades, arquitectura modular, validación de datos mediante schemas, middlewares, controladores, manejo de errores, autenticación y autorización, así como medidas de seguridad orientadas a prevenir vulnerabilidades como SQL Injection y accesos no autorizados.

### 2.2 Justificación de la Relevancia para el Campo Laboral

El proyecto surge de una necesidad real de una PYME chilena. Actualmente, las solicitudes de los clientes se reciben mediante distintos canales (redes sociales y mensajería), lo que genera que la información sobre clientes, reservas, servicios y pedidos esté distribuida en múltiples lugares. Esta situación dificulta el seguimiento de las solicitudes, aumenta el riesgo de errores en la coordinación de horarios, puede generar pérdida o duplicidad de información e incrementa la carga administrativa del negocio.

La transformación de procesos manuales o distribuidos en procesos digitales centralizados constituye una de las aplicaciones prácticas de la ingeniería de software y un aporte concreto al proceso de digitalización de las PYMEs. Desde el punto de vista del campo laboral de la carrera, la solución exige aplicar conocimientos de ingeniería de requisitos, diseño y desarrollo de software, bases de datos relacionales, desarrollo web full-stack, integración de servicios externos y seguridad informática, competencias directamente vinculadas con el perfil de un Ingeniero en Informática.

El aporte de valor del proyecto consiste en desarrollar una plataforma que centralice estos procesos en un único sistema, permitiendo gestionar usuarios, clientes, servicios, disponibilidad de horarios, reservas, productos y pedidos, proporcionando una estructura organizada para administrar la información y facilitando la interacción entre la PYME y sus clientes.

La problemática impacta principalmente a dos grupos: los administradores del negocio, quienes deben revisar y organizar información proveniente de diferentes canales; y los clientes, quienes deben recurrir a distintos medios para solicitar información, reservar servicios o realizar pedidos, con dificultades para realizar el seguimiento de sus solicitudes.

---

## 3. RELACIÓN DEL PROYECTO APT CON LAS COMPETENCIAS DEL PERFIL DE EGRESO

El proyecto se relaciona directamente con el perfil de egreso del Ingeniero en Informática, ya que contempla el análisis de una problemática real de una organización y el diseño, desarrollo e implementación de una solución tecnológica destinada a resolver sus necesidades. No se trata de la construcción aislada de una aplicación, sino de un proceso integral que exige comprender el contexto y los procesos del negocio, transformar sus necesidades en requerimientos y materializarlos en una solución funcional, segura y mantenible.

Para ello, el proyecto integra de manera articulada las distintas competencias del perfil de egreso. Por un lado, requiere aplicar la ingeniería de requisitos para identificar y priorizar las necesidades de la PYME, traducirlas en especificaciones claras y validarlas con los actores involucrados. Por otro lado, exige el diseño y desarrollo de una solución de software de calidad, considerando una arquitectura cliente-servidor, la separación de responsabilidades entre frontend y backend y la aplicación de buenas prácticas de la industria.

Asimismo, el proyecto contempla el diseño e implementación de un modelo de base de datos relacional que permita almacenar y relacionar la información de usuarios, clientes, servicios, reservas, productos y pedidos de manera consistente y escalable. Implica también la gestión del proyecto durante todo su ciclo de vida —análisis, diseño, implementación, pruebas, documentación y preparación para el despliegue—, junto con la integración de servicios externos como Gmail y Cloudinary. Finalmente, la seguridad es considerada como un componente transversal desde el diseño, mediante autenticación, autorización, control de roles y permisos, validación de datos y medidas orientadas a prevenir vulnerabilidades como SQL Injection y accesos no autorizados.

De esta manera, el Proyecto APT constituye una instancia para demostrar la capacidad de integrar conocimientos técnicos, metodologías de desarrollo y buenas prácticas de ingeniería de software, considerando tanto las necesidades de la organización como la experiencia de los usuarios finales. La relación con cada competencia y la forma en que será utilizada se detalla a continuación.

### 3.1 Diseñar y generar soluciones de software innovadoras y de calidad

Se aplica mediante el diseño y desarrollo de una plataforma web orientada a resolver una necesidad concreta de una PYME. Se consideran las etapas del ciclo de vida del software, desde el levantamiento de requerimientos hasta el diseño, implementación, pruebas y preparación para el despliegue. El uso de buenas prácticas permitirá construir una solución modular y mantenible con una estructura organizada entre frontend y backend.

### 3.2 Diseñar y generar soluciones que permitan resolver requerimientos de información considerando bases de datos relacionales

La plataforma administra información relacionada de forma transversal: usuarios, clientes, servicios, reservas, productos y pedidos. Para ello se utiliza MySQL como sistema de gestión de base de datos relacional, diseñando un modelo de datos que permite almacenar y relacionar la información de manera consistente y escalable. Esto centraliza los datos que se encontraban distribuidos en distintos canales, facilitando su consulta y administración.

### 3.3 Diseñar y adaptar procesos de ingeniería de requisitos

Esta competencia es el origen del proyecto: la solución parte de una problemática existente dentro de la organización. Se identifican las necesidades de la PYME, se analizan sus procesos actuales y se transforman en requerimientos funcionales y no funcionales priorizados. A partir de este análisis se determinan las funcionalidades de la plataforma: gestión de usuarios, servicios, reservas, productos y pedidos, considerando los procesos reales de los usuarios y de la organización.

### 3.4 Evaluar y gestionar proyectos durante todo su ciclo de vida

Se aplica mediante la planificación, organización y seguimiento de las etapas del proyecto: análisis, diseño, implementación, pruebas y preparación para el despliegue. Se utilizarán herramientas y prácticas como Git y GitHub para gestionar los cambios, controlar versiones y mantener una organización adecuada del código y de las funcionalidades implementadas, permitiendo responder ante cambios o nuevos requerimientos.

### 3.5 Diseñar soluciones considerando calidad, seguridad y sostenibilidad

Especialmente relevante, pues la plataforma maneja información de usuarios, clientes, reservas y pedidos. La seguridad se considera desde el diseño mediante autenticación y autorización, control de roles y permisos (RBAC), validación de datos mediante schemas, middlewares y medidas para prevenir SQL Injection y accesos no autorizados. La separación frontend/backend y la arquitectura modular permitirán una solución mantenible y ampliable.

---

## 4. RELACIÓN DEL PROYECTO APT CON LOS INTERESES PROFESIONALES

Los intereses profesionales del autor se centran en el desarrollo de software, especialmente aplicaciones web full-stack, el diseño de arquitecturas de software, el desarrollo de sistemas backend, la gestión de bases de datos y la implementación de soluciones seguras y escalables.

El proyecto se relaciona directamente con estos intereses por las siguientes razones:

- **Desarrollo full-stack:** La utilización de React para la interfaz y Node.js con Express para el servidor permite aplicar conocimientos full-stack y comprender la interacción entre las capas de una aplicación web.
- **Desarrollo backend:** El diseño de APIs REST, implementación de controladores, middlewares, validación mediante schemas, autenticación y autorización, manejo de errores y separación de responsabilidades acercan el trabajo a prácticas utilizadas en proyectos profesionales.
- **Bases de datos relacionales:** El diseño y uso de MySQL para administrar usuarios, clientes, servicios, reservas, productos y pedidos permite aplicar modelamiento de datos, relaciones entre entidades, consultas y gestión de información en una aplicación real.
- **Seguridad informática aplicada al desarrollo:** La implementación de autenticación, autorización, validación de entradas y protección frente a vulnerabilidades como SQL Injection posiciona la seguridad como parte integral del desarrollo.
- **Integración de servicios externos:** Gmail y Cloudinary amplían la experiencia más allá del desarrollo aislado, incorporando herramientas que forman parte de arquitecturas tecnológicas reales.

El proyecto permitirá construir experiencia práctica en la resolución de problemas tecnológicos y fortalecer la capacidad de tomar decisiones técnicas considerando seguridad, mantenibilidad, calidad y utilidad para los usuarios, aspectos relevantes para el desempeño profesional como Ingeniero en Informática en roles de desarrollo full-stack y backend.

---

## 5. FACTIBILIDAD DEL PROYECTO APT EN EL MARCO DE LA ASIGNATURA

El desarrollo del Proyecto APT se considera factible dentro del período académico por las siguientes razones:

### 5.1 Duración del semestre y horas asignadas

El proyecto será desarrollado durante el semestre correspondiente a la asignatura, distribuyéndose en etapas: levantamiento y análisis de requerimientos, diseño de la solución, modelamiento de la base de datos, desarrollo de frontend y backend, integración de servicios, pruebas y preparación para la implementación. Las horas se distribuyen planificadamente entre análisis, diseño, programación, pruebas, documentación y corrección de errores, con objetivos y entregables parciales que facilitan el seguimiento del avance. Para controlar el alcance, se priorizan las funcionalidades principales (usuarios, servicios, reservas, productos y pedidos), dejando funcionalidades secundarias para etapas posteriores.

### 5.2 Recursos y materiales requeridos

Los recursos principales corresponden a: computador personal; Visual Studio Code; Node.js y gestor de paquetes (pnpm); React para el frontend; Node.js y Express para el backend; MySQL/MariaDB con Docker; Git y GitHub para control de versiones; Cloudinary para imágenes; Gmail para notificaciones; y herramientas de prueba y depuración de APIs. La mayoría son herramientas de software disponibles, por lo que no representan una barrera económica significativa. El uso de Cloudinary permite delegar el almacenamiento de recursos multimedia, evitando sobrecargar la base de datos principal. Se requiere conexión a Internet para el desarrollo e integración de servicios.

### 5.3 Factores que facilitan el desarrollo

- **Contexto organizacional real:** permite obtener información de la PYME y validar funcionalidades desarrolladas.
- **Tecnologías ampliamente utilizadas:** React, Node.js, Express y MySQL poseen abundante documentación y soporte técnico.
- **Servicios externos disponibles:** Cloudinary y Gmail complementan las funcionalidades de la plataforma.
- **Base inicial de desarrollo:** existe una base previa con separación frontend/backend, autenticación, validaciones, middlewares, controladores, conexión a base de datos e integración con servicios externos, lo que permite concentrar el trabajo del semestre en mejorar, completar, probar y consolidar la solución.

### 5.4 Factores que dificultan el desarrollo y medidas de solución

| Factor | Medida de solución |
|---|---|
| Cambios o nuevos requerimientos del cliente | Establecer un alcance inicial y priorizar los requerimientos fundamentales; incorporar funcionalidades adicionales solo si el tiempo lo permite. |
| Problemas técnicos con servicios externos (Gmail, Cloudinary), APIs o configuración | Realizar pruebas tempranas de integraciones y mantener una arquitectura que permita aislar los componentes externos del funcionamiento principal. |
| Dificultades con carga, almacenamiento o disponibilidad de imágenes en Cloudinary | Implementar una gestión adecuada de imágenes y evitar dependencia del almacenamiento local del servidor. |
| Errores de programación, problemas de seguridad o incompatibilidades | Pruebas progresivas, control de versiones, documentación técnica, revisión del código y buenas prácticas de desarrollo. |
| Disponibilidad limitada de tiempo | Priorizar funcionalidades esenciales y realizar seguimiento periódico del avance, procurando disponer de una versión funcional antes de incorporar características secundarias. |

### 5.5 Escalabilidad de la solución

Desde el punto de vista de la arquitectura, la solución presenta una base escalable, ya que la separación entre frontend y backend, la comunicación mediante una API REST y el modelo de datos relacional permiten crecer en funcionalidades, usuarios y volumen de información de manera progresiva. El frontend (React) es desplegable desde un hosting estático o CDN, mientras que el backend (Node.js y Express) puede ejecutarse en múltiples instancias detrás de un balanceador de carga, manteniendo la autenticación mediante JWT en cookie, lo que no requiere estado de sesión en el servidor.

El uso de servicios externos especializados también favorece la escalabilidad, ya que Cloudinary absorbe el almacenamiento y la entrega de recursos multimedia y Gmail delega el envío de notificaciones, evitando que estas tareas sobrecarguen el servidor principal. Asimismo, el uso de consultas SQL parametrizadas y la estructura normalizada de la base de datos permiten optimizar y ampliar el sistema con índices, réplicas de lectura o particionado según el crecimiento de la información.

Como líneas futuras de mejora, se contempla incorporar mecanismos de límite de solicitudes (rate limiting), un sistema de colas para el envío asíncrono de correos, mecanismos de caché para consultas frecuentes y el desacoplamiento de módulos en controladores más pequeños y especializados. Estas mejoras permitirán que la plataforma continúe siendo mantenible y pueda responder a un mayor número de clientes y operaciones sin rediseños estructurales, manteniendo su calidad, seguridad y sostenibilidad.

En conclusión, el proyecto es viable de desarrollar dentro del período académico debido a que cuenta con un alcance controlable, tecnologías conocidas y disponibles, recursos técnicos suficientes y acceso a un contexto real que permite validar la solución.

---

## 6. OBJETIVOS

### 6.1 Objetivo general

Desarrollar una plataforma web integral que permita centralizar y digitalizar la gestión de clientes, servicios, reservas y pedidos de una PYME dedicada a servicios de cuidado personal, manicura y comercialización de productos de repostería, mejorando la organización de la información y la gestión de las solicitudes de sus clientes.

### 6.2 Objetivos específicos

1. Analizar los procesos actuales de gestión de clientes, servicios, reservas y pedidos de la PYME para identificar sus necesidades y requerimientos.
2. Diseñar la arquitectura de software y el modelo de datos relacional necesarios para la implementación de la plataforma web.
3. Desarrollar los módulos de gestión de usuarios, servicios, reservas, productos y pedidos de acuerdo con los requerimientos definidos.
4. Implementar mecanismos de autenticación, autorización y validación de datos para proteger la información y controlar el acceso a las funcionalidades del sistema.
5. Integrar los servicios de Gmail y Cloudinary para gestionar las comunicaciones y los recursos multimedia asociados a la plataforma.
6. Realizar pruebas funcionales y técnicas para verificar el correcto funcionamiento de la plataforma y el cumplimiento de los requerimientos establecidos.

Los objetivos son claros, concisos y coherentes con la disciplina (Ingeniería Informática) y con la situación abordada, descomponiendo el objetivo general en resultados verificables y medibles.

---

## 7. METODOLOGÍA DE TRABAJO

### 7.1 Enfoque metodológico

Se utilizará una metodología ágil basada en Scrum, adaptada al contexto académico individual y a las características del proyecto. Este enfoque permite organizar el desarrollo en iteraciones, priorizar los requerimientos de la PYME, realizar entregas progresivas y efectuar ajustes a partir de las necesidades identificadas durante el desarrollo. El proyecto se divide en etapas y ciclos de trabajo que avanzan desde el análisis de la problemática hasta la validación de la solución.

### 7.2 Etapas de la metodología

1. **Levantamiento y análisis de requerimientos:** recopilación y análisis de información sobre los procesos actuales de la PYME asociados a clientes, servicios, reservas y pedidos. Se identifican las necesidades de los usuarios y se definen los requerimientos funcionales y no funcionales, priorizados según su importancia para el negocio.

2. **Planificación y priorización:** organización y priorización de los requerimientos para establecer el orden de desarrollo; definición de tareas y entregables por ciclo, priorizando funcionalidades esenciales (autenticación, gestión de usuarios, servicios, reservas, productos y pedidos). Se utilizan control de versiones y gestión de tareas para registrar avances, cambios y pendientes.

3. **Diseño de la solución:** diseño de la arquitectura (frontend y backend, comunicación mediante API REST, base de datos relacional MySQL), modelo de datos, relaciones entre entidades y estructura de componentes, considerando seguridad, validación, autenticación y separación de responsabilidades desde el diseño.

4. **Desarrollo iterativo:** implementación mediante ciclos de desarrollo progresivos; frontend con React y backend con Node.js y Express; información gestionada con MySQL. Cada funcionalidad se desarrolla, integra y prueba antes de continuar, permitiendo detección temprana de errores.

5. **Integración de servicios externos:** integración de Gmail para el envío de comunicaciones y notificaciones, y de Cloudinary para la gestión y almacenamiento de recursos multimedia (imágenes de productos y servicios), probadas progresivamente dentro de la arquitectura.

6. **Pruebas y validación:** pruebas funcionales de los principales procesos (registro, inicio de sesión, gestión de usuarios, reservas, pedidos, productos y servicios) y pruebas técnicas (validaciones, autenticación, autorización, comunicación con la API e integraciones externas). Los errores se registran, corrigen y validan mediante nuevas pruebas.

7. **Evaluación y mejora:** al finalizar cada ciclo se revisan los resultados frente a los requerimientos, identificando funcionalidades incompletas, errores o necesidades de modificación, que se incorporan al siguiente ciclo según prioridad y disponibilidad de tiempo.

8. **Documentación y cierre:** documentación de la solución (arquitectura, modelo de datos, funcionalidades, tecnologías y consideraciones de seguridad) y evaluación final del cumplimiento de los objetivos y requerimientos definidos.

Esta metodología permite abordar progresivamente la problemática de la PYME, transformando los procesos distribuidos en una plataforma centralizada. Al tratarse de un proyecto individual, las actividades de análisis, planificación, diseño, desarrollo, integración, pruebas, documentación y gestión serán realizadas por el estudiante, manteniendo una planificación de tareas y avances durante todo el período.

---

## 8. PLAN DE TRABAJO Y CARTA GANTT

### 8.1 Plan de trabajo

| Competencia | Actividad/Tarea | Descripción | Recursos | Duración | Responsable | Observaciones |
|---|---|---|---|---|---|---|
| Diseñar y adaptar procesos de ingeniería de requisitos | Levantamiento y análisis de requerimientos | Analizar los procesos actuales de la PYME, identificar necesidades y definir los requerimientos funcionales y no funcionales | Reuniones con el cliente, computador, documentación, gestión de tareas | 1 semana | Jesús Castro | Posible dificultad para obtener información del cliente; se priorizan las necesidades principales |
| Diseñar y generar soluciones de software de calidad | Diseño de arquitectura y base de datos | Diseñar la arquitectura cliente-servidor, estructura de frontend y backend, API REST y modelo relacional MySQL | VS Code, MySQL, diagramación, Git/GitHub | 1 semana | Jesús Castro | La arquitectura debe permitir mantener y ampliar la plataforma |
| Diseñar y generar soluciones de software de calidad | Desarrollo de la plataforma web | Implementar el frontend (React) y backend (Node.js/Express) con módulos de usuarios, servicios, reservas, productos y pedidos | React, Node.js, Express, MySQL, VS Code, Git/GitHub | 4 semanas | Jesús Castro | La cantidad de funcionalidades puede afectar el tiempo; se priorizan los módulos esenciales |
| Diseñar soluciones de software con foco en calidad y seguridad | Implementación de autenticación y seguridad | Implementar registro, inicio de sesión, autenticación, autorización, roles, validación con schemas, middlewares y protección frente a accesos no autorizados y SQL Injection | Node.js, Express, schemas, MySQL, pruebas, Git | 1 semana | Jesús Castro | Se realizarán pruebas de validación y control de acceso |
| Diseñar y generar soluciones de software de calidad | Integración de servicios externos | Integrar Gmail para comunicaciones y Cloudinary para almacenamiento de imágenes | Gmail API, Cloudinary, Node.js, React, Internet | 1 semana | Jesús Castro | Posibles problemas de configuración o credenciales; pruebas individuales antes de integrar |
| Diseñar soluciones de software con foco en calidad y seguridad | Pruebas y validación del sistema | Ejecutar pruebas funcionales y técnicas, detectar errores, corregir y verificar el cumplimiento de requerimientos | Casos de prueba, navegador, herramientas de pruebas de API, MySQL, Git | 1 semana | Jesús Castro | Los errores pueden requerir tiempo adicional; se priorizan funcionalidades críticas |
| Evaluar y gestionar proyectos durante su ciclo de vida | Documentación y evaluación final | Elaborar documentación técnica, registrar resultados y evaluar el cumplimiento de objetivos y requerimientos | Documentación, Git/GitHub, computador, evidencias | 1 semana | Jesús Castro | Evidencias recopiladas durante todo el desarrollo |

### 8.2 Carta Gantt

**Proyecto:** Studio Valenur — Sistema de Gestión para PYME de Spa y Estética
**Tecnologías:** React + Vite (frontend), Node.js/Express (backend), MySQL/MariaDB, Cloudinary, Gmail
**Período:** 18 semanas académicas — Fase 1 (S1–S6), Fase 2 (S7–S12), Fase 3 (S13–S18)

| Actividad | S1 | S2 | S3 | S4 | S5 | S6 | S7 | S8 | S9 | S10 | S11 | S12 | S13 | S14 | S15 | S16 | S17 | S18 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1. Levantamiento y análisis de requerimientos | X | X | X | X | | | | | | | | | | | | | | |
| 2. Planificación y priorización | | | | X | X | X | X | | | | | | | | | | | |
| 3. Diseño de la solución | | | | | | | X | X | X | X | | | | | | | | |
| 4. Desarrollo iterativo | | | | | | | | | | | X | X | X | X | X | X | X | |
| 5. Integración de servicios externos | | | | | | | | | | | | | X | X | X | X | X | |
| 6. Pruebas y validación | | | | | | | | | | | | | | | X | X | X | X |
| 7. Evaluación y mejora | | | | | | | | | | | | | | | | | X | X |
| 8. Documentación y cierre | | | | | | | | | | | | | | | | | | X |

El plan de trabajo permite el logro de los objetivos propuestos en los tiempos asignados, identificando recursos, responsables, facilitadores y obstaculizadores por actividad, y estableciendo una secuencia que asegura una versión funcional de la plataforma antes de incorporar características secundarias.

---

## 9. EVIDENCIAS DEL PROYECTO APT Y SU JUSTIFICACIÓN

Las evidencias corresponden a los productos y documentos generados durante las distintas etapas del desarrollo y permiten demostrar el avance, la implementación y el cumplimiento de los objetivos. Se prevé la validación y acuerdo con el docente de los criterios de evaluación de la asignatura.

### 9.1 Evidencias para el informe de avance

- **Levantamiento y análisis de requerimientos:** documento con identificación de necesidades de la PYME, requerimientos funcionales y no funcionales y priorización de funcionalidades. Ver `docs/requerimientos.md`.
- **Definición del alcance:** descripción de funcionalidades dentro del alcance inicial y aquellas diferidas a etapas posteriores.
- **Diseño de la solución:** arquitectura general, diagramas y definición de la comunicación entre frontend, backend y base de datos.
- **Modelo de base de datos:** modelo entidad-relación y estructura inicial de la base de datos MySQL.
- **Prototipos o interfaces iniciales:** diseños o implementaciones preliminares de las principales pantallas.
- **Avance del desarrollo:** evidencia del código en React, Node.js y Express con los principales módulos.
- **Implementación inicial de autenticación y seguridad:** evidencia de registro, inicio de sesión, validación de datos, middleware de autenticación y control de acceso.
- **Gestión del avance:** registro de tareas realizadas, pendientes y avances mediante control de versiones.

### 9.2 Evidencias para el informe final

- **Plataforma web funcional:** versión final de la solución con frontend y backend.
- **Módulo de usuarios y autenticación:** registro, inicio de sesión, autenticación, autorización y gestión de roles y permisos.
- **Módulo de servicios y reservas:** gestión de servicios, disponibilidad de horarios y reservas de clientes.
- **Módulo de productos y pedidos:** gestión de productos y proceso de creación y seguimiento de pedidos.
- **Base de datos final:** modelo entidad-relación y estructura implementada en MySQL.
- **Integración con Gmail:** envío de correos y notificaciones asociados a las operaciones.
- **Integración con Cloudinary:** carga, almacenamiento y utilización de imágenes de productos y servicios.
- **Evidencias de seguridad:** validación, autenticación, autorización, control de acceso y medidas contra SQL Injection.
- **Pruebas del sistema:** casos de prueba, resultados, errores detectados y correcciones.
- **Documentación técnica:** arquitectura, tecnologías, estructura, configuración y componentes principales.
- **Control de versiones:** historial de desarrollo con Git que evidencia la evolución del código.
- **Evaluación del cumplimiento de objetivos:** comparación entre objetivos definidos inicialmente y resultados obtenidos.

### 9.3 Tabla resumen de evidencias

| Tipo de evidencia | Nombre de la evidencia | Descripción | Justificación |
|---|---|---|---|
| Avance | Análisis y diseño de la solución | Documento con requerimientos funcionales y no funcionales, alcance, arquitectura y modelo entidad-relación de MySQL | Evidencia que la solución se diseñó a partir de las necesidades reales de la PYME y que existe planificación técnica previa a la implementación |
| Avance | Prototipo y avance funcional de la plataforma | Versión inicial con las principales interfaces y funcionalidades en React, Node.js y Express | Demuestra el avance concreto del desarrollo y verifica que las funcionalidades responden a los requerimientos |
| Final | Plataforma web funcional e integrada | Versión final con módulos de usuarios, servicios, reservas, productos y pedidos, con integraciones de Gmail y Cloudinary | Demuestra la implementación de la solución y el cumplimiento del objetivo de centralizar y digitalizar los procesos de la PYME |
| Final | Pruebas y documentación técnica de la solución | Casos de prueba, resultados, correcciones, medidas de seguridad y documentación de arquitectura, base de datos y componentes | Evidencia la calidad, seguridad, funcionamiento y mantenibilidad de la solución y el cumplimiento de requerimientos y objetivos |

---

## 10. CONCLUSIONES INDIVIDUALES

### Individual Conclusions

The development of this Capstone project allowed me to consolidate the competences of the Software Engineering profile by facing a real organizational problem: the digitization of the management processes of a SME dedicated to personal care services, manicure, and the commercialization of pastry products. Throughout the design phase, I confirmed that transforming manual and distributed processes into a centralized digital solution requires not only programming skills, but also the ability to analyze requirements, design a scalable architecture, model a relational database, and integrate external services such as Cloudinary and Gmail.

The agile approach based on Scrum, adapted to an individual academic context, proved to be a suitable methodology. Iterative cycles, the prioritization of essential functionalities, and the progressive validation of each module reduced the risk of errors and allowed continuous improvements. This experience strengthened my project management skills, my capacity to delimit a realistic scope, and my ability to make technical decisions considering quality, security, and maintainability.

From a professional perspective, the project allowed me to deepen my knowledge in full-stack development with React, Node.js and Express, in the design of REST APIs, in the use of relational databases, and in the implementation of security mechanisms such as authentication, authorization based on roles and permissions, input validation, and protection against vulnerabilities such as SQL Injection. In conclusion, the realization of this project constitutes a valuable instance to demonstrate the application of the profile competences and to prepare for my future professional performance as a Software Engineer.

---

## 11. REFLEXIÓN

### Personal Reflection

This project represents an opportunity to exercise the whole software development cycle in a context close to a real organizational scenario. One of the main reflections that arises is the importance of understanding the business needs before introducing any technological solution. The problem of distributed information management often seems simple, but its resolution requires a comprehensive view that combines requirements engineering, software design, data modeling, security, and the integration of external services.

Another relevant aspect is the value of adopting industrial best practices from the beginning of the project. The separation of responsibilities between layers, data validation, and the implementation of security measures throughout the development, instead of at the end, allow building a more robust and maintainable solution. This also strengthens the professional identity, since it makes it clear that designing software goes beyond programming functionality: it implies making decisions that favor quality, security, and sustainable maintenance over time.

Finally, this project reaffirms my interest in full-stack and backend development and my motivation to continue specializing in architecture design and secure software development. Working on a project based on a real need showed me that the Engineer in Informatics contributes concrete value to organizations, transforming processes and improving the experience of both administrators and clients. I hope to continue deepening this path in my professional career.

---

## 12. FUENTES Y REFERENCIAS

- Duoc UC. (s. f.). *Pauta de Evaluación — Guía Definición Proyecto APT. Programa PTY4614.* Documento interno de la asignatura.
- Sitio oficial de React. https://react.dev
- Documentación de Node.js. https://nodejs.org
- Documentación de Express. https://expressjs.com
- Documentación de MySQL / MariaDB. https://dev.mysql.com / https://mariadb.org
- Documentación de Cloudinary. https://cloudinary.com/documentation
- Documentación de Nodemailer. https://nodemailer.com

---

## 13. ANEXOS

- **Anexo A:** Ficha de definición del Proyecto APT (documento de la asignatura).
- **Anexo B:** Esquema de arquitectura de la solución (frontend, backend, API REST, base de datos, servicios externos). Ver `docs/anexo-b-arquitectura.md`.
- **Anexo C:** Modelo entidad-relación de la base de datos MySQL/MariaDB con diccionario de datos. Ver `docs/anexo-c-modelo-bd.md`.
- **Anexo D:** Evidencias de control de versiones (repositorio Git/GitHub).
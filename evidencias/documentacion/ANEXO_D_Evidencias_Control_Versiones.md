# Anexo D: Evidencias de control de versiones (Git/GitHub)

## D.1 Objetivo y fecha de corte

Este anexo documenta la evidencia del control de versiones distribuido del proyecto
**Studio Valenur**: Git para el historial local y GitHub como alojamiento remoto. Los datos
fueron verificados el **2026-11-21** con comandos Git de solo lectura sobre el repositorio
local. Las cifras reflejan el estado verificado: último commit `b3dedc1` (`update context`), que
incorpora la auditoría de documentación y está sincronizado con `origin/main`. Durante la
verificación no se ejecutaron `commit`, `push` ni `fetch`; los comandos usados fueron de solo
lectura. Como los contadores cambian con cada commit, D.3 indica cómo recalcularlos.

## D.2 Identificación del repositorio

| Ítem | Detalle verificado |
|------|--------------------|
| Remoto `origin` (fetch y push) | `https://github.com/J3sUs78/mern-valerin.git` |
| URL web del repositorio | https://github.com/J3sUs78/mern-valerin |
| Rama actual | `main` |
| Upstream | `origin/main` |
| HEAD | `b3dedc17745a689863df01e8607efb8a7cc826f9` (`b3dedc1`) |
| Sincronización | `main` y `origin/main` apuntan al mismo commit |
| Estado del working tree | Consultar con `git status --short`; puede cambiar al editar este anexo |
| Commits en la rama actual (`HEAD`) | **86** |
| Commits contando todas las refs (`--all`) | **121** |
| Rango de fechas | **2026-08-01** a **2026-11-21** (fechas de commit según metadatos Git; verificación documental 2026-11-21) |
| Primer commit | `a263ca3` — `first commit` (2026-08-01) |
| Último commit | `b3dedc1` — `update context` (2026-11-21) |

Los 35 commits adicionales de `--all` provienen de 20 refs de checkpoint automático de sesiones
de agentes en `refs/agents/*` (`Agent host session … - turn N`): las puntas de esas refs y sus
ancestros intermedios. No son historia del proyecto. La rama remota
`origin/deploy/titulacion-vercel-vps` (`2f87b8a`) es ancestro de `main`:
`git rev-list --count HEAD..origin/deploy/titulacion-vercel-vps` → `0`. Por eso 86 (proyecto)
y 121 (todas las refs, incluidos los checkpoints) responden a alcances distintos.

## D.3 Reproducción de las cifras

```bash
git rev-parse --abbrev-ref HEAD                       # main
git remote -v                                         # origin (fetch/push)
git rev-list --count HEAD                             # 86
git rev-list --count --all                            # 121 (incluye refs/agents/*)
git status --porcelain                                # estado actual, ver D.2
git status -sb                                        # ## main...origin/main
git branch -a                                         # main, origin/main, origin/deploy/...
git for-each-ref --format='%(refname)' refs/agents/    # 20 refs, 35 commits extras
git shortlog -sne HEAD                                # 86 commits, una identidad
git log --reverse --date=short --pretty=format:'%h|%ad|%s'
```

## D.4 Historial de commits

El historial completo de la rama se obtiene con:

```bash
git log --oneline --date=short
```

La siguiente tabla muestra los **16 commits más recientes** de `main`, en orden
cronológico inverso. Los mensajes se transcriben literalmente; la última columna es una
clasificación derivada del propio mensaje, no una descripción técnica auditada.

| Hash | Fecha | Mensaje | Área según el mensaje |
|------|-------|---------|------------------------|
| `b3dedc1` | 2026-11-21 | `update context` | Auditoría de contexto: Anexo D, índices, backlog, tablero, HU y memoria |
| `1ba80df` | 2026-11-17 | `updt context` | Documentación viva: Anexo D, backlog, tablero y memoria |
| `6ef4886` | 2026-11-17 | `feat fices` | Auditoría QA: seguridad, stock y documentación |
| `574e34b` | 2026-11-17 | `feat edit own profile` | Perfil propio |
| `b2d94b3` | 2026-11-17 | `feat warehousemov` | Movimientos de bodega |
| `4279ba8` | 2026-11-17 | `fix design` | Ajuste visual |
| `caba6b3` | 2026-11-17 | `feat mejoras` | Mejoras generales |
| `334f627` | 2026-11-16 | `updt context` | Documentación de contexto |
| `7ef0efa` | 2026-11-15 | `feat abono` | Abono de reservas |
| `fdd7189` | 2026-11-13 | `feat updt context` | Documentación de contexto |
| `e352a3b` | 2026-11-13 | `feat agents` | Agentes de desarrollo |
| `8afcd42` | 2026-11-10 | `ffeat locl pnpm` | Entorno local / pnpm |
| `1a7a10a` | 2026-11-10 | `feat packages` | Dependencias |
| `afccfc1` | 2026-11-09 | `updt context` | Documentación de contexto |
| `9f23345` | 2026-11-08 | `featurs` | Mensaje genérico |
| `e9ca9d7` | 2026-11-01 | `feat ver-email` | Verificación de correo |

Varios mensajes históricos son abreviados (`updt context`, `featurs`, `ffeat locl pnpm`).
Se conservan sin normalizar para que la tabla pueda contrastarse con `git log`.

## D.5 Funcionalidades evidenciadas en los commits

La evidencia son los propios mensajes de commit. La descripción se apoya en la
documentación del proyecto ([README.md](../README.md) y
[índice de funcionalidades](.context/funcionalidades-indice.md)); no sustituye una revisión
de código ni una ejecución de pruebas.

| Área | Commits de evidencia | Funcionalidad reflejada en los mensajes |
|------|----------------------|------------------------------------------|
| Autenticación, roles y perfil | `42b8d78`, `aa3e136`, `4945810`, `913831c`, `4af82e0`, `e9ca9d7`, `574e34b` | Registro de clientes, roles, edición sanitizada de perfil, RUT opcional, límite de intentos de login, verificación de correo y edición del perfil propio. |
| Agenda, reservas y abonos | `73f353b`, `e1145ce`, `84fc4f6`, `f81cba1`, `643b998`, `7ef0efa` | Reserva de horas, corrección de zona horaria y de bucles de manejo de horas, y registro de abonos. |
| Pedidos y notificaciones | `45c285a`, `8bc1ab7`, `74f28a1`, `567c763`, `4aae60a` | Histórico de pedidos del administrador, interfaz de confirmación, correo de estado de pedidos y correcciones de lógica. |
| Catálogo y bodega | `93e732a`, `f92d7b9`, `48d6992`, `c16b3e4`, `b2d94b3` | Listado y diseño de productos, corrección de referencias al eliminar, tabla mejorada y movimientos de bodega. |
| Base de datos y migraciones | `00b8ed3`, `832f7af`, `d7a306e`, `d71345c` | Integración de migraciones en `db_bodega.sql` y actualizaciones sucesivas del esquema. |
| Integraciones y entorno | `5444827`, `ad964dc`, `66f66de`, `1a7a10a`, `8afcd42` | API de WhatsApp, Nodemailer, proceso de despliegue, paquetes y entorno pnpm. |
| Interfaz y documentación | `a651854`, `7ed984b`, `0fd9ecc`, `4279ba8`, `e352a3b`, `1a496e4`, `55485dc`, `00b8ed3`, `1ba80df`, `b3dedc1` | Landing y página de inicio, mejoras visuales, documentación viva, agentes de desarrollo, auditoría de contexto y anexos técnicos. |
| Auditoría y calidad | `6ef4886` | Revalidación de sesión, recuperación sin enumeración, `updateStock` transaccional y evidencias de QA/documentación. |

## D.6 Autoría y contribuciones

### Autoría real en Git

| Identidad Git | Correo | Commits en `HEAD` | Commits en `--all` | Presencia en el historial |
|---------------|--------|-------------------|--------------------|----------------------------|
| `J3sUs78` | `jesusignacio.dev@gmail.com` | 86 | 121 | Único autor y único committer |

Los 35 commits adicionales de `--all` provienen de 20 refs de checkpoint de agentes, no son commits
de proyecto; por eso se reporta **86** como cifra académica y **121** solo como dato técnico de
todas las refs.

Verificación:

```bash
git shortlog -sne HEAD                                  # 86  J3sUs78 <jesusignacio.dev@gmail.com>
git shortlog -sne --all                                 # 121 J3sUs78 <jesusignacio.dev@gmail.com>
git log --all --pretty=format:'%cn|%ce' | sort -u       # jesusignacio.dev@gmail.com
git log --all --grep='Co-authored-by' -i --oneline      # sin resultados
```

### Nota de transparencia sobre la discrepancia

La autoría **Git efectiva** corresponde a un solo correo porque el versionado del
repositorio lo realizó un integrante con la identidad `J3sUs78
<jesusignacio.dev@gmail.com>`. No hay en el historial commits ni trailers `Co-authored-by:`
que atribuyan cambios a otra persona.

Al mismo tiempo, [README.md](../README.md) acredita a **Jesús Castro y Andy Machuca** como
estudiantes responsables del proyecto y describe actividades de análisis, diseño,
desarrollo, validación y documentación distribuidas entre ambos. El
[informe final](Informe%20final%20JesusCastro%20y%20AndyMachuca.docx) —portada y secciones
7.1 y 7.2— acredita igualmente a los dos estudiantes: a Andy Machuca en seguimiento y
control, validación funcional, planificación del backlog, trazabilidad de requerimientos y
diseño de casos de prueba, y a Jesús Castro en análisis, diseño y desarrollo.

Por lo tanto:

- Git **no respalda** la afirmación de que ambos estudiantes hicieron commits; este anexo
  no atribuye commits a ninguna identidad distinta de la registrada.
- La versión anterior de este anexo afirmaba «proyecto desarrollado de forma individual»;
  esa conclusión se retira por contradecir la acreditación documental de README e informe
  final. La acreditación académica y la autoría técnica de commits son evidencias de
  naturaleza distinta.
- Como buena práctica futura, cuando se requiera acreditación formal conviene usar trailers
  `Co-authored-by: Nombre <correo>` en los commits correspondientes —solo cuando reflejen
  participación real— y conservar evidencia de actividades (registro de tareas, revisiones
  de Pull Request, actas y casos de prueba) que sustente los roles descritos en el informe.

## D.7 Evidencia visual sugerida

Las siguientes capturas no están incrustadas en este anexo; se sugiere incorporarlas como
respaldo visual:

1. Página principal del repositorio en GitHub: nombre, rama `main`, número de commits y
   fecha del último commit.
2. Listado de commits de `main` mostrando el rango 2026-08-01 → 2026-11-21 y el commit
   `b3dedc1` en la cima.
3. Terminal con `git log --oneline --date=short | head -n 16` y la tabla de D.4.
4. Terminal con `git shortlog -sne HEAD` y `git shortlog -sne --all` para la autoría real.
5. Terminal con `git status -sb` y `git branch -a` para el estado del working tree (ver D.2) y la
   rama remota `origin/deploy/titulacion-vercel-vps`.
6. Terminal con `git for-each-ref --format='%(refname)' refs/agents/` para hacer visibles las
   20 refs que explican los 35 commits de diferencia entre 86 y 121.

## D.8 Alcance de la verificación

Las cifras y identificaciones de este anexo provienen del repositorio local. `origin/main`
es la referencia local del remoto: no se consultó GitHub en vivo durante esta verificación.
`git rev-list --count --all` incluye los checkpoints de `refs/agents/*` y puede aumentar sin
que cambie el proyecto; para citar commits del proyecto use `--count HEAD`. Los totales y el HEAD
son una foto del 2026-11-21 (`b3dedc1`): cambian con cada commit, incluso con el que versiona este
anexo. Para actualizarlos basta repetir los comandos de D.3 y contrastar las tablas de D.4 y D.6.

---

*Fin del Anexo D.*

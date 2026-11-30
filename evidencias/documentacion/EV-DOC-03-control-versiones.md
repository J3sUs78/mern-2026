# EV-DOC-03 — Control de versiones (Git / GitHub)

**Fecha de verificación:** 2026-11-23 · **Estado:** Generada; capturas pendientes.

## 1. Qué demuestra

Continuidad y trazabilidad del desarrollo: historial real con commits fechados, un único autor,
remoto público en GitHub y un anexo que documenta cómo recalcular las cifras. La evidencia
complementa el anexo `docs/ANEXO_D_Evidencias_Control_Versiones.md` (corte al 2026-11-21) con el
estado verificable al 2026-11-23.

## 2. Fuente

Comandos Git de solo lectura ejecutados en la raíz del repositorio y
`docs/ANEXO_D_Evidencias_Control_Versiones.md`.

## 3. Resultado observado

| Ítem | Valor verificado el 2026-11-23 |
|---|---|
| Remoto `origin` | `https://github.com/J3sUs78/mern-valerin.git` |
| URL pública | https://github.com/J3sUs78/mern-valerin |
| Rama | `main` (`origin/main` sin divergencia en la verificación local) |
| HEAD | `6967e4bd870ad52cd47177ba690380d8862a5f8c` (`6967e4b`) |
| Último commit | `feat emails details` (2026-11-23) |
| Primer commit | `a263ca3` — `first commit` (2026-08-01) |
| Commits en `HEAD` | **95** |
| Autores en `HEAD` | 1: `J3sUs78 <jesusignacio.dev@gmail.com>` |
| Archivos versionados | **258** |
| Estado del árbol | 5 archivos modificados por trabajo en curso; esta carpeta aún sin commitear |

> El Anexo D registra 86 commits al 2026-11-21. La diferencia con los 95 actuales se explica por
> los commits posteriores (`f8612fb`, `03436ab`, `6967e4b`, entre otros). Para citar cifras en un
> informe, indicar siempre la fecha de corte.

### Commits recientes (transcripción literal de `git log`)

| Hash | Fecha | Mensaje |
|---|---|---|
| `6967e4b` | 2026-11-23 | `feat emails details` |
| `03436ab` | 2026-11-23 | `feat orders state` |
| `f8612fb` | 2026-11-23 | `feat context` |
| `96fb2a7` | 2026-11-23 | `feat ordes` |
| `144fc70` | 2026-11-23 | `feat darkmode` |
| `6af17e0` | 2026-11-23 | `feat msjorder` |
| `b641676` | 2026-11-22 | `feat msjorder` |
| `61c733e` | 2026-11-22 | `feat emailsnot` |
| `fbb3e93` | 2026-11-21 | `feat price order` |
| `b3dedc1` | 2026-11-21 | `update context` |
| `6ef4886` | 2026-11-17 | `feat fices` |
| `574e34b` | 2026-11-17 | `feat edit own profile` |

Los mensajes históricos se conservan sin normalizar (`feat ordes`, `feat fices`) para que puedan
contrastarse con `git log`. El Anexo D §D.5 los agrupa por área funcional.

## 4. Cómo reproducirlo

```bash
git remote -v
git rev-parse --abbrev-ref HEAD
git rev-parse HEAD
git rev-list --count HEAD                 # 95: use HEAD, no --all
git shortlog -sne HEAD                    # 95  J3sUs78 <...>
git ls-files | wc -l                      # 258
git log --date=short --pretty='%h|%ad|%s' | head -12
git status -sb
```

**Precaución:** `git rev-list --count --all` incluye refs de checkpoints de agentes
(`refs/agents/*/checkpoints/turn/*`) y no debe citarse como número de commits del proyecto. El
Anexo D §D.2 documenta la diferencia (86 vs. 121 en ese corte).

## 5. Capturas asociadas

| Ranura | Contenido esperado | Pie de foto sugerido | Estado |
|---|---|---|---|
| `EV-DOC-03-CAP-01.png` | Salida de `git log --oneline --graph --date=short` | “Historial real de commits de la rama main” | **PENDIENTE** |
| `EV-DOC-03-CAP-02.png` | Página de commits del repositorio en GitHub | “Repositorio público con historial de desarrollo” | **PENDIENTE** |
| `EV-DOC-03-CAP-03.png` | Salida de `git shortlog -sne HEAD` | “Autoría verificada en Git” | **PENDIENTE** |
| `EV-DOC-03-CAP-04.png` | `git status -sb` y `git remote -v` | “Rama, remoto y estado del árbol de trabajo” | **PENDIENTE** |

# EV-SIS-06 — Build, lint y calidad verificable

**Fecha de verificación:** 2026-11-23 · **Estado:** Generada con salidas reales; capturas pendientes.

## 1. Qué demuestra

Que el frontend compila para producción y que la deuda de lint se conoce y se compara contra una
línea base en vez de presentarse como un resultado limpio. Cubre el criterio de calidad y
mantenibilidad.

## 2. Fuente

Ejecución de `pnpm --prefix client run build` y `pnpm --prefix client run lint` en la raíz del
repositorio, el 2026-11-23.

## 3. Resultado observado

### Build de producción

```text
$ pnpm --prefix client run build

> client@0.0.0 build /home/vinuro/Projects/mern-valerin/client
> vite build

vite v5.4.21 building for production...
✓ 224 modules transformed.
dist/index.html                   0.99 kB │ gzip:   0.54 kB
dist/assets/index-DyKP2u5F.css   79.47 kB │ gzip:  13.29 kB
dist/assets/index-DmjzVtPh.js   830.14 kB │ gzip: 225.78 kB

(!) Some chunks are larger than 500 kB after minification.
✓ built in 6.82s
```

**Resultado:** compilación exitosa. La advertencia de tamaño de chunk es informativa y no bloquea
el build.

### Lint del cliente

```text
$ pnpm --prefix client run lint
...
✖ 103 problems (75 errors, 28 warnings)
1 error and 0 warnings potentially fixable with the `--fix` option.
[ELIFECYCLE] Command failed with exit code 1
```

**Resultado:** el lint **falla por diseño** respecto de la línea base documentada
(75 errores / 28–29 warnings, casi todos `react/prop-types`, `no-unused-vars`, `no-undef` y
`react-hooks/exhaustive-deps`). El criterio del proyecto es **no introducir errores nuevos**; no se
limpió el baseline porque no fue solicitado.

### Otras verificaciones del mismo día

| Verificación | Resultado | Ficha |
|---|---|---|
| `curl -i http://localhost:3000/health` | 200, `{"status":"ok"}` | EV-SIS-02 |
| Conteos de esquema MariaDB | 24 tablas / 36 FKs / 32 permisos / 2 triggers | EV-SIS-03 |
| Ejecución de casos de prueba | 19 ejecutados; 15 aprobados, 3 con observación, 1 fallido histórico | EV-DOC-04 |
| No hay runner de tests | La validación es manual + build + lint + arranque | `AGENTS.md` §2 |

## 4. Cómo reproducirlo

```bash
pnpm --prefix client run build                         # debe compilar
pnpm --prefix client run lint 2>&1 | tail -5           # comparar con 75/28
curl -i http://localhost:3000/health                   # 200 / status ok
```

Notas del entorno: instalar desde la raíz con `pnpm install` (no `npm install` dentro de `client/`);
el lint no es una puerta limpia; no existe un runner de tests automatizados.

## 5. Capturas asociadas

| Ranura | Contenido esperado | Pie de foto sugerido | Estado |
|---|---|---|---|
| `EV-SIS-06-CAP-01.png` | Terminal con `vite build` y `✓ built in …` | “Build de producción exitoso” | **PENDIENTE** |
| `EV-SIS-06-CAP-02.png` | Terminal con el resumen `103 problems (75 errors, 28 warnings)` | “Lint comparado contra la línea base conocida” | **PENDIENTE** |
| `EV-SIS-06-CAP-03.png` | `dist/` generado o vista previa del build en el navegador | “Bundle de producción desplegable” | **PENDIENTE** |

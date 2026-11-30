# Memoria compartida del proyecto

Esta carpeta es la **memoria persistente** entre sesiones de OpenCode y Claude Code. No es
documentación derivada del código (para eso está `docs/contexto/`); aquí se guarda lo que cambia
con el trabajo: foco actual, decisiones y trampas aprendidas.

## Archivos

| Archivo | Propósito | Regla |
|---|---|---|
| `state.md` | Foco actual, pendientes y últimas sesiones. | ≤ 60 líneas. Lo viejo se archiva. |
| `decisions.md` | Registro append-only de decisiones técnicas. | No se edita el pasado; se agrega. |
| `gotchas.md` | Trampas de entorno, comandos y configuración. | Append-only; corrige con fecha si algo cambia. |
| `archive/YYYY.md` | Historial recortado de `state.md`. | Solo lectura para contexto. |

## Protocolo

**Al iniciar una sesión**

1. Lee `state.md` (en OpenCode se inyecta automáticamente vía `.opencode/opencode.json`).
2. Si el tema lo amerita, busca en `decisions.md` y `gotchas.md`.
3. Verifica en el código cualquier afirmación de la memoria antes de actuar; puede estar desactualizada.

**Al terminar trabajo significativo**

1. Actualiza `state.md`: foco, qué se hizo, qué queda pendiente y bloqueos.
2. Agrega a `decisions.md` toda decisión con consecuencias (stack, arquitectura, convenciones).
3. Agrega a `gotchas.md` lo que te costó tiempo descubrir.
4. Si `state.md` supera 60 líneas, mueve lo más antiguo a `archive/YYYY.md` y deja un resumen.
5. Usa `/remember` o la skill `project-memory` para hacerlo de forma consistente.

## Límites

- No guardes secretos, tokens, credenciales ni datos personales.
- No dupliques aquí el inventario de bugs: `docs/contexto/deuda-tecnica.md` es la fuente de verdad.
- No borres entradas de `decisions.md`; si una decisión se revierte, agrega otra que lo indique.
- Sé conciso: la memoria se lee al inicio de cada sesión y consume contexto.

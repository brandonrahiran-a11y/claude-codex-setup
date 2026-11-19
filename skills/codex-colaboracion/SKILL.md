---
name: codex-colaboracion
description: Trabajar en equipo con Codex CLI (OpenAI) en cualquier proyecto del usuario. Úsalo cuando el usuario mencione Codex, pida una segunda opinión, revisión cruzada o trabajo en paralelo, y también por iniciativa propia al terminar un cambio de código importante (más de ~50 líneas, lógica nueva, o algo difícil de revertir) para pedirle a Codex una revisión antes de dar el trabajo por terminado.
---

# Colaboración Claude Code + Codex CLI

Codex CLI está instalado en esta máquina (`codex`, Windows, Git Bash). No existe
`codex mcp-server` (se retiró): Codex no aparece en `/mcp`. Se integra desde la
terminal con `codex exec`, que Claude ejecuta y coordina.

Regla central: **nada de lo que escriba uno entra sin que el otro lo revise.**
Claude decide qué hallazgos acepta y lo explica al usuario.

## Cuándo usar a Codex

| Situación | Modo |
|---|---|
| Revisar un cambio terminado, revisión general (proyecto con git) | `diff` (sin commit) o `base` (contra una rama) |
| Revisar con instrucciones concretas, o sin git | `revisar` (solo lectura; en el prompt pide que lea `git diff` si aplica) |
| Tarea acotada y verificable con pruebas, en archivos que Claude no está tocando | `escribir`, en segundo plano |
| UI, automatización de Windows (UI Automation, COM, WPS, consola), cualquier cosa que haya que ver en pantalla | **No delegar**: el sandbox de Codex no ejecuta la app ni tiene esos servicios |

Buenos encargos para `escribir`: tablas de reglas, diccionarios, casos de prueba,
funciones puras, refactors de un módulo con pruebas. Malos: cambios repartidos por
muchos archivos, decisiones de diseño, nada sin pruebas.

## Cómo ejecutarlo

Usa siempre el script (resuelve `--skip-git-repo-check`, lee el prompt desde un
archivo, guarda la respuesta final y avisa si Codex dejó carpetas nuevas):

```bash
S="$HOME/.claude/skills/codex-colaboracion/scripts/codex-run.sh"
bash "$S" revisar  "<proyecto>" "<scratchpad>/prompt.txt" "<scratchpad>/codex.md"
bash "$S" diff     "<proyecto>" - "<scratchpad>/codex.md"
bash "$S" base     "<proyecto>" - "<scratchpad>/codex.md" main
bash "$S" escribir "<proyecto>" "<scratchpad>/prompt.txt" "<scratchpad>/codex.md"
```

- `diff` y `base` no admiten instrucciones propias: Codex rechaza `--uncommitted`
  o `--base` junto con un prompt. Pasa `-` y usa `revisar` cuando necesites
  instrucciones.
- Escribe el prompt con la herramienta Write en el scratchpad; no lo pases en línea
  (los heredocs y las comillas fallan en Bash/PowerShell de Windows).
- `escribir` y las revisiones largas: ejecútalos con `run_in_background: true` y sigue
  trabajando en otros archivos; lee `<salida>` cuando llegue la notificación.
- Timeout de 10 minutos como máximo si va en primer plano.

## Qué poner en el prompt

1. Contexto mínimo: lenguaje y versión (p. ej. «C# 5 con csc de .NET Framework 4.x:
   nada de interpolación `$""`, `?.`, `=>` en miembros, `out var`»), cómo compilar y
   cómo correr las pruebas.
2. Para `escribir`: **lista cerrada de archivos que puede modificar** y aviso explícito
   de que otros archivos los está editando otra persona en paralelo.
3. Especificación con ejemplos positivos **y negativos** (los falsos positivos son el
   error típico de Codex: en SpanishWriter propuso marcar «el vino tinto» → «él vino»).
4. Que ejecute las pruebas y diga si el sandbox no se lo permitió.
5. Respuesta final breve, en español, con archivo:línea y gravedad.

## Después de que Codex termine

1. Lee su respuesta final y, si escribió código, **lee el diff completo**
   (`git diff`) antes de aceptar nada.
2. Corre tú las pruebas en la máquina real: el sandbox de Codex no tiene todo
   (p. ej. el corrector COM de Windows), así que sus resultados pueden diferir.
3. Busca casos que su especificación no cubría y añade pruebas para los que
   corrijas.
4. Si el script avisa de carpetas nuevas: el sandbox puede crear carpetas basura
   con nombres ilegibles (en SpanishWriter fueron `Microsoft\Spelling\neutral`
   vacías). Comprueba que no tengan archivos antes de borrarlas.
5. Informa al usuario con una tabla: hallazgo / acepto o rechazo / motivo.
   Rechazar está bien si se explica (p. ej. un problema que ya existía y no tiene
   impacto).

## Requisitos por proyecto

- Trabaja en un clon de git: Codex revisa mejor un diff que una carpeta suelta.
  Haz commit (o deja los cambios sin commit a propósito para `diff`) antes de pedir
  la revisión.
- Si el proyecto no tiene `AGENTS.md`, propón crearlo con: lenguaje y restricciones,
  cómo compilar, cómo probar, qué no tocar y dónde están los datos privados. Crea
  también `CLAUDE.md` con la línea `@AGENTS.md` para que ambos lean las mismas reglas.
- Nunca pases a Codex datos de pacientes ni datos personales en el prompt.

## Balance de la primera experiencia (SpanishWriter, 2026-11-19)

- Como revisor encontró 4 problemas reales (fugas de recursos de GDI, pérdida de
  palabras personales al recargar el diccionario, un plural mal aceptado).
- Como programador en paralelo escribió 81 casos de prueba y las reglas en ~10 min,
  pero con 5 falsos positivos que Claude tuvo que corregir.
- Corrigió a Claude: `codex mcp-server` ya no existe.
- Valoración: útil como complemento (7/10). Mejor como revisor y para tareas
  acotadas con pruebas.

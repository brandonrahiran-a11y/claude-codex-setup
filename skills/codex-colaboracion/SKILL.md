---
name: codex-colaboracion
description: Trabajar en equipo con Codex CLI (OpenAI) en cualquier proyecto del usuario. Úsalo cuando el usuario mencione Codex, pida una segunda opinión, revisión cruzada o trabajo en paralelo. Úsalo también antes de programar algo no trivial (que Codex critique el plan), ante un fallo difícil (que investigue en paralelo), al escribir pruebas y al terminar cualquier cambio de lógica (que lo revise). En todos esos casos propónselo al usuario y espera su sí antes de lanzarlo.
---

# Colaboración Claude Code + Codex CLI

Codex CLI está instalado en esta máquina (`codex`, Windows, Git Bash). No existe
`codex mcp-server` (se retiró): Codex no aparece en `/mcp`. Se integra desde la
terminal con `codex exec`, que Claude ejecuta y coordina.

Regla central: **nada de lo que escriba uno entra sin que el otro lo revise.**
Claude decide qué hallazgos acepta y lo explica al usuario.

**Antes de mandar nada a Codex, pregunta al usuario y espera su sí.** Codex es un
servicio externo (OpenAI): lo que lee sale del equipo. Di qué se le mandaría (modo,
carpeta o archivos) y por qué. La excepción es que el usuario lo haya pedido
expresamente en ese mismo encargo («revísalo con Codex»).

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

## Aprovechar todo el potencial de Codex

El objetivo es que Codex **mejore el resultado**, no ahorrar límites (decisión del
usuario, 2026-11-22: por eso no se usa el plugin `openai/codex-plugin-cc`). No lo
dejes solo para la revisión final. Propónselo al usuario (con su sí) en estos cinco
momentos:

1. **Antes de programar algo no trivial: criticar el plan.** Escribe el plan
   (objetivo, archivos, pasos, cómo se va a probar) y pásaselo en modo `revisar`
   pidiéndole que use su skill `grill-me`: supuestos sin comprobar, casos que
   faltan, riesgos, una alternativa más simple. Corregir el plan es más barato que
   corregir el código. Lleva sus objeciones a la tabla acepto/rechazo antes de
   empezar. Si es una decisión con varias opciones y cara de deshacer, propón en
   cambio la skill `consejo` (cinco enfoques, Codex como Contrario).
2. **Ante un fallo difícil: dos investigaciones independientes.** Dale el síntoma,
   cómo reproducirlo y los archivos relevantes, **sin tu hipótesis**, en modo
   `revisar` y en segundo plano, mientras tú investigas por tu lado. Compara al
   final: si los dos llegan a la misma causa, la confianza es alta; si no coinciden,
   investiga esa diferencia antes de corregir nada.
3. **Pruebas «en contra».** Pídele que escriba casos para romper la funcionalidad
   a partir de la **especificación solamente** (no le pases tu implementación), en
   modo `escribir` y limitado a los archivos de prueba. Corre esas pruebas contra tu
   código; cada fallo real es un caso que no habías pensado. Filtra los casos que
   contradicen la especificación (sus falsos positivos).
4. **Trabajo en paralelo de verdad.** En tareas grandes, reparte módulos completos
   y no solo lo pequeño: tú escribes el contrato (firmas exactas, reglas, cómo se
   prueba, en `AGENTS.md` o en el prompt) y cada uno implementa su parte con listas
   de archivos disjuntas. Al integrar, prueba de punta a punta con datos reales
   (lección de inversion-aprendizaje).
5. **Revisión cruzada siempre, en los dos sentidos.** Lo que escribe Codex lo
   revisas tú (diff completo y pruebas en la máquina real). Lo que escribes tú lo
   revisa Codex: propónlo al terminar **cualquier** cambio de lógica, no solo los
   de más de ~50 líneas.

Las reglas de siempre siguen valiendo en los cinco: primero el sí del usuario,
nada de datos privados (clon limpio y resúmenes anonimizados), y nada de interfaz
ni de automatización de Windows.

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
5. Si las pruebas fallan solo en tu máquina con «Acceso denegado» en `Temp\pytest-of-<usuario>`:
   esa carpeta la creó el usuario del sandbox de Codex. Usa una carpeta temporal del
   proyecto (`pytest.ini`: `addopts = --basetemp=.pytest_tmp`, ignorada por git).
6. Informa al usuario con una tabla: hallazgo / acepto o rechazo / motivo.
   Rechazar está bien si se explica (p. ej. un problema que ya existía y no tiene
   impacto).

## Proyectos con datos privados (pacientes, personas)

Codex es un servicio externo: lo que lee sale del equipo. En estos proyectos:

1. Haz commit del estado actual y dale a Codex un **clon limpio**:
   `git clone <proyecto> <scratchpad>/<nombre>-codex`. Solo contiene archivos
   versionados; comprueba que el `.gitignore` excluya los datos privados y que el
   clon no los tenga antes de lanzar a Codex.
2. Si la tarea parte de documentos reales (informes, PDF), **léelos tú** y dale a
   Codex un resumen anonimizado: estructura, frases útiles y errores que evitar,
   sin nombres, RUT, folios ni historias.
3. Codex no puede escribir en `.git` desde su sandbox (no hace commit). Al terminar:
   `git diff --binary > cambios.patch` en el clon, revisa el diff y aplícalo en el
   proyecto real con `git apply --check` y `git apply` (desde Git Bash; PowerShell 5
   cambia la codificación del parche).
4. Corre las pruebas completas en el proyecto real: en el clon fallan las que
   necesitan los datos privados.

Si git rechaza un repositorio por «dubious ownership» (lo creó el usuario del
sandbox de Codex), usa `git -c safe.directory=<ruta> ...` en cada comando en vez
de cambiar la configuración global.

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

## Segunda experiencia (Asistente de informes 3.21, 2026-11-19)

- Clon limpio y resumen anonimizado: Codex nunca vio datos de pacientes.
- Diff pequeño y acotado a la lista de archivos; pruebas positivas y negativas;
  decisiones prudentes (no inventó hallazgos de examen mental).
- Hubo que rechazar 1 cambio: reemplazaba «la paciente» en todo el texto,
  incluido el escrito por el médico. Patrón a vigilar: Codex aplica una regla
  pensada para texto generado a funciones que también procesan texto del usuario.
  Pregunta siempre «¿dónde más se usa esta función?».

## Tercera experiencia: Claude como orquestador (inversion-aprendizaje, 2026-11-19)

- Patrón que funcionó: Claude escribe el contrato (`AGENTS.md` con firmas exactas y
  reglas no negociables) y la política (config); Codex implementa en paralelo
  3 encargos con listas de archivos disjuntas; luego correcciones B2/C2 y el panel.
- La revisión encontró 2 fallos que las pruebas de Codex no detectaban: un conflicto
  entre el límite de riesgo y las estrategias (el ciclo nunca operaba) y rebalanceos
  perdidos en feriados. Lección: prueba de punta a punta con datos reales tras
  integrar, no solo las pruebas unitarias de cada encargo.
- Streamlit escucha en todas las interfaces por defecto: fija `server.address =
  "localhost"` en `.streamlit/config.toml` (sin BOM; PowerShell 5 lo agrega).

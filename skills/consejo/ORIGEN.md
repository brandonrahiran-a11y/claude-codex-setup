# Origen

Inspirada en `llm-council`, de Ole Lehmann (repositorio aiwithremy/claude-skills-llm-council),
que a su vez adapta el *LLM Council* de Andrej Karpathy.

- Fuente: https://github.com/aiwithremy/claude-skills-llm-council
- Idea original: https://github.com/karpathy/llm-council
- Licencia: **ninguna declarada**. Por eso no se copió su texto: la skill se escribió desde cero
  y solo toma el método (cinco enfoques, revisión anónima, presidente).
- Leída el 23/11/2026 (3.238 estrellas). Solo se leyó; no se instaló.
- También se miró `gcpdev/llm-council-skill` (MIT, 513 estrellas), que consulta ChatGPT y
  Gemini por API. Se descartó: necesita claves de API en un `.env` y usa modelos baratos;
  Codex ya cumple ese papel.

## Qué se conserva

- Los cinco enfoques (Contrario, Primeros principios, Expansivo, Forastero, Ejecutor) y las
  tensiones entre ellos.
- La revisión anónima con letras al azar y sus tres preguntas.
- El veredicto: coincidencias, choques, puntos ciegos, recomendación y un solo primer paso.
- El presidente puede dar la razón a la minoría.

## Qué cambia

- Está en español.
- **Dos modelos de verdad**: el Contrario y uno de los revisores los hace Codex, como en la
  idea de Karpathy, y no cinco veces el mismo modelo.
- No lee la memoria ni el `CLAUDE.md` para pasárselos a otros: Claude resume el contexto y
  quita los datos privados antes de que lo lea nadie. Codex trabaja en una carpeta vacía.
- El Forastero no recibe el contexto del proyecto.
- Hay un tamaño rápido (sin revisión) para ahorrar subagentes.
- Solo se convoca si el usuario lo pide o acepta la propuesta.
- El presidente es Claude, el orquestador, y no un subagente aparte.
- Se añaden las reglas del usuario: las decisiones técnicas son suyas; en inversión no
  sustituye a `validar-estrategia`; en el Asistente de informes no se habla de pacientes.

# Instrucciones globales para Codex

## Trabajo en equipo con Claude Code

En los proyectos de este usuario, Codex y Claude Code trabajan juntos. Claude Code suele coordinar y te llama con `codex exec` para revisar cambios o hacer tareas concretas. A veces otra sesión edita archivos del mismo proyecto al mismo tiempo.

- Cuando el encargo incluya una lista de archivos que puedes modificar, modifica **solo** esos archivos. Si necesitas cambiar otro, dilo en tu respuesta y no lo cambies.
- No crees carpetas ni archivos fuera de lo que pide la tarea. Si el sandbox deja carpetas temporales en el proyecto, menciónalo.
- Ejecuta las pruebas del proyecto. Si el sandbox te impide compilar o ejecutarlas, dilo claramente. Aclara también si un resultado puede cambiar por falta de servicios del sistema, como el corrector de Windows (COM) o UI Automation.
- Prioriza la precisión: en reglas heurísticas, un falso positivo es peor que un caso no detectado. Incluye casos de prueba negativos.
- En las revisiones, cita archivo:línea y la gravedad, y separa los errores que introduce el cambio de los que ya existían.
- Para dudas sobre la API de una librería o framework, consulta la documentación actual con el servidor MCP `context7` antes de suponer. No incluyas datos privados en las consultas.
- Responde en español, de forma breve.

## Configuración de Codex

Claude Code administra la configuración de Codex de este usuario desde el repositorio `~/claude-codex-setup`: estas instrucciones (`codex/AGENTS.md`) y las skills personales (`codex/skills/`).

- `~/.codex/skills/<nombre>` son enlaces al repositorio y `~/.codex/AGENTS.md` es una copia. No los edites ni crees skills nuevas directamente en `~/.codex/skills`.
- Si crees que conviene una skill nueva o un cambio en estas instrucciones, propónlo en tu respuesta con el texto sugerido. Claude Code lo revisa, lo aplica en el repositorio y lo sincroniza con los demás equipos.
- No modifiques `~/.codex/config.toml` ni `~/.codex/auth.json` salvo que el usuario lo pida expresamente.

## Privacidad

Algunos proyectos manejan datos médicos o personales. No los copies en respuestas, registros ni archivos nuevos, y no los envíes a servicios externos.

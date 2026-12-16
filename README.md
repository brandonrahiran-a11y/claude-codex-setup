# Configuración de Claude Code + Codex

Skills personales de Claude Code e instrucciones globales de Codex CLI, compartidos entre mis equipos de trabajo.

| Contenido | Destino al instalar |
|---|---|
| `skills/codex-colaboracion/` | `%USERPROFILE%\.claude\skills\codex-colaboracion` (enlace) |
| `skills/diseno-interfaz/` | `%USERPROFILE%\.claude\skills\diseno-interfaz` (enlace) |
| `skills/buscar-skills/` | `%USERPROFILE%\.claude\skills\buscar-skills` (enlace) |
| `skills/validar-estrategia/` | `%USERPROFILE%\.claude\skills\validar-estrategia` (enlace) |
| `skills/consejo/` | `%USERPROFILE%\.claude\skills\consejo` (enlace) |
| `skills/cazar-fallos/` | `%USERPROFILE%\.claude\skills\cazar-fallos` (enlace) |
| `skills/revision-a-la-contra/` | `%USERPROFILE%\.claude\skills\revision-a-la-contra` (enlace) |
| `skills/entrevista/` | `%USERPROFILE%\.claude\skills\entrevista` (enlace) |
| `skills/dar-por-terminado/` | `%USERPROFILE%\.claude\skills\dar-por-terminado` (enlace) |
| `skills/revisar-cambio/` | `%USERPROFILE%\.claude\skills\revisar-cambio` (enlace) |
| Context7 (documentación actual de librerías) | plugin de Claude + `[mcp_servers.context7]` en `config.toml` de Codex |
| `codex/skills/grill-me/` | `%USERPROFILE%\.codex\skills\grill-me` (enlace) |
| `codex/AGENTS.md` | `%USERPROFILE%\.codex\AGENTS.md` (copia) |

De `~/.codex/config.toml` solo se agrega la entrada de Context7; el resto no se sincroniza (tiene rutas y versiones propias de cada equipo). Tampoco se sincroniza ni `~/.codex/auth.json` (credenciales): en cada PC inicia sesión con `codex login`.

El skill `codex-colaboracion` le indica a Claude Code cómo trabajar en equipo con Codex en cualquier proyecto: revisiones (`diff`, `base`, `revisar`), tareas delegadas en paralelo (`escribir`), qué no delegar y cómo revisar el resultado. Usa el script `scripts/codex-run.sh`.

## Requisitos

1. **Git para Windows**, que incluye Git Bash: https://git-scm.com/download/win
2. **Claude Code**, con la sesión iniciada en tu cuenta.
3. **Codex CLI**, con la sesión iniciada: instálalo y ejecuta `codex login`. Comprueba que funciona con `codex --version`.
4. **GitHub CLI** (opcional), para clonar con `gh`: https://cli.github.com y después `gh auth login`.

## Instalar en un equipo nuevo

```powershell
cd $env:USERPROFILE
gh repo clone brandonrahiran-a11y/claude-codex-setup
# o bien: git clone https://github.com/brandonrahiran-a11y/claude-codex-setup.git
cd claude-codex-setup
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

Abre una sesión nueva de Claude Code y comprueba que el skill aparece. Por ejemplo, pide «revisa este cambio con Codex».

## Actualizar

Cuando el skill cambie en otro equipo:

```powershell
cd $env:USERPROFILE\claude-codex-setup
git pull
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

El skill se actualiza con `git pull` porque está enlazado al repositorio. El instalador solo hace falta para copiar `AGENTS.md` de Codex, aunque ejecutarlo siempre no hace daño.

## Modificar el skill

Edita los archivos dentro de este repositorio, nunca en `.claude\skills` ni en `.codex\skills`, porque esas carpetas son solo enlaces. Para una skill nueva de Codex, créala en `codex/skills/<nombre>/` y vuelve a ejecutar el instalador. Después haz commit y push. Claude Code puede hacerlo si se lo pides: «actualiza el skill codex-colaboracion y súbelo».

## Si algo ya existía

El instalador no borra nada. Si encuentra una carpeta o archivo distinto, lo respalda antes de instalar: los skills van a `%USERPROFILE%\.claude\skills-respaldos\` o `%USERPROFILE%\.codex\skills-respaldos\`, y el `AGENTS.md` de Codex se guarda junto al original con el sufijo `.respaldo-<fecha>`.

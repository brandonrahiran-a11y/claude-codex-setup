#!/usr/bin/env bash
# Ejecuta Codex CLI de forma no interactiva para colaborar con Claude Code.
#
# Uso:
#   codex-run.sh revisar  <proyecto> <archivo-prompt> <salida>   # solo lectura, instrucciones propias
#   codex-run.sh escribir <proyecto> <archivo-prompt> <salida>   # puede modificar archivos del proyecto
#   codex-run.sh diff     <proyecto> -  <salida>          # revisión nativa de cambios sin commit (git)
#   codex-run.sh base     <proyecto> -  <salida> <rama>   # revisión nativa contra una rama (git)
#
# Los modos diff y base no admiten instrucciones propias (Codex lo rechaza):
# pasa "-" como prompt. Para revisar un diff con instrucciones, usa «revisar» y
# pide en el prompt que lea `git diff`.
#
# El prompt se lee de un archivo (evita problemas de comillas y heredocs en
# Windows). La respuesta final de Codex queda en <salida>; el registro completo
# en <salida>.log. Código de salida: el de Codex.
set -u
modo="${1:?modo: revisar|diff|base|escribir}"
proyecto="${2:?carpeta del proyecto}"
prompt="${3:?archivo con el prompt}"
salida="${4:?archivo de salida}"
rama="${5:-main}"

[ -d "$proyecto" ] || { echo "No existe la carpeta: $proyecto" >&2; exit 2; }
if [ "$modo" = "revisar" ] || [ "$modo" = "escribir" ]; then
  [ -f "$prompt" ] || { echo "No existe el prompt: $prompt" >&2; exit 2; }
fi
command -v codex >/dev/null || { echo "Codex CLI no está instalado o no está en PATH." >&2; exit 2; }

git_flag=()
if ! git -C "$proyecto" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git_flag=(--skip-git-repo-check)
  if [ "$modo" = "diff" ] || [ "$modo" = "base" ]; then
    echo "El modo $modo necesita un repositorio git; usa 'revisar'." >&2; exit 2
  fi
fi

# Carpetas antes de la ejecución, para detectar basura que deje el sandbox.
antes="$(ls -A "$proyecto")"

case "$modo" in
  revisar)  codex exec "${git_flag[@]}" -C "$proyecto" --sandbox read-only -o "$salida" - < "$prompt" > "$salida.log" 2>&1 ;;
  escribir) codex exec "${git_flag[@]}" -C "$proyecto" --sandbox workspace-write -o "$salida" - < "$prompt" > "$salida.log" 2>&1 ;;
  diff)     (cd "$proyecto" && codex exec review --uncommitted -o "$salida" < /dev/null) > "$salida.log" 2>&1 ;;
  base)     (cd "$proyecto" && codex exec review --base "$rama" -o "$salida" < /dev/null) > "$salida.log" 2>&1 ;;
  *) echo "Modo desconocido: $modo" >&2; exit 2 ;;
esac
codigo=$?

nuevas="$(comm -13 <(printf '%s\n' "$antes" | sort) <(ls -A "$proyecto" | sort))"
if [ -n "$nuevas" ]; then
  echo "AVISO: entradas nuevas en la raíz del proyecto tras ejecutar Codex (revisar si son basura del sandbox):" >&2
  printf '  %s\n' "$nuevas" >&2
fi
[ -s "$salida" ] || tail -40 "$salida.log" >&2
exit $codigo

#!/usr/bin/env bash
set -euo pipefail

# Usage: ./launch-jviewer.sh jviewer.jnlp [JViewer-directory]
JNLP="${1:-jviewer.jnlp}"

if [[ ! -f "$JNLP" || ! -f JViewer.jar ]]; then
  echo "Error: JNLP or JViewer.jar not found in current directory." >&2
  exit 1
fi

JAR="./JViewer.jar"

if [[ ! -f "$JNLP" ]]; then
  echo "Error: JNLP file not found: $JNLP" >&2
  exit 1
fi

if [[ ! -f "$JAR" ]]; then
  echo "Error: JViewer.jar not found: $JAR" >&2
  exit 1
fi

ARGS_TEXT=$(
  sed -n '/<application-desc>/,/<\/application-desc>/p' "$JNLP" |
    sed 's#<argument>\([^<]*\)<argument>#<argument>\1</argument>\n<argument>#g' |
    sed 's#<argument>#\n<argument>#g'
)

mapfile -t ARGS < <(
  printf '%s\n' "$ARGS_TEXT" |
    sed -n 's#^[[:space:]]*<argument>\([^<]*\)</argument>.*#\1#p'
)

if ((${#ARGS[@]} < 2)); then
  echo "Error: expected at least host and port; got ${#ARGS[@]} arguments." >&2
  exit 1
fi

printf 'Host: %s\nPort: %s\nArguments extracted: %d\n' \
  "${ARGS[0]}" "${ARGS[1]}" "${#ARGS[@]}"

if ((${#ARGS[@]} < 2)); then
  echo "Error: expected at least host and port in JNLP arguments." >&2
  printf 'Extracted %d arguments.\n' "${#ARGS[@]}" >&2
  exit 1
fi

HOST="${ARGS[0]}"
PORT="${ARGS[1]}"

printf 'Host: %s\nPort: %s\nArguments extracted: %d\n' \
  "$HOST" "$PORT" "${#ARGS[@]}"

# Pass every extracted argument as its own argument, preserving spaces
# and shell-special characters.
#echo "${ARGS[@]}"
exec java \
  -Djava.library.path="$PWD" \
  -cp 'JViewer.jar:*' \
  com.ami.kvm.jviewer.JViewer \
  "${ARGS[@]}"

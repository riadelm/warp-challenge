#!/usr/bin/env bash

file="$1"

if [[ -z "$file" || ! -f "$file" ]]; then
  echo "Usage: $0 <logfile>" >&2
  exit 1
fi

awk -F'[[:space:]]*\\|[[:space:]]*' '
function trim(s){ sub(/^[[:space:]]+/, "", s); sub(/[[:space:]]+$/, "", s); return s }
function norm(s){ return tolower(trim(s)) }

$0 ~ /^[[:space:]]*#/ || NF < 8 { next }

{
  date = trim($1)
  dest = norm($3)
  stat = norm($4)
  dur  = trim($6) + 0
  code = trim($8); gsub(/\r/, "", code)
}

# longest Completed Mars mission; tie-break: newest date
dest=="mars" && stat=="completed" && dur > 0 {
  if (dur > best || (dur == best && date > best_date)) {
    best = dur; best_date = date; best_code = code
  }
}

END { if (best_code) print best_code }
' "$file"
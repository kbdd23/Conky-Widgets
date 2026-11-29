#!/bin/bash

WIDGET_DIR="$(dirname "$(readlink -f "$0")")"
DATA_FILE="$WIDGET_DIR/data.txt"
TEMP_FILE="${DATA_FILE}.tmp"

if [ ! -s "$DATA_FILE" ]; then
    echo '${alignc}--'
    exit 0
fi

NOW_EPOCH=$(date +%s)
ACTIVE_LINES=()
OUTPUT_LINES=()

while IFS='|' read -r asignatura fecha_str; do
    [[ "$asignatura" =~ ^#.*$ ]] && continue
    [ -z "$asignatura" ] && continue
    [ -z "$fecha_str" ] && continue

    TARGET_EPOCH=$(date -d "$fecha_str" +%s 2>/dev/null) || continue
    DIFF=$(( TARGET_EPOCH - NOW_EPOCH ))

    if [ "$DIFF" -le 0 ]; then
        continue
    fi

    ACTIVE_LINES+=("${asignatura}|${fecha_str}")

    DAYS=$(( DIFF / 86400 ))
    REMAINDER=$(( DIFF % 86400 ))
    HOURS=$(( REMAINDER / 3600 ))
    MINUTES=$(( (REMAINDER % 3600) / 60 ))

    HOURS_PAD=$(printf "%02d" "$HOURS")
    MINUTES_PAD=$(printf "%02d" "$MINUTES")

    if [ "$DIFF" -lt 3600 ]; then
        TIME_STR="${MINUTES_PAD}m"
    elif [ "$DAYS" -gt 0 ]; then
        TIME_STR="${DAYS}d  ${HOURS_PAD}h"
    elif [ "$MINUTES" -gt 0 ]; then
        TIME_STR="${HOURS_PAD}h  ${MINUTES_PAD}m"
    else
        TIME_STR="${HOURS_PAD}h"
    fi

    OUTPUT_LINES+=("${TARGET_EPOCH}|${asignatura}|${TIME_STR}")
done < "$DATA_FILE"

printf '%s\n' "${ACTIVE_LINES[@]}" > "$TEMP_FILE" 2>/dev/null
mv "$TEMP_FILE" "$DATA_FILE" 2>/dev/null

IFS=$'\n' SORTED=($(sort -t'|' -k1 -n <<< "${OUTPUT_LINES[*]}"))
unset IFS

echo '${alignc}${font DejaVu Sans Mono:size=9}Pendientes${font}'

for entry in "${SORTED[@]}"; do
    IFS='|' read -r _ asig tiempo <<< "$entry"
    echo '${goto 5}${font DejaVu Sans Mono:size=9}'"$asig"'${goto 110}${alignr}'"$tiempo"'${font}'
done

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
TOTAL_LINES=0

while IFS='|' read -r meta fecha_str; do
    [[ "$meta" =~ ^#.*$ ]] && continue
    [ -z "$meta" ] && continue
    [ -z "$fecha_str" ] && continue

    TOTAL_LINES=$(( TOTAL_LINES + 1 ))

    if [[ "$fecha_str" == *T* ]]; then
        TARGET_EPOCH=$(date -d "$fecha_str" +%s 2>/dev/null)
    else
        TARGET_EPOCH=$(date -d "${fecha_str}T00:00:00" +%s 2>/dev/null)
    fi

    if [ -z "$TARGET_EPOCH" ]; then
        ACTIVE_LINES+=("${meta}|${fecha_str}")
        OUTPUT_LINES+=("9999999999999|${meta}|?")
        continue
    fi

    DIFF=$(( TARGET_EPOCH - NOW_EPOCH ))

    if [ "$DIFF" -le 0 ]; then
        continue
    fi

    ACTIVE_LINES+=("${meta}|${fecha_str}")

    DAYS=$(( DIFF / 86400 ))
    REMAINDER=$(( DIFF % 86400 ))
    HOURS=$(( REMAINDER / 3600 ))
    REMAINDER=$(( REMAINDER % 3600 ))
    MINUTES=$(( REMAINDER / 60 ))
    SECONDS=$(( REMAINDER % 60 ))

    HOURS_PAD=$(printf "%02d" "$HOURS")
    MINUTES_PAD=$(printf "%02d" "$MINUTES")
    SECONDS_PAD=$(printf "%02d" "$SECONDS")

    TIME_STR="${DAYS}d ${HOURS_PAD}:${MINUTES_PAD}:${SECONDS_PAD}"

    OUTPUT_LINES+=("${TARGET_EPOCH}|${meta}|${TIME_STR}")
done < "$DATA_FILE"

if [ "${#ACTIVE_LINES[@]}" -lt "$TOTAL_LINES" ]; then
    cp -f "$DATA_FILE" "${DATA_FILE}.bak" 2>/dev/null
    printf '%s\n' "${ACTIVE_LINES[@]}" > "$TEMP_FILE" 2>/dev/null
    mv "$TEMP_FILE" "$DATA_FILE" 2>/dev/null
fi

IFS=$'\n' SORTED=($(sort -t'|' -k1 -n <<< "${OUTPUT_LINES[*]}"))
unset IFS

echo '${alignc}${font DejaVu Sans Mono:size=9}Metas${font}'

for entry in "${SORTED[@]}"; do
    IFS='|' read -r _ meta tiempo <<< "$entry"
    echo '${goto 5}${font DejaVu Sans Mono:size=9}'"${meta}"'${goto 100}${alignr}'"${tiempo}"'${font}'
done

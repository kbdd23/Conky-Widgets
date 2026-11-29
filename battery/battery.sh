#!/bin/bash

CACHE_FILE="/tmp/conky_battery_last_energy"

export LC_NUMERIC=C

DEVICE=$(upower -e 2>/dev/null | grep -m1 'battery_')

if [ -z "$DEVICE" ]; then
    echo "--"
    exit 0
fi

INFO=$(upower -i "$DEVICE")

STATE=$(echo "$INFO" | awk '$1 == "state:" {print $2}')
PERCENT_STR=$(echo "$INFO" | awk '$1 == "percentage:" {print $2}')
PERCENT_VAL=$(echo "$PERCENT_STR" | grep -oE '[0-9]+')
CURRENT_ENERGY=$(echo "$INFO" | awk '$1 == "energy:" {print $2}' | tr ',' '.')
FULL_ENERGY=$(echo "$INFO" | awk '$1 == "energy-full:" {print $2}' | tr ',' '.')

if [ -z "$CURRENT_ENERGY" ] || [ -z "$PERCENT_VAL" ]; then
    echo "--"
    exit 0
fi

if [ -f "$CACHE_FILE" ]; then
    PREVIOUS_ENERGY=$(cat "$CACHE_FILE")
else
    PREVIOUS_ENERGY="$CURRENT_ENERGY"
fi

echo "$CURRENT_ENERGY" > "$CACHE_FILE"

DELTA=$(awk -v current="$CURRENT_ENERGY" -v previous="$PREVIOUS_ENERGY" 'BEGIN { printf "%.2f", current - previous }')

DELTA_DISPLAY=$(printf "%+.2f" "$DELTA" | tr '.' ',')
ENERGY_DISPLAY=$(printf "%.2f" "$CURRENT_ENERGY" | tr '.' ',')
FULL_DISPLAY=$(printf "%.2f" "$FULL_ENERGY" | tr '.' ',')

LEVEL_FLAG=""
if [ "$PERCENT_VAL" -le 20 ]; then
    LEVEL_FLAG="!"
elif [ "$PERCENT_VAL" -ge 85 ] && [ "$STATE" = "charging" ]; then
    LEVEL_FLAG="!"
fi

CHARGING_FLAG=""
if [ "$STATE" = "charging" ]; then
    if [ "$PERCENT_VAL" -ge 99 ]; then
        CHARGING_FLAG="!"
    else
        CHARGING_FLAG="*"
    fi
fi

echo "${DELTA_DISPLAY} - ${LEVEL_FLAG}${CHARGING_FLAG}Energía (${PERCENT_STR}) ${ENERGY_DISPLAY} / ${FULL_DISPLAY} Wh"

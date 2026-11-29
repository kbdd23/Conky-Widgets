#!/bin/bash

TEMP=$(sensors 2>/dev/null | grep "Package id 0" | awk '{print $4}' | grep -oE '[0-9]+' | head -n1)
if [ -z "$TEMP" ]; then
    TEMP=$(sensors 2>/dev/null | grep -oE '\+[0-9]+' | head -n1 | tr -d '+')
fi
TEMP="${TEMP}°C"

SWAP_TOTAL=$(free -m | awk 'NR==3 {print $2}')
SWAP_USED=$(free -m | awk 'NR==3 {print $3}')
STARS=""
if [ "$SWAP_TOTAL" -gt 0 ] && [ "$SWAP_USED" -gt 0 ]; then
    PERCENT=$(( (SWAP_USED * 100) / SWAP_TOTAL ))
    if [ "$PERCENT" -le 20 ]; then
        STARS="*"
    elif [ "$PERCENT" -le 50 ]; then
        STARS="**"
    else
        STARS="***"
    fi
fi

RAM_USED=$(free -h | awk 'NR==2 {print $3}' | sed 's/[A-Za-z]//g')
RAM_TOTAL=$(free -h | awk 'NR==2 {print $2}' | sed 's/i/iB/g')

echo "$TEMP|$STARS|${RAM_USED}/${RAM_TOTAL}"

#!/bin/bash

URL="${WEATHER_URL:-}"
UA="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36"

if [ -n "$URL" ]; then
    CLEAN_TEXT=$(curl -s -L -A "$UA" --connect-timeout 5 --max-time 10 "$URL" | sed 's/<[^>]*>/ /g;s/&nbsp;/ /g')
else
    CLEAN_TEXT=""
fi

TEMP=$(echo "$CLEAN_TEXT" | grep -oE "[0-9]{1,2}&deg;" | head -n 1 | sed 's/&deg;//')
[ -z "$TEMP" ] && TEMP="--"

HUM=$(echo "$CLEAN_TEXT" | grep -oE "Humedad[^0-9]*[0-9]{1,2}%" | head -n 1 | grep -oE "[0-9]{1,2}%")
[ -z "$HUM" ] && HUM="--"

HOUR=$(date +%H)
if [ "$HOUR" -ge 7 ] && [ "$HOUR" -lt 20 ]; then
    echo "  \\ | /  "
    echo " -- O -- "
    echo "  / | \\  "
    echo ""
else
    echo "  .---.  "
    echo " /     \\ "
    echo " \\     / "
    echo "  '---'  "
fi

echo "Temp: ${TEMP}°C"
echo "Hum: $HUM"

#!/bin/bash

EXCLUDE_LIST="Xorg|xfwm4|pipewire|conky|bash|ps|grep|awk|sed|head|gvfsd|dbus-daemon|systemd|kworker|Isolated|Web|WebExtensions|node|utility|Utility|GPU|Management"

PROCESSES=$(ps -eo %cpu,comm --no-headers --sort=-%cpu | awk '$1 >= 5.0' | grep -Ev "$EXCLUDE_LIST" | head -n 5)

if [ -n "$PROCESSES" ]; then
    echo '${alignc}${font DejaVu Sans Mono:size=9}Procesos${font}'

    echo "$PROCESSES" | while read -r cpu name; do
        case "$name" in
            *firefox*) name="Firefox" ;;
            *code*)    name="VSCode" ;;
            *terminal*) name="Terminal" ;;
            *)
                name=$(echo "$name" | awk '{print $1}')
                name="$(tr '[:lower:]' '[:upper:]' <<< "${name:0:1}")${name:1}" ;;
        esac

        MAX_LEN=12
        if [ ${#name} -gt $MAX_LEN ]; then
            name="${name:0:$MAX_LEN}..."
        fi

        cpu_int=${cpu%.*}
        [ -z "$cpu_int" ] && cpu_int=0

        echo '${alignc}'"$name"' '"$cpu_int"'%'
    done
else
    echo '${alignc}${font DejaVu Sans Mono:bold:size=9}(─‿─)${font}'
fi

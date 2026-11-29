#!/bin/bash

WIDGET_DIR="$(dirname "$(readlink -f "$0")")"
DATA_FILE="$WIDGET_DIR/data.txt"

if [ ! -s "$DATA_FILE" ]; then
    echo '${alignc}--'
    exit 0
fi

echo '${alignc}${font DejaVu Sans Mono:size=9}Resultados${font}'

while IFS='|' read -r asignatura resto; do
    [[ "$asignatura" =~ ^#.*$ ]] && continue
    [ -z "$asignatura" ] && continue
    [ -z "$resto" ] && continue

    if [[ "$resto" =~ ^([0-9]+)N(.*)$ ]]; then
        n="${BASH_REMATCH[1]}"
        notas_str="${BASH_REMATCH[2]}"

        [ "$n" -gt 5 ] && n=5

        if [ "$n" -lt 1 ]; then
            echo '${goto 5}${font DejaVu Sans Mono:size=8}'"$asignatura"'${alignr}${font DejaVu Sans Mono:size=8}'"$resto"'${font}'
            continue
        fi

        IFS=',' read -ra raw_notas <<< "$notas_str"
        notas_trimmed=()
        for nota in "${raw_notas[@]}"; do
            nota_clean=$(echo "$nota" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
            notas_trimmed+=("$nota_clean")
        done

        output_notas=("${notas_trimmed[@]}")
        for ((i=${#notas_trimmed[@]}; i<n; i++)); do
            output_notas+=("*")
        done

        lista=""
        for ((i=0; i<${#output_notas[@]}; i++)); do
            [ $i -gt 0 ] && lista+=", "
            lista+="${output_notas[$i]}"
        done
    else
        echo '${goto 5}${font DejaVu Sans Mono:size=8}'"$asignatura"'${alignr}${font DejaVu Sans Mono:size=8}'"$resto"'${font}'
        continue
    fi

    echo '${goto 5}${font DejaVu Sans Mono:size=8}'"$asignatura"'${alignr}${font DejaVu Sans Mono:size=8}['"$lista"']${font}'
done < "$DATA_FILE"

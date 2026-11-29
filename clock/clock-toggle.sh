#!/usr/bin/env bash

MARKER="/tmp/conky-clock-utc"

toggle_marker() {
    if [ -f "$MARKER" ]; then
        rm -f "$MARKER"
    else
        touch "$MARKER"
    fi
}

window_is_clock_or_child() {
    local window="$1" clock_window="$2"
    local parent_hex depth=0

    while [ -n "$window" ] && [ "$window" != "0" ] && [ "$depth" -lt 10 ]; do
        [ "$window" = "$clock_window" ] && return 0
        parent_hex=$(xwininfo -id "$window" -tree 2>/dev/null |
                     sed -n 's/.*Parent window id: *\(0x[0-9a-fA-F]*\).*/\1/p')
        [ -z "$parent_hex" ] && return 1
        window=$(( parent_hex ))
        depth=$(( depth + 1 ))
    done
    return 1
}

click_hits_clock() {
    local clock_window hit_window

    clock_window=$(xdotool search --name '^Conky_Clock$' 2>/dev/null | head -1)
    [ -z "$clock_window" ] && return 1
    hit_window=$(xdotool getmouselocation --shell 2>/dev/null | sed -n 's/^WINDOW=//p')
    [ -z "$hit_window" ] && return 1
    window_is_clock_or_child "$hit_window" "$clock_window"
}

rm -f "$MARKER"

xinput test-xi2 --root 2>/dev/null | while IFS= read -r line; do
    case "$line" in
        *"EVENT type 4 (ButtonPress)"*)
            PRESSED=1
            ;;
        *"EVENT type 5 (ButtonRelease)"*)
            PRESSED=0
            ;;
        *"detail: "*)
            [ "$PRESSED" = "1" ] && BUTTON_DETAIL="${line#*detail: }"
            ;;
        *"root: "*)
            if [ "$PRESSED" = "1" ]; then
                if [ "$BUTTON_DETAIL" = "1" ] && click_hits_clock; then
                    toggle_marker
                fi
                PRESSED=0
                BUTTON_DETAIL=""
            fi
            ;;
    esac
done

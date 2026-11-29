#!/bin/bash

INTERFACE=$(ip route get 8.8.8.8 2>/dev/null | grep -Po '(?<=dev )(\S+)')

if [ -z "$INTERFACE" ]; then
    echo "--"
    exit 0
fi

PING=$(ping -c 1 -W 1 8.8.8.8 2>/dev/null | grep 'time=' | awk -F'time=' '{print $2}' | awk '{print int($1)}')

if [ -z "$PING" ]; then
    echo "--"
else
    echo "$PING"
fi

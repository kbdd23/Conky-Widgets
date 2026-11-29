#!/bin/bash

MOUNT_POINT="${DISK_MOUNT:-$HOME}"

USED=$(df -BG "$MOUNT_POINT" | tail -1 | awk '{print $3}' | tr -dc '0-9')
TOTAL=$(df -BG "$MOUNT_POINT" | tail -1 | awk '{print $2}' | tr -dc '0-9')

echo "${USED}/${TOTAL} GiB"

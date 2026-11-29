#!/bin/bash

awk '{
    hours = int($1 / 3600);
    minutes = int(($1 % 3600) / 60);
    seconds = int($1 % 60);
    printf("%02d:%02d:%02d\n", hours, minutes, seconds);
}' /proc/uptime

#!/bin/bash

# Figure out the status of the active daemon
get_status() {
    if command -v dunstctl &> /dev/null; then
        status=$(dunstctl is-paused)
        if [ "$status" = "true" ]; then echo "MUTED"; else echo "ON"; fi
        
    elif command -v swaync-client &> /dev/null; then
        status=$(swaync-client -D)
        if [ "$status" = "true" ]; then echo "MUTED"; else echo "ON"; fi
        
    elif command -v makoctl &> /dev/null; then
        mode=$(makoctl mode | grep "dnd")
        if [ -n "$mode" ]; then echo "MUTED"; else echo "ON"; fi
        
    else
        # Fallback if no daemon is found yet
        echo "ON"
    fi
}

# Toggle the active daemon
toggle_dnd() {
    if command -v dunstctl &> /dev/null; then
        dunstctl set-paused toggle
    elif command -v swaync-client &> /dev/null; then
        swaync-client -d -sw
    elif command -v makoctl &> /dev/null; then
        mode=$(makoctl mode | grep "dnd")
        if [ -n "$mode" ]; then makoctl mode -r dnd; else makoctl mode -a dnd; fi
    fi
}

# If Quickshell sends "toggle", flip it, otherwise loop the status.
if [ "$1" = "toggle" ]; then
    toggle_dnd
else
    while true; do
        get_status
        sleep 0.5
    done
fi
#!/bin/bash

while true; do
    # Grab the current status from PipeWire
    OUT=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)
    
    if [[ $OUT == *"[MUTED]"* ]]; then
        echo "MUTED"
    elif [[ -n $OUT ]]; then
        # awk extracts the decimal, multiplies by 100, and removes the decimal point
        echo "$OUT" | awk '{printf "%.0f\n", $2 * 100}'
    else
        echo "0"
    fi
    
    sleep 0.2
done
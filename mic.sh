#!/bin/bash

while true; do
    # @DEFAULT_AUDIO_SOURCE@ targets active microphone
    OUT=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null)
    
    if [[ $OUT == *"[MUTED]"* ]]; then
        echo "MUTED"
    else
        echo "ON"
    fi
    
    sleep 0.2
done
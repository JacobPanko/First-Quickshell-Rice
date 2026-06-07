#!/bin/bash

while true; do
    # Reads from NetworkManager cache without triggering a hardware scan
    # It finds the active connection and grabs its signal percentage
    SIGNAL=$(nmcli -t -f active,signal dev wifi 2>/dev/null | grep '^yes' | cut -d':' -f2 | head -n 1)
    
    if [ -z "$SIGNAL" ]; then
        echo "DISCONNECTED"
    else
        echo "$SIGNAL"
    fi
    
    sleep 3 # Check every 3 seconds
done
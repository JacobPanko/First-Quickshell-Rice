#!/bin/bash

# Finds the currently active network interface
INTERFACE=$(ip route get 8.8.8.8 2>/dev/null | awk '{print $5; exit}')

if [ -z "$INTERFACE" ]; then
    echo "0.0 0.0"
    exit 0
fi

while true; do
    # Read initial bytes
    RX1=$(cat /sys/class/net/$INTERFACE/statistics/rx_bytes)
    TX1=$(cat /sys/class/net/$INTERFACE/statistics/tx_bytes)

    sleep 1

    # Read final bytes
    RX2=$(cat /sys/class/net/$INTERFACE/statistics/rx_bytes)
    TX2=$(cat /sys/class/net/$INTERFACE/statistics/tx_bytes)

    # Calculate difference in Kilobytes
    RX_KB=$(awk "BEGIN {printf \"%.1f\", ($RX2 - $RX1) / 1024}")
    TX_KB=$(awk "BEGIN {printf \"%.1f\", ($TX2 - $TX1) / 1024}")

    # Print the output (Download Upload)
    echo "$RX_KB $TX_KB"
done
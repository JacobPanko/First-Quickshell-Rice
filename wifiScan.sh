#!/bin/bash

saved_networks=$(LC_ALL=C nmcli -t -f NAME,TYPE connection show | grep -E ":(802-11-wireless|wifi)$" | sed -E 's/:(802-11-wireless|wifi)$//')
LC_ALL=C nmcli -t -f active,ssid,signal dev wifi list | sort -t':' -k1,1r | awk -v saved_str="$saved_networks" -F':' '
BEGIN {
    split(saved_str, saved_arr, "\n")
    for (i in saved_arr) {
        if (saved_arr[i] != "") {
            saved_map[saved_arr[i]] = 1
        }
    }
}
{
    active = $1
    signal = $NF
    ssid = $2
    
    for(i=3; i<NF; i++) ssid = ssid ":" $i
    gsub(/\\/, "", ssid)
    gsub(/\|/, "-", ssid)
    
    if (ssid != "" && !seen[ssid]++) {
        
        is_saved = (ssid in saved_map) ? "yes" : "no"
        
        print active "|" is_saved "|" signal "|" ssid
    }
}' | sort -t '|' -k1,1r -k2,2r -k3,3nr | head -n 20
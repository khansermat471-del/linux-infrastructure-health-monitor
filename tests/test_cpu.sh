#!/bin/bash

# CPU Threshold Classification Test

source config/thresholds.conf || exit 1

CPU_PERCENT=80

if [ "$CPU_PERCENT" -ge "$CPU_CRITICAL_THRESHOLD" ]; then
    CPU_STATUS="CRITICAL"
elif [ "$CPU_PERCENT" -ge "$CPU_WARNING_THRESHOLD" ]; then
    CPU_STATUS="WARNING"
else
    CPU_STATUS="NORMAL"
fi

echo "CPU Usage: ${CPU_PERCENT}%"
echo "CPU Status: $CPU_STATUS"

#!/bin/bash

# Disk Threshold Classification Test

source config/thresholds.conf || exit 1

DISK_PERCENT=85

if [[ ! "$DISK_PERCENT" =~ ^[0-9]+$ ]]; then
    DISK_STATUS="UNKNOWN"
elif [ "$DISK_PERCENT" -ge "$DISK_CRITICAL_THRESHOLD" ]; then
    DISK_STATUS="CRITICAL"
elif [ "$DISK_PERCENT" -ge "$DISK_WARNING_THRESHOLD" ]; then
    DISK_STATUS="WARNING"
else
    DISK_STATUS="NORMAL"
fi

echo "Disk Usage: ${DISK_PERCENT}%"
echo "Disk Status: $DISK_STATUS"

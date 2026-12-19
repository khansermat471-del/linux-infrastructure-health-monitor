#!/bin/bash

# Memory Threshold Classification Test

source config/thresholds.conf || exit 1

MEMORY_PERCENT=85

if [ "$MEMORY_PERCENT" -ge "$MEMORY_CRITICAL_THRESHOLD" ]; then
    MEMORY_STATUS="CRITICAL"
elif [ "$MEMORY_PERCENT" -ge "$MEMORY_WARNING_THRESHOLD" ]; then
    MEMORY_STATUS="WARNING"
else
    MEMORY_STATUS="NORMAL"
fi

echo "Memory Usage: ${MEMORY_PERCENT}%"
echo "Memory Status: $MEMORY_STATUS"

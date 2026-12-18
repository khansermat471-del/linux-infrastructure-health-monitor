
#!/bin/bash

# ==========================================================
# Project : Linux Infrastructure Health Monitor
# Author  : Sermat Khan
# Version : 0.1.0
# Purpose : Automated Linux infrastructure health diagnostics
# ==========================================================


# CPU Threshold Configuration

CPU_WARNING_THRESHOLD=80
CPU_CRITICAL_THRESHOLD=90

MEMORY_WARNING_THRESHOLD=80
MEMORY_CRITICAL_THRESHOLD=90


# ----------------------------------------------------------
# 1. System Information Collection
# ----------------------------------------------------------

HOSTNAME=$(hostname)
TIMESTAMP=$(date)
KERNEL_VERSION=$(uname -r)
ARCHITECTURE=$(uname -m)
UPTIME=$(uptime -p)
CPU_UNITS=$(nproc)

OS_NAME=$(grep '^PRETTY_NAME=' /etc/os-release | cut -d '=' -f 2- | tr -d '"')


# ----------------------------------------------------------
# 2. CPU Time Collection
# ----------------------------------------------------------

# First measurement
read -r TOTAL1 IDLE1 < <(awk '/^cpu / {
    printf "%.0f %.0f\n", $2+$3+$4+$5+$6+$7+$8+$9, $5+$6
}' /proc/stat)

# Sampling interval
sleep 1

# Second measurement
read -r TOTAL2 IDLE2 < <(awk '/^cpu / {
    printf "%.0f %.0f\n", $2+$3+$4+$5+$6+$7+$8+$9, $5+$6
}' /proc/stat)


# ----------------------------------------------------------
# 3. CPU Utilization Calculation
# ----------------------------------------------------------

TOTAL_DIFF=$((TOTAL2 - TOTAL1))
IDLE_DIFF=$((IDLE2 - IDLE1))
BUSY_DIFF=$((TOTAL_DIFF - IDLE_DIFF))

# Prevent division by zero
if [ "$TOTAL_DIFF" -gt 0 ]; then
    CPU_USAGE="$((BUSY_DIFF * 100 / TOTAL_DIFF))%"
else
    CPU_USAGE="N/A"
fi

CPU_PERCENT=${CPU_USAGE%\%}

if [ "$CPU_USAGE" = "N/A" ]; then
    CPU_STATUS="UNKNOWN"
elif [ "$CPU_PERCENT" -ge "$CPU_CRITICAL_THRESHOLD" ]; then
    CPU_STATUS="CRITICAL"
elif [ "$CPU_PERCENT" -ge "$CPU_WARNING_THRESHOLD" ]; then
    CPU_STATUS="WARNING"
else
    CPU_STATUS="NORMAL"
fi


# Collect system load averages
read -r LOAD_1MIN LOAD_5MIN LOAD_15MIN < <(
    awk '{print $1, $2, $3}' /proc/loadavg)

 # Memory Information Collection

read -r TOTAL_MEMORY AVAILABLE_MEMORY < <(
    free -m | awk '/Mem:/ {print $2, $7}'
)

# Memory Utilization Calculation

USED_MEMORY=$((TOTAL_MEMORY - AVAILABLE_MEMORY))

if [ "$TOTAL_MEMORY" -gt 0 ]; then
    MEMORY_PERCENT=$((USED_MEMORY * 100 / TOTAL_MEMORY))
else
    MEMORY_PERCENT="N/A"
fi

# Memory Health Classification

if [ "$MEMORY_PERCENT" = "N/A" ]; then
    MEMORY_STATUS="UNKNOWN"
elif [ "$MEMORY_PERCENT" -ge "$MEMORY_CRITICAL_THRESHOLD" ]; then
    MEMORY_STATUS="CRITICAL"
elif [ "$MEMORY_PERCENT" -ge "$MEMORY_WARNING_THRESHOLD" ]; then
    MEMORY_STATUS="WARNING"
else
    MEMORY_STATUS="NORMAL"
fi

# Memory Usage Formatting

if [ "$MEMORY_PERCENT" = "N/A" ]; then
    MEMORY_USAGE="N/A"
else
    MEMORY_USAGE="${MEMORY_PERCENT}%"
fi


# ----------------------------------------------------------
# 4. Report Header
# ----------------------------------------------------------

echo "================================================"
echo " APEX CAPITAL - INFRASTRUCTURE HEALTH MONITOR"
echo "================================================"


# ----------------------------------------------------------
# 5. Health Report
# ----------------------------------------------------------

echo
echo            "[ SYSTEM INFORMATION ]"
echo "------------------------------------------------"

printf "%-18s : %s\n" \
    "Hostname"     "$HOSTNAME" \
    "Timestamp"    "$TIMESTAMP" \
    "OS Name"      "$OS_NAME" \
    "Kernel"       "$KERNEL_VERSION" \
    "Architecture" "$ARCHITECTURE" \
    "Uptime"       "$UPTIME" \
    "CPU Units"    "$CPU_UNITS"

echo
echo              "[ CPU MONITORING ]"
echo "------------------------------------------------"

printf "%-18s : %s\n" \
    "CPU Usage" "$CPU_USAGE" \
    "Load Average (1m)"  "$LOAD_1MIN" \
    "Load Average (5m)"  "$LOAD_5MIN" \
    "Load Average (15m)" "$LOAD_15MIN" \
    "CPU STATUS" "$CPU_STATUS" 
echo "================================================"

# Memory Monitoring Report

echo
echo "[ MEMORY MONITORING ]"
echo "------------------------------------------------"

printf "%-18s : %s\n" \
    "Total Memory"     "$TOTAL_MEMORY MiB" \
    "Available Memory" "$AVAILABLE_MEMORY MiB" \
    "Used Memory"      "$USED_MEMORY MiB" \
    "Memory Usage"     "$MEMORY_USAGE" \
    "Memory Status"    "$MEMORY_STATUS"

echo "================================================"

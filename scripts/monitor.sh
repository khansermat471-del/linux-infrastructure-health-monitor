
#!/bin/bash

# ==================================================
# Project : Linux Infrastructure Health Monitor
# Author  : Sermat Khan
# Version : 0.3.0
# Purpose : Automated Linux infrastructure health diagnostics
# ==================================================


# 1. THRESHOLD CONFIGURATION
# --------------------------------------------------

# ==================================================
# PATH AND THRESHOLD CONFIGURATION
# ==================================================

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd) || exit 1

PROJECT_DIR=$(dirname "$SCRIPT_DIR")

source "$PROJECT_DIR/config/thresholds.conf" || exit 1

# ==================================================

CPU_WARNING_THRESHOLD=80
CPU_CRITICAL_THRESHOLD=90

MEMORY_WARNING_THRESHOLD=80
MEMORY_CRITICAL_THRESHOLD=90

DISK_WARNING_THRESHOLD=80
DISK_CRITICAL_THRESHOLD=90


# 2. SYSTEM INFORMATION COLLECTION
# --------------------------------------------------

HOSTNAME=$(hostname)
TIMESTAMP=$(date)
KERNEL_VERSION=$(uname -r)
ARCHITECTURE=$(uname -m)
UPTIME=$(uptime -p)
CPU_UNITS=$(nproc)

OS_NAME=$(grep '^PRETTY_NAME=' /etc/os-release | cut -d '=' -f 2- | tr -d '"')


# 3. CPU TIME COLLECTION
# --------------------------------------------------

read -r TOTAL1 IDLE1 < <(
    awk '/^cpu / {
        printf "%.0f %.0f\n", $2+$3+$4+$5+$6+$7+$8+$9, $5+$6
    }' /proc/stat
)

sleep 1

read -r TOTAL2 IDLE2 < <(
    awk '/^cpu / {
        printf "%.0f %.0f\n", $2+$3+$4+$5+$6+$7+$8+$9, $5+$6
    }' /proc/stat
)


# 4. CPU UTILIZATION CALCULATION
# --------------------------------------------------

TOTAL_DIFF=$((TOTAL2 - TOTAL1))
IDLE_DIFF=$((IDLE2 - IDLE1))
BUSY_DIFF=$((TOTAL_DIFF - IDLE_DIFF))

if [ "$TOTAL_DIFF" -gt 0 ]; then
    CPU_PERCENT=$((BUSY_DIFF * 100 / TOTAL_DIFF))
    CPU_USAGE="${CPU_PERCENT}%"
else
    CPU_PERCENT="N/A"
    CPU_USAGE="N/A"
fi


# 5. SYSTEM LOAD AVERAGES
# --------------------------------------------------

read -r LOAD_1MIN LOAD_5MIN LOAD_15MIN < <(
    awk '{print $1, $2, $3}' /proc/loadavg
)


# 6. CPU HEALTH CLASSIFICATION
# --------------------------------------------------

if [ "$CPU_PERCENT" = "N/A" ]; then
    CPU_STATUS="UNKNOWN"
elif [ "$CPU_PERCENT" -ge "$CPU_CRITICAL_THRESHOLD" ]; then
    CPU_STATUS="CRITICAL"
elif [ "$CPU_PERCENT" -ge "$CPU_WARNING_THRESHOLD" ]; then
    CPU_STATUS="WARNING"
else
    CPU_STATUS="NORMAL"
fi


# 7. MEMORY INFORMATION COLLECTION
# --------------------------------------------------

read -r TOTAL_MEMORY AVAILABLE_MEMORY < <(
    free -m | awk '/Mem:/ {print $2, $7}'
)


# 8. MEMORY UTILIZATION CALCULATION
# --------------------------------------------------

USED_MEMORY=$((TOTAL_MEMORY - AVAILABLE_MEMORY))

if [ "$TOTAL_MEMORY" -gt 0 ]; then
    MEMORY_PERCENT=$((USED_MEMORY * 100 / TOTAL_MEMORY))
    MEMORY_USAGE="${MEMORY_PERCENT}%"
else
    MEMORY_PERCENT="N/A"
    MEMORY_USAGE="N/A"
fi


# 9. MEMORY HEALTH CLASSIFICATION
# --------------------------------------------------

if [ "$MEMORY_PERCENT" = "N/A" ]; then
    MEMORY_STATUS="UNKNOWN"
elif [ "$MEMORY_PERCENT" -ge "$MEMORY_CRITICAL_THRESHOLD" ]; then
    MEMORY_STATUS="CRITICAL"
elif [ "$MEMORY_PERCENT" -ge "$MEMORY_WARNING_THRESHOLD" ]; then
    MEMORY_STATUS="WARNING"
else
    MEMORY_STATUS="NORMAL"
fi


# 10. DISK INFORMATION COLLECTION
# --------------------------------------------------

read -r DISK_DEVICE DISK_TOTAL DISK_USED DISK_AVAILABLE DISK_USAGE DISK_MOUNT < <(
    df -h / | awk 'NR==2 {print $1, $2, $3, $4, $5, $6}'
)

DISK_PERCENT=${DISK_USAGE%\%}


# 11. DISK HEALTH CLASSIFICATION
# --------------------------------------------------

if [[ ! "$DISK_PERCENT" =~ ^[0-9]+$ ]]; then
    DISK_STATUS="UNKNOWN"
elif [ "$DISK_PERCENT" -ge "$DISK_CRITICAL_THRESHOLD" ]; then
    DISK_STATUS="CRITICAL"
elif [ "$DISK_PERCENT" -ge "$DISK_WARNING_THRESHOLD" ]; then
    DISK_STATUS="WARNING"
else
    DISK_STATUS="NORMAL"
fi


# 
# 12. PROCESS AND SERVICE MONITORING
# ==================================================

# Critical Process Monitoring

if pgrep -x sshd > /dev/null; then
    SSH_PROCESS_STATUS="RUNNING"
else
    SSH_PROCESS_STATUS="STOPPED"
fi


# Unhealthy Process Detection

read -r ZOMBIE_COUNT D_STATE_COUNT < <(
    ps -eo state | awk '
        $1=="Z" {zombie++}
        $1=="D" {blocked++}
        END {print zombie+0, blocked+0}
    '
)


# Top Five CPU-Consuming Processes

TOP_CPU_PROCESSES=$(
    ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6
)


# Top Five Memory-Consuming Processes

TOP_MEMORY_PROCESSES=$(
    ps -eo pid,comm,%cpu,%mem --sort=-%mem | head -n 6
)


# SSH Service Monitoring

if systemctl is-active --quiet ssh; then
    SSH_SERVICE_STATUS="ACTIVE"
elif systemctl is-failed --quiet ssh; then
    SSH_SERVICE_STATUS="FAILED"
else
    SSH_SERVICE_STATUS="NOT ACTIVE"
fi


# System Logging Service Monitoring

if systemctl is-active --quiet systemd-journald; then
    JOURNAL_SERVICE_STATUS="ACTIVE"
elif systemctl is-failed --quiet systemd-journald; then
    JOURNAL_SERVICE_STATUS="FAILED"
else
    JOURNAL_SERVICE_STATUS="NOT ACTIVE"
fi

# 13. REPORT HEADER
# --------------------------------------------------

echo "================================================"
echo " APEX CAPITAL - INFRASTRUCTURE HEALTH MONITOR"
echo "================================================"


# 14. SYSTEM INFORMATION REPORT
# --------------------------------------------------

echo
echo "[ SYSTEM INFORMATION ]"
echo "------------------------------------------------"

printf "%-18s : %s\n" \
    "Hostname"     "$HOSTNAME" \
    "Timestamp"    "$TIMESTAMP" \
    "OS Name"      "$OS_NAME" \
    "Kernel"       "$KERNEL_VERSION" \
    "Architecture" "$ARCHITECTURE" \
    "Uptime"       "$UPTIME" \
    "CPU Units"    "$CPU_UNITS"


# 15. CPU MONITORING REPORT
# --------------------------------------------------

echo
echo "[ CPU MONITORING ]"
echo "------------------------------------------------"

printf "%-18s : %s\n" \
    "CPU Usage"          "$CPU_USAGE" \
    "Load Average (1m)"  "$LOAD_1MIN" \
    "Load Average (5m)"  "$LOAD_5MIN" \
    "Load Average (15m)" "$LOAD_15MIN" \
    "CPU Status"         "$CPU_STATUS"


# 16. MEMORY MONITORING REPORT
# --------------------------------------------------

echo
echo "[ MEMORY MONITORING ]"
echo "------------------------------------------------"

printf "%-18s : %s\n" \
    "Total Memory"     "$TOTAL_MEMORY MiB" \
    "Available Memory" "$AVAILABLE_MEMORY MiB" \
    "Used Memory"      "$USED_MEMORY MiB" \
    "Memory Usage"     "$MEMORY_USAGE" \
    "Memory Status"    "$MEMORY_STATUS"


# 17. DISK MONITORING REPORT
# --------------------------------------------------

echo
echo "[ DISK MONITORING ]"
echo "------------------------------------------------"

printf "%-18s : %s\n" \
    "Filesystem"      "$DISK_DEVICE" \
    "Total Disk"      "$DISK_TOTAL" \
    "Used Disk"       "$DISK_USED" \
    "Available Disk"  "$DISK_AVAILABLE" \
    "Disk Usage"      "$DISK_USAGE" \
    "Mount Point"     "$DISK_MOUNT" \
    "Disk Status"     "$DISK_STATUS"

echo "================================================"


if pgrep -x sshd >/dev/null; then 
	SSH_PROCESS_STATUS="RUNNING"
else
    SSH_PROCESS_STATUS="STOPPED"
fi



# 18. PROCESS AND SERVICE MONITORING REPORT
# ==================================================

# Process Health Report

echo
echo "[ PROCESS MONITORING ]"
echo "------------------------------------------------"

printf "%-18s : %s\n" \
    "SSH Process"       "$SSH_PROCESS_STATUS" \
    "Zombie Processes"  "$ZOMBIE_COUNT" \
    "D-State Processes" "$D_STATE_COUNT"


# Top CPU Processes Report

echo
echo "[ TOP 5 CPU PROCESSES ]"
echo "------------------------------------------------"

printf "%s\n" "$TOP_CPU_PROCESSES"


# Top Memory Processes Report

echo
echo "[ TOP 5 MEMORY PROCESSES ]"
echo "------------------------------------------------"

printf "%s\n" "$TOP_MEMORY_PROCESSES"


# System Service Health Report

echo
echo "[ SERVICE MONITORING ]"
echo "------------------------------------------------"

printf "%-18s : %s\n" \
    "SSH Service"     "$SSH_SERVICE_STATUS" \
    "Logging Service" "$JOURNAL_SERVICE_STATUS"

echo "================================================"

#!/bin/bash


# Project: Linux Infrastructure Health Monitor
# Author: Sermat Khan
# Version: 0.1.0
# Description:
# Automates Linux system health checks to identify
# resource bottlenecks and potential operational failures.
# Designed with trading infrastructure reliability in mind.


echo   "========================================"
echo   "APEX CAPITAL - INFRASTRUCTURE HEALTH MONITOR"
echo   "========================================"


HOSTNAME=$(hostname)

TIMESTAMP=$(date)

KERNEL_VERSION=$(uname -r)

ARCHITECTURE=$(uname -m)

UPTIME=$(uptime -p)

CPU_UNITS=$(nproc)

OS_NAME=$(grep '^PRETTY_NAME=' /etc/os-release | cut -d '=' -f 2 | tr -d '"')

printf "%-15s : %s\n" \
    "Hostname"     "$HOSTNAME" \
    "Timestamp"    "$TIMESTAMP" \
    "Kernel"       "$KERNEL_VERSION" \
    "Architecture" "$ARCHITECTURE" \
    "Uptime"       "$UPTIME" \
    "CPU Units"    "$CPU_UNITS" \
    "OS Name"      "$OS_NAME"






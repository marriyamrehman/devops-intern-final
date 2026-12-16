#!/usr/bin/env bash
set -euo pipefail

echo "===== SYSTEM INFORMATION ====="

echo "Current User: $(whoami)"
echo "Effective UID: $(id -u)"
echo "Hostname: $(hostname)"
echo "Kernel Release: $(uname -r)"
echo "System Date: $(date '+%Y-%m-%dT%H:%M:%S%z')"

echo ""
echo "===== DISK USAGE ====="
df -h /

echo ""
echo "===== MEMORY USAGE ====="
awk '
/MemTotal:/ { total=$2 }
/MemAvailable:/ { available=$2 }
END {
    used=total-available
    printf "Total Memory: %.2f MB\n", total/1024
    printf "Used Memory: %.2f MB\n", used/1024
    printf "Available Memory: %.2f MB\n", available/1024
}' /proc/meminfo

echo ""
echo "===== DOCKER STATUS ====="

if docker info >/dev/null 2>&1; then
    echo "Docker daemon: Running"
else
    echo "Docker daemon: Not running or inaccessible"
fi

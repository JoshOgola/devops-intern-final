#!/usr/bin/env bash
set -euo pipefail

echo "=================================="
echo "       SYSTEM INFORMATION"
echo "=================================="

echo "Current User: $(whoami)"
echo "Effective UID: $(id -u)"
echo "Hostname: $(hostname)"
echo "Kernel Release: $(uname -r)"
echo "System Date: $(date -Iseconds)"

echo ""
echo "Disk Usage:"
df -h /

echo ""
echo "Memory Usage:"
if command -v free >/dev/null 2>&1; then
    free -h
else
    echo "free command is unavailable"
fi

echo ""
echo "Docker Daemon Status:"
if command -v docker >/dev/null 2>&1; then
    if docker info >/dev/null 2>&1; then
        echo "Docker daemon is running"
        echo "Docker Server Version: $(docker info --format '{{.ServerVersion}}')"
    else
        echo "Docker daemon is not running or accessible"
    fi
else
    echo "Docker CLI is not installed"
fi

echo "=================================="


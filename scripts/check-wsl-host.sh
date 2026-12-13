#!/usr/bin/env bash
set -euo pipefail

echo "=== AERIX WSL2 HOST PREFLIGHT ==="
echo "Kernel: $(uname -srmo)"
echo "Distro: $(. /etc/os-release 2>/dev/null; echo "${PRETTY_NAME:-unknown}")"
echo "CPU threads: $(nproc)"
echo "RAM:"
awk '/MemTotal|MemAvailable|SwapTotal|SwapFree/ {printf "  %-14s %8.2f GiB\n", $1, $2/1024/1024}' /proc/meminfo
echo "Filesystem space:"
df -hT "$HOME" | awk 'NR==1 || NR==2'
echo "WSL detection:"
if grep -qi microsoft /proc/version; then echo "  WSL detected"; else echo "  Not detected (or WSL kernel string unavailable)"; fi
echo "Required tools:"
for tool in git repo curl python3; do
  if command -v "$tool" >/dev/null 2>&1; then printf "  %-8s %s\n" "$tool" "$(command -v "$tool")"; else printf "  %-8s MISSING\n" "$tool"; fi
done
echo
echo "AOSP's published guidance is 400 GB free disk and 64 GB RAM."
echo "Your known host has 16 GB RAM, so a full build is experimental and may fail or be very slow."
echo "Do not start source sync until Windows/WSL has at least 400 GB free space available."

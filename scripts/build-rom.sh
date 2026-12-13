#!/usr/bin/env bash
set -euo pipefail

ROOT="${AERIX_WORKSPACE:-$HOME/aerix-work}"
cd "$ROOT"

if [[ ! -d .repo ]]; then echo "No repo checkout at $ROOT. Run sync-source.sh." >&2; exit 1; fi
if [[ ! -f device/realme/RMP6768/arrow_RMP6768.mk ]]; then
  echo "RMP6768 device tree is missing; refusing to build." >&2; exit 1
fi

avail_kb=$(df -Pk "$ROOT" | awk 'NR==2 {print $4}')
avail_gb=$((avail_kb / 1024 / 1024))
mem_kb=$(awk '/MemTotal/ {print $2}' /proc/meminfo)
mem_gb=$((mem_kb / 1024 / 1024))

echo "Available disk: ${avail_gb} GiB; RAM: ${mem_gb} GiB"
if (( avail_gb < ${AERIX_MIN_FREE_GB:-400} )); then
  echo "Insufficient free disk for a safe full Android build. Need at least 400 GiB free." >&2
  exit 2
fi
if (( mem_gb < ${AERIX_MIN_RAM_GB:-16} )); then
  echo "RAM is below the 16 GiB practical floor; use a low job count or add memory." >&2
  exit 2
fi

source build/envsetup.sh
lunch arrow_RMP6768-userdebug

JOBS="${AERIX_BUILD_JOBS:-2}"
echo "Starting build with -j$JOBS"
mka bacon -j"$JOBS"

echo "Build command completed. Locate artifacts under out/target/product/RMP6768/"
find out/target/product/RMP6768 -maxdepth 1 -type f \( -name '*.zip' -o -name '*.img' \) -print

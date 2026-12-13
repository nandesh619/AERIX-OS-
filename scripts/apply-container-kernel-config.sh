#!/usr/bin/env bash
set -euo pipefail

ROOT="${AERIX_WORKSPACE:-$HOME/aerix-work}"
KERNEL="$ROOT/kernel/realme/RMP6768"
FRAGMENT="$ROOT/.repo/local_manifests/../../aerix-container.fragment"

# Prefer the fragment in the AERIX repository checkout if supplied as argument.
if [[ -n "${1:-}" ]]; then FRAGMENT="$1"; fi
if [[ ! -d "$KERNEL" ]]; then echo "Kernel source missing: $KERNEL" >&2; exit 1; fi
if [[ ! -f "$KERNEL/arch/arm64/configs/RMP6768_defconfig" ]]; then
  echo "Expected RMP6768_defconfig not found." >&2; exit 1
fi
if [[ ! -f "$FRAGMENT" ]]; then
  echo "Pass the downloaded aerix-container.fragment path as argument." >&2
  exit 1
fi

cd "$KERNEL"
make ARCH=arm64 RMP6768_defconfig
cp .config .config.aerix-base
scripts/kconfig/merge_config.sh -m -O . .config.aerix-base "$FRAGMENT"
make ARCH=arm64 olddefconfig
cp .config .config.aerix-container

echo "Requested versus resolved kernel options:"
while read -r line; do
  case "$line" in
    CONFIG_*=y|CONFIG_*=m) key="${line%%=*}"; grep -E "^$key=|^# $key is not set" .config || true ;;
  esac
done < "$FRAGMENT"

echo "Review $KERNEL/.config.aerix-container before any kernel build."
echo "Kconfig may drop unsupported symbols. This does not establish Docker compatibility."

#!/system/bin/sh
# AERIX OS SELinux runtime toggle.
# SELinux remains compiled in and defaults to enforcing after boot.
# This script only changes the current boot's enforcement mode.

PATH=/system/bin:/system/xbin:/vendor/bin:/sbin
export PATH

usage() {
  echo "Usage: aerix-selinux-toggle.sh {on|off|status}"
  echo "  on     Set SELinux enforcing"
  echo "  off    Set SELinux permissive for this boot only"
  echo "  status Show current SELinux mode"
}

current_mode() {
  if command -v getenforce >/dev/null 2>&1; then
    getenforce
  else
    echo "UNKNOWN"
    return 1
  fi
}

case "${1:-}" in
  status)
    current_mode
    exit $?
    ;;
  on|off)
    if [ "$(id -u 2>/dev/null)" != "0" ]; then
      echo "ERROR: root privileges are required." >&2
      exit 1
    fi
    if ! command -v setenforce >/dev/null 2>&1; then
      echo "ERROR: setenforce is unavailable on this build." >&2
      exit 1
    fi
    if [ "$1" = "on" ]; then
      setenforce 1 || {
        echo "ERROR: could not enable enforcing mode." >&2
        exit 1
      }
      expected="Enforcing"
    else
      echo "WARNING: permissive mode weakens Android's security protections." >&2
      setenforce 0 || {
        echo "ERROR: could not switch to permissive mode." >&2
        exit 1
      }
      expected="Permissive"
    fi
    actual="$(current_mode)" || exit 1
    if [ "$actual" != "$expected" ]; then
      echo "ERROR: requested $expected but system reports $actual." >&2
      exit 1
    fi
    echo "SELinux mode: $actual"
    ;;
  *)
    usage
    exit 2
    ;;
esac

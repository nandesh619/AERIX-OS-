#!/usr/bin/env bash
set -euo pipefail

ROOT="${AERIX_WORKSPACE:-$HOME/aerix-work}"
MANIFEST_URL="https://github.com/ArrowOS/android_manifest.git"
BRANCH="arrow-13.1"
LOCAL_MANIFEST_URL="https://raw.githubusercontent.com/nandesh619/AERIX-OS-/main/manifests/aerix_rmp6768.xml"

if ! command -v repo >/dev/null 2>&1; then
  echo "repo command not found. Run scripts/wsl2-setup.sh first." >&2
  exit 1
fi

mkdir -p "$ROOT"
cd "$ROOT"

if [[ ! -d .repo ]]; then
  repo init -u "$MANIFEST_URL" -b "$BRANCH"
else
  echo "Existing repo checkout found at $ROOT; not reinitializing."
fi

mkdir -p .repo/local_manifests
curl -fL "$LOCAL_MANIFEST_URL" -o .repo/local_manifests/aerix_rmp6768.xml

echo "Starting source sync. This may take many hours and hundreds of GB."
repo sync -c --no-clone-bundle --no-tags -j"${AERIX_SYNC_JOBS:-4}"

echo "Sync finished. Capturing project revision list."
repo forall -c 'printf "%s %s %s\n" "$REPO_PATH" "$REPO_REMOTE" "$(git rev-parse HEAD)"' \
  | sort > AERIX_SOURCE_LOCK.txt

echo "Saved revision list: $ROOT/AERIX_SOURCE_LOCK.txt"
echo "Next: validate device dependencies, then apply the optional kernel fragment."

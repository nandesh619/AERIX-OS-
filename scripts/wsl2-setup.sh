#!/usr/bin/env bash
set -euo pipefail

# Run inside Ubuntu 22.04/24.04 on WSL2.
# Installs host packages only; does not download Android source or alter Windows.

if ! grep -qi microsoft /proc/version; then
  echo "Warning: this does not look like WSL. Continuing with Ubuntu package setup."
fi

sudo apt-get update
sudo apt-get install -y \
  git git-lfs gnupg flex bison build-essential zip curl \
  zlib1g-dev libc6-dev-i386 libncurses5-dev lib32nc1 lib32z1 \
  x11proto-core-dev libx11-dev libgl1-mesa-dev libxml2-utils \
  xsltproc unzip fontconfig python3 python3-venv python-is-python3 \
  rsync bc cpio lz4 lzop libssl-dev libelf-dev dwarves \
  device-tree-compiler gdisk m4 libncurses-dev uuid-dev \
  liblz4-tool liblz4-dev libxml2-utils openssl schedtool \
  imagemagick pngcrush repo

mkdir -p "$HOME/bin"
if ! command -v repo >/dev/null 2>&1; then
  curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo -o "$HOME/bin/repo"
  chmod +x "$HOME/bin/repo"
fi

if ! grep -q 'HOME/bin' "$HOME/.bashrc"; then
  echo 'export PATH="$HOME/bin:$PATH"' >> "$HOME/.bashrc"
fi

echo
echo "Setup packages installed. Open a new shell or run: source ~/.bashrc"
echo "Check: repo version && git --version && python3 --version"

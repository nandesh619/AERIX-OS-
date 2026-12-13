# Build AERIX OS on Windows using WSL2

The Android ROM is compiled inside Ubuntu on WSL2, not with Windows-native tools. Keep the source tree inside the WSL Linux filesystem (for example `/home/<user>/aerix-work`), not under `/mnt/c`, for Linux filesystem semantics and performance.

## Hardware reality check

AOSP's published workstation guidance calls for a 64-bit x86 Linux host, at least 400 GB free disk for checkout plus build output, and 64 GB RAM. Your known 16 GB host is below that guidance. A device-specific Android 13 build might be attempted with low parallelism and swap, but it is experimental: expect very long builds, memory pressure, or failure. Disk capacity is the first hard gate; RAM is a major risk. See the official AOSP requirements: https://source.android.com/docs/setup/start/requirements.

Before syncing, check Windows has at least 400 GB free on the drive hosting WSL and that the WSL virtual disk can expand. Do not start a full sync on a nearly-full Windows drive. Run `bash scripts/check-wsl-host.sh` after cloning the project and review the output first.

## 1. Install WSL2 Ubuntu

From elevated PowerShell:

```powershell
wsl --install -d Ubuntu-22.04
wsl --update
wsl --status
```

Restart Windows if prompted, launch Ubuntu, and create the Linux username.

## 2. Configure WSL resource limits

Create or edit `%UserProfile%\.wslconfig` in Windows. Example only; set values based on actual PC RAM and CPU:

```ini
[wsl2]
memory=10GB
processors=4
swap=8GB
```

For your known 16 GB RAM / 4-thread i5-7400 PC, start with this conservative example rather than allocating more memory than the machine has. WSL2 will leave some RAM for Windows. Then run `wsl --shutdown` in PowerShell and reopen Ubuntu. The 8 GB swap is a safety buffer, not a substitute for RAM.

## 3. Download AERIX project files

Inside Ubuntu:

```bash
sudo apt update
sudo apt install -y git
git clone https://github.com/nandesh619/AERIX-OS-.git
cd AERIX-OS-
```

## 4. Install build dependencies

```bash
bash scripts/wsl2-setup.sh
source ~/.bashrc
```

## 5. Sync Android source

```bash
bash scripts/sync-source.sh
```

This downloads the full ArrowOS 13.1 source plus the AERIX Realme Pad local manifest. It is a large checkout and may take many hours. Keep the terminal session alive and preserve logs if sync fails.

## 6. Optional container kernel config

This is experimental and must not be treated as a Docker guarantee. Download `kernel/configs/aerix-container.fragment` from the AERIX repository, then run:

```bash
AERIX_WORKSPACE="$HOME/aerix-work" bash "$HOME/AERIX-OS-/scripts/apply-container-kernel-config.sh" "$HOME/AERIX-OS-/kernel/configs/aerix-container.fragment"
```

Review the resolved `.config.aerix-container`. Unsupported options may be discarded by Kconfig. Keep the base config intact and do not flash this kernel until it has been built and tested.

## 7. Build without flashing

After successful sync and dependency validation:

```bash
AERIX_WORKSPACE="$HOME/aerix-work" AERIX_BUILD_JOBS=2 bash "$HOME/AERIX-OS-/scripts/build-rom.sh"
```

The helper checks disk and RAM, selects `arrow_RMP6768-userdebug`, and invokes `mka bacon`. The output should be under `out/target/product/RMP6768/`.

## 8. Copy artifacts to Windows

From Ubuntu, for example:

```bash
mkdir -p /mnt/c/AERIX-artifacts
cp -av "$HOME/aerix-work/out/target/product/RMP6768/"*.zip /mnt/c/AERIX-artifacts/ 2>/dev/null || true
cp -av "$HOME/aerix-work/out/target/product/RMP6768/"*.img /mnt/c/AERIX-artifacts/ 2>/dev/null || true
sha256sum /mnt/c/AERIX-artifacts/* > /mnt/c/AERIX-artifacts/SHA256SUMS.txt
```

Do not flash until the exact device variant, boot/recovery compatibility, AVB state, backup and recovery path have been checked. No script in this repository flashes the tablet.


## Free cloud CI strategy

The public GitHub-hosted runner is not a viable full Android ROM build host for this project. Its standard runner disk and memory limits are far below the published AOSP workstation guidance. Do not try to work around this by caching or splitting the full source tree across unrelated jobs.

AERIX uses free GitHub Actions for bounded validation tasks:
- `.github/workflows/validate-project.yml`: XML, shell syntax and required-file checks.
- `.github/workflows/kernel-config-ci.yml`: fetches the RMP6768 kernel source, resolves the base defconfig plus the experimental AERIX fragment, checks critical SELinux/storage/seccomp settings, and uploads the resolved config for seven days.

The kernel workflow is a **Kconfig validation job only**. It does not compile a bootable kernel, build the Android ROM, or prove that Docker works. It is intentionally bounded to avoid pretending a small free runner can host a full Android build.

A full kernel compile may be considered as a separate experiment only after verifying the exact toolchain and remaining runner disk. A full ROM build remains deferred until a suitable free compute/storage environment is actually available.

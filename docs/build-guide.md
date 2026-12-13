# AERIX OS build and validation guide

## Scope

This is a source-build procedure for the Realme Pad RMP6768 using the ArrowOS 13.1 candidate. It is not a verified build recipe yet. No device image should be flashed until a clean sync, successful build, image inspection, backup and recovery plan are complete.

## Build host

Use a native x86_64 Linux host or a suitable cloud Linux runner. Android ROM builds need substantial free disk space, RAM and sustained CPU. Do not attempt a full ROM build inside the tablet's Android/Termux environment.

Install the host packages required by the Android 13 / ArrowOS build instructions, Git, Repo, Python, Java and the compiler/build dependencies documented by the upstream project. Follow the current upstream host requirements rather than copying package lists from unrelated Android versions.

## Initialize source

```sh
mkdir -p ~/aerix-work && cd ~/aerix-work
repo init -u https://github.com/ArrowOS/android_manifest.git -b arrow-13.1
mkdir -p .repo/local_manifests
curl -L https://raw.githubusercontent.com/nandesh619/AERIX-OS-/main/manifests/aerix_rmp6768.xml -o .repo/local_manifests/aerix_rmp6768.xml
repo sync -c --no-clone-bundle --no-tags -j"$(nproc --all)"
```

If sync fails, preserve the full error output and fix the specific project/revision issue. Do not treat a partial sync as a successful source checkout.

## Resolve and lock revisions

After a successful sync, record each project name, path, remote URL and checked-out commit SHA from `.repo/project.list` and each project's Git metadata. Keep the resolved lock record with the build logs. The local manifest intentionally uses branch names and is not an immutable lockfile.

## Device dependencies

The ArrowOS 13.1 `arrow.xml` already defines `hardware/mediatek` and `device/mediatek/sepolicy_vndr`. The AERIX local manifest adds only the three Realme Pad projects to avoid duplicate project paths. Verify that all five device-tree dependencies resolve to the expected repositories after sync.

## Kernel container fragment

The optional fragment is at `kernel/configs/aerix-container.fragment`. Apply it only in a separate experimental build tree. Merge it with the device's `RMP6768_defconfig`, run the kernel's `olddefconfig`, then inspect the final `.config` for every requested symbol. Kconfig may reject symbols that are unavailable or unsupported by this 4.14 tree.

Do not disable SELinux. Keep the existing enforcing policy and address any real denials with narrow policy changes.

At minimum, validate:
- cgroup v1 controller availability and mount layout, including memory, cpu/cpuacct, cpuset, pids, devices and blkio;
- cgroup namespace and user namespace support;
- PID, mount, UTS, IPC and network namespaces;
- veth, bridge, netfilter, NAT and required iptables matches;
- OverlayFS on the intended external ext4 storage;
- seccomp filter support;
- module loading and kernel configuration consistency.

A successful config merge is not a Docker test. Docker/containerd must be installed and exercised on the actual tablet kernel and Android userspace. Android's init, SELinux, mount propagation, cgroup hierarchy and storage constraints may still block a normal Docker deployment.

## Build without flashing

Only after a clean source sync and device dependency validation:
```sh
source build/envsetup.sh
lunch arrow_RMP6768-userdebug
mka bacon
```

The lunch target and build target must be confirmed from the checked-out device tree and ArrowOS build conventions before running. Preserve the complete build log and resulting artifact checksums. Do not flash an unverified image.

## Release gate

AERIX is not build-ready until all of these pass:
1. clean, reproducible source sync with commit SHAs recorded;
2. successful device-specific build;
3. boot/recovery image and partition compatibility inspection;
4. test boot with a verified backup and recovery path;
5. hardware tests for display, touch, Wi-Fi, Bluetooth, audio, cameras, sensors, charging and suspend/resume;
6. screen-off and reboot persistence tests for the server workload;
7. container runtime tests, if Docker is retained as a supported feature.

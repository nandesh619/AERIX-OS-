# AERIX OS — Architecture

## Product direction

AERIX OS is an Android-based server distribution for the original Realme Pad. Android remains the host operating system so the project can retain device-specific boot, display, touch, power, and vendor integration. Linux server workloads are intended to run in a Debian ARM64 userspace.

This is not a standalone Linux kernel port.

## Layers

1. **Device and boot layer** — boot chain, device tree, vendor components, recovery, and verified kernel source.
2. **Android host** — Android framework and device-specific integration, based on a validated Android 13 source tree.
3. **Privileged integration** — carefully scoped root/service management. Root implementation is not considered verified until runtime checks confirm it.
4. **Linux userspace** — Debian ARM64 chroot, initially using ext4-backed storage where supported.
5. **Optional containers** — Docker/containerd only after cgroup, namespace, networking, storage, seccomp, and runtime compatibility are tested end-to-end.
6. **AERIX Hub** — local dashboard for service lifecycle, health, logs, storage, and system telemetry.

## Current evidence and open engineering questions

The running tablet has been reported as Android 13 / ArrowOS 13 with a 4.14.311-based ARM64 kernel.

Previously collected kernel checks indicate:
- Multiple namespace options are enabled and several namespace operations passed basic tests.
- Core cgroup controllers are enabled in the kernel configuration.
- Bridge, veth, conntrack, NAT, and related networking features passed basic feature checks.
- OverlayFS is enabled and a basic OverlayFS test succeeded on the ext4 microSD card.
- OverlayFS on the tablet's /data F2FS filesystem failed in the test environment.
- SELinux was enforcing during the checks.
- Docker itself has not yet been proven to start and run containers on this device.
- The cgroup v2 layout, device/pids controller availability, and actual runtime behavior remain to be tested.
- KernelSU configuration/runtime status remains unverified.

These are preliminary observations, not a compatibility certification.

## Storage strategy

Use an ext4-formatted removable storage volume for initial Linux userspace/container data if the device mounts it reliably and the user accepts the removable-media reliability trade-offs. Keep Android system and app data separate. Design for a later migration to external storage without hard-coded paths.

Do not assume OverlayFS works on every backing filesystem; test the actual mount and write path.

## Security principles

- Keep SELinux enforcing by default.
- Do not ship a permanent SELinux-disable modification as a convenience feature.
- Avoid broad privileged services and unauthenticated network dashboards.
- Bind administrative interfaces to localhost by default; document explicit LAN exposure and authentication requirements.
- Store secrets outside public repositories and build logs.
- Treat root access and container privilege as separate security boundaries.

## Source baseline requirements

Before a ROM build is declared reproducible, record:
- Android manifest URL and exact branch/tag/commit.
- Device tree URL and exact revision.
- Vendor tree URL and exact revision, plus blob provenance.
- Kernel source URL and exact revision/config.
- Required proprietary components and their redistribution status.
- Build host requirements and exact build commands.

The current ArrowOS 13 source baseline and matching Realme Pad device/vendor/kernel source revisions are still under audit. Do not infer source compatibility merely from the ROM installed on the tablet.

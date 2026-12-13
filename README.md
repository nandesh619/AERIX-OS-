# AERIX OS
### Lightweight. Limitless.

AERIX OS is an Android-based, server-oriented operating system project targeting the original **Realme Pad**. The goal is to make the tablet a dependable, low-maintenance home media and services server while retaining Android's device support.

> **Project status: early development / bring-up.** This repository is the public project home and documentation baseline. A successful reproducible ROM build, boot image, Docker runtime, or stable release has **not** yet been established.

## Project goals

- Preserve a usable Android base and the Realme Pad's device-specific hardware support.
- Provide a Debian ARM64 userspace through a chroot, subject to kernel and userspace compatibility.
- Investigate container support (Docker/containerd) rather than promise it prematurely.
- Offer an AERIX Hub for service control, health, storage, logs, and system status.
- Improve reliable background operation, including screen-off service continuity.
- Keep security controls enabled by default: SELinux enforcing wherever supported and correctly integrated.

## Target device

- Device: Realme Pad (original, 2021)
- Device codename / tree identifier: RMP6768 (to be validated against the exact hardware variant)
- SoC family: MediaTek MT6768
- Architecture: ARM64
- Current user-reported base: ArrowOS 13 / Android 13

The exact source manifest, device tree, vendor blobs, and kernel source revisions must be pinned and validated before a reproducible build can be claimed.

## Planned server stack

The intended services include Radarr, Sonarr, Prowlarr, qBittorrent, FlareSolverr, Bazarr, Seerr, Cleanuparr, Beszel, and backup tooling. Final packaging and service support depend on verified ARM64 compatibility, storage layout, and container/runtime support.

Jellyfin deployment and hardware-acceleration expectations will be documented separately after the target architecture is validated.

## Repository map

- `docs/architecture.md` — design principles and technical boundaries
- `docs/roadmap.md` — staged development plan
- `CONTRIBUTING.md` — contribution and validation expectations

## Non-goals

AERIX is not currently a standalone Linux port, and it is not a remote-control-only app. The intended product is an Android-based tablet OS with a Linux server userspace.

## Build status

There are no official builds or release artifacts yet. Do not flash experimental images unless you understand the risks and have a verified recovery path and backups.

## Upstream and licensing

AERIX is intended to build on open-source Android projects. It will retain required upstream notices and comply with each component's license. Proprietary device firmware and vendor blobs will not be redistributed unless their terms permit it. Exact upstream revisions and notices will be recorded as the source baseline is audited.

## Branding

**AERIX OS**  
*Lightweight. Limitless.*

Visual direction: obsidian, electric cyan, graphite, and silver. Planned typography uses open-source font families: Newsreader, Source Sans 3, and JetBrains Mono, with Noto Sans Devanagari fallback.

## Status

This repository is the starting point for public development. The immediate engineering priority is validating the exact Android source baseline and matching device, vendor, and kernel sources before attempting a full ROM build.

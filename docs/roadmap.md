# AERIX OS — Roadmap

This roadmap is staged. Dates and release numbers are intentionally omitted until the source baseline and build environment are validated.

## Stage 0 — Source audit
- [ ] Identify the exact ArrowOS 13 manifest and revision used for the target build.
- [ ] Verify device tree compatibility with that Android base.
- [ ] Locate a working, complete kernel source repository and pin its revision.
- [ ] Verify vendor tree provenance and proprietary blob redistribution limits.
- [ ] Record the exact tablet variant and partition/boot layout.
- [ ] Produce a source manifest and reproducible sync instructions.

**Exit condition:** all required source projects are available, compatible, and pinned.

## Stage 1 — First reproducible ROM build
- [ ] Configure the build environment.
- [ ] Complete a clean sync and build.
- [ ] Verify image outputs and checksums.
- [ ] Document recovery and rollback procedures.
- [ ] Test boot, display, touch, Wi-Fi, Bluetooth, audio, cameras, sensors, charging, and suspend/resume.

**Exit condition:** a reproducible build boots and core device functions are validated.

## Stage 2 — Server reliability
- [ ] Validate background execution while screen is off.
- [ ] Validate reboot persistence and service supervision.
- [ ] Establish safe thermal, charging, and power policies.
- [ ] Add storage health and mount checks.
- [ ] Verify logs and recovery after service crashes.

**Exit condition:** server services remain stable through normal idle, screen-off, and reboot cycles.

## Stage 3 — Debian userspace
- [ ] Create and document Debian ARM64 chroot setup.
- [ ] Configure storage paths with migration support.
- [ ] Validate DNS, networking, permissions, and service lifecycle.
- [ ] Document backup and restore.

**Exit condition:** Debian userspace works reliably without compromising Android host stability.

## Stage 4 — Optional container runtime
- [ ] Validate cgroup v1/v2 layout and controller delegation.
- [ ] Validate namespace and seccomp behavior.
- [ ] Validate overlay/storage driver on the chosen filesystem.
- [ ] Validate bridge networking, veth, NAT, and DNS.
- [ ] Test a minimal container and then Docker Compose workloads.
- [ ] Document limitations and security implications.

**Exit condition:** container runtime passes end-to-end tests. Kernel config flags alone are not sufficient.

## Stage 5 — AERIX Hub
- [ ] Define a least-privilege service-control API.
- [ ] Build service status/start/stop/restart controls.
- [ ] Add CPU, memory, temperature, storage, and uptime telemetry.
- [ ] Add logs and diagnostics.
- [ ] Add authenticated remote access only if required.

**Exit condition:** dashboard controls work reliably and safely on-device.

## Stage 6 — Media-server stack and release
- [ ] Validate ARM64 compatibility for each planned service.
- [ ] Add install/update/backup procedures.
- [ ] Complete storage migration workflow.
- [ ] Publish known limitations, checksums, and recovery instructions.
- [ ] Publish release artifacts only after device testing.

## Release policy

No build is labelled stable until it has been installed and tested on the target device, its source revisions are pinned, and recovery instructions are published.

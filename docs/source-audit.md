# AERIX OS — Realme Pad source audit

**Audit status:** promising Android 13 source set found; not yet build-validated.  
**Target:** Realme Pad RMP2102 / RMP2103 (RMP6768), MediaTek MT6768.  
**Candidate ROM base:** ArrowOS 13.1 (`arrow-13.1`).

## Findings

### 1. ArrowOS manifest

The ArrowOS manifest repository documents initialization with:

```sh
repo init -u https://github.com/ArrowOS/android_manifest.git -b arrow-13.1
repo sync
```

The ArrowOS 13.1 manifest's device source remotes include `ArrowOS-Devices`. The Realme Pad device-specific projects are not listed as standard projects in the fetched `arrow.xml`, so they need a local manifest.

### 2. Device tree

Repository: https://github.com/Realme-Pad-Dev/android_device_realme_RMP6768  
Branch: `arrow-13.1`  
Device product: `arrow_RMP6768`  
Board platform: `mt6768`  
Kernel source path expected by BoardConfig: `kernel/realme/RMP6768`  
Kernel defconfig expected by BoardConfig: `RMP6768_defconfig`

The device tree's `arrow.dependencies` declares these additional repositories:
- `android_vendor_realme_RMP6768` → `vendor/realme/RMP6768`
- `android_kernel_realme_RMP6768` → `kernel/realme/RMP6768`
- `android_hardware_mediatek` → `hardware/mediatek`
- `android_device_mediatek_sepolicy_vndr` → `device/mediatek/sepolicy_vndr`

The dependencies file does not specify revisions. The candidate local manifest below explicitly uses `arrow-13.1` for the three Realme Pad repositories. The MediaTek projects should be checked against the matching ArrowOS manifest branch before a clean sync/build is treated as reproducible.

### 3. Kernel source

Repository: https://github.com/Realme-Pad-Dev/android_kernel_realme_RMP6768  
Branch: `arrow-13.1`  
Default branch: `arrow-13.1`  
Repository is archived, but contains a large, populated kernel source tree (GitHub reports approximately 1.43 GB repository size). It includes `arch/arm64/configs/RMP6768_defconfig` and `build.config.RMP6768`.

The build config identifies an ARM64 kernel build with Clang and the RMP6768 defconfig. The device BoardConfig uses this kernel tree path and defconfig, so the paths agree.

**Important kernel-config finding:** the checked-in `RMP6768_defconfig` does not currently enable several options needed for a robust Docker/container setup:
- `# CONFIG_CGROUP_PIDS is not set`
- `# CONFIG_CGROUP_DEVICE is not set`
- `CONFIG_CGROUPS=y`
- `CONFIG_MEMCG=y`
- `CONFIG_CPUSETS=y`
- `CONFIG_NAMESPACES=y`
- `CONFIG_UTS_NS=y`
- `CONFIG_PID_NS=y`
- `CONFIG_NET_NS=y`
- `CONFIG_VETH=y`
- `CONFIG_BRIDGE=y`
- `CONFIG_BRIDGE_NETFILTER=m`
- `CONFIG_NF_NAT=y`
- `CONFIG_IP_NF_NAT=y`
- `CONFIG_SECCOMP=y`
- `CONFIG_SECCOMP_FILTER=y`
- `CONFIG_OVERLAY_FS=y`
- `CONFIG_EXT4_FS=y`

The defconfig search did not find `CONFIG_CGROUP_NS` enabled. Treat it as unavailable until verified in the built config/runtime. The defconfig also needs a deliberate audit for blkio, cgroup v2, namespaces, netfilter and storage-driver dependencies.

This matters because the running tablet kernel diagnostics collected earlier showed some capabilities (including pids/device cgroup controllers) that are not enabled in this source defconfig. The currently installed Quark-Fusion kernel and this candidate ArrowOS kernel source must not be assumed to be identical. We need to compare the live `/proc/config.gz` (or `/proc/config`) with the source defconfig when the tablet is available.

**Do not build/flash this defconfig unchanged and assume Docker will work.** Prepare a separate AERIX kernel config fragment, merge it, run `olddefconfig`, inspect the final `.config`, build, and then test the runtime on-device.

### 4. Vendor tree and proprietary blobs

Repository: https://github.com/Realme-Pad-Dev/android_vendor_realme_RMP6768  
Candidate branch: `arrow-13.1`

The vendor makefile references a large proprietary blob set. Public visibility of a vendor repository is not proof that all binary blobs may be redistributed. AERIX should not mirror these files into its own public repository unless redistribution rights are established. Prefer documented extraction from a legally obtained stock/vendor image and retain upstream notices.

### 5. Historical source references that should not be used

The old `lineage-20.0` device-tree dependency file points at `android_kernel_realme_oppo8786` on a `lineage-20.0` revision. That repository is an empty/archived redirect and is not the kernel source selected for this ArrowOS 13.1 candidate.

Use the RMP6768-named kernel repository and matching `arrow-13.1` branch instead.

## Candidate local manifest

See `manifests/aerix_rmp6768.xml`. This is a candidate branch-based manifest, not an immutable lockfile. For a reproducible build, resolve and record the exact commit SHA of every project after a successful sync.

## Current conclusion

**Source candidate:** ArrowOS 13.1 is the strongest matching base found so far. The device tree, vendor tree and kernel tree all expose an `arrow-13.1` branch; the device BoardConfig and kernel build config agree on the RMP6768 kernel path/defconfig.

**Not yet proven:**
- a clean full `repo sync` using the candidate local manifest;
- all required MediaTek dependencies and their exact revisions;
- successful ROM build;
- runtime equivalence between the currently installed Quark-Fusion kernel and the source defconfig;
- Docker/containerd operation on the tablet;
- proprietary blob redistribution rights.

**Next action:** sync the candidate source on a capable Linux build host, resolve all project revisions, fix any dependency gaps, merge the AERIX container config fragment, then build without flashing. Device flashing waits until a verified image, checksums, backup and recovery plan exist.


## Follow-up audit (13 December 2026)

A deeper read of the full RMP6768 defconfig confirmed additional container gaps:
- `CONFIG_BLK_CGROUP` is disabled.
- `CONFIG_CFS_BANDWIDTH` is disabled.
- `CONFIG_USER_NS` is disabled.
- `CONFIG_CGROUP_PIDS` and `CONFIG_CGROUP_DEVICE` are disabled.
- `CONFIG_CGROUP_NS` is not present as an enabled setting in the checked-in defconfig.
- `CONFIG_NETFILTER_XT_MATCH_ADDRTYPE` is disabled, which may matter for Docker's iptables rules.
- `CONFIG_BRIDGE_NETFILTER=m`; the experimental AERIX fragment requests built-in support.

The defconfig already includes memory cgroups, cpusets, cgroup freezer, cpu accounting, network namespaces, veth, bridge, IPv4 NAT/masquerade, seccomp filter, OverlayFS, ext4 and FUSE. These are source-config observations, not runtime tests.

### Manifest correction

The first local manifest redundantly declared `hardware/mediatek` and `device/mediatek/sepolicy_vndr`, even though ArrowOS 13.1's `arrow.xml` already declares both project paths. The manifest has been corrected to add only the three Realme Pad device/vendor/kernel projects. This removes a known duplicate-project-path sync hazard.

### New AERIX files

- `kernel/configs/aerix-container.fragment`: experimental optional kernel config fragment. It does not turn Docker support on by itself. Run the kernel's Kconfig resolution step and inspect the final config; unknown or unavailable symbols may be dropped.
- `docs/build-guide.md`: source sync, revision locking, safe build and release-gate procedure.

### Current execution boundary

The three Realme Pad source branches named by the manifest were rechecked and each currently exposes `arrow-13.1`. The product makefile confirms `PRODUCT_NAME := arrow_RMP6768`, so `lunch arrow_RMP6768-userdebug` is the expected product target.

No Linux build host has been provisioned in this task, and no multi-gigabyte `repo sync`, Kconfig merge, kernel compile or ROM build has been run. The manifest and config fragment are source-reviewed candidates only.

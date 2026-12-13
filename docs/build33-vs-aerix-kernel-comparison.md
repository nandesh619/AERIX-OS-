# AERIX vs PotatoStation Build33: kernel baseline comparison

Date: 2026-12-13

## Executive result

Build33 is the only one of these two kernel pipelines with a verified successful kernel compilation. The earlier AERIX experimental kernel workflow did not reach configuration or compilation: its Clang r487747 fetch step failed. The separate AERIX Kconfig-only workflow passed, but it only resolved a configuration and explicitly did not compile a kernel.

The new `.github/workflows/aerix-build33-kernel.yml` workflow pins the Build33 source commit and its toolchains/configuration procedure for a reproducible AERIX kernel build. It is a baseline rebuild, not yet an AERIX-modified kernel.

## Side-by-side

| Area | Earlier AERIX experimental kernel | PotatoStation Build33 |
|---|---|---|
| Kernel source | `Realme-Pad-Dev/android_kernel_realme_RMP6768`, branch `arrow-13.1` | `nandesh619/android_kernel_realme_server`, branch `potatostation-kernel`, pinned commit `02f1556...` |
| Kernel version | Candidate tree; expected target not explicitly pinned in that workflow | Explicitly asserts `4.14.311-Quark-Fusion-g7cc51fe9352a` |
| Compiler | Android Clang r487747 | Clang r437112 |
| Cross compilers | Ubuntu `gcc-aarch64-linux-gnu` and `gcc-arm-linux-gnueabi` packages | Pinned Android GCC 4.9 AArch64 and ARM prebuilts |
| KernelSU | Not integrated by the experimental AERIX compile workflow | Pinned KernelSU-Next legacy commit with manual hooks; verifies hook points |
| Container config | AERIX fragment, narrower set of explicit options | Build33 `docker-native.config` plus `kernelsu.config`; more explicit netfilter, cgroup and virtual network options |
| SELinux | Required enabled, DEVELOP and default SELinux in config CI/build checks | Preserves stock SELinux settings; enabled, DEVELOP enabled, bootparam disabled |
| DTB/DTBO validation | Earlier compile workflow only checked that a DTS directory existed; boot package workflow retains the supplied base boot DTB | Reconstructs appended DTB payload from hashed originals and validates all three DTBO table entries |
| Boot packaging | Separate experimental workflow repacks a supplied original boot image, verifies ramdisk and DTB preservation, metadata and 32 MiB size limit | Build33 kernel workflow uploads raw diagnostic outputs only; no flashable package |
| Build result | Experimental compile run #1 failed at Clang r487747 fetch; kernel compile was skipped | Run #33 succeeded through kernel compilation, DTB/DTBO checksums and artifact upload |
| Runtime proof | None | None; no on-device boot/Docker runtime test is recorded |

## Important details

### Earlier AERIX run

- Workflow: `AERIX RMP6768 kernel build`
- Run ID: `49095151821`
- Result: failed at “Fetch Android Clang r487747”.
- Kernel configure/compile and output verification steps were skipped.
- The separate AERIX kernel config CI passed Kconfig assertions but states that it does not compile a kernel or prove Docker runtime compatibility.

### Build33

- Workflow run: `49079007065`
- Result: success.
- Compiler and source are pinned by the workflow and Build33 documentation.
- It successfully compiled and produced `Image`, `Image.gz`, `Image.gz-dtb`, config, System.map and vmlinux diagnostics.
- The uploaded boot candidate was separately checked to contain the same compressed kernel and DTB payloads as Build33's raw outputs.
- Neither the raw artifact nor the boot candidate has been demonstrated to boot on the target tablet in this work.

## Config delta

Build33's `configs/docker-native.config` explicitly requests additional options not present in the earlier AERIX fragment, including:
- `CONFIG_KEYS`
- `CONFIG_BLK_DEV_THROTTLING`
- `CONFIG_CGROUP_PERF`
- `CONFIG_CGROUP_NET_PRIO`
- `CONFIG_NET_CLS_CGROUP`
- `CONFIG_NF_CONNTRACK` and IPv4 conntrack/NAT options
- `CONFIG_NETFILTER_XT_MATCH_CONNTRACK`, `CONFIG_NETFILTER_XT_MATCH_MARK`, `CONFIG_NETFILTER_XT_MARK`
- `CONFIG_NETFILTER_XT_TARGET_CHECKSUM`, `CONFIG_NETFILTER_XT_TARGET_REDIRECT`
- `CONFIG_MACVLAN`, `CONFIG_VXLAN`, `CONFIG_DUMMY`
- `CONFIG_EXT4_FS_POSIX_ACL` and `CONFIG_EXT4_FS_SECURITY`

The AERIX fragment already requested the core namespaces, cgroups, veth, bridge, NAT, seccomp, OverlayFS, ext4 and FUSE features. The difference is not that AERIX had no container support; rather, its fragment requested a smaller set and had not yet been proven by a successful kernel build.

## What the new AERIX workflow does

`.github/workflows/aerix-build33-kernel.yml` checks out the exact Build33 kernel commit, uses the Build33 Clang/GCC toolchains, integrates the pinned KernelSU-Next legacy source, invokes the source-pinned Build33 config script, compiles the kernel and uploads checksum-verified diagnostic outputs. This makes the next AERIX build reproducible against the known-good Build33 baseline.

It intentionally does not create a boot image or flashable ZIP. A later AERIX feature change must be applied as a separate patch, then built and compared against this baseline. Do not flash until the exact installed ROM boot image, partition layout, AVB state and recovery path have been verified and the kernel has been tested on the device.


The baseline workflow is pinned to the Build33 kernel source commit and Build33 toolchain revisions so future builds do not silently drift with upstream branch updates.

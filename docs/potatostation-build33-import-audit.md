# PotatoStation Build33 import audit

Date: 2026-12-13

## Source of truth

Imported the GitHub Actions artifact from:

- Repository: `nandesh619/android_kernel_realme_server`
- Branch: `potatostation-kernel`
- Workflow: `PotatoStation RMP6768 Kernel`
- Run: `#33` (ID `49079007065`)
- Source commit: `02f1556da14b2bb4fe34413ac2713a9ecee4f802`
- Artifact: `PotatoStation-RMP6768-kernel-02f1556da14b2bb4fe34413ac2713a9ecee4f802`
- Artifact ID: `16661468826`
- Artifact SHA-256: `f780a1c378730d5c8be0aa01833bbb7bdc5f03b4238309acc4f48908f6096dac`

The GitHub Actions run completed successfully. Its job steps confirm configuration generation, kernel compilation, appended-DTB reconstruction and validation, DTBO validation, checksums, and raw artifact upload all passed.

## Build identity

- Target: Realme Pad LTE RMP2102 / MT6768
- Kernel release: `4.14.311-Quark-Fusion-g7cc51fe9352a`
- Compiler: Android Clang 14.0.0 based on r437112
- KernelSU-Next legacy commit: `e5f5ec998de88b9fc43c62cff8f7ae12d3f4800a`
- KernelSU integration: manual hooks
- SELinux: enabled; `CONFIG_SECURITY_SELINUX_DEVELOP=y`; SELinux boot parameter disabled to match stock
- Build output: raw kernel and diagnostics only; the workflow explicitly says it does not produce a flashable boot image or installer.

## Imported artifact integrity

The artifact ZIP was downloaded from GitHub Actions and extracted locally. All entries in its `SHA256SUMS` verified successfully.

Key output hashes:

| File | SHA-256 |
|---|---|
| `Image` | `8e5c30f2d1491b242e3225ff0f8dafeeccadf49c4e1e025fa8839ec001c6e4c3` |
| `Image.gz` | `c4d19cc25f0928617d44e88fc4c79eabea06070e9aaf91dfe068c57e43789b93` |
| `Image.gz-dtb` | `64143581ce76427b947a61efe036bee507931c78310fe263ff0a0b68142bacf7` |
| `kernel.config` | `e7784fc5668f34f22777809b5521ac6d692ad0a5bf89eb7d829a159b09bb0e0c` |
| `vmlinux` | `ea1390d4199d6ed5ab8ece83e7a0d4ce407063ecbb8a210bb28321865f2bfd18` |

## Cross-check against the uploaded Build33 boot candidate

The uploaded `PotatoStation-Build33-boot-candidate-DO-NOT-FLASH.img` was inspected independently.

- Boot header v2, page size 2048, total size 33,554,432 bytes.
- Embedded kernel payload is byte-for-byte identical to imported artifact `Image.gz`.
- Embedded DTB payload is byte-for-byte identical to the appended DTB payload in imported `Image.gz-dtb`.
- Both kernel payloads have SHA-256 `c4d19cc25f0928617d44e88fc4c79eabea06070e9aaf91dfe068c57e43789b93`.
- Both DTB payloads have SHA-256 `926855eef5703e20c460579d9898a6fe56809ff0a34e2238ec7f0c39e4a3f39a`.

This proves the candidate boot image contains the same kernel and DTB outputs as Build33. It does not prove the image boots on the tablet or matches the currently installed ROM/ramdisk.

## Container configuration observations

The resolved Build33 config includes namespaces (UTS, IPC, PID, network and user), cgroups (PIDS, device, CPU accounting, scheduler, freezer, cpusets, memory and blkio), veth, bridge, netfilter/NAT, seccomp, OverlayFS, ext4, FUSE, tmpfs and SELinux.

The workflow's config script explicitly asserts the above feature set and KernelSU manual-hook symbols. A successful kernel build and config audit do not by themselves prove Docker runtime compatibility.

## AERIX engineering decision

Treat this successful Build33 source, configuration procedure, toolchain and artifact as the proven kernel baseline. Do not silently replace it with the separate upstream ArrowOS branch/toolchain combination used by the earlier experimental AERIX workflow. AERIX-specific changes should be applied as a small, reviewable delta on top of this baseline, then rebuilt and compared.

No flashing is authorized by this audit. Before flashing, verify the exact currently installed ROM build, boot/DTBO partition layout, AVB state and recovery path, and test boot compatibility.

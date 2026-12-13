# AERIX OS — Build4 offline compatibility audit

Date: 2026-12-13  
Status: **OFFLINE REVIEW ONLY — DO NOT FLASH OR FASTBOOT BOOT YET**

## Scope

Compared Build4 kernel outputs with the supplied original `boot.img`, `dtbo.img`, `vendor_boot.img`, and AVB metadata backups. No device was connected. No partition was written and no boot test was performed.

The user has explicitly corrected the earlier inspection's bootloader state: the bootloader is unlocked. The historical inspection's locked/green properties are treated as stale/conflicting and are not used as current evidence.

## 1. Backup identity and integrity

- `boot.img` and `boot(1).img` are byte-identical. SHA-256: `824c024697205ffa590bd1f1dc564103ea44862a90dc903d67357efcd23cd4f8`.
- `dtbo.img` SHA-256: `9505624fd73f371bba09105b391ff9f582478106c68102d2f63a9fe7f9beaaf7`.
- `vendor_boot.img` SHA-256: `3b6a07d0d404fab4e23b6d34bc6696a6a312dd92821332385e5af7c01c421351`.
- `vendor_boot.img` is exactly 64 MiB and all-zero. This is what the supplied backup contains; it is not a usable vendor_boot payload for comparison.
- Located `vbmeta.img`, `vbmeta_system.img`, and `vbmeta_vendor.img` in the Library. Each is 8 MiB and begins with `AVB0`.
- `vbmeta.img` SHA-256: `b026ec8146a877d86780e682cb48b1678396212e97a31ba4e8ca4a621693a813`.
- `vbmeta_system.img` SHA-256: `4c4a8c89607dd0bc6d1ce6ea708b020d0a1381a66ac8d22effa76e981758ce33`.
- `vbmeta_vendor.img` SHA-256: `47c9c44a6b7490fe1d73edb5171221e9db521833362637b1a0cd431a83b0dca8`.
- A second `vbmeta.img` copy is byte-identical to the first.

## 2. Original boot image structure

- Android boot header v2; page size 2048; header size 1660.
- Original boot partition image size: 33,554,432 bytes (32 MiB).
- Original kernel size: 18,930,813 bytes.
- Original ramdisk size: 1,267,600 bytes.
- Original appended DTB payload size: 586,589 bytes.
- Load addresses: kernel `0x40080000`; ramdisk `0x47c80000`; tags `0x4bc80000`.
- No second-stage bootloader and no recovery_dtbo component were indicated by the inspected header.
- Original boot command line: `bootopt=64S3,32N2,64N2 androidboot.init_fatal_reboot_target=recovery buildvariant=userdebug`.

## 3. Build4 kernel and candidate boot image

- Build4 `Image.gz` SHA-256: `fcfd0bdb5a2dd583c80a6d6bc9a16f8c8cd015a52f2657db6bb064ac958666b6`.
- Candidate boot image SHA-256: `9cb741d8a887048d7a7d7559e53d30f5cd8d44a52e1969cb89f1ac49a6ac0edc`.
- Candidate size: 33,554,432 bytes; fits the saved boot partition image size exactly.
- Candidate kernel payload is byte-identical to Build4 `Image.gz`: **PASS**.
- Candidate ramdisk is byte-identical to original boot ramdisk: **PASS**.
- Candidate appended DTB payload is byte-identical to original boot DTB payload: **PASS**.
- Android boot v2 image ID was recomputed; candidate ID: `8fb28b1c520989bebd117df094acae3f757d7b40`. Original ID: `9fb91dde5e1f45bf7d1eaf9202499ec94f54e1ae`.
- These are structural/integrity checks only, not proof of bootability.

## 4. DTB / DTBO cross-check

- Saved `dtbo.img` has a valid big-endian DT table header: magic `0xd7b7ab1e`, table size 365,300 bytes, header size 32, entry size 32, 3 entries, page size 2048.
- All three entries are within the declared table and each begins with FDT magic.
- Decompressing Build4 `Image.gz-dtb` yields a 475,647-byte appended FDT sequence.
- That sequence contains the same base FDT found in the original boot image (SHA-256 `08b09cab74a8ef4dad3aa3f1e3702e4828aa181e47b2b9c5ba4d25444076f1d1`) and all three FDT payloads from the saved DTBO entries, byte-for-byte. The overlay order in the Build4 sequence differs from the DTBO table order.
- The complete appended payload in the original boot image is 586,589 bytes and is not byte-identical to the Build4 `Image.gz-dtb` tail. The component FDTs match, but the whole payload layout/length differs. This needs source/build packaging review before using `Image.gz-dtb` as a replacement; the current candidate instead preserves the original boot DTB payload unchanged.

## 5. AVB / vbmeta structural and descriptor cross-check

- Main vbmeta image parses as `AVB0`. Header flags value is 3 (AVB flags convention: verification disabled and hashtree disabled).
- Main vbmeta contains chain descriptors for `vbmeta_system` (rollback index location 2) and `vbmeta_vendor` (location 3). The public-key blobs in both child vbmeta images exactly match the corresponding parent chain-descriptor keys: **PASS**.
- Main vbmeta contains a boot hash descriptor for 20,918,272 bytes using SHA-256 with salt `3b27061f2bba27b7dc775ac691b201c3cb0cc0e990e45a18b93945e5f4c8ec3b`. Expected digest: `6b22a803141fdd7955af43c2ad7d1c0a70c86e97c02d9c6e19fba5b27da6b2cc`.
- Calculated digest for supplied `boot.img` over the descriptor's exact image size: `4e1898943c90ef2a68c2a794c1d34a0cb95e859c91a68395c0096c1ba2190237` — **MISMATCH**.
- Calculated digest for Build4 candidate over the same image size: `cbbc37c65c3c9b7755491ad5f69aa9c8bc43b383ba27a7adf3fe8e65ae7c0ab6` — **MISMATCH**, expected because its kernel payload differs.
- Main vbmeta contains a dtbo hash descriptor for 365,300 bytes. The calculated salted SHA-256 exactly matches the descriptor: **PASS**.
- The boot descriptor mismatch means supplied `boot.img` and `vbmeta.img` cannot currently be treated as a fully consistent snapshot. Possible causes include backups taken from different device states/ROM builds or a boot image altered independently. The main vbmeta flags indicate AVB verification and hashtree checks are disabled, but that does not explain the mismatch or prove the backup set is from one coherent state.
- This was a structural/descriptor audit; cryptographic verification of vbmeta signatures and child-chain signatures was not performed.

## 6. Build4 kernel config spot-check

The resolved Build4 `kernel.config` explicitly contains:

- `CONFIG_SECURITY_SELINUX=y`
- `CONFIG_SECURITY_SELINUX_DEVELOP=y`
- `CONFIG_SECURITY_SELINUX_BOOTPARAM` is not set
- `CONFIG_KSU=y` and `CONFIG_KSU_MANUAL_HOOK=y`
- `CONFIG_USER_NS=y`
- `CONFIG_CGROUP_PIDS=y`, `CONFIG_CGROUP_DEVICE=y`, `CONFIG_BLK_CGROUP=y`, `CONFIG_CFS_BANDWIDTH=y`
- `CONFIG_NETFILTER_XT_MATCH_ADDRTYPE=y`
- `CONFIG_OVERLAY_FS=y` and `CONFIG_EXT4_FS=y`

This matches the intended policy: SELinux stays enabled; permissive mode is not baked in.

## 7. Missing evidence / release blockers

- The supplied `vendor_boot` backup is all-zero, so it cannot establish a usable vendor_boot layout or contents.
- Although the DTBO hash matches its vbmeta hash descriptor, the boot hash does not. The source of this inconsistency must be identified.
- The exact currently installed ROM fingerprint/build and active boot state have not been freshly read from the device.
- The bootloader being unlocked is accepted as user-confirmed, but has not been independently re-read in this offline audit.
- No proof exists yet for kernel/vendor module compatibility, SELinux policy compatibility, KernelSU runtime, display/touch, Wi-Fi, Bluetooth, audio, modem, charging, suspend/resume, or reboot stability.

## Decision

- Build4 compiles and its boot candidate is structurally well-formed against the supplied `boot.img`.
- The candidate preserves the supplied ramdisk and DTB, has a recomputed v2 image ID, and fits the boot partition size.
- DTB component payloads match the saved base DTB and all three saved DTBO entries, but the concatenated `Image.gz-dtb` payload layout differs from the original boot payload.
- AVB descriptor audit finds the saved dtbo matches its vbmeta hash descriptor, but saved boot does not. This is a backup-set consistency issue that must be explained before the candidate is cleared for testing.
- **Compatibility is NOT cleared. Do not flash or fastboot boot this candidate yet.**
- Next required evidence when the tablet is available: fresh device/ROM identity, current partition map, fresh read-only hashes of boot/dtbo/vbmeta/vbmeta_system/vbmeta_vendor, and a controlled test plan with rollback. Do not assume the old vbmeta set belongs to the supplied boot backup until the boot hash mismatch is resolved.

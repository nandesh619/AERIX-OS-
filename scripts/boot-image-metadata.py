#!/usr/bin/env python3
"""Validate an Android boot v2 image and emit lossless mkbootimg metadata."""
import os
import struct
import sys
from pathlib import Path

if len(sys.argv) != 3:
    raise SystemExit("usage: boot-image-metadata.py BOOT.IMG GITHUB_ENV")

image = Path(sys.argv[1]).read_bytes()
if image[:8] != b"ANDROID!":
    raise SystemExit("Not an Android boot image")
if len(image) < 1660:
    raise SystemExit("Truncated boot v2 header")

(k_size, k_addr, r_size, r_addr, second_size, second_addr,
 tags_addr, page_size, header_version, os_word) = struct.unpack_from("<10I", image, 8)

if header_version != 2:
    raise SystemExit(f"Unsupported boot header version {header_version}; expected v2")
if page_size != 2048:
    raise SystemExit(f"Unexpected page size {page_size}; expected 2048")
if second_size:
    raise SystemExit("Boot image contains a second-stage bootloader; refusing lossy repack")
board = image[48:64].split(b"\\0", 1)[0].decode("ascii")
cmdline = image[64:576].split(b"\\0", 1)[0].decode("ascii")
extra = image[608:1632].split(b"\\0", 1)[0].decode("ascii")
recovery_dtbo_size = struct.unpack_from("<I", image, 1632)[0]
recovery_dtbo_offset = struct.unpack_from("<Q", image, 1636)[0]
header_size = struct.unpack_from("<I", image, 1644)[0]
dtb_size = struct.unpack_from("<I", image, 1648)[0]
dtb_addr = struct.unpack_from("<Q", image, 1652)[0]

if recovery_dtbo_size:
    raise SystemExit("Boot image contains recovery_dtbo; refusing repack until explicitly supported")
if header_size != 1660:
    raise SystemExit(f"Unexpected v2 header size {header_size}")
if not k_size or not r_size or not dtb_size:
    raise SystemExit("Kernel, ramdisk and embedded DTB must all be present")

def align(value, alignment):
    return (value + alignment - 1) // alignment * alignment

dtb_offset = page_size + align(k_size, page_size) + align(r_size, page_size)
if dtb_offset + dtb_size > len(image):
    raise SystemExit("DTB extends beyond boot image")
if image[dtb_offset:dtb_offset+4] != bytes.fromhex("d00dfeed"):
    raise SystemExit("DTB magic not found at expected location")

major = (os_word >> 25) & 0x7f
minor = (os_word >> 18) & 0x7f
patch = (os_word >> 11) & 0x7f
year = 2000 + ((os_word >> 4) & 0x7ff)
month = os_word & 0xf
if month < 1 or month > 12:
    raise SystemExit(f"Invalid encoded OS patch month: {month}")

# Use base=0 and absolute load addresses as offsets. This reproduces the
# original physical addresses without guessing the original base value.
values = {
    "AERIX_BOARD": board,
    "AERIX_CMDLINE": (cmdline + " " + extra).strip(),
    "AERIX_OS_VERSION": f"{major}.{minor}.{patch}",
    "AERIX_OS_PATCH_LEVEL": f"{year:04d}-{month:02d}",
    "AERIX_KERNEL_ADDR": f"0x{k_addr:x}",
    "AERIX_RAMDISK_ADDR": f"0x{r_addr:x}",
    "AERIX_TAGS_ADDR": f"0x{tags_addr:x}",
    "AERIX_DTB_ADDR": f"0x{dtb_addr:x}",
    "AERIX_PAGE_SIZE": str(page_size),
}
with open(sys.argv[2], "a", encoding="utf-8") as env:
    for key, value in values.items():
        if "\\n" in value or "\\r" in value:
            raise SystemExit(f"Unsafe newline in {key}")
        env.write(f"{key}={value}\\n")

print(f"Validated Android boot v2: board={board!r}, kernel={k_size}, ramdisk={r_size}, DTB={dtb_size}")
print(f"Preserving cmdline={values['AERIX_CMDLINE']!r}")
print(f"Preserving OS={values['AERIX_OS_VERSION']} patch={values['AERIX_OS_PATCH_LEVEL']}")
print(f"Preserving absolute load addresses: kernel={values['AERIX_KERNEL_ADDR']} ramdisk={values['AERIX_RAMDISK_ADDR']} tags={values['AERIX_TAGS_ADDR']} dtb={values['AERIX_DTB_ADDR']}")

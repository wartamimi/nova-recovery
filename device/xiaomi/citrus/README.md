# device/xiaomi/citrus

TWRP `twrp-12.1` device tree for the Xiaomi POCO M3 (`citrus`). Written in Phase 3 from the sources in `docs/DEVICE_RESEARCH.md`. Every board value cites its section there.

| File | What it is |
|---|---|
| `AndroidProducts.mk`, `twrp_citrus.mk` | Product `twrp_citrus`, lunch target `twrp_citrus-eng` |
| `device.mk` | Packages: fastbootd, Qualcomm decrypt services (only when blobs are staged) |
| `BoardConfig.mk` | Kernel, boot image header v2, partitions, crypto, TWRP flags |
| `prebuilt/` | Stock kernel 4.19.157 (`Image.gz`), `dtb.img`, `dtbo.img` from MIUI V14.0.2.0.SJFMIXM, hashes in `SHA256SUMS` |
| `recovery/root/init.recovery.qcom.rc` | bootdevice symlink, USB controller, backlight (from the stock recovery rc) |
| `recovery/root/init.recovery.usb.rc` | Adds MTP to upstream's configfs USB gadget |
| `recovery/root/system/etc/recovery.fstab` | fs_mgr fstab (MIUI 14 vendor layout), microSD/OTG by sysfs path |
| `recovery/root/system/etc/twrp.flags` | TWRP partition list: protected partitions are backup-only, image flashing only for boot/recovery/dtbo/vbmeta/vbmeta_system |
| `proprietary-files.txt`, `extract-blobs.sh` | Stage keymaster/gatekeeper/qseecomd/touch firmware from **your own** firmware into `blobs/` (git-ignored) |

## Decryption blobs

Without `blobs/`, the image builds and boots, but `/data` stays encrypted. To include decryption:

```bash
device/xiaomi/citrus/extract-blobs.sh /path/to/extracted/vendor
scripts/build.sh
```

`blobs/SOURCE.txt` records which firmware the files came from. Never commit `blobs/`.

## Still open (see DEVICE_RESEARCH §12)

- U3 super size and group: left unset (`[CONFLICT]`), not needed for a recovery-only build.
- U5 pixel format: `RGBX_8888` (`[CONFLICT]`), check colours on first temporary boot.
- Notch offset: `TW_Y_OFFSET` left off (`[UNVERIFIED]`).
- U8 kernel hashes against the official ROM's `recovery.img`.
- U9 keymaster 4.0 vs 4.1: both listed as optional blobs.

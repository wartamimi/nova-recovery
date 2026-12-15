# Changelog

## Unreleased

### Phase 1: device research (2026-11-12)
- Added `docs/DEVICE_RESEARCH.md`: verified device identity, boot architecture (non-A/B, header v2, 128 MiB recovery), partition map with conflicts flagged, stock kernel 4.19.157 config, FBE v2 + wrapped-key requirements, upstream choice (`twrp-12.1`).
- Saved the stock kernel config from MIUI V14.0.2.0.SJFMIXM to `docs/reference/`.

### Phase 2: project skeleton (2026-11-12)
- Project layout, Claude rules, build scripts (setup/sync/build/verify/package/clean), boot image inspector, static, partition and read-only device-probe tests, documentation stubs.

### Phase 3: device tree and build config (2026-12-15)
- Added the citrus device tree (`device/xiaomi/citrus`): `AndroidProducts.mk`, `twrp_citrus.mk`, `device.mk`, `BoardConfig.mk` with a source comment on every value, stock prebuilt kernel/dtb/dtbo from V14.0.2.0.SJFMIXM (twrpdtgen `fe3da651`) with SHA-256 pins, recovery init scripts, `recovery.fstab` and `twrp.flags`.
- Protected partitions (persist, EFS, modem, bluetooth, dsp) are backup-only with `canbewiped=0`. Image flashing only for boot, recovery, dtbo, vbmeta, vbmeta_system.
- microSD and USB-OTG use sysfs paths from the MIUI 14 vendor fstab, which sidesteps the mmcblk0/mmcblk1 conflict.
- Decryption: FBE v2 + metadata encryption + wrapped keys configured. The QTI services are only included when the owner stages blobs with the new `extract-blobs.sh` (git-ignored `blobs/`).
- Super size/group, pixel format, notch offset stay marked `[CONFLICT]`/`[UNVERIFIED]`.
- `scripts/sync.sh`/`build.sh` now copy the device tree into the source tree instead of symlinking it (the Android 12 build finder does not follow symlinked directories).
- `tests/partition/check_fstab.sh` now checks both fstab files, `canbewiped=0` on protected partitions and the image-flash allow-list. Static checks also lint `device/` scripts.
- Scripts are now committed as executable (they were stored as 0644).
- Added `.github/workflows/build-recovery.yml`: cloud build on Ubuntu 22.04 that uploads the image, log and verify report. The owner's Mac (arm64) cannot run the AOSP build, and this sandbox cannot reach android.googlesource.com.
- Added three chime twrp-12.1 reference trees to DEVICE_RESEARCH §3.2.
- First cloud build (Actions run 49489020938) compiled `recovery.img` (`#### build completed successfully (29:53)`), but `verify.sh` could not read `out/build-info.env` because the HOST value had spaces. `build.sh` now shell-quotes every value.


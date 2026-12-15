#
# Copyright (C) 2026 NOVA Recovery
# SPDX-License-Identifier: Apache-2.0
#
# Board configuration for NOVA Recovery on the Xiaomi POCO M3 (citrus).
#
# Every value cites its source in docs/DEVICE_RESEARCH.md ("DR §n").
# Values tagged [CONFLICT] or [UNVERIFIED] there stay tagged here until a
# device probe (tests/device/probe_device.sh) resolves them.
#
# Reference trees used for cross-checking (never copied wholesale):
#   twrpdtgen/android_device_xiaomi_citrus @ fe3da651 (generated from stock
#     V14.0.2.0.SJFMIXM recovery)  -> "dtgen"
#   hac4us06/device_xiaomi_chime-recovery (12.1) @ 04722ab5,
#   frstprjkt/device_xiaomi_chime-recovery (twrp-12.1) @ 38e781d9 -> "chime-12.1"
#

DEVICE_PATH := device/xiaomi/citrus

# src: .claude/rules/android-build.md (minimal manifest)
ALLOW_MISSING_DEPENDENCIES := true

# ---- Architecture -----------------------------------------------------------
# src: DR §2 (arm64 primary, arm secondary; Kryo 260 = cortex-a73 variant)
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a73

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a73

TARGET_SUPPORTS_64_BIT_APPS := true

# ---- Platform / bootloader --------------------------------------------------
# src: DR §2 (SM6115, platform name bengal)
TARGET_BOARD_PLATFORM := bengal
TARGET_BOOTLOADER_BOARD_NAME := citrus
TARGET_NO_BOOTLOADER := true
TARGET_USES_UEFI := true

# ---- Kernel (stock prebuilt) ------------------------------------------------
# Stock kernel 4.19.157 from MIUI V14.0.2.0.SJFMIXM recovery, via dtgen.
# Hashes pinned in prebuilt/SHA256SUMS.
# [UNVERIFIED] DR §12 U8: not yet compared against the official ROM's recovery.img.
# src: DR §4.1, §4.3, §6
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/Image.gz
TARGET_PREBUILT_DTB := $(DEVICE_PATH)/prebuilt/dtb.img
BOARD_PREBUILT_DTBOIMAGE := $(DEVICE_PATH)/prebuilt/dtbo.img
BOARD_KERNEL_IMAGE_NAME := Image.gz
TARGET_KERNEL_ARCH := arm64

# Kernel command line, exactly as in the stock recovery.
# src: DR §6 "Kernel cmdline (stock)" [VERIFIED-SRC]
BOARD_KERNEL_CMDLINE := console=ttyMSM0,115200n8 earlycon=msm_geni_serial,0x4a90000 androidboot.hardware=qcom androidboot.console=ttyMSM0 androidboot.memcg=1 lpm_levels.sleep_disabled=1 video=vfb:640x400,bpp=32,memsize=3072000 msm_rtb.filter=0x237 service_locator.enable=1 swiotlb=2048 loop.max_part=7 androidboot.fstab_suffix=default buildvariant=user

# Boot image header v2, page size and offsets.
# src: DR §6 [CROSS-CHECKED: dtgen + PE + 2021 trees]
BOARD_BOOT_HEADER_VERSION := 2
BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_OFFSET := 0x00008000
BOARD_RAMDISK_OFFSET := 0x01000000
BOARD_KERNEL_SECOND_OFFSET := 0x00f00000
BOARD_KERNEL_TAGS_OFFSET := 0x00000100
BOARD_DTB_OFFSET := 0x01f00000

# --base and --pagesize are added by build/make core/Makefile itself.
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_MKBOOTIMG_ARGS += --kernel_offset $(BOARD_KERNEL_OFFSET)
BOARD_MKBOOTIMG_ARGS += --ramdisk_offset $(BOARD_RAMDISK_OFFSET)
BOARD_MKBOOTIMG_ARGS += --second_offset $(BOARD_KERNEL_SECOND_OFFSET)
BOARD_MKBOOTIMG_ARGS += --tags_offset $(BOARD_KERNEL_TAGS_OFFSET)
BOARD_MKBOOTIMG_ARGS += --dtb_offset $(BOARD_DTB_OFFSET)
# DTB is inside the boot image (header v2). Passed directly, as dtgen does.
BOARD_MKBOOTIMG_ARGS += --dtb $(TARGET_PREBUILT_DTB)

# Recovery DTBO is included in the recovery image.
# src: DR §6 [CROSS-CHECKED]
BOARD_INCLUDE_RECOVERY_DTBO := true

# ---- Partitions -------------------------------------------------------------
# src: DR §5.1 (boot and recovery are 134217728 bytes each) [CROSS-CHECKED]
BOARD_FLASH_BLOCK_SIZE := 262144
BOARD_BOOTIMAGE_PARTITION_SIZE := 134217728
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 134217728
BOARD_HAS_LARGE_FILESYSTEM := true

# src: DR §5.4 (system/vendor ext4, userdata f2fs)
BOARD_SYSTEMIMAGE_PARTITION_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_VENDOR := vendor
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true

# Super partition: [CONFLICT] DR §5.2. Sources disagree on size and group:
#   PE chime / 2021 TWRP : 8589934592, qti_dynamic_partitions
#   dtgen (generator TODO): 9126805504, xiaomi_dynamic_partitions
# A recovery-only build does not need these (TWRP reads super metadata at
# runtime), so they stay unset until DR §12 U3 is resolved on the device.
# BOARD_SUPER_PARTITION_SIZE :=
# BOARD_SUPER_PARTITION_GROUPS :=

# Metadata partition, needed for metadata encryption.
# src: DR §5.1 (metadata, CROSS-CHECKED path), §5.4
BOARD_USES_METADATA_PARTITION := true

# ---- Verified boot ----------------------------------------------------------
# Recovery signed with the AOSP test key, as in all working citrus/chime trees.
# src: DR §6 "AVB" [VERIFIED-SRC dtgen: SHA256_RSA4096]
BOARD_AVB_ENABLE := true
BOARD_AVB_RECOVERY_KEY_PATH := external/avb/test/data/testkey_rsa4096.pem
BOARD_AVB_RECOVERY_ALGORITHM := SHA256_RSA4096
BOARD_AVB_RECOVERY_ROLLBACK_INDEX := 1
BOARD_AVB_RECOVERY_ROLLBACK_INDEX_LOCATION := 1

# Anti-rollback: keymaster rejects a recovery with an older patch level.
# src: DR §6 "Anti-rollback hack" [CROSS-CHECKED], §11 item 7
PLATFORM_SECURITY_PATCH := 2099-12-31
VENDOR_SECURITY_PATCH := 2099-12-31
PLATFORM_VERSION := 16.1.0
PLATFORM_VERSION_LAST_STABLE := $(PLATFORM_VERSION)

# ---- Recovery ---------------------------------------------------------------
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery/root/system/etc/recovery.fstab

# [CONFLICT] DR §6: RGBX_8888 (working TWRP builds) vs BGRA_8888 (PE ROM).
# RGBX_8888 chosen; check colours during the Stage 4 temporary boot (U5).
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888

# Screen. src: DR §2 (1080 x 2340, density 440) [CROSS-CHECKED]
TARGET_SCREEN_WIDTH := 1080
TARGET_SCREEN_HEIGHT := 2340
TARGET_SCREEN_DENSITY := 440

# Proprietary blobs from extract-blobs.sh live in a second, git-ignored
# recovery/root tree. Both trees are copied into the recovery ramdisk.
# src: TeamWin android_build android-12.1 core/Makefile (TARGET_RECOVERY_DEVICE_DIRS)
NOVA_BLOBS_DIR := $(DEVICE_PATH)/blobs
TARGET_RECOVERY_DEVICE_DIRS := $(DEVICE_PATH)
ifneq ($(wildcard $(NOVA_BLOBS_DIR)/recovery/root),)
TARGET_RECOVERY_DEVICE_DIRS += $(NOVA_BLOBS_DIR)
endif

# ---- Crypto (FBE v2 + metadata encryption + wrapped keys) -------------------
# src: DR §4.2, §5.4, §7
TW_INCLUDE_CRYPTO := true
TW_INCLUDE_CRYPTO_FBE := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true
TW_USE_FSCRYPT_POLICY := 2

# QTI decryption services (device/qcom/twrp-common) need the owner's keymaster,
# gatekeeper and qseecomd blobs. Without them /data stays encrypted and the
# NOVA UI must say so (no fake success).
ifneq ($(wildcard $(NOVA_BLOBS_DIR)/recovery/root/system/bin/qseecomd),)
BOARD_USES_QCOM_FBE_DECRYPTION := true
endif

# ---- TWRP -------------------------------------------------------------------
# Base theme; NOVA's own ui.xml is added via TW_CUSTOM_THEME in Phase 5.
# src: DR §13 "Theme"
TW_THEME := portrait_hdpi
TW_DEVICE_VERSION := NOVA

# Internal storage lives in /data/media/0. src: DR §8
RECOVERY_SDCARD_ON_DATA := true

# Brightness. src: DR §2 / §8 [CROSS-CHECKED: three 2021 trees + stock rc]
TW_BRIGHTNESS_PATH := "/sys/class/backlight/panel0-backlight/brightness"
TW_MAX_BRIGHTNESS := 2047
TW_DEFAULT_BRIGHTNESS := 1200

# Notch offsets. [UNVERIFIED] DR §6 (darkpewds: Y 80 / H -80). Left off until
# the Stage 4 temporary boot shows whether the top of the screen is cut.
# TW_Y_OFFSET := 80
# TW_H_OFFSET := -80

# Touch: drivers are built into the kernel; ignore the virtual hbtp device.
# src: DR §4.2, §8 [CROSS-CHECKED]
TW_INPUT_BLACKLIST := "hbtp_vm"

# USB is configfs-based. Upstream's default init.recovery.usb.rc only drives
# the legacy android_usb gadget, so NOVA ships its own (adds MTP).
# src: DR §4.2 "USB", §8
TW_EXCLUDE_DEFAULT_USB_INIT := true

# Qualcomm RTC fix (time is otherwise reset to 1970 in recovery).
TARGET_RECOVERY_QCOM_RTC_FIX := true

# fastbootd. src: DR §6
TW_INCLUDE_FASTBOOTD := true

# Filesystems on microSD. src: DR §4.2 (exFAT, NTFS in kernel)
TW_INCLUDE_NTFS_3G := true

# Tools.
TW_USE_TOOLBOX := true
TW_INCLUDE_RESETPROP := true
TW_INCLUDE_REPACKTOOLS := true
TW_EXCLUDE_APEX := true
TW_EXTRA_LANGUAGES := true
TW_FRAMERATE := 60
TWRP_INCLUDE_LOGCAT := true
TARGET_USES_LOGD := true
TARGET_USES_MKE2FS := true

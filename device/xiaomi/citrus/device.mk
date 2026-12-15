#
# Copyright (C) 2026 NOVA Recovery
# SPDX-License-Identifier: Apache-2.0
#
# Product packages and properties for the citrus recovery.
#

DEVICE_PATH := device/xiaomi/citrus

# Proprietary decryption blobs are staged here by extract-blobs.sh from the
# owner's own firmware. The folder is git-ignored and never committed.
# Without it the image still builds, but /data decryption is not included.
NOVA_BLOBS_DIR := $(DEVICE_PATH)/blobs
ifneq ($(wildcard $(NOVA_BLOBS_DIR)/recovery/root/system/bin/qseecomd),)
NOVA_HAS_DECRYPT_BLOBS := true
endif

# API level the device launched with.
# src: DEVICE_RESEARCH §2 (launch firmware Android 10, shipping API 29)
PRODUCT_SHIPPING_API_LEVEL := 29

# Dynamic partitions (super). TWRP reads the live super metadata via liblp,
# so the super size is not needed here.
# src: DEVICE_RESEARCH §1 item 3 and §5.2
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# fastbootd, needed to flash logical partitions inside super.
# src: DEVICE_RESEARCH §6 ("fastbootd: Required")
PRODUCT_PACKAGES += \
    android.hardware.fastboot@1.0-impl-mock \
    fastbootd

# Qualcomm FBE decryption services from device/qcom/twrp-common.
# Only when the owner's blobs are present (see extract-blobs.sh).
# src: DEVICE_RESEARCH §7; twrp-common README (android-12.1 @ 98506f79)
ifeq ($(NOVA_HAS_DECRYPT_BLOBS),true)
PRODUCT_PACKAGES += \
    qcom_decrypt \
    qcom_decrypt_fbe
endif

#
# Copyright (C) 2026 NOVA Recovery
# SPDX-License-Identifier: Apache-2.0
#
# Product definition for NOVA Recovery on the Xiaomi POCO M3 (citrus).
#

# Inherit from the base product (minimal manifest: aosp_base, not full_base_telephony).
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_base.mk)

# TWRP common product configuration (vendor/twrp, from the twrp-12.1 manifest).
$(call inherit-product, vendor/twrp/config/common.mk)

# citrus device configuration.
$(call inherit-product, device/xiaomi/citrus/device.mk)

# Device identifier. This must come after all inclusions.
# src: DEVICE_RESEARCH §2 (codename, global model M2010J19CG, brand POCO)
PRODUCT_DEVICE := citrus
PRODUCT_NAME := twrp_citrus
PRODUCT_BRAND := POCO
PRODUCT_MODEL := M2010J19CG
PRODUCT_MANUFACTURER := Xiaomi
PRODUCT_RELEASE_NAME := POCO M3

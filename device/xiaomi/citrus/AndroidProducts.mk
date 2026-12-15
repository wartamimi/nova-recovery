#
# Copyright (C) 2026 NOVA Recovery
# SPDX-License-Identifier: Apache-2.0
#

PRODUCT_MAKEFILES := \
    $(LOCAL_DIR)/twrp_citrus.mk

# src: .claude/rules/android-build.md (lunch target twrp_citrus-eng)
COMMON_LUNCH_CHOICES := \
    twrp_citrus-eng

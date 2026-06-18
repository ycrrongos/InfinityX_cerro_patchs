# SPDX-FileCopyrightText: 2025 The Android Open Source Project
# SPDX-License-Identifier: Apache-2.0
#
# Soong evaluates lineage_generator (generated_kernel_includes / prebuilt_kernel_includes)
# for all products that pull vendor/infinity headers. Generic passes (e.g. aosp_arm64)
# do not include BoardConfigLineage.mk, so lineageVarsPlugin would be unset and
# lineageExpandVariables leaves $(KERNEL_BUILD_OUT_PREFIX) etc., which then fails
# the second Expand in generator.go. Register the same keys with empty defaults.

ifndef INFINITY_LINEAGE_SOONG_BOOTSTRAP
INFINITY_LINEAGE_SOONG_BOOTSTRAP := true

KERNEL_ARCH ?=
KERNEL_BUILD_OUT_PREFIX ?=
KERNEL_CROSS_COMPILE ?=
KERNEL_MAKE_CMD ?=
KERNEL_MAKE_FLAGS ?=
KERNEL_PATH ?=
PATH_OVERRIDE_SOONG ?=
TARGET_KERNEL_CONFIG ?=
TARGET_KERNEL_SOURCE ?=
TARGET_KERNEL_PLATFORM_TARGET ?=
TARGET_PREBUILT_KERNEL_HEADERS ?=

EXPORT_TO_SOONG_BOOTSTRAP := \
    KERNEL_ARCH \
    KERNEL_BUILD_OUT_PREFIX \
    KERNEL_CROSS_COMPILE \
    KERNEL_MAKE_CMD \
    KERNEL_MAKE_FLAGS \
    KERNEL_PATH \
    PATH_OVERRIDE_SOONG \
    TARGET_KERNEL_CONFIG \
    TARGET_KERNEL_SOURCE \
    TARGET_KERNEL_PLATFORM_TARGET \
    TARGET_PREBUILT_KERNEL_HEADERS

$(call add_soong_config_namespace,lineageVarsPlugin)
$(foreach v,$(EXPORT_TO_SOONG_BOOTSTRAP),$(eval $(call add_soong_config_var,lineageVarsPlugin,$(v))))

endif

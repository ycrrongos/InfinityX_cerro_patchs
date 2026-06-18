#
# cerro stealth product tweaks — only included when INFINITY_STEALTH_MODE=true
# See device/nubia/cerro/stealth/README_CN.md
#

DEVICE_STEALTH_PATH := device/nubia/cerro/stealth

ifneq ($(INFINITY_STEALTH_MODE),true)
$(error stealth.mk must only be included when INFINITY_STEALTH_MODE=true)
endif

# Stock-like flavor string (does not change PRODUCT_NAME / OTA target name).
PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildFlavor=PQ83A01-UN-user

PRODUCT_VENDOR_PROPERTIES += \
    persist.sys.infinity.stealth_mode=1

PRODUCT_PRODUCT_PROPERTIES += \
    ro.infinity.stealth=1

# Replace "This is Lineage" feature XML (common.mk skips the real file when stealth is on).
PRODUCT_COPY_FILES += \
    $(DEVICE_STEALTH_PATH)/stubs/org.lineageos.android.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/org.lineageos.android.xml \
    $(DEVICE_STEALTH_PATH)/etc/stealth_hide_packages.txt:$(TARGET_COPY_OUT_PRODUCT)/etc/infinity/stealth_hide_packages.txt \
    $(DEVICE_STEALTH_PATH)/init/init.stealth.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.stealth.rc

PRODUCT_PACKAGES += \
    apply_stealth_defaults

# InfinitySuite UI is built into com.android.settings — overlay must target Settings.
PRODUCT_PACKAGE_OVERLAYS += $(DEVICE_STEALTH_PATH)/overlays/Settings

# Do not ship updater APKs.
PRODUCT_PACKAGES := $(filter-out \
    Updater \
    UpdaterGMSOverlay \
    ,$(PRODUCT_PACKAGES))

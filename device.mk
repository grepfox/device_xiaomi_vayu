#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/xiaomi/vayu

$(call inherit-product, frameworks/native/build/phone-xhdpi-6144-dalvik-heap.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

PRODUCT_SHIPPING_API_LEVEL := 30
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_ENABLE_UFFD_GC := true

PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := xxhdpi
TARGET_SCREEN_HEIGHT := 2400
TARGET_SCREEN_WIDTH := 1080

PRODUCT_SOONG_NAMESPACES += $(LOCAL_PATH) $(LOCAL_PATH)/turnip

# Audio
$(call inherit-product, hardware/interfaces/audio/aidl/default/audio_effects.mk)
AUDIO_POLICY_CFG := frameworks/av/services/audiopolicy/config
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/audio/audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_configuration.xml \
    $(LOCAL_PATH)/audio/stub_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/stub_audio_policy_configuration.xml \
    $(AUDIO_POLICY_CFG)/bluetooth_audio_policy_configuration_7_0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/bluetooth_audio_policy_configuration_7_0.xml \
    $(AUDIO_POLICY_CFG)/usb_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/usb_audio_policy_configuration.xml \
    $(AUDIO_POLICY_CFG)/primary_audio_policy_configuration_7_0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/primary_audio_policy_configuration_7_0.xml \
    $(AUDIO_POLICY_CFG)/r_submix_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/r_submix_audio_policy_configuration.xml \
    $(AUDIO_POLICY_CFG)/audio_policy_volumes.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_volumes.xml \
    $(AUDIO_POLICY_CFG)/default_volume_tables.xml:$(TARGET_COPY_OUT_VENDOR)/etc/default_volume_tables.xml \
    $(AUDIO_POLICY_CFG)/surround_sound_configuration_5_0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/surround_sound_configuration_5_0.xml
PRODUCT_PACKAGES += \
    com.android.hardware.audio \
    tinymix \
    tinyplay

# Graphics
$(call soong_config_set,minigbm,platform,msm)

PRODUCT_PACKAGES += \
    android.hardware.composer.hwc3-service.drm \
    android.hardware.graphics.allocator-service.minigbm \
    mapper.minigbm \
    libEGL_angle \
    libGLESv1_CM_angle \
    libGLESv2_angle \
    vulkan.pastel \
    vulkan.adreno

PRODUCT_VENDOR_PROPERTIES += \
    ro.hardware.egl=angle \
    ro.hardware.vulkan=adreno \
    ro.opengles.version=196609 \
    ro.sf.lcd_density=410 \
    ro.surface_flinger.default_composition_pixel_format=5 \
    vendor.minigbm.debug=nocompression

PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.vulkan.level-0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.vulkan.level.xml \
    frameworks/native/data/etc/android.hardware.vulkan.version-1_3.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.vulkan.version.xml \
    frameworks/native/data/etc/android.software.vulkan.deqp.level-latest.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.vulkan.deqp.level.xml

# GPU firmware
PRODUCT_COPY_FILES += \
    $(foreach f,a630_sqe.fw a640_gmu.bin a640_zap.mdt a640_zap.b00 a640_zap.b01 a640_zap.b02, \
        vendor/xiaomi/vayu/proprietary/vendor/firmware/$(f):$(TARGET_COPY_OUT_VENDOR)/firmware/$(f))

# Touchscreen firmware
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/firmware/j20s_novatek_ts_fw01.bin:$(TARGET_COPY_OUT_VENDOR)/firmware/j20s_novatek_ts_fw01.bin \
    $(LOCAL_PATH)/firmware/j20s_novatek_ts_fw02.bin:$(TARGET_COPY_OUT_VENDOR)/firmware/j20s_novatek_ts_fw02.bin

# Modem firmware
PRODUCT_PACKAGES += \
    vayu_modem_pr \
    vayu_wlanmdsp

# Wi-Fi firmware
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/firmware/firmware-5.bin:$(TARGET_COPY_OUT_VENDOR)/firmware/ath10k/WCN3990/hw1.0/firmware-5.bin \
    $(LOCAL_PATH)/firmware/board-2.bin:$(TARGET_COPY_OUT_VENDOR)/firmware/ath10k/WCN3990/hw1.0/board-2.bin

# Overlays
PRODUCT_PACKAGES += \
    ApertureOverlayVayu \
    CarrierConfigOverlayVayu \
    FrameworkResOverlayVayu \
    FrameworkResOverlayVayu612 \
    SettingsOverlayVayu \
    SettingsProviderOverlayVayu \
    SystemUIOverlayVayu \
    SystemUIOverlayVayu612 \
    TelephonyOverlayVayu \
    WifiResourcesOverlayVayu \
    YAAPSettingsOverlayVayu

# Health / Power
PRODUCT_PACKAGES += \
    android.hardware.health-service.example \
    android.hardware.health-service.example_recovery \
    android.hardware.power-service.example

# Keymint / Gatekeeper
PRODUCT_PACKAGES += \
    android.hardware.security.keymint-service.nonsecure \
    com.android.hardware.gatekeeper.nonsecure

# DRM
PRODUCT_PACKAGES += \
    android.hardware.drm-service.clearkey

# fastbootd
PRODUCT_PACKAGES += \
    fastbootd

# QRTR
PRODUCT_PACKAGES += \
    pd-mapper \
    qrtr-lookup \
    rmtfs \
    tqftpserv \
    vendor_firmware_mnt_mountpoint

# Rootdir
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/fstab.vayu:$(TARGET_COPY_OUT_VENDOR)/etc/fstab.vayu \
    $(LOCAL_PATH)/rootdir/fstab.vayu:$(TARGET_COPY_OUT_RAMDISK)/fstab.vayu \
    $(LOCAL_PATH)/rootdir/init.vayu.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.vayu.rc \
    $(LOCAL_PATH)/rootdir/init.recovery.vayu.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.vayu.rc \
    $(LOCAL_PATH)/rootdir/init.vayu.usb.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.vayu.usb.rc \
    $(LOCAL_PATH)/rootdir/ueventd.vayu.rc:$(TARGET_COPY_OUT_VENDOR)/etc/ueventd.rc

# USB
PRODUCT_PACKAGES += \
    android.hardware.usb-service.example \
    android.hardware.usb.gadget-service.example

# Wi-Fi
PRODUCT_PACKAGES += \
    android.hardware.wifi-service \
    hostapd \
    wpa_supplicant \
    wpa_supplicant.conf

PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.wifi.direct.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.wifi.direct.xml \
    frameworks/native/data/etc/android.hardware.wifi.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.wifi.xml \
    frameworks/native/data/etc/android.hardware.usb.accessory.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.accessory.xml \
    frameworks/native/data/etc/android.hardware.usb.host.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.host.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.touchscreen.xml

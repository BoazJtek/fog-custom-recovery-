# 🌲 TWRP Device Tree Guide

How to build TWRP (Team Win Recovery Project) for unsupported devices — from scratch.

---

## What is a device tree?

A device tree tells the Android build system everything about a specific device: partitions, hardware, display, encryption, and more. TWRP needs a device tree to build a recovery image for your device.

---

## Prerequisites

```bash
# Linux (Ubuntu 20.04+ recommended)
sudo apt install git-core gnupg flex bison gperf build-essential   zip curl zlib1g-dev gcc-multilib g++-multilib libc6-dev-i386   lib32ncurses5-dev x11proto-core-dev libx11-dev lib32z-dev   libgl1-mesa-dev libxml2-utils xsltproc unzip python3

# Repo tool
curl https://storage.googleapis.com/git-repo-downloads/repo > ~/bin/repo
chmod a+x ~/bin/repo
```

---

## Sync TWRP source

```bash
mkdir ~/twrp && cd ~/twrp
repo init -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp -b twrp-12.1
repo sync -j$(nproc) --force-sync
```

---

## Minimal device tree structure

```
device/<vendor>/<codename>/
├── Android.mk
├── AndroidProducts.mk
├── BoardConfig.mk      ← most important file
├── device.mk
├── omni_<codename>.mk
└── recovery/
    └── root/
        └── init.recovery.<codename>.rc
```

---

## BoardConfig.mk — key variables

```makefile
# Device codename
DEVICE_PATH := device/samsung/a51

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_VARIANT := cortex-a55

# Bootloader
TARGET_BOOTLOADER_BOARD_NAME := a51

# Kernel
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/Image.gz
BOARD_KERNEL_CMDLINE := console=ttyMSM0,115200n8 androidboot.hardware=qcom
BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_PAGESIZE := 4096

# Partitions
BOARD_HAS_LARGE_FILESYSTEM := true
BOARD_SYSTEMIMAGE_PARTITION_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4

# A/B
AB_OTA_UPDATER := true
BOARD_USES_RECOVERY_AS_BOOT := true

# Recovery
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true

# Encryption
PLATFORM_VERSION := 16.1.0
PLATFORM_SECURITY_PATCH := 2127-12-31  # far future to bypass version check
VENDOR_SECURITY_PATCH := 2127-12-31
PLATFORM_VERSION_LAST_STABLE := $(PLATFORM_VERSION)
TW_INCLUDE_CRYPTO := true
TW_INCLUDE_CRYPTO_FBE := true

# TWRP specific
TW_THEME := portrait_hdpi
RECOVERY_SDCARD_ON_DATA := true
TW_INCLUDE_NTFS_3G := true
TW_EXTRA_LANGUAGES := true
TW_SCREEN_BLANK_ON_BOOT := true
TW_INPUT_BLACKLIST := "hbtp_vm"
TW_USE_TOOLBOX := true
TW_INCLUDE_REPACKTOOLS := true
```

---

## Build

```bash
cd ~/twrp
. build/envsetup.sh
export ALLOW_MISSING_DEPENDENCIES=true
lunch twrp_<codename>-eng
mka recoveryimage -j$(nproc)

# Output: out/target/product/<codename>/recovery.img
```

---

## Finding device info

```bash
# Partition layout
adb shell cat /proc/partitions
adb shell ls -la /dev/block/by-name/

# Kernel cmdline
adb shell cat /proc/cmdline

# Build props
adb shell getprop | grep -E "ro\.(board|product|build)\."

# Screen resolution/density
adb shell wm size
adb shell wm density
```

---

## Resources

- TWRP device tree examples: https://github.com/TeamWin/
- Minimal manifest: https://github.com/minimal-manifest-twrp
- XDA TWRP development: https://forum.xda-developers.com/c/twrp-for-devices.4066/

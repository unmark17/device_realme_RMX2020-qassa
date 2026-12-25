# Device Tree for Realme C3 / Narzo 10A (`RMX2020` / `RMX2027`)

<p align="center">
  <img src="https://fdn2.gsmarena.com/vv/pics/realme/realme-c3-2020-1.jpg" alt="Realme C3 Frozen Blue (RMX2020)" width="220" />
  &nbsp;&nbsp;
  <img src="https://fdn2.gsmarena.com/vv/pics/realme/realme-c3-2020-2.jpg" alt="Realme C3 Blazing Red (RMX2020)" width="220" />
</p>

- **Device:** Realme C3 / Narzo 10A (`RMX2020` / `RMX2027`, MediaTek Helio G70 / MT6768)
- **Target ROM:** keepQASSA Android 10 (`Q`, `QASSA_BUILD_TYPE ?= COMMUNITY`)
- **SELinux:** Enforcing
- **Tree Path:** `device/realme/RMX2020`

## Device Specifications

| Feature | Specification |
|--------:|:--------------|
| **CPU** | Octa-core (2x2.0 GHz Cortex-A75 & 6x1.7 GHz Cortex-A55) |
| **Chipset** | MediaTek Helio G70 (MT6768, 12 nm) |
| **GPU** | Mali-G52 2EEMC2 |
| **Memory** | 3 / 4 GB RAM |
| **Shipped Android Version** | Android 10, realme UI 1.0 |
| **Storage** | 32 / 64 GB (eMMC 5.1) |
| **MicroSD** | Up to 512 GB |
| **Battery** | Li-Po 5000 mAh, non-removable |
| **Dimensions** | 164.4 x 75 x 9 mm (6.47 x 2.95 x 0.35 in) |
| **Display** | 720 x 1560 pixels, 6.50" IPS LCD, 20:9 ratio (~270 ppi) |
| **Rear Camera** | 12 MP (wide) + 2 MP (depth) + 2 MP (macro, Global / Narzo 10A) |
| **Front Camera** | 5 MP |
| **Release** | February 2020 (Realme C3) / May 2020 (Narzo 10A) |

## Companion Repositories (`local_manifest.xml`)

```xml
<?xml version="1.0" encoding="UTF-8"?>
<manifest>
    <project path="device/realme/RMX2020" name="unmark17/device_realme_RMX2020-qassa" remote="github" revision="qassa-Q" />
    <project path="vendor/realme/RMX2020" name="unmark17/vendor_realme_RMX2020-qassa" remote="github" revision="qassa-Q" />
    <project path="kernel/realme/RMX2020" name="unmark17/kernel_realme_RMX2020-qassa" remote="github" revision="qassa-Q" clone-depth="1" />
</manifest>
```

## Build Instructions

```bash
. build/envsetup.sh
lunch qassa_RMX2020-userdebug
mka qassa -j$(nproc --all)
```

---

## Changelog & Summary of Changes

### 1. keepQASSA ROM Bring-up & Build Identity
- Replaced `nad_RMX2020.mk` with `qassa_RMX2020.mk`, inheriting `vendor/qassa/config/common_full_phone.mk` and setting `PRODUCT_NAME := qassa_RMX2020`.
- Configured QASSA build flags prior to vendor inheritance: `TARGET_BOOT_ANIMATION_RES := 720`, `WITH_GAPPS ?= true`, `TARGET_GAPPS_ARCH := arm64`, `TARGET_SUPPORTS_GOOGLE_RECORDER := true`, `PRODUCT_GMS_CLIENTID_BASE := android-oppo`, and `QASSA_BUILD_TYPE ?= COMMUNITY`.
- Updated `AndroidProducts.mk` to reference `qassa_RMX2020.mk` and `COMMON_LUNCH_CHOICES` (`qassa_RMX2020-{user,userdebug,eng}`).
- Replaced `overlay/packages/apps/Settings/res/values/du_strings.xml` with `qassa_strings.xml` for keepQASSA Settings overlay strings.
- Updated `extract-files.sh` and `setup-makefiles.sh` to point to `vendor/qassa/build/tools/extract_utils.sh`.
- Removed the unused `overlay/lineage-sdk/` directory not present in keepQASSA.

### 2. Play Integrity & Certified Stock Fingerprint
- Unified `PRODUCT_MODEL := RMX2020` and set the official certified stock Realme C3 Android 10 fingerprint (`realme/RMX2020/RMX2020:10/QP1A.190711.020/1651798546:user/release-keys`) across `PRIVATE_BUILD_DESC` and all `ro.*.build.fingerprint` properties, along with `ro.build.tags=release-keys`, `ro.build.type=user`, and `ro.build.keys=release-keys`.

### 3. SELinux Enforcing & Policies
- Removed `androidboot.selinux=permissive` from `BOARD_KERNEL_CMDLINE` in `BoardConfig.mk` so the device boots in **SELinux Enforcing** mode (while retaining `SELINUX_IGNORE_NEVERALLOWS := true` for prebuilt vendor sepolicy compatibility).
- Added and verified custom SELinux policies under `sepolicy/private/`:
  - `file_contexts`, `property_contexts`
  - `hal_fingerprint_rmx2020.te` (fingerprint HAL)
  - `radio.te` (VoLTE / IMS / RIL)
  - `perf_profile.te` (performance profile service)
  - `system_app.te` (sysfs and property access for `RealmeParts` and `RealmeDirac`)

### 4. VoLTE / IMS Fixes
- Fixed Makefile syntax in `system_prop.mk` and completed MT6768 IMS/VoLTE properties.
- Added MTK IMS library permissions (`permissions/com.mediatek.ims.legacy.xml`, `permissions/com.mediatek.ims.plugin.xml`) and registered them in `device.mk`.
- Added `config_ims_package` (`com.mediatek.ims`) and enabled `config_carrier_volte_available`, VT, and WFC in `frameworks/base/core/res/res/values/config.xml`.
- Fixed `ImsInit` (`BootCompletedReceiver.java`, `PhoneStateService.java`) with proper null checks, listener cleanup, and automatic VoLTE re-toggle on boot.

### 5. BoardConfig, Partitions, Rootdir, Recovery, Audio & HALs
- `BoardConfig.mk`: fixed `TARGET_SCREEN_DENSITY := 320`, `BOARD_SUPER_PARTITION_ERROR_LIMIT := 6685720576`, removed trailing whitespace in `BOARD_MAIN_SIZE`, deduplicated entries, and ensured `BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4`.
- `device.mk`: removed `overlay-remove` from `DEVICE_PACKAGE_OVERLAYS`, dropped missing references (`NotchBarKiller`, `wpa_supplicant.conf`), fixed `xhdpi` AAPT configuration, and included `android.hardware.light@2.0` for KPOC charger support.
- `rootdir/`: corrected `fstab.mt6785` → `fstab.mt6768`, removed duplicate services and broken `early-init start adbd` / `airplane_mode_on` entries in `init.mt6768.rc`, and added a 3-mode `oneshot` `persist.perf_profile=0/1/2` service backed by `rootdir/bin/perf_profile.sh` (MT6768 OPP table).
- `recovery/`: fixed `EXECUTABLES` module class in `recovery/Android.mk` and added `oneshot` flag in `init.recovery.mt6768.rc`.
- `audio/audio_policy_configuration.xml`: fixed `BT SCO Headset Mic` channel mask to `AUDIO_CHANNEL_IN_MONO`.
- `fingerprint/` & `lights/`: fixed illegal `import`, missing null checks, and `std::atomic<bool>` usage.
- `GoogleCameraGo/Android.mk`, `libhidl/Android.mk`, `releasetools.py`: cleaned up build definitions and OTA scripts.
- Overlays (`config.xml`, `power_profile.xml`, `Settings`, `DocumentsUI`): stripped 9 Android 11+ only resources, fixed brightness arrays and SQLite journal modes, and installed the proper RMX2020 `power_profile.xml` (`6+2` core MT6768). All overlay keys verified 100% present against keepQASSA `Q`.

### 6. Device-Specific Feature Apps
- Added **RealmeDirac** (`RealmeDirac/`, 66/66 resources verified, package `com.realme.dirac`).
- Added **RealmeParts** (`RealmeParts/`, 114/114 resources verified, standalone Android 10 adaptation featuring 3-mode performance profiles, Game Mode, CABC, etc.).
- Normalized all text files to Unix `LF` line endings.

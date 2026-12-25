# Changelog — `device_RMX2020-10` (`device/realme/RMX2020`)

- **Device:** Realme C3 / Narzo 10A (`RMX2020` / `RMX2027`, MediaTek Helio G70 / MT6768)
- **Target ROM:** keepQASSA Android 10 (`Q`, `QASSA_BUILD_TYPE ?= COMMUNITY`)
- **Maintainer:** Abidin

## Ringkasan Perubahan

### 1. Adaptasi ROM ke keepQASSA & Identitas Build
- Mengganti `nad_RMX2020.mk` menjadi `qassa_RMX2020.mk` dengan inherit `vendor/qassa/config/common_full_phone.mk` dan `PRODUCT_NAME := qassa_RMX2020`.
- Mengatur flag QASSA sebelum inherit vendor: `TARGET_BOOT_ANIMATION_RES := 720`, `WITH_GAPPS ?= true`, `TARGET_GAPPS_ARCH := arm64`, `TARGET_SUPPORTS_GOOGLE_RECORDER := true`, `PRODUCT_GMS_CLIENTID_BASE := android-oppo`, dan `QASSA_BUILD_TYPE ?= COMMUNITY`.
- Memperbarui `AndroidProducts.mk` ke `qassa_RMX2020.mk` serta `COMMON_LUNCH_CHOICES` (`qassa_RMX2020-{user,userdebug,eng}`).
- Mengganti `overlay/packages/apps/Settings/res/values/du_strings.xml` menjadi `qassa_strings.xml` dengan `maintainer_name` = `Abidin`.
- Memperbarui `extract-files.sh` & `setup-makefiles.sh` agar merujuk ke `vendor/qassa/build/tools/extract_utils.sh`.
- Menghapus folder `overlay/lineage-sdk/` yang tidak digunakan di keepQASSA dan memperbarui `README.md`.

### 2. Play Integrity & Fingerprint Stock Terverifikasi
- Menyamakan `PRODUCT_MODEL := RMX2020` dan menggunakan fingerprint stock resmi Realme C3 Android 10 (`realme/RMX2020/RMX2020:10/QP1A.190711.020/1651798546:user/release-keys`) pada `PRIVATE_BUILD_DESC` dan seluruh properti `ro.*.build.fingerprint` serta `ro.build.tags=release-keys`, `ro.build.type=user`, `ro.build.keys=release-keys`.

### 3. SELinux Enforcing & Policy
- Menghapus `androidboot.selinux=permissive` dari `BOARD_KERNEL_CMDLINE` di `BoardConfig.mk` agar perangkat boot dalam mode **SELinux Enforcing** (mempertahankan `SELINUX_IGNORE_NEVERALLOWS := true` untuk kompatibilitas prebuilt vendor sepolicy).
- Menambahkan & memverifikasi kebijakan SELinux di `sepolicy/private/`:
  - `file_contexts`, `property_contexts`
  - `hal_fingerprint_rmx2020.te` (HAL fingerprint)
  - `radio.te` (VoLTE / IMS / RIL)
  - `perf_profile.te` (service profil performa)
  - `system_app.te` (akses sysfs/properti untuk `RealmeParts` & `RealmeDirac`)

### 4. Perbaikan VoLTE / IMS
- Memperbaiki sintaks Makefile di `system_prop.mk` dan melengkapi properti IMS/VoLTE MT6768.
- Menambahkan permission library IMS (`permissions/com.mediatek.ims.legacy.xml`, `permissions/com.mediatek.ims.plugin.xml`) dan mendaftarkannya di `device.mk`.
- Menambahkan `config_ims_package` (`com.mediatek.ims`) serta mengaktifkan `config_carrier_volte_available`, VT, dan WFC di overlay `frameworks/base/core/res/res/values/config.xml`.
- Memperbaiki `ImsInit` (`BootCompletedReceiver.java`, `PhoneStateService.java`): null checks, pembersihan listener, dan toggle ulang VoLTE setiap boot.

### 5. BoardConfig, Partisi, Rootdir, Recovery, Audio & HAL
- `BoardConfig.mk`: memperbaiki `TARGET_SCREEN_DENSITY := 320`, `BOARD_SUPER_PARTITION_ERROR_LIMIT := 6685720576`, menghapus spasi trailing `BOARD_MAIN_SIZE`, menghapus entri duplikat, dan memastikan `BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4`.
- `device.mk`: menghapus `overlay-remove` dari `DEVICE_PACKAGE_OVERLAYS`, menghapus referensi hilang (`NotchBarKiller`, `wpa_supplicant.conf`), memperbaiki konfigurasi AAPT `xhdpi`, dan menambahkan `android.hardware.light@2.0` untuk KPOC charger.
- `rootdir/`: memperbaiki `fstab.mt6785` → `fstab.mt6768`, menghapus duplikat service & `early-init start adbd` / `airplane_mode_on` yang rusak di `init.mt6768.rc`, dan menambahkan service `oneshot` 3-mode `persist.perf_profile=0/1/2` beserta `rootdir/bin/perf_profile.sh` (tabel OPP MT6768).
- `recovery/`: memperbaiki kelas modul `EXECUTABLES` di `recovery/Android.mk` dan menambahkan flag `oneshot` di `init.recovery.mt6768.rc`.
- `audio/audio_policy_configuration.xml`: memperbaiki `BT SCO Headset Mic` → `AUDIO_CHANNEL_IN_MONO`.
- `fingerprint/` & `lights/`: memperbaiki illegal `import`, null checks, dan `std::atomic<bool>`.
- `GoogleCameraGo/Android.mk`, `libhidl/Android.mk`, `releasetools.py`: perbaikan sintaks build dan OTA script.
- Overlays (`config.xml`, `power_profile.xml`, `Settings`, `DocumentsUI`): menghapus 9 resource khusus Android 11+, memperbaiki array brightness & mode SQLite, dan memasang `power_profile.xml` asli RMX2020 (`6+2` core MT6768). Seluruh resource terverifikasi 100% ada di keepQASSA `Q`.

### 6. Aplikasi Fitur Perangkat
- Menambahkan **RealmeDirac** (`RealmeDirac/`, 66/66 resource valid, package `com.realme.dirac`).
- Menambahkan **RealmeParts** (`RealmeParts/`, 114/114 resource valid, diadaptasi mandiri untuk Android 10 dengan profil performa 3-mode, game mode, CABC, dll.).
- Seluruh file teks dinormalisasi ke Unix `LF`.


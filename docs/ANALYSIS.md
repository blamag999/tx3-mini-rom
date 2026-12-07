# Phân tích kỹ thuật các bản ROM TX3 Mini (S905W)

Tài liệu ghi nhận kết quả kiểm tra trực tiếp cấu trúc 4 file `.img` (Amlogic Upgrade Image v2) phục vụ thiết kế bản ROM tối ưu.

## 1. Bảng so sánh 4 bản ROM

| Thành phần | DaiVietPDA v3.1 (Nguồn) | SlimBOX 9.17 | Stock Android 7 (`20181210`) | Aidan's ROM v9 |
| :--- | :--- | :--- | :--- | :--- |
| **Kích thước file** | `1212.6 MB` (28 items) | `1388.7 MB` (28 items) | `1331.5 MB` (19 items) | `1259.9 MB` (28 items) |
| **Bootloader** | `864K` (`2020/08/25`, AES-CBC) | `832K` (`2019/09/30`, AES-CBC) | `736K` (`2018/10/08`, AES-CBC) | `1305K` (không AES) |
| **DTB (`_aml_dtb`)** | Multi-DTB (`gxl_p281_1g`, `gxl_p281_2g`) | Multi-DTB (`gxl_p281_1g`, `gxl_p281_2g`) | Multi-DTB (`gxl_p281_1g`, `gxl_p281_2g`) | Single/gzip DTB (`61K`) |
| **Boot (`boot.img`)** | `hdr_v1`, SAR (`root=/dev/mmcblk0p18`) | `hdr_v1`, SAR (`root=/dev/mmcblk0p18`) | `hdr_v0`, ramdisk (`1.68MB`) | `hdr_v1`, SAR (`root=/dev/mmcblk0p18`) |
| **System / Vendor** | Sparse (`2048MB` / `320MB`) | Sparse (`1280MB` / `320MB`) | Sparse | Raw ext4 (`1000MB` / `230MB`) |
| **Mã hóa `/data`** | Có (`fileencryption=aes-256-xts`) | **Đã tắt** | Không | Có (`fileencryption=aes-256-xts`) |
| **KeyLayout Xiaomi (`2717`)** | **Không có** | Có 8 file (`3144`, `3200`, `32b0`..`32ba`) | Không có | Có 8 file (`3144`, `3200`, `32b0`..`32ba`) |

## 2. Phát hiện quan trọng

### 2.1. Dual-Boot SD Card (eMMC chạy ATV9, SD chạy Armbian/CoreELEC)
- Bản DaiVietPDA có sẵn `aml_sdc_burn.UBOOT` + `aml_sdc_burn.ini` (`erase_bootloader=1`), dùng để flash ROM từ thẻ SD vào eMMC.
- Để boot Armbian/CoreELEC từ thẻ SD (chạy song song với ATV9 trên eMMC), **U-Boot trên eMMC** phải hỗ trợ kích hoạt `aml_autoscript` (nút Reset trong lỗ AV hoặc `reboot update`) và chainload `u-boot.ext`.
- `TX3Mini-20181210.img` (Stock 7) đã kiểm chứng boot SD tốt; `SlimBOX 9.17` (`2019/09/30`) hỗ trợ chuẩn ATV9 SAR (`hdr_v1` + `vbmeta`).

### 2.2. Thay thế Launcher bằng CleanYourTV 3.6
- Các launcher cũ trong DaiVietPDA gồm: `LeanbackLauncher.apk`, `TVLauncher.apk`, `TVRecommendations.apk`, `LauncherCustomizer.apk`, và `AppDrawer.apk` (trong `vendor`).
- `CleanYourTV 3.6` (`com.gathin.tvhome`, `minSdk 26`, `targetSdk 34`) được build trực tiếp từ nhánh `custom/launcher-v3.6` và cài vào `/system/priv-app/CleanYourTV/CleanYourTV.apk`.

### 2.3. Hỗ trợ Remote Bluetooth Mi Box S 4K (3rd Gen)
- DaiVietPDA thiếu toàn bộ file `Vendor_2717_Product_*.kl` trong `/vendor/usr/keylayout/`. Khi ghép nối remote Bluetooth Xiaomi, Android rơi về `Generic.kl` khiến nút Home/Back/Voice hoạt động sai.
- Bổ sung bộ `.kl` chuẩn cho `Vendor_2717` (các mã `3144`, `3200`, `32b0`, `32b2`, `32b4`, `32b8`, `32b9`, `32ba`, `32bc`, `2717`) với ánh xạ chuẩn cho `HOME (172)`, `BACK (158)`, `DPAD_CENTER (353/28)`, `VOICE_ASSIST (217/582)`, `VOLUME_UP/DOWN`, `MUTE`, `POWER`.

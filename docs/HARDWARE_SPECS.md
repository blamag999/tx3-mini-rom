# Thông số cấu hình kỹ thuật Tanix TX3 Mini (S905W)

Tài liệu tổng hợp các thông số thực tế trích xuất từ firmware TX3 Mini 2021 (ATV9) và các bản ROM tham chiếu (`DaiVietPDA v3.1`, `SlimBOX 9.17`, `Stock Android 7`, `Aidan's ROM v9`).

## 1. Phần cứng & Board
- **SoC:** Amlogic S905W (Quad-core ARM Cortex-A53, 32-bit `armeabi-v7a` userland trên ATV9)
- **GPU:** Mali-450 MP
- **Board / Platform:** `p281` (`ro.product.board=p281`, `ro.product.device=p281`)
- **DTB (`_aml_dtb` / `meson1.dtb`):** Amlogic Multi-DTB (`AML_`), hỗ trợ:
  - `gxl_p281_1g` (RAM 1GB)
  - `gxl_p281_2g` (RAM 2GB)
  - Bộ nhớ trong: **eMMC** (`sd_emmc_c`) và **NAND** (`mtd_nand`)

## 2. Cấu trúc Boot & Phân vùng (ATV9)
- **Định dạng gói nạp:** Amlogic Upgrade Image v2 (`magic=0x27b51956`, `align=4`, `28 items`, CRC32 bitwise NOT)
- **Bootloader (`U-Boot`):**
  - Dual-Boot SD Card (Armbian/CoreELEC): Dùng U-Boot từ **SlimBOX 9.17 (`2019/09/30`, `832 KB`)** thay cho bản `2020/08/25` để hỗ trợ `aml_autoscript` / `u-boot.ext` ổn định.
  - Kích hoạt boot SD lần đầu: Nhấn giữ nút Reset bên trong cổng **AV** khi cấp nguồn (hoặc lệnh `reboot update`).
- **Kernel (`boot.PARTITION`):**
  - Header v1 (`hdr_ver=1`), System-As-Root (`ramdisk=0`, `second=_aml_dtb`)
  - `cmdline`: `androidboot.dtbo_idx=0 --cmdline root=/dev/mmcblk0p18 buildvariant=userdebug`
- **Verified Boot (`vbmeta.PARTITION`):** `AVB0`, `flags=2` (verification disabled)
- **Phân vùng chính (Sparse `ext4`, `file_type=0xfe`):**
  - `system`: ~`2048 MB` (sau debloat & `resize2fs -M` thu gọn đáng kể)
  - `vendor`: `320 MB` (mở rộng tạm `600 MB` khi nhúng preinstall APK rồi co gọn lại)
  - `product`: `128 MB`
  - `odm`: `128 MB`
- **Swap / ZRAM (`vendor/etc/fstab.*`):** `/dev/block/zram0` (`zramsize=268435456` — `256 MB`)
- **Mã hóa `/data`:** Bản gốc bật `fileencryption=aes-256-xts`; bản custom đã tắt để tăng tốc I/O.

## 3. Phần cứng đặc trưng & Điều khiển
- **Màn hình LED mặt trước (VFD):** Điều khiển qua `LedStatus.apk` (`/product/app/`) và đồng bộ giờ qua NTP (`vn.pool.ntp.org`).
- **Cài đặt phần cứng Amlogic:** `DroidTvSettings.apk`, `droidlogic-res.apk` (HDMI CEC, Dolby/DTS passthrough, RealOutputMode).
- **Remote Bluetooth (Xiaomi Mi Box S / TV Box S 1st–3rd Gen):**
  - Vendor ID: `0x2717` (`Vendor_2717_Product_*.kl` đặt trong `/vendor/usr/keylayout/`)
  - Các Product ID đã khai báo: `2717`, `3144`, `3200`, `32b0`, `32b2`, `32b4`, `32b8`, `32b9`, `32ba`, `32bc`, `32bd`, `32bf`
  - Hỗ trợ tìm kiếm giọng nói qua `Katniss.apk` + `Bluetooth.apk` + `BluetoothRemote.apk`.

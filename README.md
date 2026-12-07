# TX3 Mini (Amlogic S905W) — Custom ATV9 ROM

Dự án xây dựng bản ROM **Android TV 9** tối ưu cho **Tanix TX3 Mini (S905W)**, lấy nền tảng phần cứng từ **DaiVietPDA v3.1**, kết hợp các tinh chỉnh hiệu năng từ **SlimBOX 9.17** & **Aidan's ROM v9**, hỗ trợ **Dual-Boot SD Card** (Armbian / CoreELEC), thay thế launcher mặc định bằng **CleanYourTV 3.6**, và bổ sung hỗ trợ **Remote Bluetooth Mi Box S 4K (3rd Gen)**.

## Tính năng chính

- **Nền tảng phần cứng chuẩn TX3 Mini 2021:** Giữ nguyên Multi-DTB (`gxl_p281_1g` & `gxl_p281_2g`, hỗ trợ cả eMMC & NAND), driver Wi-Fi/BT, LED mặt trước (`LedStatus.apk`).
- **Hỗ trợ Dual-Boot SD Card (Armbian / OS ngoài):** Tùy chọn bootloader mở `aml_autoscript` (tham chiếu từ Stock Android 7 / SlimBOX) để chạy Armbian/CoreELEC trên thẻ SD và ATV9 trên eMMC.
- **Tối ưu từ SlimBOX 9.17 & Aidan's ROM v9:**
  - Tắt mã hóa `/data` (`fileencryption=aes-256-xts`) trong `fstab` giúp tăng tốc độ đọc/ghi và khởi động.
  - Tinh chỉnh `dalvik.vm.*`, ZRAM `256MB`, HDMI CEC, `force_land`, `noise_reduction=0`, `avsync=true`.
  - Gỡ bỏ bloatware, launcher cũ và OTA server đã ngừng hoạt động.
- **Launcher mặc định:** Build trực tiếp từ mã nguồn [blamag999/cleanyourtv (nhánh `custom/launcher-v3.6`)](https://github.com/blamag999/cleanyourtv/tree/custom/launcher-v3.6).
- **Hỗ trợ Remote Bluetooth Mi Box S 4K (3rd Gen):** Tích hợp đầy đủ các file KeyLayout (`Vendor_2717_Product_*.kl`) vào `/vendor/usr/keylayout/`.

## Cấu trúc thư mục

```text
├── .github/workflows/build-rom.yml   # GitHub Actions build & release ROM (chạy thủ công)
├── AGENTS.md                         # Quy tắc làm việc trên repo
├── docs/
│   ├── ANALYSIS.md                   # Báo cáo phân tích kỹ thuật 4 bản ROM tham chiếu
│   ├── BT_REMOTE_MIBOX_S3.md         # Hướng dẫn & cấu hình remote Bluetooth Mi Box S
│   ├── HARDWARE_SPECS.md             # Thông số cấu hình kỹ thuật Tanix TX3 Mini (S905W)
│   └── SD_BOOT_GUIDE.md              # Hướng dẫn Dual-Boot SD Card (Armbian / CoreELEC)
├── extracted/                        # File cấu hình đã tối ưu từ bản ROM build cuối (v1.0)
├── overlays/
│   └── vendor/usr/keylayout/         # KeyLayout cho Xiaomi Mi Box S Bluetooth Remote (Vendor 2717)
├── patches/
│   ├── build_prop_tweaks.json        # Cấu hình tinh chỉnh build.prop (system & vendor)
│   └── debloat_list.txt              # Danh sách APK gỡ bỏ khi build
└── scripts/
    ├── aml_img_tool.py               # Tool Python unpack/repack Amlogic Upgrade Image v2
    └── build_rom.sh                  # Script tự động build ROM trên Ubuntu/GitHub Actions
```

## Cách build & release qua GitHub Actions

1. Cấu hình **Repository Secrets** trên GitHub (Settings $\rightarrow$ Secrets and variables $\rightarrow$ Actions):
   - `BASE_ROM_URL`: Link tải Base ROM DaiVietPDA (Google Drive hoặc direct URL).
   - `EXTRA_APK_URLS` *(tùy chọn)*: Link tải các APK cài sẵn (cách nhau bởi dấu cách).
2. Vào tab **Actions** trên GitHub $\rightarrow$ chọn workflow **Build & Release TX3 Mini ATV9 ROM**.
3. Bấm **Run workflow** và tùy chỉnh tham số nếu cần (`rom_version`, `low_ram_mode`).
4. Workflow sẽ tự động:
   - Build APK CleanYourTV 3.6 từ nhánh `custom/launcher-v3.6`.
   - Tải Base ROM từ `BASE_ROM_URL` (secret hoặc input).
   - Áp dụng debloat, thay launcher, chép keylayout, patch `fstab` & `build.prop`.
   - Đóng gói file `.img.zip` chuẩn Amlogic v2 và phát hành lên **GitHub Releases**.

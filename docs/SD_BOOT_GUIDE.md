# Hướng dẫn Dual-Boot SD Card (Armbian / CoreELEC) trên TX3 Mini (S905W)

Mô hình Dual-Boot:
- **eMMC (bộ nhớ trong):** Chạy Android TV 9 (từ ROM custom `tx3-mini-rom`, dùng U-Boot của SlimBOX 9.17).
- **Thẻ nhớ SD:** Chạy Armbian / CoreELEC / EmuELEC... Khi cắm thẻ SD vào sẽ boot OS trên thẻ; khi rút thẻ ra sẽ tự boot lại Android TV 9 trên eMMC.

## 1. Chuẩn bị thẻ nhớ SD (Ví dụ Armbian `ophub/amlogic-s9xxx-armbian`)
1. Tải bản Armbian cho chip **Amlogic S905W** (`Armbian_*_amlogic_s905w_*.img.gz`).
2. Dùng **Rufus** hoặc **BalenaEtcher** ghi image ra thẻ nhớ MicroSD (khuyến nghị 16GB+ Class 10 / UHS-I).
3. Mở phân vùng `BOOT` (FAT32) trên thẻ SD:
   - Copy/đổi tên `u-boot-s905x-s912` thành **`u-boot.ext`**.
   - Mở `extlinux/extlinux.conf`, kiểm tra dòng `FDT` trỏ đúng DTB TX3 Mini (ví dụ `/dtb/amlogic/meson-gxl-s905w-tx3-mini.dtb` hoặc `meson-gxl-s905w-p281.dtb`).

## 2. Kích hoạt Dual-Boot lần đầu
1. Rút nguồn TX3 Mini, cắm thẻ nhớ SD vào khe thẻ.
2. Dùng que tăm nhấn giữ nút **Reset** nằm sâu bên trong cổng **AV** (nghe tiếng click nhẹ).
3. Vẫn giữ nút Reset, cắm dây nguồn vào box và giữ thêm **5–8 giây** cho đến khi thấy màn hình Armbian/CoreELEC xuất hiện thì thả ra.
4. Từ các lần sau: chỉ cần cắm thẻ SD là máy tự boot Armbian/CoreELEC; rút thẻ SD ra máy tự boot lại Android TV 9 trên eMMC.

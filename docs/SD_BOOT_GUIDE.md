# Dual-Boot SD Card Guide (Armbian / CoreELEC)

- **Layout:** eMMC = ATV9 (SlimBOX U-Boot); SD Card = Armbian/CoreELEC (auto-boots when inserted).
- **SD Prep (Armbian `s905w`):**
  1. Flash image to MicroSD (16GB+ Class 10/UHS-I).
  2. On `BOOT` (FAT32): copy `u-boot-s905x-s912` -> `u-boot.ext`.
  3. In `extlinux/extlinux.conf`: set `FDT /dtb/amlogic/meson-gxl-s905w-tx3-mini.dtb` (or `p281`).
- **First Boot:** Unplug power -> insert SD -> hold Reset button inside **AV port** -> plug power for 5–8s until SD OS boots. Remove SD to return to ATV9.

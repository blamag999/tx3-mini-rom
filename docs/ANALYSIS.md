# ROM Comparison (`TX3 Mini S905W`)

| Item | DaiVietPDA v3.1 (Base) | SlimBOX 9.17 | Stock 7 (`20181210`) | Aidan v9 |
| :--- | :--- | :--- | :--- | :--- |
| **Size / Type** | `1212.6 MB`, v2 (28 items) | `1388.7 MB`, v2 (28 items) | `1331.5 MB`, v2 (19 items) | `1259.9 MB`, v2 (28 items) |
| **Bootloader** | `864K` (`2020/08/25`, AES) | `832K` (`2019/09/30`, AES) | `736K` (`2018/10/08`, AES) | `1305K` (no AES) |
| **DTB** | Multi-DTB `p281_1g`/`2g` | Multi-DTB `p281_1g`/`2g` | Multi-DTB `p281_1g`/`2g` | Single/gz (`61K`) |
| **Boot** | `hdr_v1`, SAR (`mmcblk0p18`) | `hdr_v1`, SAR (`mmcblk0p18`) | `hdr_v0`, ramdisk `1.68M` | `hdr_v1`, SAR (`mmcblk0p18`) |
| **`/data` Encrypt** | Enabled (`aes-256-xts`) | Disabled | Disabled | Enabled (`aes-256-xts`) |
| **Xiaomi `2717` `.kl`** | None | 8 files (`3144`–`32ba`) | None | 8 files (`3144`–`32ba`) |

## Key Decisions
- **Dual-Boot U-Boot:** Use SlimBOX `2019/09/30` (`hdr_v1` + `vbmeta` compatible, supports `aml_autoscript` / `u-boot.ext`). Stock 7 `hdr_v0` risks ATV9 boot failure.
- **Launcher:** Remove stock launchers (`LeanbackLauncher`, `TVLauncher`, `TVRecommendations`, `LauncherCustomizer`, `AppDrawer`); install CleanYourTV 3.6 (`com.gathin.tvhome`) + `privapp-permissions-cleanyourtv.xml` (`WRITE_SECURE_SETTINGS`).
- **BT Remote:** Add `/vendor/usr/keylayout/Vendor_2717_Product_*.kl` for Mi Box S 1st–3rd Gen.

# TX3 Mini Hardware & Firmware Specs

- **SoC / GPU:** Amlogic S905W (4x Cortex-A53, `armeabi-v7a` userland) / Mali-450 MP
- **Board / DTB:** `p281`; Multi-DTB (`AML_`): `gxl_p281_1g`, `gxl_p281_2g`; storage: eMMC (`sd_emmc_c`) & NAND (`mtd_nand`)
- **Package Format:** Amlogic v2 (`magic=0x27b51956`, `align=4`, 28 items, CRC32 bitwise NOT)
- **Boot / AVB:** `boot.PARTITION` `hdr_v1` SAR (`androidboot.dtbo_idx=0 --cmdline root=/dev/mmcblk0p18 buildvariant=userdebug`); `vbmeta` `AVB0` (`flags=2`)
- **Partitions (Sparse `0xfe`):** `system` (`2048M` raw -> shrunk), `vendor` (`320M`, `600M` temp for preinstall), `product` (`128M`), `odm` (`128M`), ZRAM `256M` (`zramsize=268435456`)
- **Hardware Services:** `LedStatus.apk` (VFD clock, `vn.pool.ntp.org`), `DroidTvSettings.apk`, `droidlogic-res.apk` (CEC, Dolby/DTS), `Katniss.apk` + `BluetoothRemote.apk` + `AtvRemoteService.apk`
- **BT Remote (`Vendor_2717`):** `2717`, `3144`, `3200`, `32b0`, `32b2`, `32b4`, `32b8`, `32b9`, `32ba`, `32bc`, `32bd`, `32bf`

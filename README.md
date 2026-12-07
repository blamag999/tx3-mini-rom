# TX3 Mini (S905W) Custom ATV9 ROM

Custom Android TV 9 for Tanix TX3 Mini (`p281`): **DaiVietPDA v3.1** base + **SlimBOX 9.17** & **Aidan v9** optimizations + **Dual-Boot SD** (Armbian/CoreELEC) + **CleanYourTV 3.6** + **Mi Box S (3rd Gen) BT Remote**.

## Structure
- `.github/workflows/build-rom.yml` — Modular CI (`build-launcher` -> `build-rom` -> `release`)
- `AGENTS.md` — Repo rules & constraints
- `docs/` — [ANALYSIS.md](docs/ANALYSIS.md), [HARDWARE_SPECS.md](docs/HARDWARE_SPECS.md), [SD_BOOT_GUIDE.md](docs/SD_BOOT_GUIDE.md), [BT_REMOTE_MIBOX_S3.md](docs/BT_REMOTE_MIBOX_S3.md)
- `extracted/` — Final optimized ROM configs (`v1.0`)
- `overlays/` — `CleanYourTV` privapp XML, `hosts`, `init.tx3_opt.rc`, Xiaomi `Vendor_2717` `.kl`
- `patches/` — `build_prop_tweaks.json`, `debloat_list.txt`
- `scripts/` — `aml_img_tool.py`, `apply_patches.py`, `build_rom.sh`

## Build (GitHub Actions)
1. Set Secrets: `BASE_ROM_URL`, `DUALBOOT_ROM_URL`, `EXTRA_APK_URLS`.
2. **Actions** -> **Build & Release TX3 Mini ATV9 ROM** -> **Run workflow** (`rom_version`, `low_ram_mode`).
3. Output: `.img.zip` + `.sha256` on **GitHub Releases**.

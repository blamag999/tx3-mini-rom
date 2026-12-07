# Repo Rules (`tx3-mini-rom`)

- **Review First:** Evaluate partition, bootloader, and app changes before triggering ROM builds.
- **Secrets Only for URLs:** Never hardcode Google Drive, Yandex Disk, or private URLs in code, docs, or git history. Use GitHub Secrets (`BASE_ROM_URL`, `DUALBOOT_ROM_URL`, `EXTRA_APK_URLS`) or `workflow_dispatch` inputs.
- **No Large Binaries in Git:** Keep `.img`, `.zip`, `.apk` (>100 MB) out of Git; publish outputs via GitHub Releases.
- **32-bit ABI Only:** TX3 Mini ATV9 is `armeabi-v7a`. Prebundled APKs must include `armeabi-v7a` (reject `arm64-v8a`-only APKs).
- **SELinux & `ext4`:** Convert sparse via `simg2img`, loop-mount, preserve contexts, and set `security.selinux` (`setfattr`) on added files (`.apk`, `.xml`, `.kl`, `.rc`, `hosts`).
- **`priv-app` Whitelist:** Any `/system/priv-app/` APK using privileged permissions (e.g. `WRITE_SECURE_SETTINGS`) requires `/system/etc/permissions/*.xml`.
- **Removable Preinstalls:** Put user-removable APKs in `/vendor/preinstall/` and install once at boot via `pm install -r`.
- **Amlogic v2 Pack:** Use `scripts/aml_img_tool.py` to update `VERIFY` SHA1 and CRC32.
- **Modular CI & Release:** Split `.github/workflows/build-rom.yml` into `build-launcher` -> `build-rom` -> `release` for **Re-run failed jobs**. Release `.img.zip` + `.sha256` only (no standalone APKs).
- **Token-Optimized Docs:** Keep `AGENTS.md`, `README.md`, and `docs/*` concise (tables/bullets, zero fluff, no duplicate prose) to minimize token usage.

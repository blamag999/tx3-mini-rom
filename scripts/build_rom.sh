#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_DIR="${WORK_DIR:-/tmp/tx3_rom_build}"
OUT_DIR="${OUT_DIR:-$REPO_ROOT/dist}"

BASE_GDRIVE_ID="${BASE_GDRIVE_ID:-10Cw4qx4wpArv-1jOUwWrqQVev6Ins2-a}"
BASE_ROM_URL="${BASE_ROM_URL:-}"
DUALBOOT_ROM_URL="${DUALBOOT_ROM_URL:-https://disk.yandex.ru/d/y_bNt_mObfUcOg/sbx_tx3mini_9012p_atv_9_21.zip}"
EXTRA_APK_URLS="${EXTRA_APK_URLS:-https://drive.google.com/file/d/1bUw9OtaZZKkJnTsDMx2n0-tpgeCOLweO/view?usp=sharing}"
LAUNCHER_APK="${LAUNCHER_APK:-}"
ROM_VERSION="${ROM_VERSION:-v1.0}"
LOW_RAM_MODE="${LOW_RAM_MODE:-false}"

download_rom_file() {
    local url="$1"
    local dest_img="$2"
    local tmp_dl="$WORK_DIR/dl_$(basename "$dest_img")"

    if [[ "$url" =~ ^https?://disk\.yandex\.ru/d/([^/]+)/(.+)$ ]]; then
        local pub_url="https://disk.yandex.ru/d/${BASH_REMATCH[1]}"
        local ypath="/${BASH_REMATCH[2]}"
        local href
        href=$(python3 -c "
import json, sys, urllib.parse, urllib.request
api = 'https://cloud-api.yandex.net/v1/disk/public/resources/download?' + urllib.parse.urlencode({'public_key': sys.argv[1], 'path': sys.argv[2]})
with urllib.request.urlopen(api) as r:
    print(json.load(r)['href'])
" "$pub_url" "$ypath")
        curl -L --fail -o "$tmp_dl" "$href"
    elif [[ "$url" =~ ^https?://disk\.yandex\.ru/d/([^/?]+)$ ]]; then
        local href
        href=$(python3 -c "
import json, sys, urllib.parse, urllib.request
api = 'https://cloud-api.yandex.net/v1/disk/public/resources/download?' + urllib.parse.urlencode({'public_key': sys.argv[1]})
with urllib.request.urlopen(api) as r:
    print(json.load(r)['href'])
" "$url")
        curl -L --fail -o "$tmp_dl" "$href"
    elif [[ "$url" =~ ^gdrive://(.+)$ ]]; then
        echo ">>> Downloading from Google Drive (${BASH_REMATCH[1]})..."
        gdown "${BASH_REMATCH[1]}" -O "$tmp_dl"
    elif [[ "$url" =~ drive\.google\.com ]]; then
        gdown "$url" -O "$tmp_dl"
    else
        curl -L --fail -o "$tmp_dl" "$url"
    fi

    # Extract if downloaded file is a .zip archive
    if file "$tmp_dl" | grep -qi "Zip archive"; then
        local unzip_dir="$WORK_DIR/unzip_$(basename "$dest_img")"
        mkdir -p "$unzip_dir"
        unzip -o "$tmp_dl" -d "$unzip_dir"
        rm -f "$tmp_dl"
        local found_img
        found_img=$(find "$unzip_dir" -type f -iname '*.img' | head -n 1)
        if [[ -z "$found_img" ]]; then
            echo "Error: No .img found inside downloaded zip from $url" >&2
            exit 1
        fi
        mv "$found_img" "$dest_img"
        rm -rf "$unzip_dir"
    else
        mv "$tmp_dl" "$dest_img"
    fi
}

rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR/unpacked" "$WORK_DIR/mnt_system" "$WORK_DIR/mnt_vendor" "$WORK_DIR/mnt_product" "$OUT_DIR"

BASE_IMG="$WORK_DIR/base_daivietpda.img"
if [[ -n "$BASE_ROM_URL" ]]; then
    echo ">>> Downloading Base ROM from custom URL..."
    download_rom_file "$BASE_ROM_URL" "$BASE_IMG"
else
    download_rom_file "gdrive://$BASE_GDRIVE_ID" "$BASE_IMG"
fi

echo ">>> Unpacking Amlogic Upgrade Image..."
python3 "$REPO_ROOT/scripts/aml_img_tool.py" unpack "$BASE_IMG" "$WORK_DIR/unpacked"
rm -f "$BASE_IMG"

UNPACKED="$WORK_DIR/unpacked"

if [[ -n "$DUALBOOT_ROM_URL" ]]; then
    echo ">>> Downloading Dual-Boot reference ROM (SlimBOX) for U-Boot replacement..."
    DB_IMG="$WORK_DIR/dualboot_ref.img"
    mkdir -p "$WORK_DIR/unpacked_db"
    download_rom_file "$DUALBOOT_ROM_URL" "$DB_IMG"
    python3 "$REPO_ROOT/scripts/aml_img_tool.py" unpack "$DB_IMG" "$WORK_DIR/unpacked_db"
    rm -f "$DB_IMG"
    for f in bootloader.PARTITION DDR.USB UBOOT.USB aml_sdc_burn.UBOOT; do
        if [[ -f "$WORK_DIR/unpacked_db/$f" ]]; then
            cp "$WORK_DIR/unpacked_db/$f" "$UNPACKED/$f"
            echo ">>> Replaced $f from Dual-Boot reference ROM"
        fi
    done
    rm -rf "$WORK_DIR/unpacked_db"
fi

convert_and_mount() {
    local part="$1"
    local mnt="$2"
    local simg="$UNPACKED/${part}.PARTITION"
    local rimg="$WORK_DIR/${part}.raw.img"
    simg2img "$simg" "$rimg"
    e2fsck -f -y "$rimg" || true
    # Ensure enough free space for CleanYourTV APK / keylayouts before mounting
    if [[ "$part" == "vendor" ]]; then
        resize2fs "$rimg" 600M || true
    fi
    sudo mount -o loop,rw "$rimg" "$mnt"
}

cleanup_mounts() {
    for mnt in "$WORK_DIR/mnt_system" "$WORK_DIR/mnt_vendor" "$WORK_DIR/mnt_product"; do
        if mountpoint -q "$mnt"; then
            sudo umount "$mnt" || true
        fi
    done
}
trap cleanup_mounts EXIT

convert_and_mount "system" "$WORK_DIR/mnt_system"
convert_and_mount "vendor" "$WORK_DIR/mnt_vendor"
convert_and_mount "product" "$WORK_DIR/mnt_product"

echo ">>> Applying debloat, fstab, and build.prop patches..."
sudo python3 "$REPO_ROOT/scripts/apply_patches.py" \
    --system "$WORK_DIR/mnt_system" \
    --vendor "$WORK_DIR/mnt_vendor" \
    --product "$WORK_DIR/mnt_product" \
    --tweaks "$REPO_ROOT/patches/build_prop_tweaks.json" \
    --debloat "$REPO_ROOT/patches/debloat_list.txt" \
    --low-ram "$LOW_RAM_MODE"

# Install CleanYourTV 3.6 APK into system/priv-app + privapp-permissions whitelist
SYS_ROOT="$WORK_DIR/mnt_system/system"
if [[ ! -d "$SYS_ROOT/priv-app" ]]; then
    SYS_ROOT="$WORK_DIR/mnt_system"
fi

if [[ -n "$LAUNCHER_APK" && -f "$LAUNCHER_APK" ]]; then
    TARGET_APP_DIR="$SYS_ROOT/priv-app/CleanYourTV"
    sudo mkdir -p "$TARGET_APP_DIR"
    sudo cp "$LAUNCHER_APK" "$TARGET_APP_DIR/CleanYourTV.apk"
    sudo chmod 0755 "$TARGET_APP_DIR"
    sudo chmod 0644 "$TARGET_APP_DIR/CleanYourTV.apk"
    sudo setfattr -n security.selinux -v "u:object_r:system_file:s0" "$TARGET_APP_DIR" "$TARGET_APP_DIR/CleanYourTV.apk" || true
    echo ">>> Installed CleanYourTV.apk to $TARGET_APP_DIR"
fi

# Install CleanYourTV privapp-permissions whitelist
PERM_DIR="$SYS_ROOT/etc/permissions"
if [[ -d "$PERM_DIR" ]]; then
    sudo cp "$REPO_ROOT/overlays/system/etc/permissions/privapp-permissions-cleanyourtv.xml" \
        "$PERM_DIR/privapp-permissions-cleanyourtv.xml"
    sudo chmod 0644 "$PERM_DIR/privapp-permissions-cleanyourtv.xml"
    sudo setfattr -n security.selinux -v "u:object_r:system_file:s0" "$PERM_DIR/privapp-permissions-cleanyourtv.xml" || true
    echo ">>> Installed privapp-permissions-cleanyourtv.xml"
fi

# Install ad-blocking & telemetry hosts file
HOSTS_DEST="$SYS_ROOT/etc/hosts"
HOSTS_CTX="u:object_r:system_file:s0"
if [[ -f "$HOSTS_DEST" ]]; then
    HOSTS_CTX=$(getfattr -n security.selinux --only-values "$HOSTS_DEST" 2>/dev/null | tr -d '\0' || echo "u:object_r:system_file:s0")
fi
sudo cp "$REPO_ROOT/overlays/system/etc/hosts" "$HOSTS_DEST"
sudo chmod 0644 "$HOSTS_DEST"
sudo setfattr -n security.selinux -v "$HOSTS_CTX" "$HOSTS_DEST" || true
echo ">>> Installed custom /system/etc/hosts"

# Install Xiaomi Mi Box S Bluetooth Remote KeyLayouts (Vendor_2717)
KL_DIR="$WORK_DIR/mnt_vendor/usr/keylayout"
SAMPLE_KL=$(find "$KL_DIR" -maxdepth 1 -name '*.kl' | head -n 1 || true)
KL_CTX="u:object_r:vendor_file:s0"
if [[ -n "$SAMPLE_KL" ]]; then
    KL_CTX=$(getfattr -n security.selinux --only-values "$SAMPLE_KL" 2>/dev/null | tr -d '\0' || echo "u:object_r:vendor_file:s0")
fi

SRC_KL="$REPO_ROOT/overlays/vendor/usr/keylayout/Vendor_2717_xiaomi_bt.kl"
while IFS= read -r pid; do
    pid="${pid%%#*}"
    pid="$(echo "$pid" | xargs)"
    [[ -z "$pid" ]] && continue
    dest="$KL_DIR/Vendor_2717_Product_${pid}.kl"
    sudo cp "$SRC_KL" "$dest"
    sudo chmod 0644 "$dest"
    sudo setfattr -n security.selinux -v "$KL_CTX" "$dest" || true
done < "$REPO_ROOT/overlays/vendor/usr/keylayout/product_ids.txt"
echo ">>> Installed Xiaomi Mi Box S Bluetooth Remote keylayouts"

# Install boot-time I/O and animation optimization init script
INIT_DIR="$WORK_DIR/mnt_vendor/etc/init"
SAMPLE_RC=$(find "$INIT_DIR" -maxdepth 1 -name '*.rc' | head -n 1 || true)
RC_CTX="u:object_r:vendor_configs_file:s0"
if [[ -n "$SAMPLE_RC" ]]; then
    RC_CTX=$(getfattr -n security.selinux --only-values "$SAMPLE_RC" 2>/dev/null | tr -d '\0' || echo "u:object_r:vendor_configs_file:s0")
fi
sudo cp "$REPO_ROOT/overlays/vendor/etc/init/init.tx3_opt.rc" "$INIT_DIR/init.tx3_opt.rc"
sudo chmod 0644 "$INIT_DIR/init.tx3_opt.rc"
sudo setfattr -n security.selinux -v "$RC_CTX" "$INIT_DIR/init.tx3_opt.rc" || true
echo ">>> Installed init.tx3_opt.rc"

# Install optional user-removable preinstall APKs into /vendor/preinstall
if [[ -n "$EXTRA_APK_URLS" ]]; then
    PRE_DIR="$WORK_DIR/mnt_vendor/preinstall"
    sudo mkdir -p "$PRE_DIR"
    sudo chmod 0755 "$PRE_DIR"
    sudo setfattr -n security.selinux -v "u:object_r:vendor_file:s0" "$PRE_DIR" || true
    idx=1
    for url in $EXTRA_APK_URLS; do
        dl_apk="$WORK_DIR/extra_${idx}.apk"
        if [[ "$url" =~ drive\.google\.com ]]; then
            gdown "$url" -O "$dl_apk"
        else
            curl -L --fail -o "$dl_apk" "$url"
        fi
        sudo cp "$dl_apk" "$PRE_DIR/app_${idx}.apk"
        sudo chmod 0644 "$PRE_DIR/app_${idx}.apk"
        sudo setfattr -n security.selinux -v "u:object_r:vendor_file:s0" "$PRE_DIR/app_${idx}.apk" || true
        rm -f "$dl_apk"
        echo ">>> Added preinstall APK #$idx from $url"
        idx=$((idx + 1))
    done
fi

sync
cleanup_mounts

for part in system vendor product; do
    rimg="$WORK_DIR/${part}.raw.img"
    simg="$UNPACKED/${part}.PARTITION"
    e2fsck -f -y "$rimg" || true
    resize2fs -M "$rimg" || true
    img2simg "$rimg" "$simg"
    rm -f "$rimg"
done

OUT_IMG="$OUT_DIR/TX3Mini-ATV9-Custom-${ROM_VERSION}.img"
echo ">>> Repacking final Amlogic image: $OUT_IMG"
python3 "$REPO_ROOT/scripts/aml_img_tool.py" pack "$UNPACKED" "$OUT_IMG"

(cd "$OUT_DIR" && sha256sum "$(basename "$OUT_IMG")" > "$(basename "$OUT_IMG").sha256")
echo ">>> Build completed successfully: $OUT_IMG"

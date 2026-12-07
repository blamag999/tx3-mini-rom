#!/usr/bin/env python3
"""Apply build.prop tweaks, fstab decryption, and debloat rules to mounted partitions."""

import argparse
import json
import os
import re
import shutil


def patch_prop_file(prop_path: str, updates: dict[str, str]) -> None:
    """Update or append properties in a build.prop file."""
    if not os.path.exists(prop_path):
        print(f"Warning: {prop_path} not found, skipping.")
        return

    with open(prop_path, "r", encoding="utf-8", errors="replace") as f:
        lines = f.read().splitlines()

    remaining = dict(updates)
    new_lines = []
    for line in lines:
        stripped = line.strip()
        if stripped and not stripped.startswith("#") and "=" in stripped:
            key = stripped.split("=", 1)[0]
            if key in remaining:
                val = remaining.pop(key)
                if val != "":
                    new_lines.append(f"{key}={val}")
                continue
        new_lines.append(line)

    if remaining:
        new_lines.append("")
        new_lines.append("# Custom TX3 Mini ATV9 optimizations")
        for key, val in remaining.items():
            if val != "":
                new_lines.append(f"{key}={val}")

    with open(prop_path, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(new_lines) + "\n")
    print(f"Patched {prop_path}")


def patch_fstab_files(vendor_dir: str) -> None:
    """Disable forced fileencryption on /data in vendor fstab files."""
    etc_dir = os.path.join(vendor_dir, "etc")
    if not os.path.isdir(etc_dir):
        return

    for fname in os.listdir(etc_dir):
        if fname.startswith("fstab."):
            fpath = os.path.join(etc_dir, fname)
            with open(fpath, "r", encoding="utf-8", errors="replace") as f:
                content = f.read()
            updated = re.sub(r",?fileencryption=[^,\s]+", "", content)
            if updated != content:
                with open(fpath, "w", encoding="utf-8", newline="\n") as f:
                    f.write(updated)
                print(f"Disabled fileencryption in {fpath}")


def debloat_partitions(roots: list[str], debloat_file: str) -> None:
    """Remove unwanted APKs and their containing app directories."""
    with open(debloat_file, "r", encoding="utf-8") as f:
        targets = {
            line.strip()
            for line in f
            if line.strip() and not line.strip().startswith("#")
        }

    for root in roots:
        if not os.path.isdir(root):
            continue
        for sub in ("app", "priv-app", "preload", "preinstall"):
            app_root = os.path.join(root, sub)
            if not os.path.isdir(app_root):
                continue
            for dirpath, _, filenames in os.walk(app_root, topdown=False):
                for fn in filenames:
                    if fn in targets:
                        full = os.path.join(dirpath, fn)
                        if dirpath == app_root:
                            os.remove(full)
                            print(f"Removed APK: {full}")
                        else:
                            shutil.rmtree(dirpath, ignore_errors=True)
                            print(f"Removed app dir: {dirpath}")
                        break


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--system", required=True)
    parser.add_argument("--vendor", required=True)
    parser.add_argument("--product", required=True)
    parser.add_argument("--tweaks", required=True)
    parser.add_argument("--debloat", required=True)
    parser.add_argument("--low-ram", default="false", choices=["true", "false"])
    args = parser.parse_args()

    with open(args.tweaks, "r", encoding="utf-8") as f:
        tweaks = json.load(f)

    vendor_tweaks = dict(tweaks.get("vendor", {}))
    vendor_tweaks["ro.config.low_ram"] = args.low_ram

    patch_prop_file(os.path.join(args.system, "system", "build.prop"), tweaks.get("system", {}))
    # Fallback if system is mounted without extra /system prefix
    if not os.path.exists(os.path.join(args.system, "system", "build.prop")):
        patch_prop_file(os.path.join(args.system, "build.prop"), tweaks.get("system", {}))

    patch_prop_file(os.path.join(args.vendor, "build.prop"), vendor_tweaks)
    patch_fstab_files(args.vendor)

    sys_root = os.path.join(args.system, "system") if os.path.isdir(os.path.join(args.system, "system", "priv-app")) else args.system
    debloat_partitions([sys_root, args.vendor, args.product], args.debloat)


if __name__ == "__main__":
    main()

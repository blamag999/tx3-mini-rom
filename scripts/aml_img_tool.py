#!/usr/bin/env python3
"""Unpack and repack Amlogic Upgrade Image v2 (.img) files."""

import argparse
import hashlib
import json
import os
import struct
import zlib

MAGIC = 0x27B51956
HEADER_SIZE = 64
ITEM_SIZE_V2 = 576
CHUNK_SIZE = 16 * 1024 * 1024


def calc_aml_crc32(path: str) -> int:
    """Compute Amlogic CRC32 over file[4:] (bitwise NOT of standard zlib.crc32)."""
    crc = 0
    with open(path, "rb") as f:
        f.seek(4)
        while True:
            buf = f.read(CHUNK_SIZE)
            if not buf:
                break
            crc = zlib.crc32(buf, crc)
    return (~crc) & 0xFFFFFFFF


def sha1_file(path: str) -> str:
    """Compute SHA1 hex digest of a file."""
    h = hashlib.sha1()
    with open(path, "rb") as f:
        while True:
            buf = f.read(CHUNK_SIZE)
            if not buf:
                break
            h.update(buf)
    return h.hexdigest()


def is_sparse_file(path: str) -> bool:
    """Check if a file starts with Android sparse image magic."""
    with open(path, "rb") as f:
        return f.read(4) == b"\x3a\xff\x26\xed"


def unpack_image(img_path: str, out_dir: str) -> None:
    """Unpack an Amlogic v2 .img into out_dir with manifest.json."""
    os.makedirs(out_dir, exist_ok=True)
    with open(img_path, "rb") as f:
        hdr = f.read(HEADER_SIZE)
        crc, ver, magic, img_size, align, count = struct.unpack("<IIIQII", hdr[:28])
        if magic != MAGIC or ver != 2:
            raise ValueError(f"Unsupported image format: magic={magic:#x}, version={ver}")

        items = []
        for idx in range(count):
            raw_item = f.read(ITEM_SIZE_V2)
            item_id = struct.unpack("<Q", raw_item[0:8])[0]
            file_type = struct.unpack("<I", raw_item[8:12])[0]
            off, sz = struct.unpack("<QQ", raw_item[16:32])
            itype = raw_item[32:288].split(b"\x00")[0].decode("ascii", "ignore")
            name = raw_item[288:544].split(b"\x00")[0].decode("ascii", "ignore")
            tail = raw_item[544:576]

            filename = f"{name}.{itype}"
            out_file = os.path.join(out_dir, filename)
            items.append({
                "id": item_id,
                "file_type": file_type,
                "itype": itype,
                "name": name,
                "filename": filename,
                "tail_hex": tail.hex(),
            })

            pos_save = f.tell()
            f.seek(off)
            with open(out_file, "wb") as out_f:
                rem = sz
                while rem > 0:
                    buf = f.read(min(CHUNK_SIZE, rem))
                    if not buf:
                        break
                    out_f.write(buf)
                    rem -= len(buf)
            f.seek(pos_save)

    manifest = {
        "version": ver,
        "align": align,
        "header_tail_hex": hdr[28:64].hex(),
        "items": items,
    }
    with open(os.path.join(out_dir, "manifest.json"), "w", encoding="utf-8") as mf:
        json.dump(manifest, mf, indent=2)
    print(f"Unpacked {count} items to {out_dir}")


def pack_image(in_dir: str, out_img: str) -> None:
    """Repack an unpacked Amlogic v2 directory into out_img."""
    with open(os.path.join(in_dir, "manifest.json"), "r", encoding="utf-8") as mf:
        manifest = json.load(mf)

    ver = manifest["version"]
    align = manifest["align"]
    header_tail = bytes.fromhex(manifest["header_tail_hex"])
    items = manifest["items"]
    count = len(items)

    # Refresh VERIFY sha1sum files for every PARTITION item
    part_files = {
        it["name"]: os.path.join(in_dir, it["filename"])
        for it in items
        if it["itype"] == "PARTITION"
    }
    for it in items:
        if it["itype"] == "VERIFY" and it["name"] in part_files:
            digest = sha1_file(part_files[it["name"]])
            vpath = os.path.join(in_dir, it["filename"])
            with open(vpath, "wb") as vf:
                vf.write(f"sha1sum {digest}".encode("ascii"))

    data_offset = HEADER_SIZE + count * ITEM_SIZE_V2
    cur_offset = data_offset

    with open(out_img, "wb") as out_f:
        # Reserve header + item table space
        out_f.write(b"\x00" * data_offset)
        item_records = []

        for it in items:
            fpath = os.path.join(in_dir, it["filename"])
            sz = os.path.getsize(fpath)

            # Align offset
            pad = (align - (cur_offset % align)) % align
            if pad:
                out_f.write(b"\x00" * pad)
                cur_offset += pad

            item_off = cur_offset
            with open(fpath, "rb") as inf:
                while True:
                    buf = inf.read(CHUNK_SIZE)
                    if not buf:
                        break
                    out_f.write(buf)
                    cur_offset += len(buf)

            ftype = 0xFE if (it["itype"] == "PARTITION" and is_sparse_file(fpath)) else it["file_type"]
            if it["itype"] == "PARTITION" and not is_sparse_file(fpath):
                ftype = 0

            rec = bytearray(ITEM_SIZE_V2)
            struct.pack_into("<QI", rec, 0, it["id"], ftype)
            struct.pack_into("<QQ", rec, 16, item_off, sz)
            itype_b = it["itype"].encode("ascii")[:255]
            name_b = it["name"].encode("ascii")[:255]
            rec[32 : 32 + len(itype_b)] = itype_b
            rec[288 : 288 + len(name_b)] = name_b
            tail_b = bytes.fromhex(it["tail_hex"])
            rec[544 : 544 + len(tail_b)] = tail_b
            item_records.append(bytes(rec))

        total_size = cur_offset
        hdr = bytearray(HEADER_SIZE)
        struct.pack_into("<IIIQII", hdr, 0, 0, ver, MAGIC, total_size, align, count)
        hdr[28:64] = header_tail

        out_f.seek(0)
        out_f.write(hdr)
        for rec in item_records:
            out_f.write(rec)

    crc = calc_aml_crc32(out_img)
    with open(out_img, "r+b") as out_f:
        out_f.seek(0)
        out_f.write(struct.pack("<I", crc))

    print(f"Packed {out_img} ({total_size} bytes, CRC32={crc:#010x})")


def main() -> None:
    parser = argparse.ArgumentParser(description="Amlogic Upgrade Image v2 unpack/pack tool")
    sub = parser.add_subparsers(dest="cmd", required=True)

    p_un = sub.add_parser("unpack")
    p_un.add_argument("img")
    p_un.add_argument("out_dir")

    p_pk = sub.add_parser("pack")
    p_pk.add_argument("in_dir")
    p_pk.add_argument("out_img")

    args = parser.parse_args()
    if args.cmd == "unpack":
        unpack_image(args.img, args.out_dir)
    else:
        pack_image(args.in_dir, args.out_img)


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""
Creates silent versions of Life is Strange music PCK files.
Each .stm.pck gets a matching .stm.pck.silent with identical size and structure,
but all WEM audio data replaced with a valid silent PCM WAV.
"""

import struct
import sys
import os

# Minimal valid RIFF/PCM WAV: 2ch, 44100Hz, 16-bit, 0 samples = 44 bytes
SILENT_WEM = (
    b'RIFF' + struct.pack('<I', 36) +
    b'WAVE' +
    b'fmt ' + struct.pack('<I', 16) +
    struct.pack('<HHIIHH', 1, 2, 44100, 176400, 4, 16) +
    b'data' + struct.pack('<I', 0)
)

def patch_pck(src_path, dst_path):
    print(f"  Reading {os.path.basename(src_path)} ({os.path.getsize(src_path) // 1024 // 1024} MB)...")
    with open(src_path, 'rb') as f:
        data = bytearray(f.read())

    if data[:4] != b'AKPK':
        print(f"  ERROR: not an AKPK file, skipping")
        return False

    ext_count = struct.unpack_from('<I', data, 52)[0]
    print(f"  Silencing {ext_count} WEM entries...")

    for i in range(ext_count):
        off = 56 + i * 20
        _wem_id, _block_align, filesize, start_block, _lang_id = struct.unpack_from('<IIIII', data, off)

        if start_block + filesize > len(data):
            print(f"  WARN: entry {i} out of bounds, skipping")
            continue

        if filesize >= len(SILENT_WEM):
            data[start_block:start_block + len(SILENT_WEM)] = SILENT_WEM
            data[start_block + len(SILENT_WEM):start_block + filesize] = bytes(filesize - len(SILENT_WEM))
        else:
            data[start_block:start_block + filesize] = bytes(filesize)

    print(f"  Writing {os.path.basename(dst_path)}...")
    with open(dst_path, 'wb') as f:
        f.write(data)

    return True

def main():
    script_dir = os.path.dirname(os.path.abspath(__file__))
    files_list = os.path.join(script_dir, 'music_files.txt')

    if not os.path.exists(files_list):
        print(f"ERROR: music_files.txt not found in {script_dir}")
        sys.exit(1)

    with open(files_list) as f:
        paths = [line.strip() for line in f if line.strip() and not line.startswith('#')]

    done = 0
    skipped = 0
    for pck in paths:
        silent = pck + '.silent'

        if os.path.exists(silent):
            print(f"SKIP (already exists): {os.path.basename(silent)}")
            skipped += 1
            continue

        if not os.path.exists(pck):
            original = pck + '.original'
            if os.path.exists(original):
                pck = original
            else:
                print(f"WARN (not found): {pck}")
                skipped += 1
                continue

        if patch_pck(pck, silent):
            done += 1

    print(f"\nDone. Created: {done}  Skipped: {skipped}")

if __name__ == '__main__':
    main()

# CLAUDE.md — no-copyright-music mod

This document covers everything needed to understand, maintain, and extend the no-copyright-music mod for Life is Strange (Linux/Feral Interactive port).

---

## What this mod does

Replaces copyrighted licensed music tracks in Life is Strange with valid silent audio files. The replacements are byte-for-byte the same size as the originals so Wwise streaming behavior and loading times are unaffected. The mod is fully togglable — originals are never deleted.

---

## Platform

**Linux only — Feral Interactive Steam port.**

Game root: `/home/nyx/.steam/steam/steamapps/common/Life Is Strange/`
Game data: `share/data/lifeisstrangegame/` (14 GB)

The Feral port uses a VFS layer (`share/vfs-config.xml`) that maps `C:\FeralNativeRoot` → `/`. The actual game data lives under `share/data/lifeisstrangegame/`, not in the Steam root.

---

## Audio system: Audiokinetic Wwise

Life is Strange uses Wwise for all audio. Relevant file types:

### `.stm.pck` — Wwise Streaming Packages (AKPK format)
These are the containers this mod targets. Each file holds multiple WEM audio entries.

**AKPK binary layout:**
- Bytes 0–3: magic `AKPK`
- Offset 52 (4 bytes, little-endian uint32): number of WEM entries in the "ext" block
- Offset 56+: TOC entries, 20 bytes each:
  ```
  wem_id      (4 bytes, uint32) — Wwise audio ID
  block_align (4 bytes, uint32) — streaming block alignment
  filesize    (4 bytes, uint32) — size of WEM data in bytes
  start_block (4 bytes, uint32) — ABSOLUTE byte offset of WEM data in this file
  lang_id     (4 bytes, uint32) — language ID (0 = SFX/music)
  ```
- `start_block` is a direct byte offset, NOT a block-multiplied value.

### `.wem` — Wwise Encoded Media
RIFF/WAVE containers using Wwise's custom Vorbis codec (format tag `0xFFFF`). Standard ffmpeg cannot decode these — use `vgmstream-cli` instead.

### `.bnk` — Wwise Sound Banks
Contain event/metadata and sometimes embedded WEM audio. This mod does NOT touch BNK files.

---

## File locations

**Episode 1** music: `share/data/lifeisstrangegame/wwiseaudio/pc/e1_music.stm.pck`

**Episodes 2–5** music: `share/data/lifeisstrangegame/build/pcconsole/dlc/episodeXX/lifeisstrangegame/wwiseaudio/pc/`

**NOT targeted** (untouched by this mod):
- `gen_menu.stm.pck` — main menu music (original score, no licensed content confirmed)
- `gen_menu_ambiance_e*.stm.pck` — episode menu ambient tracks (original score)
- All `.bnk` files — sound bank metadata

The full list of targeted files is in `music_files.txt`.

---

## How the patcher works (`patch.py`)

1. Reads each `.stm.pck` into memory as a `bytearray`
2. Parses the AKPK TOC at offset 52/56 to find every WEM entry
3. For each WEM, overwrites its data region (`data[start_block:start_block+filesize]`) with:
   - A 44-byte minimal valid RIFF/PCM WAV (2ch, 44100Hz, 16-bit, 0 samples)
   - Zero bytes to pad out to exactly `filesize` bytes
4. Writes the result to `<original>.silent` — AKPK header/TOC untouched, file size identical

The silent WEM is valid PCM (format tag `0x0001`) — Wwise decodes it and outputs silence. The size match ensures disk read times are identical to the original.

**Silent WEM bytes (44 bytes):**
```
52 49 46 46 24 00 00 00  RIFF....
57 41 56 45 66 6D 74 20  WAVEfmt 
10 00 00 00 01 00 02 00  ........
44 AC 00 00 10 B1 02 00  D.......
04 00 10 00 64 61 74 61  ....data
00 00 00 00              ....
```

---

## Toggle mechanism

Three file states per PCK:

| State | Files present |
|---|---|
| Mod OFF (fresh) | `foo.stm.pck` (original) |
| After first install | `foo.stm.pck` (silent), `foo.stm.pck.original` |
| After uninstall | `foo.stm.pck` (original), `foo.stm.pck.silent` |

- **install.sh**: if `.silent` doesn't exist, runs `patch.py` first (one-time, ~30s). Then renames: original → `.original`, `.silent` → active.
- **uninstall.sh**: renames active → `.silent`, `.original` → active.

Toggling after first install is instant (renames only, no I/O). Disk overhead: ~872 MB for the `.silent` copies.

---

## Identified licensed tracks

See `SONGS.md` for the full identification log with WEM IDs.

Identified via: WEM extraction from AKPK → `vgmstream-cli` decode → WAV → `fpcalc` chromaprint fingerprint → AcoustID API lookup (`K4tb2q_iAAo` key from AcoustID docs).

**Major licensed songs:**

| Song | Artist | Episodes |
|---|---|---|
| To All of You | Syd Matters | E1, E5 |
| Obstacles | Syd Matters | E1, E5 |
| Crosses | José González | E1, E2 |
| Main Street | Angus & Julia Stone | E1, E3 |
| Piano Fire | Sparklehorse | E1, E3, E4 |
| Mt. Washington | Local Natives | E2 |
| Something Good | alt-J | E2 |
| Lua | Bright Eyes | E3, E4 |
| In My Mind | Amanda Palmer & Brian Viglione | E4 |
| Sense of Me | Mud Flow | E5 |
| Crazy Like Me | David Tobin, Jeffery Scott Meegan, Tim Garland | E5 |

Production library tracks are also silenced (they share packages with the above).

The original Jonathan Morali score is in separate banks and is unaffected.

---

## Adding tracks / updating music_files.txt

To fingerprint a PCK you haven't identified yet:

```python
import struct, subprocess, os, json, requests

PCK = "/path/to/file.stm.pck"
with open(PCK, "rb") as f:
    data = f.read()

ext_count = struct.unpack_from('<I', data, 52)[0]
for i in range(ext_count):
    off = 56 + i * 20
    wem_id, _, filesize, start_block, _ = struct.unpack_from('<IIIII', data, off)
    wem_data = data[start_block:start_block + filesize]

    wem_path = f"/tmp/{wem_id:08x}.wem"
    wav_path = f"/tmp/{wem_id:08x}.wav"
    with open(wem_path, "wb") as f:
        f.write(wem_data)

    subprocess.run(["vgmstream-cli", "-i", "-o", wav_path, wem_path], capture_output=True)
    os.unlink(wem_path)

    r = subprocess.run(["fpcalc", "-json", wav_path], capture_output=True, text=True)
    os.unlink(wav_path)  # delete immediately to avoid filling /tmp

    fp = json.loads(r.stdout)
    resp = requests.get("https://api.acoustid.org/v2/lookup", params={
        "client": "K4tb2q_iAAo",
        "meta": "recordings+releasegroups",
        "duration": fp["duration"],
        "fingerprint": fp["fingerprint"],
    })
    results = resp.json().get("results", [])
    print(f"{wem_id:08x}: {results[0]['recordings'][0]['title'] if results else 'no match'}")
```

**Important**: process one episode at a time and delete WAVs immediately. WAV files are large (~100MB each for long tracks) and `/tmp` is a 7.7GB tmpfs — filling it breaks the shell.

---

## Steam file verification

If Steam verifies game files, it will restore the original `.stm.pck` files. The `.silent` copies remain untouched. Re-run `install.sh` to re-enable the mod — it will be instant since `.silent` files already exist.

---

## Tools used

- `vgmstream-cli` (AUR: `vgmstream-cli-bin`) — decodes WEM to WAV
- `fpcalc` / `chromaprint` — generates audio fingerprints
- AcoustID API — matches fingerprints to MusicBrainz recordings
- Python 3 (stdlib only for the patcher)

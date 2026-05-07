# No Copyright Music — Life is Strange

A mod for speedrunners and content creators that silences the copyrighted licensed music in Life is Strange, preventing YouTube Content ID from muting your recordings.

**Platform: Linux (Feral Interactive Steam port) only.**

---

## The problem

Life is Strange has a beloved licensed soundtrack. YouTube's Content ID system detects these songs and mutes the audio for entire sections of videos — taking out commentary, dialogue, and sound effects along with the music. For speedrunners especially, this is a significant problem.

## What this mod does

Replaces all licensed music tracks with valid silent audio files. The replacements are structurally identical to the originals — same file format, same file size — so the game loads and runs exactly as normal. All other audio is completely unaffected: dialogue, sound effects, and Jonathan Morali's original score all play normally.

The mod is fully reversible and toggleable. Your original files are never deleted.

---

## Silenced tracks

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

Several production library tracks are also silenced as they share packages with the above.

Tracks were identified via AcoustID audio fingerprinting of the game's Wwise audio packages. See `SONGS.md` for the full identification log.

---

## Requirements

- Life is Strange installed via Steam on Linux (Feral Interactive port)
- Python 3 (for first-time setup)
- ~872 MB free disk space (for the silent file copies)

---

## Installation

```bash
chmod +x install.sh uninstall.sh patch.py
./install.sh
```

**First run** creates silent versions of all music packages (~30 seconds). Launch the game — licensed music cues will play silence.

**Subsequent enables** are instant (just file renames, no re-processing).

---

## Uninstall / toggle off

```bash
./uninstall.sh
```

Restores original music instantly. The silent copies are kept so re-enabling is instant too.

---

## Notes

- **Steam file verification** will restore the original files. Re-run `./install.sh` afterwards — it'll be instant since the silent copies are still there.
- **Loading times** are unaffected. The silent files are the exact same size as the originals, so disk I/O is identical.
- **Disk usage**: ~872 MB extra while the mod is installed (both the active silent files and the `.original` backups exist simultaneously).
- This mod only affects the Linux (Feral) version. Windows and macOS use different file paths and formats.

---

## How it works

Life is Strange streams music from Wwise AKPK container files (`.stm.pck`). This mod patches each container in-place: the AKPK header and table of contents are preserved exactly, but every WEM audio entry is replaced with a minimal valid PCM WAV containing silence, zero-padded to the original entry's size. Wwise loads a structurally valid file, seeks to the correct offsets, and decodes silence.

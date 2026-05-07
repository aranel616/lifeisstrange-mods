# Life is Strange — Licensed Music Identification

Identified via AcoustID audio fingerprinting of Wwise streaming packages (`*_music.stm.pck`).
Method: WEM extracted → vgmstream → fpcalc fingerprint → AcoustID API lookup.

Songs are grouped by episode. "Library tracks" are production music (multi-credited generic composers) that may still trigger Content ID but are less prominent than the major licensed songs.

---

## Episode 1

| Title | Artist | Duration | WEM ID |
|---|---|---|---|
| To All of You | Syd Matters | 3:30 | 0015819e8c |
| Obstacles | Syd Matters | 3:28 | 0025bb0657 |
| Crosses | José González | 2:40 | 0022b58c80 |
| Crosses (mono stem) | José González | 2:40 | 000d472869 |
| Main Street | Angus & Julia Stone | 5:25 | 0022e6ff63 |
| Piano Fire | Sparklehorse | 2:39 | 003af8dea4 |

---

## Episode 2

| Title | Artist | Duration | WEM ID |
|---|---|---|---|
| Mt. Washington | Local Natives | 3:13 | 00156aeac9 |
| Something Good | alt-J | 3:38 | 001b28c4fa |
| Something Good (stem) | alt-J | 3:38 | 00296f727c |
| Something Good (stem) | alt-J | 3:38 | 003b5b6786 |
| Crosses | José González | 2:41 | 00243d4106 |

**Library tracks (production music):**

| Title | Artist | Duration | WEM ID |
|---|---|---|---|
| Come and Have a Go | Adam Drake | 2:29 | 00176646c4 |
| Texas Time | Jeremy Sherman | 3:02 | 0035e52688 |
| Old Timer | Lincoln Thomas Grounds, Thomm Jutz, Justin Moses | 2:29 | 0037d3b9b3 |
| What a Day | Barrie Gledden, Chris Bussey, Steve Dymond | 3:17 | 00398d6b86 |

---

## Episode 3

| Title | Artist | Duration | WEM ID |
|---|---|---|---|
| Lua | Bright Eyes | 4:25 | 001e8a9173 |
| Piano Fire | Sparklehorse | 2:39 | 0012575137 |
| Main Street | Angus & Julia Stone | 5:26 | 002cf91474 |

**Library tracks:**

| Title | Artist | Duration | WEM ID |
|---|---|---|---|
| Breaking and Entering | Deborah Lurie | 2:24 | 001b25caef |
| Texas Time | Jeremy Sherman | 3:02 | 002f822be9 |

---

## Episode 4

| Title | Artist | Duration | WEM ID |
|---|---|---|---|
| Lua | Bright Eyes | 4:25 | 000c39a37f |
| In My Mind | Amanda Palmer & Brian Viglione | 4:13 | 000e1a5c2e |
| In My Mind (stem) | Amanda Palmer & Brian Viglione | 4:13 | 00116e638a |
| Piano Fire | Sparklehorse | 2:39 | 003426f76e |

**Library tracks:**

| Title | Artist | Duration | WEM ID |
|---|---|---|---|
| Preacher Man 2 | Dan Skinner, Adam Skinner, Randall Breneman | 3:54 | 00173fe55b |

**Note:** `e4_s08_8b_music.stm.pck` contains 3 tracks each ~26 min long (looping score beds for the dark room / barn sequence) — not matched to any commercial release, likely original score.

---

## Episode 5

| Title | Artist | Duration | WEM ID |
|---|---|---|---|
| Obstacles | Syd Matters | 3:28 | 000d7fef50 |
| To All of You | Syd Matters | 3:25 | 00366f5ac8 |
| Sense of Me | Mud Flow | 2:31 | 00229c1b3b |
| Crazy Like Me | David Tobin, Jeffery Scott Meegan, Tim Garland | 4:10 | 00018ea3fb |

---

## Recurring / Cross-episode

Songs that appear in multiple episodes (the game reuses tracks across eps):

- **"Crosses"** — José González: E1, E2
- **"Piano Fire"** — Sparklehorse: E1, E3, E4
- **"Main Street"** — Angus & Julia Stone: E1, E3
- **"Obstacles"** — Syd Matters: E1, E5
- **"Lua"** — Bright Eyes: E3, E4
- **"Texas Time"** — Jeremy Sherman (library): E2, E3

---

## Unmatched tracks

Many tracks returned no AcoustID match — these are likely original score by Jonathan Morali not yet in the MusicBrainz database, or custom arrangements. They are unlikely to trigger Content ID.

The original score (Jonathan Morali) tracks that *were* matched include: Blackwell Academy variants (Main Campus 1–4, Dorms, Parking Lot), Golden Hour, Max & Chloe at the Lighthouse, Kate in the Rain, The Storm, Timelines, Frozen Rain, Night Walk, Max & Chloe on the Swing, I Have to Do This by Myself.

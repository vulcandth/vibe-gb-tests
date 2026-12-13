# Three OAM DMA measurements on one cart

Flash **`dma_triplet_measure-v1-cgb-agb.gbc`** once. Wait about 12 seconds from power-on for RUN to change to LANE 01. Take one photo per page, including the edges of the LCD. Press and release **Right** between photos. Left goes back. The pages wrap and stay put until you press a direction.

| Page | What to include |
| --- | --- |
| [LANE 01](../../tests/ppu/oam_dma_obj_word_update/) | Both marks beside 106 and 114. Look for gaps within the right mark. |
| [SCAN 01](../../tests/ppu/oam_dma_scan_resume/) | Which dashes remain at 302 and beside the title? |
| [HOLD 01](../../tests/ppu/oam_dma_vblank_obj_latch/) | All six readings and any dash at the very top left. |

Include the console model, revision if known, and any flicker. Keep photos of unexpected readings or ERROR. Each standalone ROM runs the same code as its page. The combined ROM is only a shortcut for collecting measurements.

## Console results

On December 13, 2026 we ran a 32 KiB collection build on an MBC3000. It started the triplet normally or MAP with A held at boot. SHA-256 `315a2d80929e4c1460b1e3a015b7898798dfcb30eec0d9a6e13df2e05ca11e33`. The [build script](collection/build.sh) combines the two measurement ROMs from `a9fbf88`. We compared both paths with the separate ROMs on the 16 vibeEmu and SameBoy configurations below. The serial lines and LCD images matched their respective originals.

| Console | LANE | SCAN | HOLD | MAP A | MAP B |
| --- | --- | --- | --- | --- | --- |
| CGB B | 1000009701 | 1000009702 | 1000009703 | 1000009704 | 1000009705 |
| CGB C | 1000009706 | 1000009707 | 1000009708 | 1000009709 | 1000009710 |
| CGB D | 1797194304274 | 1797194311316 | 1797194318198 | 1797194334208 | 1797194340375 |
| GBA | 1000009695 | 1000009696 | 1000009697 | 1000009698 | 1000009699 |

These are photo IDs. We identified CGB C by its previously labeled yellow shell. The GBA used widescreen to make the dashes easier to see. The photos establish counts and shapes, including both repeats. They do not establish exact pixel widths, serial data or flicker. The four standalone verifiers use the same trials. We [reconstructed their reference screens](../../tools/check_dma_screen.py) from the photos, tile masks and font.

## Why these tests

We compared saved frames from verified Game Boy Player runs with emulator replays. We replayed the original inputs from power-on on vibeEmu AGB at [158f6a1](https://github.com/vulcandth/vibeEmu/commit/158f6a11c1c30624a6f485f22ca5cdc789637559). The four screens below matched the archived vibeEmu frame checksums. Sample numbers count input intervals from 1. They can differ from video frame numbers.

| Movie and console recording | Replay observation | What the ROM isolates |
| --- | --- | --- |
| [Yellow 6228S](https://tasvideos.org/6228S) · [3:11](https://www.youtube.com/watch?v=gkwTCYtwt4I&t=191s) | Sample 10,724. Two pixels at X=10–11 on line 112 favor vibeEmu and SameBoy over Gambatte. DMA starts at dot 114. | LANE keeps the two selected sprites in place and gives the old and incoming words distinct patterns. The original game does not encode those patterns. |
| [Silver 6793S](https://tasvideos.org/6793S) · [23:59](https://www.youtube.com/watch?v=Ou-vCcvj1zY&t=1439s) | Sample 85,898. SameBoy differs at X=8–13 on line 19. A transfer started at line 17, dot 302 ends around dot 34 of line 19. | SCAN moves the end of DMA past each sprite in turn. The video has too many unrelated differences for a six-pixel verdict. |
| [Crystal 6395S](https://tasvideos.org/6395S) · [9:36](https://www.youtube.com/watch?v=Q7z9mKgr00w&t=576s) | Sample 34,370. Gambatte differs at X=1–8 on line 0. The last visible sprite used tile and flags `0D 09`. DMA starts on line 152 at dot 434. | HOLD varies the tile byte and empties the incoming list. Only one disputed pixel separated cleanly by brightness, with 541 mismatches elsewhere. The simplified case also separates vibeEmu and SameBoy, which agreed in the game. |
| [Blue 6377S](https://tasvideos.org/6377S) · [1:11](https://www.youtube.com/watch?v=TlnN9OlkW6Y&t=71s) | Sample 4,098. Eight distinguishable pixels at the sprite crossing favor vibeEmu and SameBoy. DMA runs in VBlank, long before the crossing on lines 72–75. | Left for a separate compatibility-mode investigation. The three tests here use native CGB mode. |

Launch dots refer to the end of the FF46 write in the vibeEmu trace. The replays used variable input intervals and RTC divisor offsets of −16 for Silver and −90 for Crystal. The recordings helped locate the cases. The console results above come from the test ROMs themselves.

## Emulator predictions

We ran the combined and standalone ROMs on every [listed vibeEmu and SameBoy model](../#emulator-results), using vibeEmu `158f6a1` and SameBoy 1.0.2. Each page matched its standalone serial line, RAM report and full picture on all 16 configurations. We also ran the standalones on Gambatte `631fcd1` in CGB and AGB modes.

| Observation | vibeEmu | SameBoy | Gambatte |
| --- | --- | --- | --- |
| LANE right mark at 106 and 114 | CGB `##....##`, AGB `..####..` | `..####..` | Blank |
| SCAN at 302 | `0A`, right only | `07`, neither | `0A`, right only |
| HOLD at 09, 0D and 10 | `16` for each. Dash at 0D. | `06` for each. Blank. | `06` for each. Blank. |

Every LANE count was `0D`. At 110 and 118 the right mark was `.##..##.` except on Gambatte, where it was blank. SCAN showed both sprites and `0D` through 298, then neither and `07` at 306 and 310. HOLD reported `06` for CTRL, 08 and 11.

In separate control builds on vibeEmu AGB, making both lists identical removed the split marks at 110 and 118. Disabling the timed transfer restored both SCAN marks throughout. Removing the last visible sprite left HOLD blank with all six counts at `06`.

The standalone verifiers produced the same differences. SCAN and HOLD sent `FAIL TIME` on SameBoy, and HOLD also failed on Gambatte. LANE passed timing everywhere. Its picture failed on SameBoy CGB and on both Gambatte profiles. See the [MAP results](../#map-01) for the other boot path.

## Serial and capture

Each page sends one ASCII line ending in LF when its sweep finishes. The first byte after the name and revision is the error flag. The next six bytes are hexadecimal counts in screen order, starting with CTRL. For example, vibeEmu AGB sent

```text
LANE 01 00 0D 0D 0D 0D 0D 0D
SCAN 01 00 0D 0D 0D 0A 07 07
HOLD 01 00 06 06 16 16 16 06
```

Each count is the number of mode 3 reads before HBlank in 28 trials, spaced four dots apart. The first STAT read ends at nominal dot 234. Error flag `01` means a sweep missed one of the two modes, encountered another mode or crossed the boundary more than once. Timing cannot tell us the shape of a mark.

Allow 20 seconds for the cart or 10 for a standalone. Wait for `C200=A5` and three displayed frames. The seven-byte reports start at `C201`, `C208` and `C20F`. The page number at `C216` starts at zero. A standalone uses only `C201–C207` and stores zero at `C208`. Hold each direction for five frames and release for five. Changing pages does not resend serial data.

With the [SameBoy driver](../#capture-with-sameboy) built, compare SCAN on CGB C with its standalone using

```sh
build/run-test 515 build/dma_triplet_measure-v1-cgb-agb.gbc "$CGB_BOOT" build/cart R
build/run-test 515 build/oam_dma_scan_resume_measure-v1-cgb-agb.gbc "$CGB_BOOT" build/scan
python3 dev/dma_triplet/check_capture.py build/cart --compare build/scan
```

[Shared timing code](../../lib/dma_trials.asm) · [Cart entry point](measure.asm)

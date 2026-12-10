# Validation of the flash image

The SHA-256 of the original 32 KiB v1 image is `923b2c3a86fd22204f1466264bb4f90e2afa8c1089586cb8ef0fa716d25d89d2`. The table below records the original emulator predictions. Retail measurements and v2 verdicts follow in the [survey guide](README.md).

| Emulator | Modes tested | SCAN | NEXT | TOP |
| --- | --- | --- | --- | --- |
| vibeEmu, `02f83fb` | CGB 0/A/B/C/D/E, AGB0, AGB | 07C8 | A9B6 | 07C8 |
| SameBoy 1.0.2 | CGB 0/A/B/C/D/E, AGB-A | 5F7D | AAC4 | FDBA |
| Gambatte, BizHawk 2.9.1 core | CGB, GBA compatibility | 9B3A | 3F1D | 9B3A |
| Emulicious, March 2026 build | CGB | 5EBC | BDCF | 5EBC |

All tested models produced 8 for the empty control and 26 for the loaded control. On CGB-C, vibeEmu and SameBoy differed at 10 of 24 launches for SCAN, five for NEXT, and 13 for TOP. Each emulator produced the same readings across its tested CGB and AGB models where both were available. Testing both physical consoles matters because the models can share an assumption. An unexpected hardware code is a valid observation if the controls succeeded. [Raw measurements](tests/reference/profiles.tsv)

These are captures of the final framebuffer. The comparison checked all 23,040 pixels against a separate renderer that recomputed the codes from measured RAM.

| vibeEmu | SameBoy | Gambatte | Emulicious |
| --- | --- | --- | --- |
| ![vibeEmu screen](tests/reference/vibeEmu.png) | ![SameBoy screen](tests/reference/SameBoy.png) | ![Gambatte screen](tests/reference/Gambatte.png) | ![Emulicious screen](tests/reference/Emulicious.png) |

The SameBoy checks included repeat cold boots with different random seeds, raw pages 00, 01 and 17, wraparound in both directions, and returning to the summary with B. The survey took 394 frames (about 6.6 seconds) after scene setup on the AGB-A model. Two separately assembled negative controls exercised the failure display. Moving `READ_AT` from 151 to 168 produced `CHECK / FLAG 01 / EMPTY 00 / FULL 09`. Hiding every sprite in the loaded control produced `CHECK / FLAG 02 / EMPTY 08 / FULL 08`. The calibration-negative images are development fixtures.

## Reproduce the current cartridges

From the repository root, set `SAMEBOY_SRC` to the SameBoy 1.0.2 source root, `SAMEBOY_LIB` to its native library archive and `CGB_BOOT` to a matching retail boot ROM. The driver writes RAM from C200, a 160×144 framebuffer with red intensity 0–31, and the actual outgoing link bytes. The checker recalculates all three CRCs from the raw points, independently renders the whole page, and compares the complete link transcript.

```sh
make verify-release
testdir=roms/ppu/oam_dma_sprite_fetch_hblank
cc -O2 -I"$SAMEBOY_SRC" tools/run_sameboy.c "$SAMEBOY_LIB" -lm -o build/run-test
build/run-test 515 dist/oam_dma_sprite_fetch_hblank_measure-v3-cgb-agb.gbc "$CGB_BOOT" build/measure R
python3 "$testdir/tests/check_screen.py" build/measure --measure --model CGB --page 1 --serial
build/run-test 515 dist/oam_dma_sprite_fetch_hblank_verify-v3-cgbBCD-agb.gbc "$CGB_BOOT" build/verify R
python3 "$testdir/tests/check_screen.py" build/verify --model CGB --page 0 --serial
```

515 selects CGB C. For AGB use 519, the AGB firmware and `--model GBA`. Pressing Right selects point 00 in the measurement build. The verification build stays on the result. The measurement emits a summary and 24 points even on a previously unseen CRC. The verification example on SameBoy 1.0.2 emits `FAIL CGB 5F7D AAC4 FDBA 00`. During development a calibration-negative variant hid all sprites in the loaded control. This produced `FAIL CGB 5F7D AAC4 FDBA 02` and the calibration diagnostic screen.

Both v3 builds reproduce all 72 raw values from their preceding images on vibeEmu and SameBoy in CGB C and GBA modes. The four pass/mismatch summary screenshots are identical to the corresponding v2 screens. The [historical release](https://github.com/vulcandth/vibe-gb-tests/tree/03c76a51dd7905b93dce416d223f69c9b21cb012/roms/oam-dma-survey/validation.md) includes the original v1 driver commands and pinned emulator details.

## Revision sweep after the retail timing fix

The original v1 measurement image and both v3 images were cold-booted in each mode below. All three cartridges produced identical 72-byte curves within each emulator/model pair. The v3 verifier reads the hardware family at boot. Its title reports whether the collected readings match that family's retail profile. A passing emulator run on CGB 0, A or E remains a prediction for that physical revision.

| Core | Models run individually | SCAN | NEXT | TOP | v3 verifier |
| --- | --- | --- | --- | --- | --- |
| vibeEmu 0c4c208 | CGB 0, A, B, C, D, E | 07C8 | 3C53 | 5659 | PASS CGB |
| vibeEmu 0c4c208 | AGB0, AGB | 07C8 | AAC4 | 5659 | PASS GBA |
| SameBoy 1.0.2 | CGB 0, A, B, C, D, E | 5F7D | AAC4 | FDBA | FAIL CGB |
| SameBoy 1.0.2 | AGB-A, Game Boy Player A | 5F7D | AAC4 | FDBA | FAIL GBA |

All runs passed the timing controls. The checks independently recomputed the CRCs, compared the entire summary framebuffer, and checked the outgoing serial bytes on both v3 cartridges. All six vibeEmu CGB runs also matched every photographed CGB C point. The Game Boy Player configuration in SameBoy uses its AGB-A silicon model.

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

## Reproduce a run

Run the image normally in a color-capable emulator to read the codes. For raw-data and pixel validation, the included driver uses an existing native SameBoy 1.0.2 library and a retail boot ROM supplied by the operator. Set `SAMEBOY_SRC` to the source root, `SAMEBOY_LIB` to the library archive, and `CGB_BOOT` to the firmware path.

```sh
make verify-release
cc -O2 -I"$SAMEBOY_SRC" roms/oam-dma-survey/tests/sameboy.c "$SAMEBOY_LIB" -lm -o build/run-survey
build/run-survey 515 dist/oam-dma-survey-v1.gbc "$CGB_BOOT" build/cgb
python3 roms/oam-dma-survey/tests/check_screen.py build/cgb --page 0
build/run-survey 515 dist/oam-dma-survey-v1.gbc "$CGB_BOOT" build/last L 98765
python3 roms/oam-dma-survey/tests/check_screen.py build/last --page 24
```

515 selects CGB-C. For AGB-A use 519 and matching firmware. The driver writes a 128-byte memory capture beginning at C200 and a raw 160×144 red-channel framebuffer scaled 0–31. The validator checks the entire screen, the three CRCs and the control flag. Other launchers can supply the same output format. The measurements used retail boot firmware. Emulicious supplies a CGB observation only.

The Gambatte library SHA-256 was `88f0b659594766e839b56c1b0a9aa8ca030f3afc0e78d8835b64159fd27aacd4` and the Emulicious JAR SHA-256 was `db185a1ed0af3bdab5ebdeb254612d02d3848bac155dbc89333d1b04e21c371d`. [vibeEmu revision](https://github.com/vulcandth/vibeEmu/commit/02f83fb14068945eaf52c85cc71b06cda7791eb8) · [SameBoy](https://github.com/LIJI32/SameBoy)

## Verify v2 verdicts

From the repository root, build the SameBoy driver above, then run the following. The driver records the actual outgoing link bits from cartridge execution. The checker independently computes the CRCs from RAM, selects the expected verdict, compares every LCD pixel and checks the complete transmitted line.

```sh
build/run-survey 515 dist/oam-dma-survey-v2.gbc "$CGB_BOOT" build/v2-cgb
python3 roms/oam-dma-survey/tests/check_screen.py build/v2-cgb --model CGB --page 0 --serial
```

With SameBoy 1.0.2 this produces the documented mismatch with flag 00. A calibration-negative build in which the loaded control's sprites are all hidden produced `FAIL CGB 5F7D AAC4 FDBA 02`. Its diagnostic screen and serial line were independently verified. For an AGB run, use 519, the matching AGB firmware and `--model GBA`. The probe signatures from the v2 pass captures matched the v1 physical summaries. The retail testing used v1.

# Shared RGBDS routines

Include these files in an executable ROM section. The routines assume the standard Game Boy CPU calling environment.

| Source | Entry points and contract |
| --- | --- |
| [serial.asm](serial.asm) | `SendByte` transmits A using the internal link clock and waits for completion. `SendHex` sends A as two uppercase ASCII hex digits. Both clobber AF and preserve BC, DE and HL. |
| [crc16.asm](crc16.asm) | `CRC16` reads B bytes (1–255) from HL, advances HL and returns CRC-16/CCITT-FALSE in DE. Clobbers AF and BC. |
| [text.asm](text.asm) | `Text` consumes a zero-terminated uppercase ASCII string in DE and writes 16×16 glyphs to the 32-tile-wide background map at HL. `Glyph` and `HexByte` render from A. HL advances by two tiles per character. Load the [generated font](../tools/font.py) at tile zero and access VRAM when writable. Supported characters are space, 0–9 and A–Z. |

# LANE 01 · Which bytes supply a sprite fetch during DMA?

Run `oam_dma_obj_word_update_measure-v1-cgb-agb.gbc` or use the first page of the [three-test cart](../../../dev/dma_triplet/). Photograph the full screen. The most useful detail is the **right-hand mark at 106 and 114**. Is it solid, split or missing? Each pair of marks repeats on two lines.

The PPU has already selected two sprites when the CPU starts copying data into OAM. It still has to read their tile numbers and attributes. If it reads a word that DMA is updating, it could see old bytes, new bytes or a mixture.

CTRL leaves DMA off during the fetch. The other labels are launch times in decimal dots. The selected sprites stay in slots 8 and 9, at screen X=0 and 8. Only the first eight hidden slots change. A change to the low byte selects another tile. A change to the high byte reverses the vertical flip. The patterns below identify those combinations in the test data.

| Eight pixels, # is black | Tile byte | Attribute byte |
| --- | --- | --- |
| `.######.` | Ordinary sprite | Ordinary sprite |
| `..####..` | Old | Old |
| `.##..##.` | New | Old |
| `#......#` | Old | New |
| `##....##` | New | New |

Record other shapes or missing marks as seen. A blank alone cannot identify the bytes. The right column counts mode 3 samples on line 112. The visible repeats move the sprites and launch together to preserve the same tile row. Equal counts can accompany different pictures.

[Source](main.asm) · [Yellow replay, emulator predictions and serial format](../../../dev/dma_triplet/)

#!/bin/bash
# Local hardware collection image for vibe-gb-tests a9fbf88, RGBDS 1.0.4.
# Pass the path of the built suite. Keep temporary files outside the checkout.
set -euo pipefail
suite=$(realpath "$1")
selector=$(realpath "$(dirname "$0")/dual.asm")
work=$(mktemp -d)
cd "$work"
echo "Collection build in $work"
mkdir -p tests/ppu/oam_dma_obj_tile_fetch lib build
p=tests/ppu/oam_dma_obj_tile_fetch
cp "$suite"/lib/{text,serial}.asm lib/
cp "$suite"/build/font.bin build/
cp "$suite/$p"/{display,source}.asm "$p/"
cp "$suite"/build/dma_triplet_measure-v1-cgb-agb.gbc triplet.gbc
cp "$suite"/build/oam_dma_obj_tile_source_measure-v1-cgb-agb.gbc map.gbc
echo 'a0ff1351a3667f71de45bd884e9fc4af49f3fc2073567509ae9d3a64dd29ea81  triplet.gbc
9cc07f49138109d824b863351114d7a4f00e8fb04f0a5c88dda8f84c1f4bc534  map.gbc' | sha256sum -c -
# Relocate MAP by whole pages, leaving its fixed font and WRAM alone.
sed -e 's/"OBJ bus", ROM0\[\$150\]/"OBJ bus", ROM0[$1550]/' -e 's/"Timed launches", ROM0, ALIGN\[8\]/"Timed launches", ROM0[$1800]/' "$suite/$p/main.asm" > "$p/main.asm"
sed 's/"Source markers", ROM0$/"Source markers", ROM0[$1a66]/' "$suite/$p/source.asm" >"$p/source.asm"
rgbasm -Wall -Werror -o map.o "$p/source.asm"
rgblink -p 0 -n map.sym -m map.map -o shifted.gbc map.o
grep -q '^00:1550 Start$' map.sym
grep -q '^00:1800 Delays$' map.sym
grep -q '^00:1a66 SourceMarkers$' map.sym
cmp -n 1 -i 72:72 triplet.gbc shifted.gbc
rgbasm -Wall -Werror -o dual.o "$selector"
rgblink -p 0 -o dma-triplet-map01.gbc dual.o
rgbfix -v -p 0 -C -t 'DMA 3 AND MAP' dma-triplet-map01.gbc
python3 "$suite/tools/check_header.py" dma-triplet-map01.gbc 'DMA 3 AND MAP'
echo '315a2d80929e4c1460b1e3a015b7898798dfcb30eec0d9a6e13df2e05ca11e33  dma-triplet-map01.gbc' | sha256sum -c -

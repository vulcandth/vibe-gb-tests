wx_dir := experiments/ppu/window_wx_trigger_timing
wx_entry := measure/ppu/window_wx_trigger_timing/main.asm
wx_rom := window_wx_trigger_timing_measure-v1-cgb-agb
ROMS += $(wx_rom).gbc
CHECKS += check-window-wx-trigger
build/$(wx_rom).o: SOURCE := $(wx_entry)
build/$(wx_rom).o: $(wx_entry) $(wx_dir)/main.asm build/font.bin
build/$(wx_rom).gbc: HEADER := -c -m 0 -r 0 -t "WX TRIGGER 01"
.PHONY: check-window-wx-trigger
check-window-wx-trigger: build/$(wx_rom).gbc
	$(PYTHON) tools/check_header.py $< "WX TRIGGER 01" --cgb-enhanced
	$(PYTHON) $(wx_dir)/check_capture.py $(wx_dir)/reference/emulators.serial

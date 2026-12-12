wx_dir := tests/ppu/window_wx_trigger_timing
wx_rom := window_wx_trigger_timing_measure-v1-cgb-agb
wx_verify := window_wx_trigger_timing_verify-v1-cgbBCD-agb
ROMS += $(wx_rom).gbc $(wx_verify).gbc
CHECKS += check-window-wx-trigger
build/$(wx_rom).o: SOURCE := $(wx_dir)/measure.asm
build/$(wx_rom).o: $(wx_dir)/measure.asm
build/$(wx_verify).o: SOURCE := $(wx_dir)/verify.asm
build/$(wx_verify).o: $(wx_dir)/verify.asm
build/$(wx_rom).o build/$(wx_verify).o: $(wx_dir)/main.asm build/font.bin
build/$(wx_rom).gbc: HEADER := -c -m 0 -r 0 -t "WX TRIGGER 01"
build/$(wx_verify).gbc: HEADER := -c -m 0 -r 0 -t "WX VERIFY 01"
.PHONY: check-window-wx-trigger
check-window-wx-trigger: build/$(wx_rom).gbc build/$(wx_verify).gbc
	$(PYTHON) tools/check_header.py $< "WX TRIGGER 01" --cgb-enhanced
	$(PYTHON) tools/check_header.py build/$(wx_verify).gbc "WX VERIFY 01" --cgb-enhanced
	$(PYTHON) $(wx_dir)/check_capture.py $(wx_dir)/reference/emulators.serial
	$(PYTHON) $(wx_dir)/check_verifier.py

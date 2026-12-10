survey_dir := roms/oam-dma-survey
survey_roms := oam-dma-survey-v1.gbc oam-dma-survey-v2.gbc
ROMS += $(survey_roms)
CHECKS += check-oam-dma-survey

survey_objects := $(addprefix build/,$(survey_roms:.gbc=.o))
$(survey_objects): SOURCE := $(survey_dir)/main.asm
$(survey_objects): $(survey_dir)/main.asm build/font.bin
build/oam-dma-survey-v2.o: DEFINES := -D HARDWARE_VERDICT=1
$(addprefix build/,$(survey_roms)): HEADER := -C -m 0 -r 0 -t "OAM DMA SURVEY"

.PHONY: check-oam-dma-survey
check-oam-dma-survey: $(addprefix build/,$(survey_roms))
	$(PYTHON) $(survey_dir)/tests/check_header.py build/oam-dma-survey-v1.gbc
	$(PYTHON) $(survey_dir)/tests/check_header.py build/oam-dma-survey-v2.gbc
	$(PYTHON) $(survey_dir)/tests/check_hardware.py

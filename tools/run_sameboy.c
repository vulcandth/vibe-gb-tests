/* Optional headless validation driver for the upstream SameBoy 1.0.2 C API.
 * Usage: survey MODEL ROM BOOT OUTPUT_PREFIX [BUTTONS] [RNG_SEED]
 * Each character in BUTTONS is a separate R/L/U/D/A/B press.
 * GB_REPORT_BASE is the hex WRAM address of the report (default C200).
 */
#include "Core/gb.h"
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static uint32_t screen[160 * 144];
static uint8_t transcript[512], shift;
static unsigned bits, transmitted;

static void serial_bit(GB_gameboy_t *gb, bool bit)
{
    (void)gb;
    shift = (uint8_t)((shift << 1) | bit);
    if (++bits == 8) {
        if (transmitted < sizeof(transcript))
            transcript[transmitted] = shift;
        ++transmitted;
        bits = 0;
    }
}

static bool serial_idle(GB_gameboy_t *gb)
{
    (void)gb;
    return true;
}


static uint32_t grayscale(GB_gameboy_t *gb, uint8_t red, uint8_t green, uint8_t blue)
{
    (void)gb;
    (void)green;
    (void)blue;
    return red >> 3;
}

static void run_frames(GB_gameboy_t *gb, unsigned frames)
{
    for (uint64_t ticks = 0; ticks < (uint64_t)frames * 70224 * 2;)
        ticks += GB_run(gb);
}

static bool output(const char *prefix, const char *suffix, const uint8_t *data, size_t size)
{
    char path[4096];
    if (snprintf(path, sizeof(path), "%s%s", prefix, suffix) >= (int)sizeof(path))
        return false;
    FILE *file = fopen(path, "wb");
    if (!file)
        return false;
    bool written = fwrite(data, 1, size, file) == size;
    return fclose(file) == 0 && written;
}

int main(int argc, char **argv)
{
    if (argc < 5 || argc > 7) {
        fprintf(stderr, "usage: survey MODEL ROM BOOT OUTPUT_PREFIX [BUTTONS] [RNG_SEED]\n");
        return 1;
    }
    GB_random_seed(argc == 7 ? (unsigned)strtoul(argv[6], NULL, 0) : 1);
    GB_gameboy_t *gb = GB_init(GB_alloc(), (GB_model_t)strtoul(argv[1], NULL, 0));
    GB_set_border_mode(gb, GB_BORDER_NEVER);
    GB_set_color_correction_mode(gb, GB_COLOR_CORRECTION_DISABLED);
    GB_set_rgb_encode_callback(gb, grayscale);
    GB_set_pixels_output(gb, screen);
    GB_set_serial_transfer_bit_start_callback(gb, serial_bit);
    GB_set_serial_transfer_bit_end_callback(gb, serial_idle);
    GB_set_turbo_mode(gb, true, true);
    if (GB_load_rom(gb, argv[2]) || GB_load_boot_rom(gb, argv[3]))
        return 2;
    run_frames(gb, 900);
    if (argc >= 6) {
        for (const char *k = argv[5]; *k; ++k) {
            GB_key_t key;
            switch (*k) {
                case 'R': key = GB_KEY_RIGHT; break;
                case 'L': key = GB_KEY_LEFT; break;
                case 'U': key = GB_KEY_UP; break;
                case 'D': key = GB_KEY_DOWN; break;
                case 'A': key = GB_KEY_A; break;
                case 'B': key = GB_KEY_B; break;
                default: return 3;
            }
            GB_set_key_state(gb, key, true);
            run_frames(gb, 5);
            GB_set_key_state(gb, key, false);
            run_frames(gb, 5);
        }
    }
    uint8_t ram[128], pixels[160 * 144];
    const char *address = getenv("GB_REPORT_BASE");
    char *end = NULL;
    unsigned long base = address ? strtoul(address, &end, 16) : 0xc200;
    if (base < 0xc000 || base > 0xe000 - sizeof(ram) || (address && *end))
        return 3;
    for (unsigned i = 0; i < sizeof(ram); ++i)
        ram[i] = GB_safe_read_memory(gb, (uint16_t)(base + i));
    for (unsigned i = 0; i < sizeof(pixels); ++i)
        pixels[i] = (uint8_t)screen[i];
    bool ok = output(argv[4], ".bin", ram, sizeof(ram)) &&
              output(argv[4], ".pix", pixels, sizeof(pixels)) &&
              !bits && transmitted <= sizeof(transcript) &&
              output(argv[4], ".serial", transcript, transmitted) && ram[0] == 0xa5;
    GB_free(gb);
    free(gb);
    return ok ? 0 : 4;
}

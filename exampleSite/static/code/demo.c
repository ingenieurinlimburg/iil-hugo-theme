#include <stdint.h>

#define LEDS (*(volatile uint32_t *) 0x40000000)

int main(void) {
    uint32_t pattern = 1;
    for (;;) {
        LEDS = pattern;
        pattern = (pattern << 1) | (pattern >> 3);   /* rotate over 4 LEDs */
        for (volatile int i = 0; i < 500000; i++) { }
    }
}

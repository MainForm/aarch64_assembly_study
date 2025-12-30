#include "aarch64.h"

.section ".text.boot"
.global _start

_start:
    ldr     x0, =BCM2711_GIC_BASE
    ldr     w1, [x0, #0x08]


halt:
    wfi
    b halt
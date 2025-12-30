ENTRY(_start)

MEMORY
{
    RAM     (rwx):  ORIGIN = 0x40080000,   LENGTH = 32M
}

SECTIONS
{
    . = 0x40080000;

    .text : {
        KEEP(*(.text.boot))
        *(.text*)
        *(.rodata*)
    } > RAM
}
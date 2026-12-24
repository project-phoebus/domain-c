OUTPUT_FORMAT("elf64-bigaarch64")
ENTRY(_start)
SECTIONS
{
    . = 0x40100000;
    .text : { *(.text) *(.rodata*) }
    .data : ALIGN(4096) { *(.data*) *(.cells) *(.moddata*) }
    .bss : ALIGN(4096) { *(.bss*) *(COMMON) }
}

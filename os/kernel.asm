; Debugging
[map all ../debug/output.map]

;
;   --[ BOOT ]--
;
%include 'bootsector.asm'
%include 'init.asm'
%include "sys/sysvars.asm"

kstart db "Start", 0x0
kdone db "Done", 0x0
kernel_start:
    call vga_init
    call IDT_init

    mov cl, 0x20
    mov ch, 0x28
    call pic_remap
    call pit_init

    jmp CSS:kernel_main

kernel_main:

exit:
    cli
    hlt
    jmp $

%include "interrupts.asm"
%include "drivers.asm"
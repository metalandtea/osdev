; Debugging
[map all ../debug/output.map]

;
;   --[ BOOT ]--
;
%include 'bootsector.asm'
%include 'init.asm'
%include "sys/sysvars.asm"

section .KERNEL
kernel_start:
    call vga_init
    call dbg_serial_init
    call IDT_init

    mov cl, 0x20
    mov ch, 0x28
    call pic_init
    call pit_init

    call vga_newline
    mov esi, .msg_enter
    call vga_puts
    call vga_newline

    jmp CSS:kernel_main

.msg_enter db "Entering the Kernel Space: ", 0x0

kernel_main:
    


exit:
    cli
    hlt
    jmp $

%include "interrupts.asm"
%include "drivers.asm"
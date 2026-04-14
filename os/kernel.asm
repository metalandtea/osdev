; Debugging

[map all ../debug/output.map]

;
;   --[ BOOT ]--
;
%include "bootsector.asm"
%include "init.asm"

kmsg_brack db "<===]-=-=-=-=-=-=-=-=-=[===>", 0x0
kmsg_1 db "Video Memory Address: ", 0x0
kmsg_help_msg db "      muahahahaha", 0x0
kmsg_usr db ">: ", 0x0

kernel_start:
    call vga_init
    call vga_csr_disable
    mov esi, kmsg_1
    call vga_csr_puts
    mov edx, 0xb8000
    call vga_putd

exit:
    cli
    hlt
    jmp $

;%include "interrupts.asm"
%include "drivers.asm"
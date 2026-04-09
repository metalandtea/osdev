; Debugging

[map all ../debug/output.map]

;
;   --[ BOOT ]--
;
%include "bootsector.asm"
%include "init.asm"

kmsg_brack db "<===]-=-=-=-=-=-=-=-=-=[===>", 0x0
kmsg_1 db "  Welcome to the terminal", 0x0
kmsg_help_msg db "      muahahahaha", 0x0
kmsg_usr db ">: ", 0x0

kernel_start:
    call vga_init

    mov esi, kmsg_1
    call vga_csr_puts
    call vga_csr_newline
    mov esi, kmsg_usr
    call vga_csr_puts
exit:
    cli
    hlt
    jmp $

%include "drivers.asm"
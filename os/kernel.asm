;
;   --[ BOOT ]--
;
%include "bootsector.asm"
%include "init.asm"

hello_world db "Hello, World!", 0

kernel_start:
    call vga_init

    mov esi, hello_world
    call vga_csr_puts
exit:
    cli
    hlt
    jmp $

%include "drivers.asm"
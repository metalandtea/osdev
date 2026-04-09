switch_to_32bit:
    cli ;stop interrupts
    lgdt [GDT_descriptor] ;load gdt descriptor
    mov eax, cr0 ;
    or eax, 1
    mov cr0, eax

    jmp CSS:start_protected_mode

[bits 32]
start_protected_mode:
    ;reset all the pointer stuff
    mov ax, 0x10
    mov ds, ax
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax

    ;setup stack
    mov esp, 0x90000
    mov ebp, esp

    ;jump to kernel
    jmp kernel_start
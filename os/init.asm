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
    jmp CSS:kernel_start

;
;   GLOBAL DESCRIPTOR TABLE
;
align 8
GDT_start:
    null_descriptor:    ; offset 0
        dq 0x00000000   ; null sector size
    
    ;since we're using a FMM, base should be 0s
    GDT_code_descriptor:   ;offset 8 (CS points)
        dw 0xffff          ; first 16 bits of limit
        dw 0x0             ; base first 0-15 bits
        db 0x0             ; base 16-23 bits
        db 0b1001_1010     ; kernel code access byte and first 4 bits of flags
        
        ;Lower four bits are flags and upper
        ;four bits are the next 4 bits of the limit
        db 0b1100_1111  ; last 4 bits of flags and the last 4 bits of the limit
        db 0x0          ; base 24-31 bit

    GDT_data_descriptor:
        dw 0xffff       ; first 16 bits of limit
        dw 0x0          ; base
        db 0x0          ; ----
        db 0b1001_0010  ; kernel data access byte
        db 0b1100_1111  ; same flags, I think it works (?)
        db 0x0          ; base again (bruh intel just make it consecutive)
GDT_end:

GDT_descriptor:
    dw GDT_end - GDT_start - 1  ; size
    dd GDT_start                ; start

CSS equ GDT_code_descriptor - GDT_start
DSS equ GDT_data_descriptor - GDT_start

times 1024-($-$$) db 0x0
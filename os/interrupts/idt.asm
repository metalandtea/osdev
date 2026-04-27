                                                                                        
struc interrupt_entry
    .offset_low: resw 1
    .selector: resw 1
    .zero: resb 1
    .attributes: resb 1
    .offset_high: resw 1
endstruc

; by default uses CSS and ring 0
%macro initEntry 0
    istruc interrupt_entry
        at interrupt_entry.offset_low, dw 0
        at interrupt_entry.selector, dw 0x08
        at interrupt_entry.zero, db 0
        at interrupt_entry.attributes, db 0x8E
        at interrupt_entry.offset_high, dw 0
    iend
%endmacro

align 4
IDT_start:
    %rep 256
        initEntry
    %endrep
IDT_end:

IDT_descriptor:
    dw IDT_end - IDT_start - 1 ;size
    dd IDT_start

;--------------------
;   in: eax <- segment offset address 
;       ecx <- entry number
;   out"
;       regs preserved   
IDT_set_entry_offset:
    push eax
    push ebx
    push ecx

    ;get position from entry_num
    mov ebx, IDT_start
    lea ebx, [ebx + ecx*8]
    mov word [ebx + interrupt_entry.offset_low], ax
    shr eax, 16
    mov word [ebx + interrupt_entry.offset_high], ax

    pop ecx
    pop ebx
    pop eax
    ret
;-----------------------
;   in: ax <- selector adress (GDT)
;       ecx <- entry number
;   out:
;       regs preserved
IDT_set_entry_selector:
    push eax
    push ebx
    push ecx

    ;get position from entry_num
    mov ebx, IDT_start
    lea ebx, [ebx + ecx*8]
    mov word [ebx + interrupt_entry.selector], ax

    pop ecx
    pop ebx
    pop eax
    ret

;------------------------
;   in: al <- attributes
;       ecx <- emtry number
;   out:
;       regs preserverd

IDT_init:
    ;set up everything
    mov eax, irq0
    mov ecx, 0x20
    call IDT_set_entry_offset

    lidt [IDT_descriptor]
    sti
    ret
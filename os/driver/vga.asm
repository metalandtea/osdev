
; variables
vga_Color db 0x02
vga_CsrX dw 0x0
vga_CsrY dw 0x0
vga_Width dw 0x50 ;80
vga_Height dw 0x19 ;25
vga_Addr dd 0xb8000
vga_Size dd 0x2000

vga_CRTCAddr dw 0x3D4 ;port (+1 is data)

vga_init:
    mov word [vga_CsrX], 0x0
    mov word [vga_CsrY], 0x0
    call vga_clear
    call vga_csr_enable
    call vga_csr_update
.done:
    ret

;-
; vga_clear
;   clears screen and resets to base color
;-
vga_clear:
    push edi

    mov edi, [vga_Addr]
    mov eax, [vga_Size]
    mov dl, [vga_Color]
    xor ecx, ecx
.lp:
    mov byte [edi+ecx], 0
    inc ecx
    mov byte [edi+ecx], dl
    inc ecx

    cmp ecx, eax
    je .done
    jmp .lp
.done:
    pop edi
    ret

;==================================;
;           Cursor                 
;==================================;
vga_csr_disable:
    pushf
    mov dx, [vga_CRTCAddr]
    mov al, 0x0A ; low cursor shape register
    out dx, al
    
    inc dx
    mov al, 0x20 ; bits 0-4 control cursor shape, bit 5 disables cursor, bits 6-7 unused
    out dx, al
    popf
    ret

;   in <- n/a
;
vga_csr_enable:
    push eax
    push ebx
    push edx

    mov dx, word [vga_CRTCAddr]
    mov al, 0x0A
    out dx, al
    inc dx
    in al, dx
    mov bl, al
    mov al, 0x1f
    and al, bl
    out dx, al

    pop edx
    pop ebx
    pop eax
    ret

;   in <- n/a
;   out <- allreg preserved
vga_csr_update:
    push eax
    push ebx
    push edx

    mov al, byte [vga_Width]
    mov dl, byte [vga_CsrY]
    mul dl
    mov dl, byte [vga_CsrX]
    xor dh, dh
    add ax, dx
    mov bx, ax ;store for later
    
    mov dx, word [vga_CRTCAddr]
    mov al, 0x0E
    out dx, al

    inc dx
    mov al, bh
    out dx, al
    
    dec dx
    mov al, 0x0F
    out dx, al

    inc dx
    mov al, bl
    out dx, al

    pop edx
    pop ebx
    pop eax
    ret

;   in <- n/a
;   out <- allreg preserved
vga_csr_inc:
    push eax
    inc word [vga_CsrX]
    mov ax, word [vga_CsrX]
    cmp ax, word [vga_Width]
    jne .done

    mov word [vga_CsrX], 0
    inc word [vga_CsrY]
.done:
    pop eax
    ret

vga_csr_dec:
    push eax
    cmp word [vga_CsrX], 0
    jne .done
    dec word [vga_CsrY]
    mov ax, [vga_Width]
    mov word [vga_CsrX], ax

.done:
    dec word [vga_CsrX]
    pop eax
    ret

;==================================
;      Cursor Based Printing
;==================================

;   in <- al = char
;   out <- allreg preserved
vga_csr_putc:
    push eax
    push ecx
    push edx
    push edi

    mov bl, al
    xor eax, eax

    mov al, byte [vga_CsrY]
    mov cl, byte [vga_Width]
    mul cl
    add ax, ax
    mov cx, word [vga_CsrX]
    add ax, cx
    add ax, cx

    mov edx, dword [vga_Addr]
    mov byte [edx+eax], bl

    call vga_csr_inc

    pop edi
    pop edx
    pop ecx
    pop eax
    ret

;   in <- esi = null terminated string ptr
;   out <- allreg preserved
vga_csr_puts:
    push eax
    push ecx
    xor ecx, ecx
.lp:
    mov al, byte [esi+ecx]
    cmp al, byte 0x0
    je .done
    call vga_csr_putc
    inc ecx
    jmp .lp
.done:
    call vga_csr_update
    pop ecx
    pop eax
    ret

vga_csr_newline:
    inc word [vga_CsrY]
    mov word [vga_CsrX], 0x0
    call vga_csr_update
    ret

vga_csr_newline_preserve:
    inc word [vga_CsrX]
    call vga_csr_update
    ret
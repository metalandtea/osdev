
; variables
vga_Color db 0x0f
vga_CsrX dw 0x0
vga_CsrY dw 0x0
vga_Width dw 0x50 ;80
vga_Height dw 0x19 ;25
vga_Addr dd 0xb8000
vga_Size dd 0x2000


;-----------------
;   in <- dl=hex
;   out <- dl=flipped hex
hex_flipb:
    push eax
    ;flip nibbles
    mov ah, dl ;0x24
    shr ah, 4 ;0x02
    mov al, dl ;0x24
    shl al, 4 ;0x20
    or ah, al

    mov dl, ah
    pop eax
    ret
;-----------------
;   in <-dx=hex
;   out <- dx=flipped hex
hex_flipw:
    push eax
    push ecx

    mov ax, dx ;0x2345
    shr ax, 8 ; 0x0023
    mov cx, dx ; 0x2345
    shl cx, 8 ; 0x4500
    or ax, cx ;0x4523
    
    mov dx, ax
    pop ecx
    pop eax
    ret

;-----------------
;   in <-edx=hex
;   out <- edx=flipped hex
hex_flipd:
    push eax
    push ecx

    mov eax, edx ;0x2345
    shr eax, 16 ; 0x0023
    mov ecx, edx ; 0x2345
    shl ecx, 16 ; 0x4500
    or eax, ecx ;0x4523
    
    mov edx, eax
    pop ecx
    pop eax
    ret

;
;   in <- dl=hex value
;   out <- ah=character
;       <- dl=new hex
;   other regs preservered       
hex_nibble_to_char:
    push dx
    and dl, 0x0f
hex_lookup:
    cmp dl, 0x01
    je .1
    cmp dl, 0x02
    je .2
    cmp dl, 0x03
    je .3
    cmp dl, 0x04
    je .4
    cmp dl, 0x05
    je .5
    cmp dl, 0x06
    je .6
    cmp dl, 0x07
    je .7
    cmp dl, 0x08
    je .8
    cmp dl, 0x09
    je .9
    cmp dl, 0x0a
    je .a
    cmp dl, 0x0b
    je .b
    cmp dl, 0x0c
    je .c
    cmp dl, 0x0d
    je .d
    cmp dl, 0x0e
    je .e
    cmp dl, 0x0f
    je .f
.0: 
    mov al, '0'
    jmp .done
.1: 
    mov al, '1'
    jmp .done
.2:
    mov al, '2'
    jmp .done
.3:
    mov al, '3'
    jmp .done
.4:
    mov al, '4'
    jmp .done
.5:
    mov al, '5'
    jmp .done
.6: 
    mov al, '6'
    jmp .done
.7:
    mov al, '7'
    jmp .done
.8:
    mov al, '8'
    jmp .done
.9:
    mov al, '9'
    jmp .done
.a:
    mov al, 'a'
    jmp .done
.b:
    mov al, 'b'
    jmp .done
.c:
    mov al, 'c'
    jmp .done
.d:
    mov al, 'd'
    jmp .done
.e:
    mov al, 'e'
    jmp .done
.f:
    mov al, 'f'

.done:
    pop dx
    shr dl, 4
    ret
;--------------------------------
;   in -> dl=byte   
;   out <- all reg preserved
vga_putb:
    push dx
    call hex_flipb
    call hex_nibble_to_char
    call vga_putc
    call hex_nibble_to_char
    call vga_putc
    pop dx
    ret

;--------------------------------
;   in -> dx=word
;   out <- all reg preserved
vga_putw:
    push dx
    call hex_flipw
    call vga_putb
    shr dx, 8
    call vga_putb
    pop dx
    ret

vga_put_hex_repr:
    mov al, '0'
    call vga_putc
    mov al, 'x'
    call vga_putc
    ret
    
;--------------------------------
;   in -> edx=Dword
;   out <- all reg preserved
vga_putd:
    push edx
    call hex_flipd
    call vga_putw
    shr edx, 16
    call vga_putw
    pop edx
    ret

vga_CRTCAddr dw 0x3D4 ;port (+1 is data)

vga_init:
    mov word [vga_CsrX], 0x0
    mov word [vga_CsrY], 0x0
    call vga_clear
    call vga_enable_csr
    call vga_update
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
vga_disable_csr:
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
vga_enable_csr:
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
vga_update:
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
vga_inc:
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

vga_dec:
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
vga_putc:
    push eax
    push ebx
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
    add edx, 1
    mov bl, [vga_Color]
    mov byte [edx+eax],bl

    call vga_inc

    pop edi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret

;   in <- esi = null terminated string ptr
;   out <- allreg preserved
vga_puts:
    push eax
    push ecx
    xor ecx, ecx
.lp:
    mov al, byte [esi+ecx]
    cmp al, byte 0x0
    je .done
    call vga_putc
    inc ecx
    jmp .lp
.done:
    call vga_update
    pop ecx
    pop eax
    ret

vga_newline:
    inc word [vga_CsrY]
    mov word [vga_CsrX], 0x0
    call vga_update
    ret

vga_newline_preserve:
    inc word [vga_CsrY]
    call vga_update
    ret

;-------------------------
_RegisterNum db 0x8

_RegisterRepr:
    db "EAX=", 0x0
    db "EBX=", 0x0
    db "ECX=", 0x0
    db "EDX=", 0x0
    db "ESP=", 0x0
    db "EBP=", 0x0

    db "ESI=", 0x0
    db "EDI=", 0x0

_TempDWord_0 dd 0x0
_TempDWord_1 dd 0x0

;-----------------------
;   in <- ecx=offset*4
;   out <- all reg preserved
;
; eax = 0
; ebx = 1
; ecx = 2
; edx = 3
; esp = 4
; ebp = 5
; esi = 6
; edi = 7
vga_put_register_repr:
    push esi
    push eax

    mov esi, _RegisterRepr
    add esi, ecx
    add esi, ecx
    add esi, ecx
    add esi, ecx
    add esi, ecx

    call vga_puts

    pop eax
    pop esi
    ret

;-----------------------
;   in <- none
;   out <- all regs preserved
vga_dump_regs:
    push eax
    push ebx
    push ecx
    push edx
    push esi

    mov byte [vga_Color], VGA_COLOR_REG_H
    mov dword [_TempDWord_0], esi
    mov esi, dbg_str_0
    call vga_puts

    mov byte [vga_Color], VGA_COLOR_REG
    call vga_newline

    mov dword [_TempDWord_0], edx
    mov dword [_TempDWord_1], ecx

    mov ecx, 0
    mov edx, eax
    call .dump_reg

    mov ecx, 1
    mov edx, ebx
    call .dump_reg

    mov ecx, 2
    mov edx, dword [_TempDWord_1] ;ecx
    call .dump_reg

    mov ecx, 3
    mov edx, dword [_TempDWord_0] ;edx
    call .dump_reg

    pop eax
    pop ebx
    pop ecx
    pop edx
    pop esi
    ret

.dump_reg:
    call vga_put_register_repr
    call vga_put_hex_repr
    call vga_putd
    call vga_newline
    ret

; Debug Strings
dbg_str_0 db "[Debug]", 0x0

;
;   Colors!!!
;

VGA_COLOR_TXT equ 0x07

VGA_COLOR_SUCCESS equ 0x02

VGA_COLOR_FAIL equ 0x04
VGA_COLOR_FAIL_H equ 0x40

VGA_COLOR_INTERRUPT equ 0x5f

VGA_COLOR_REG equ 0x03
VGA_COLOR_REG_H equ 0x30
;NOTE:
;   Right now booting will NOT work on hardware, just virtualization like QEMU
;   (we need to spin it multiple times, basically)
[org 0x7c00]
[bits 16]

mov [BOOT_DRIVE], dl ;get drive at beggining of execution

boot_start:
    mov ax, 0x0000 ;pointer (0x0000: 0x0300)
    mov es, ax
    mov bx, switch_to_32bit

    mov cx, 0x10

    mov ah, 0x2 ; ah -> instruction
    mov al, 63 ; al -> #of sectors to read
    mov ch, 0x0 ; cylinder 0
    mov cl, 0x2 ; sector 2
    mov dh, 0x0 ; dh -> head number
    mov dl, [BOOT_DRIVE] ; dl -> *BOOT_DRIVE (drive number)

    int 0x13 ; Read Disk (CHS)

    jc boot_hang ;jump fail if carry
    jmp switch_to_32bit ;otherwise, success
    
boot_hang:
    hlt
    jmp $

BOOT_DRIVE: db 0

;pad and give signature
times 510-($-$$) db 0
dw 0x0aa55
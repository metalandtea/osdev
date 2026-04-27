;---------------------------------------------------;
;   PROGRAMMABLE INTERRUPT CONTROLLER DIRVER        ;
;---------------------------------------------------;

; Ports
PIC_M equ 0x20
PIC_S equ 0xA0 

PIC_M_CMD equ PIC_M
PIC_M_DATA equ PIC_M + 1
PIC_S_CMD equ PIC_S
PIC_S_DATA equ PIC_S + 1

;Command Codes
PIC_CMD_EOI equ 0x20
PIC_CMD_INIT equ 0x11

;---------------------------------------------------

;----------------------
; in:   al <- irq num
; out:  regs preserved
pic_send_eoi: ;eoi = end of interrupt
    push eax 
    push edx

    xchg dl, al
    mov al, 0x20 ;end of interrupt cmd
    out PIC_M_CMD, al
    cmp dl, 0x08
    jl .done
    out PIC_S_CMD, al
.done:
    pop edx
    pop eax
    ret

;--------------------------------
; in:   cl <- master loc
;       ch <- slave loc
; out: regs preserved
pic_init:
    push esi
    push eax
    push ecx

    mov al, 0x11 ; 0x10 <- init | 0x01 <- ICW4 present (for 8086 mode)
    out PIC_M_CMD, al
    out PIC_S_CMD, al

    mov al, cl ;master loc
    out PIC_M_DATA, al
    mov al, ch ;slave loc
    out PIC_S_DATA, al

    mov al, 0x04 ; 1b << 2 (tell master where that slave is in IRQ 2)
    out PIC_M_DATA, al
    mov al, 0x02 ;cascade identity (the 2 we shifted with)
    out PIC_S_DATA, al

    mov al, 0x01 ;8086 mode
    out PIC_M_DATA, al
    out PIC_S_DATA, al

    mov al, 0x0 ;unmask
    out PIC_M_DATA, al
    out PIC_S_DATA, al

    mov esi, .msg_Succ
    call vga_give_ok

    pop esi
    pop ecx
    pop eax
    ret

.msg_Succ db "PIC has been initialized", 0x0

;-------------------------------
;
;
pic_disable:
    ret
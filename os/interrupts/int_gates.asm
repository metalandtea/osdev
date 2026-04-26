;-------------------------
int_msg db "Interrupt 0x", 0x0

;-------------------------------;
;       INTERRUPT HANDLER       ;
;-------------------------------;
; in:    dl <- interrupt code
; out:  regs preserved
interrupt_handler:
    pusha
    mov byte [vga_Color], VGA_COLOR_INTERRUPT
    mov esi, int_msg
    call vga_puts
    call vga_putb
    call vga_newline
    popa
    ret
;--------------------------------
test_str: db "Exception: I'm In your walls", 0x0
exc_gate_0:
    mov dl, 0x30
    call interrupt_handler
    iret

irq0: ;0x20 REMAPPED TO HARDWARE TIMER)
    push eax
    mov eax, dword [os_Timer]
    test eax, eax
    jz .done
    dec dword [os_Timer]

    mov al, 0x20
    out PIC_M_CMD, al
.done:
    pop eax
    iret

;------------------
; in:   ecx <- milliseconds65
; out:  regs preserved
os_wait:
    mov dword [os_Timer], ecx
.lp:
    cmp word [os_Timer], 0
    je .done
    jmp .lp
.done:
    ret
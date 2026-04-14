;
;   Interrupts
;

; default gate
; IDT
; etc, etc.

align 8
int_gate:
    iret

exception_gate_0
    mov al, 0
    call exception_gate

;--------------------
;
;
;dump_reg:
;    pusha
;    mov eax, [ebp+4]


db reg_eax "EAX", 0x0
db reg_ebx "EBX", 0x0
db reg_ecx "ECX", 0x0
db reg_edx "EDX", 0x0
db reg_ebp "EBP", 0x0
db reg_esp "ESP", 0x0


int_msg_0 db "Operating System - Interrupt", 0x0
exc_msg db "[Exception] ", 0x04
exc_msg_no_sad: db "Don't be sad it's joever, be glad it jappened :)", 0x0
exc_msg db "Unknown Fatal Exception", 0x0
exc_msg_0 db "Divide Error (#DE)", 0x0 

ecx_color db 0x0
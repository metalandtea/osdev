;
;   For now, the serial driver is only handling the serial
;   DBG_serialPort 1, which is used explicitly for debugging
;

; -- macros -- ;
DBG_serialPort equ 0x3F8
;BAUD RATE: 9600 (115200/12)1

;
;   outb <DBG_serialPort> <value>
;
%macro outb 2
    mov dx, %1
    mov al, %2
    out dx, al
%endmacro

;
;   inb <dest> <DBG_serialPort>
;
%macro inb 2
    mov ax, %1
    mov dx, %2
    in ax, dx
%endmacro

;-- stubs --;

;
; serialStart
;
dbg_serial_init:
    ;this is all fine because it can be evaluated at compile time
    outb (DBG_serialPort + 1), 0x00 ; disable interrupts
    outb (DBG_serialPort + 3), 0x80 ; enable DLAB 
    outb (DBG_serialPort + 0), 0x0C ; set divisor (lo)
    outb (DBG_serialPort + 1), 0x00 ; (hi)
    outb (DBG_serialPort + 3), 0x03 ; 8 bits, no parity, one stop bit (standard)
    outb (DBG_serialPort + 2), 0xc7 ; Enable FIFO, clear, with 14 byte thresh
    outb (DBG_serialPort + 4), 0xbe ; RTS set and IRQ enabled
    outb (DBG_serialPort + 4), 0x1E ; loopback mode (to test)
    outb (DBG_serialPort + 0), 0xAE ; magic number to test DBG_serialPort 

    ;test serial against magic number
    inb ax, (DBG_serialPort + 0)
    cmp ax, 0xAE

    je .succ

.fail:
    mov esi, .msg_Fail
    call vga_give_fail
    ret

.succ:
    mov esi, .msg_Succ
    call vga_give_ok
    outb (DBG_serialPort + 4), 0x0F ;put in normal mode
    ret

.msg_Fail db "Serial could not be initialized (I disabled it hehe)", 0x0
.msg_Succ db "Serial has been initialized", 0x0

;
;   serialPutC
;       al -> character
;       
dbg_serial_putc:
    outb (DBG_serialPort), al
    ret
;
;   serialWrite
;       esi -> source (null terminated)
;
dbg_serial_write:
.lp:
    lodsb
    cmp al, 0
    je .done

    outb (DBG_serialPort), al
    jmp .lp
.done:
    ret
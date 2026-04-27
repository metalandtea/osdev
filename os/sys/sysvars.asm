;
;   Sysvars should be loaded with kernel in future so
;   these memory adresses are standard and always loaded with
;   kernel.
;
section .OS_VARS
; Timer
os_Timer dd 0x0

; VGA
os_VgaAddr dd 0x0
os_VgaSize dd 0x0
os_VgaCol db 0x0
os_CsrX dw 0x0
os_CsrY dw 0x0
os_ScrW dw 0x0
os_ScrH dw 0x0

;
; Debug Messages
;
os_MsgOk:   db "[OK]    ", 0x0
os_MsgErr:  db "[ERR]   ", 0x0

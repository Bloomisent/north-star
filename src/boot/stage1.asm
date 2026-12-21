org 0x7C00
bits 16

section .data
    hello_world db "hello world", 0
    hello_len equ $ - hello_world

section .text

main:
    ; INIT
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax      ; stack segment to 0
    mov sp, 0x7C00  ; stack pointer below the bootloader

    ; Main
    mov dl, 1 ; dl is the register I will be using to decide if it is upper or lower case. 1 is for lower, 0 is for upper
    mov al, 0x40 ; hex for '@', not A since loop will increment it anyways
    mov ah, 0x0e
    call alphabet

    mov si, hello_world ; load mem address of hello_world into al via dereference
    call print

    call kill

; ============ KILL ===============

kill:
    cli
    hlt

; ========== ALPHABET ============
; needs al as 0

alphabet:
    cmp al, 0x5A
    je .done_abc
    test dl, dl ; dl is the register which decides if it is upper or lower case
    jz .upper ; since dl is 0
    jmp .lower

.lower:
    inc al
    add al, 0x20 ; lower case variant
    int 0x10 ; bios interrupt, for printing
    sub al, 0x20 ; take away 0x20 from al so upper doesn't print invalid character.
    xor dl, dl ; reset to 0
    jmp alphabet

.upper:
    inc al
    int 0x10
    inc dl ; increment dl to 1
    jmp alphabet

.done_abc:
    ret

; ========== PRINT ============
; needs null terminated string in si

print:
    mov ah, 0x0e
    jmp .loop

.loop:
    mov al, [si] ; update al (it wont magically update dumbass)
    cmp al, 0 ; al is the register which has the current char
    je .done ; since al is 0 (null terminator)

    int 0x10 ; bios interrupt, for printing

    inc si ; increment pointer
    jmp .loop

.done:
    ret

times 510-($-$$) db 0
dw 0xaa55

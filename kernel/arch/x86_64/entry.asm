BITS 64

section .text
global _start
extern kernel_main
extern __bss_start
extern __bss_end

_start:
    cli

    mov rsp, 0x90000
    xor rbp, rbp

    ; Initialise BSS.
    lea rdi, [rel __bss_start]
    lea rcx, [rel __bss_end]
    sub rcx, rdi
    xor eax, eax
    rep stosb

    ; Call C++ kernel.
    call kernel_main

.halt:
    cli
    hlt
    jmp .halt

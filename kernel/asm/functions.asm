section .text:
global asm_sub

asm_sub:
    mov eax, edi
    sub eax, esi
    ret


; North Star - BIOS Stage 1
; Loads Stage 2 from disk into physical address 0x8000.

BITS 16
ORG 0x7C00

STAGE2_SECTORS equ 4
STAGE2_ADDRESS equ 0x8000

start:
    cli
    xor ax, ax

    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    sti
    cld

    ; Save the BIOS boot drive.
    mov [boot_drive], dl

    ; Read Stage 2: sectors 2-5, into 0000:8000.
    mov ah, 0x02
    mov al, STAGE2_SECTORS
    mov ch, 0x00
    mov cl, 0x02
    mov dh, 0x00
    mov dl, [boot_drive]
    mov bx, STAGE2_ADDRESS

    int 0x13
    jc disk_error

    ; Transfer control to Stage 2.
    jmp 0x0000:STAGE2_ADDRESS

disk_error:
    mov si, error_message
    call print_string

.halt:
    cli
    hlt
    jmp .halt

print_string:
    lodsb
    test al, al
    jz .done

    mov ah, 0x0E
    mov bh, 0x00
    int 0x10

    jmp print_string

.done:
    ret

boot_drive:
    db 0

error_message:
    db 'North Star: disk read failed!', 0

times 510 - ($ - $$) db 0
dw 0xAA55

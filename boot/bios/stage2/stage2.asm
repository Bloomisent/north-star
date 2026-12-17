BITS 16
ORG 0x8000

CODE32_SEG equ 0x08
DATA_SEG   equ 0x10
CODE64_SEG equ 0x18

PML4_ADDR equ 0x1000
PDPT_ADDR equ 0x2000
PD_ADDR   equ 0x3000

KERNEL_TEMP equ 0x10000
KERNEL_DEST equ 0x100000

KERNEL_SECTORS equ 13
KERNEL_DWORDS  equ (KERNEL_SECTORS * 512) / 4

start:
    cli
    cld

    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x9000

    ; Save BIOS boot drive.
    mov [boot_drive], dl

    ; --------------------------------------------------------
    ; Load kernel using BIOS INT 13h.
    ;
    ; Floppy CHS:
    ; Cylinder 0, Head 0, Sector 6.
    ; Reads sectors 6 through 18.
    ; --------------------------------------------------------

    mov ax, 0x1000
    mov es, ax
    xor bx, bx

    mov ah, 0x02
    mov al, KERNEL_SECTORS
    mov ch, 0
    mov cl, 6
    mov dh, 0
    mov dl, [boot_drive]

    int 0x13
    jc disk_error

    ; --------------------------------------------------------
    ; Enable A20.
    ; --------------------------------------------------------

    in al, 0x92
    or al, 00000010b
    and al, 11111110b
    out 0x92, al

    ; Load GDT.
    lgdt [gdt_descriptor]

    ; Enable protected mode.
    mov eax, cr0
    or eax, 1
    mov cr0, eax

    jmp dword CODE32_SEG:protected_mode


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
    mov bh, 0
    int 0x10

    jmp print_string

.done:
    ret


; ============================================================
; GDT
; ============================================================

align 8

gdt_start:
    dq 0

; 32-bit code
    dq 0x00CF9A000000FFFF

; Data
    dq 0x00CF92000000FFFF

; 64-bit code
    dq 0x00AF9A000000FFFF

gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start


boot_drive:
    db 0

error_message:
    db 'North Star: kernel disk read failed!', 0


; ============================================================
; 32-bit protected mode
; ============================================================

BITS 32

protected_mode:

    mov ax, DATA_SEG
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax

    mov esp, 0x90000

    ; --------------------------------------------------------
    ; Copy kernel from 0x10000 to 0x100000.
    ; --------------------------------------------------------

    mov esi, KERNEL_TEMP
    mov edi, KERNEL_DEST
    mov ecx, KERNEL_DWORDS
    rep movsd

    ; --------------------------------------------------------
    ; Clear page tables.
    ; --------------------------------------------------------

    mov edi, PML4_ADDR
    xor eax, eax
    mov ecx, (3 * 4096) / 4
    rep stosd

    ; PML4[0] -> PDPT
    mov dword [PML4_ADDR], PDPT_ADDR | 0x03

    ; PDPT[0] -> PD
    mov dword [PDPT_ADDR], PD_ADDR | 0x03

    ; Identity map first 1 GiB using 2 MiB pages.
    mov edi, PD_ADDR
    mov eax, 0x83
    xor ebx, ebx
    mov ecx, 512

.map_pages:
    mov dword [edi], eax
    mov dword [edi + 4], ebx

    add eax, 0x200000
    adc ebx, 0

    add edi, 8
    loop .map_pages

    ; Enable PAE.
    mov eax, cr4
    or eax, 1 << 5
    mov cr4, eax

    ; Set page table root.
    mov eax, PML4_ADDR
    mov cr3, eax

    ; Enable long mode.
    mov ecx, 0xC0000080
    rdmsr
    or eax, 1 << 8
    wrmsr

    ; Enable paging.
    mov eax, cr0
    or eax, 1 << 31
    mov cr0, eax

    ; Enter 64-bit mode.
    jmp CODE64_SEG:long_mode


; ============================================================
; 64-bit long mode
; ============================================================

BITS 64

long_mode:

    mov ax, DATA_SEG
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax

    mov rsp, 0x90000

    ; Jump to kernel entry at physical 0x100000.
    mov rax, KERNEL_DEST
    jmp rax


; Stage 2 occupies exactly four sectors.
times 2048 - ($ - $$) db 0

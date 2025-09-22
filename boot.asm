org 0x7c00
bits 16

_start:
jmp 0:kernel ; this is a far jump but could also be 'jmp kernel'
             ; I do the far jump if not using a BPB to set CS:IP registers...
             
DriveNumber: db 0

MSG db "Hello, World!", 0x0d, 0x0a, 0

TeletypeOutput:
 mov ah, 0x0e
 .l0:
  lodsb
  or al, al
  je .r0
  int 0x10
  jmp .l0
 .r0:
  ret

; Highly suggest adding a function/routine to check for the System Drive Parameters using AH=08h INT 13h as well...

CHSRead:
 
 

kernel:
 cli
 xor ax, ax
 mov ds, ax
 mov es, ax
 mov ss, ax
 mov sp, _start
 sti

 mov byte [DriveNumber], dl ; Save DriveNumber to a known location because we will need this in the future...

 mov si, MSG
 call TeletypeOutput

 mov al, 4
 mov ch, 0
 mov cl, 2
 mov dh, 0
 mov dl, byte [DriveNumber]
 call CHSRead

 cli
 lgdt [gdt_descriptor]
 mov eax, cr0
 or eax, 1
 mov cr0, eax

 jmp 0x08:protected_mode

gdt_start:
gdt_null: dd 0, 0
gdt_code:
 dw 0xffff
 db 0
 db 0
 db 10011010b
 db 11001111b
 db 0
gdt_data:
 dw 0xffff
 db 0
 db 0
 db 10010010b
 db 11001111b
 db 0
gdt_end:

gdt_descriptor:
 dw gdt_end - gdt_start - 1
 dd gdt_start

bits 32

protected_mode:


times (510-($-$$)) db 0
dw 0xaa55

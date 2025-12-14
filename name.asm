;-------------------------------------------------
; Самостоятельное задание (name.asm)
;-------------------------------------------------
%include 'in_out.asm'

SECTION .data
askMsg   db 'Как Вас зовут?', 0h
prefix   db 'Меня зовут ', 0h
filename db 'name.txt', 0h

SECTION .bss
input    resb 255
buffer   resb 300

SECTION .text
global _start

_start:
    mov eax, askMsg
    call sprintLF

    mov ecx, input
    mov edx, 255
    call sread

    mov edi, buffer
    mov esi, prefix
.copy1:
    lodsb
    cmp al, 0
    je .c1done
    stosb
    jmp .copy1
.c1done:

    mov esi, input
.copy2:
    lodsb
    cmp al, 0
    je .c2done
    stosb
    jmp .copy2
.c2done:

    mov al, 0
    stosb

    mov ecx, 0777o
    mov ebx, filename
    mov eax, 8
    int 80h

    mov esi, eax
    mov eax, buffer
    call slen

    mov edx, eax
    mov ecx, buffer
    mov ebx, esi
    mov eax, 4
    int 80h

    mov ebx, esi
    mov eax, 6
    int 80h

    call quit

slen:
    push ebx
    mov ebx, eax
    xor eax, eax
.loop:
    cmp byte [ebx], 0
    je .done
    inc ebx
    inc eax
    jmp .loop
.done:
    pop ebx
    ret

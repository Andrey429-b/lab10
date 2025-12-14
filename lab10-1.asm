;--------------------------------------------
; Лабораторная №10 (lab10-1.asm)
; Запись строки, введённой с клавиатуры, в файл readme.txt
;--------------------------------------------
%include 'in_out.asm'

SECTION .data
filename db 'readme.txt', 0h
msg      db 'Введите строку для записи в файл: ', 0h

SECTION .bss
contents resb 255

SECTION .text
global _start

_start:
    mov eax, msg
    call sprint

    mov ecx, contents
    mov edx, 255
    call sread

    mov ecx, 0777o
    mov ebx, filename
    mov eax, 8              ; sys_creat
    int 80h

    mov esi, eax

    mov eax, contents
    call slen

    mov edx, eax
    mov ecx, contents
    mov ebx, esi
    mov eax, 4              ; sys_write
    int 80h

    mov ebx, esi
    mov eax, 6              ; sys_close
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

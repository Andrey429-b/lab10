# ОТЧЁТ  
по лабораторной работе №10  

**Дисциплина:** Архитектура ЭВМ  
**Тема:** Работа с файлами средствами NASM  
**Студент:** Зайцев А.А.  
**Группа:** НКАбд-03-25  
**Город:** Москва  
**Год:** 2025  

---

## Цель работы
Приобретение навыков написания программ для работы с файлами в ОС Linux средствами NASM, а также изучение прав доступа к файлам.

---

## Используемое программное обеспечение
- Операционная система: Fedora Linux  
- Ассемблер: NASM  
- Компоновщик: ld  

---

## Ход выполнения работы

### Этап 1. Создание каталога и файлов лабораторной работы
Команды: `mkdir`, `cd`, `touch`, проверка `ls -l`.

![Этап 1](img1.jpg)

---

### Этап 2. Исходный код программы `lab10-1.asm`
Подготовлен исходный код для записи введённой строки в файл `readme.txt`.

![Этап 2](img2.jpg)

---

### Этап 3. Компиляция и компоновка программы
Сборка выполнена командами:
- `nasm -f elf -g -l lab10-1.lst lab10-1.asm`
- `ld -m elf_i386 -o lab10-1 lab10-1.o`

---

### Этап 4. Запуск программы и ввод строки
После запуска программы введена строка для записи в файл.

---

### Этап 5. Проверка содержимого файла `readme.txt`
Файл проверен командой `cat readme.txt`.

![Этап 3–5](img3.jpg)

---

### Этап 6. Запрет выполнения исполняемого файла
Командой `chmod 644 lab10-1` право на выполнение было убрано. При попытке запуска получена ошибка доступа (`Permission denied`).

![Этап 6](img4.jpg)

---

### Этап 7. Попытка выполнения файла исходного кода
Файлу `lab10-1.asm` были добавлены права на исполнение, однако запуск `.asm` приводит к ошибке (это текстовый файл, а не исполняемый бинарный).

![Этап 7](img5.jpg)

---

### Этап 8. Установка прав доступа (вариант 8)
- `readme-1.txt`: символьная запись прав `u=rw,g=wx,o=x`  
- `readme-2.txt`: восьмеричная запись прав `210`  
Проверка выполнена командой `ls -l readme-1.txt readme-2.txt`.

![Этап 8](img6.jpg)

---

## Задание для самостоятельной работы

### Этап 9. Программа `name.asm`
Программа выводит приглашение «Как Вас зовут?», принимает ФИО, создаёт `name.txt` и записывает в него строку «Меня зовут <ФИО>». Проверка выполнена командой `cat name.txt`.

![Этап 9](img7.jpg)

---

## Листинги программ

### `lab10-1.asm`
```asm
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
    ; --- Вывод сообщения
    mov eax, msg
    call sprint

    ; --- Ввод строки
    mov ecx, contents
    mov edx, 255
    call sread

    ; --- Создание/очистка файла (sys_creat)
    mov ecx, 0777o
    mov ebx, filename
    mov eax, 8              ; sys_creat
    int 80h

    mov esi, eax            ; дескриптор файла

    ; --- Длина строки
    mov eax, contents
    call slen

    ; --- Запись в файл (sys_write)
    mov edx, eax
    mov ecx, contents
    mov ebx, esi
    mov eax, 4              ; sys_write
    int 80h

    ; --- Закрыть файл (sys_close)
    mov ebx, esi
    mov eax, 6              ; sys_close
    int 80h

    call quit

;-------------------------------------------------
; slen — длина 0-терминированной строки
; Вход:  eax = адрес строки
; Выход: eax = длина
;-------------------------------------------------
slen:
    push ebx
    mov ebx, eax
    xor eax, eax
.len_loop:
    cmp byte [ebx], 0
    je .len_done
    inc ebx
    inc eax
    jmp .len_loop
.len_done:
    pop ebx
    ret

```

### `name.asm`
```asm
;-------------------------------------------------
; Самостоятельное задание (name.asm)
; Ввод ФИО и запись в файл name.txt строки "Меня зовут <ФИО>"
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
    ; --- вывод вопроса
    mov eax, askMsg
    call sprintLF

    ; --- ввод строки
    mov ecx, input
    mov edx, 255
    call sread

    ; --- формируем строку "Меня зовут <имя>"
    mov edi, buffer

    mov esi, prefix
.copy_prefix:
    lodsb
    cmp al, 0
    je .prefix_done
    stosb
    jmp .copy_prefix
.prefix_done:

    mov esi, input
.copy_input:
    lodsb
    cmp al, 0
    je .input_done
    stosb
    jmp .copy_input
.input_done:

    mov al, 0
    stosb

    ; --- создаём файл name.txt
    mov ecx, 0777o
    mov ebx, filename
    mov eax, 8              ; sys_creat
    int 80h

    mov esi, eax

    ; --- длина строки
    mov eax, buffer
    call slen

    ; --- запись в файл
    mov edx, eax
    mov ecx, buffer
    mov ebx, esi
    mov eax, 4              ; sys_write
    int 80h

    ; --- закрыть файл
    mov ebx, esi
    mov eax, 6              ; sys_close
    int 80h

    call quit

;-------------------------------------------------
; slen — длина 0-терминированной строки
;-------------------------------------------------
slen:
    push ebx
    mov ebx, eax
    xor eax, eax
.len_loop:
    cmp byte [ebx], 0
    je .len_done
    inc ebx
    inc eax
    jmp .len_loop
.len_done:
    pop ebx
    ret

```

---

## Вывод
В ходе выполнения лабораторной работы освоены системные вызовы Linux для работы с файлами (создание, запись, закрытие), а также управление правами доступа к файлам с помощью `chmod`. Получены практические навыки разработки программ на NASM для взаимодействия с файловой системой.

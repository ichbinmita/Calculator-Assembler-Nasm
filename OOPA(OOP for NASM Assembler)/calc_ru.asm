; calculator.asm - простой калькулятор для Windows x64
; Компиляция: nasm -f win64 calculator.asm
; Линковка: link /subsystem:console /entry:main calculator.obj kernel32.lib

default rel
extern GetStdHandle, WriteConsoleA, ReadConsoleA, ExitProcess
extern printf, scanf

section .data
    msg1        db 'Введите первое число: ', 0
    msg2        db 'Введите оператор (+, -, *, /): ', 0
    msg3        db 'Введите второе число: ', 0
    result_msg  db 'Результат: %d', 13, 10, 0
    error_msg   db 'Ошибка: деление на ноль!', 13, 10, 0
    invalid_msg db 'Неверный оператор!', 13, 10, 0
    format_int  db '%d', 0
    format_char db ' %c', 0
    
section .bss
    num1    resd 1
    num2    resd 1
    op      resb 2
    input   resb 32

section .text
global main

main:
    push    rbp
    mov     rbp, rsp
    sub     rsp, 32
    
    ; Ввод первого числа
    lea     rcx, [msg1]
    call    printf
    
    lea     rcx, [format_int]
    lea     rdx, [num1]
    call    scanf
    
    ; Ввод оператора
    lea     rcx, [msg2]
    call    printf
    
    lea     rcx, [format_char]
    lea     rdx, [op]
    call    scanf
    
    ; Ввод второго числа
    lea     rcx, [msg3]
    call    printf
    
    lea     rcx, [format_int]
    lea     rdx, [num2]
    call    scanf
    
    ; Выполнение операции
    mov     eax, [num1]
    mov     ebx, [num2]
    mov     cl, [op]
    
    cmp     cl, '+'
    je      addition
    cmp     cl, '-'
    je      subtraction
    cmp     cl, '*'
    je      multiplication
    cmp     cl, '/'
    je      division
    
    ; Неверный оператор
    lea     rcx, [invalid_msg]
    call    printf
    jmp     exit

addition:
    add     eax, ebx
    jmp     show_result

subtraction:
    sub     eax, ebx
    jmp     show_result

multiplication:
    imul    eax, ebx
    jmp     show_result

division:
    test    ebx, ebx
    jz      division_error
    cdq
    idiv    ebx
    jmp     show_result

division_error:
    lea     rcx, [error_msg]
    call    printf
    jmp     exit

show_result:
    mov     edx, eax
    lea     rcx, [result_msg]
    call    printf

exit:
    xor     rax, rax
    call    ExitProcess
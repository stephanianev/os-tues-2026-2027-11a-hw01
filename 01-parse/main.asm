default rel

section .data
    number db "0099", 0
    buffer times 20 db 0

section .text
    global _start

parse:
    xor rbx, rbx                ; резултат = 0
.loop:
    xor rax, rax                ; нулираме целия rax
    mov al, [rsi]               ; четем един байт (al е най- малката част от rax)
    cmp al, 0                   ; нулев байт ли е?
    je .done
    sub rax, 48                 ; в ASCII '0' = 48 => реалната стойност на цифрата

    ; възможно е да се замести с imul rbx, rbx, 10
    
    mov rcx, rbx                ; rcx = x
    add rbx, rbx                ; 2x
    add rbx, rbx                ; 4x
    add rbx, rcx                ; 5x
    add rbx, rbx                ; 10x
    add rbx, rax                ; + следващата цифрата

    inc rsi
    jmp .loop
.done:
    ret

print:
    ; Поставете функцията print от задачата в час
    ret

_start:
    mov rsi, number
    call parse

    ; Добавете 1 към полученото число

    call print

    mov rax, 60
    mov rdi, 0
    syscall

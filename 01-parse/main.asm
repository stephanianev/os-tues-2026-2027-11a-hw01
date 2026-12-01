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
    mov al, [rsi]               ; четем един байт (al е най- малката част от rax / [rsi] - чете съдържанието на адреса, а не самия адрес)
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
    mov rax, rbx                ; копие на числото, с което работим
    mov rdi, buffer
    add rdi, 20                 ; отместваме курзера към края на buffer
    mov rcx, 10
    xor r8, r8                  ; брояч за броя цифри
.digit:
    xor rdx, rdx                ; чистим делимото
    div rcx                     ; rax = частно, rdx = остатък (разделяме числото на единици)
    add dl, 48                  ; цифра -> ASCII (dl - най- ниския байт на rdx, защото остатъкът е под 10)
    dec rdi                     ; мести курзера един символ назад
    mov [rdi], dl               ; [rdi] - "запиши на адреса", а не "пренапиши адреса"
    inc r8
    cmp rax, 0
    jne .digit

    mov rsi, rdi                ; начало на текста
    mov rdx, r8                 ; дължина
    mov rax, 1                  ; sys_write
    mov rdi, 1                  ; stdout
    syscall
    ret

_start:
    mov rsi, number
    call parse

    add rbx, 1

    call print

    mov rax, 60
    mov rdi, 0
    syscall

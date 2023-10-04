%define OFFSET_APROBADO 1
%define OFFSET_PAGADOR 8
%define OFFSET_COBRADOR 16
%define OFFSET_PAGOT 24

%define OFFSET_CANTRECHAZADOS 1
%define OFFSET_APROBADOS 8
%define OFFSET_RECHAZADOS 16
%define OFFSET_SPLITTED 24

%define OFFSET_NEXT 8

section .text

global contar_pagos_aprobados_asm
global contar_pagos_rechazados_asm

global split_pagos_usuario_asm

extern malloc
extern free
extern strcmp


;########### SECCION DE TEXTO (PROGRAMA)

; uint8_t contar_pagos_aprobados_asm(list_t* pList, char* usuario);
;list_t* pList --> RDI, char* usuario --> RSI

contar_pagos_aprobados_asm:

    push rbp
    mov rbp, rsp

    ;mov rsi, r8
    mov rdx, [rdi + 8] ; rdx --> *last
    mov rcx, [rdi]     ; rcx --> *first
    mov r10, rcx
    mov rcx, [rcx]     ; rcx --> first = *data
    xor r9, r9

    aprobadosLoop:
    mov rdi, [rcx + OFFSET_COBRADOR] ; rdi = *char cobrador
    
    push rdx
    push rcx
    push r10
    push r9
    
    call strcmp
    
    pop r9
    pop r10
    pop rcx
    pop rdx
    
    cmp al, 0
    
    jne seguirLoop
    
    mov rdi, [rcx + OFFSET_APROBADO] ; rdi = bool aprobado
    cmp rdi, 1
    
    jne seguirLoop
    
    add r9, 1   ;r9 += monto

    seguirLoop:

    cmp rdx, rcx    ;rdx = *last. Quiero saber si estoy en el ultimo elemento
    je aprobadosFin
    mov rcx, [r10 + 8]
    mov r10, rcx
    jmp aprobadosLoop

    aprobadosFin:
    mov rax, r9
    pop rbp
    ret

; uint8_t contar_pagos_rechazados_asm(list_t* pList, char* usuario);
contar_pagos_rechazados_asm:
    push rbp
    mov rbp, rsp

    ;mov rsi, r8
    mov rdx, [rdi + 8] ; rdx --> *last
    mov rcx, [rdi]     ; rcx --> *first
    mov r10, rcx
    mov rcx, [rcx]     ; rcx --> first = *data
    xor r9, r9

    rechazadosLoop:
    mov rdi, [rcx + OFFSET_COBRADOR] ; rdi = *char cobrador
    
    push rdx
    push rcx
    push r10
    push r9
    
    call strcmp
    
    pop r9
    pop r10
    pop rcx
    pop rdx
    
    cmp al, 0
    
    jne seguirLoop2
    
    mov rdi, [rcx + OFFSET_APROBADO] ; rdi = bool aprobado
    cmp rdi, 0
    
    jne seguirLoop2
    
    add r9, 1   

    seguirLoop2:

    cmp rdx, rcx    ;rdx = *last. Quiero saber si estoy en el ultimo elemento
    je rechazadosFin
    mov rcx, [r10 + 8]
    mov r10, rcx
    ;mov rcx, [rcx]
    jmp rechazadosLoop

    rechazadosFin:
    mov rax, r9
    pop rbp
    ret

; pagoSplitted_t* split_pagos_usuario_asm(list_t* pList, char* usuario);
split_pagos_usuario_asm:
    push rbp
    mov rbp, rsp

    mov r9, rdi
    mov r10, rsi

    mov rdi, 24

    call malloc     ;hago espacio para el pagoSplitted_t

    mov r11, rax
    mov rdi, r9
    mov rsi, r10

    call contar_pagos_aprobados_asm

    mov [r11], rax

    call contar_pagos_rechazados_asm

    mov [r11 + 1], rax
    
    

    pop rbp
    ret

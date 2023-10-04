global mezclarColores


section .data

blue: dq 0x0C080400, 0xFFFFFFFF
green: dq 0x0d090501, 0xFFFFFFFF
red: dq 0x0e0a0602, 0xFFFFFFFF
alpha: dq 0x0f0b0703, 0xFFFFFFFF  
primerCaso: dq 0xFF000201, 0xFFFFFFFF
segundoCaso: dq 0xFF010002, 0xFFFFFFFF
;########### SECCION DE TEXTO (PROGRAMA)
section .text

;void mezclarColores( uint8_t *X RDI, uint8_t *Y RSI, uint32_t width RDX, uint32_t height RCX);
mezclarColores:

    push rbp
    mov rbp, rsp

    mov rax, rdx
    mul rcx
    shl rdx, 32
    mov edx, eax
    shr rdx, 2
    mov r11B, 0xFF

    movdqu xmm9, [blue]
    movdqu xmm10, [green]
    movdqu xmm11, [red]
    movdqu xmm12, [alpha]
    movdqu xmm8, [primerCaso]
    movdqu xmm13, [segundoCaso]
    xorps xmm0, xmm0

    ciclo:
        movdqu xmm1, [rdi]
        pextrq [rsi], xmm1, 0
        pextrq [rsi + 4], xmm1, 1
        movdqa xmm2, xmm1
        movdqa xmm3, xmm1
        movdqa xmm4, xmm1

        pshufb xmm1, xmm9
        movdqa xmm5, xmm1

        pshufb xmm2, xmm10
        movdqa xmm6, xmm2

        pshufb xmm3, xmm11
        movdqa xmm7, xmm3
        
        pcmpgtb xmm1, xmm2
        pcmpgtb xmm2, xmm3
        andps xmm1, xmm2

        mov r12, 0
        
        comparacion1:
        cmp r12, 4
        je finComparacion1

        pextrb r10, xmm1, 0
        cmp r10B, r11B
        je caso1
        inc r12
        psrldq xmm1, 4
        jmp comparacion1

        caso1:
        movd xmm0,[rdi + r12]
        pshufb xmm0, xmm8
        pextrd [rsi + r12], xmm0, 0
        add rsi, 4
        inc r12
        psrldq xmm1, 4
        jmp comparacion1

        finComparacion1:
        pcmpgtb xmm7, xmm6
        pcmpgtb xmm6, xmm5
        andps xmm6, xmm7

        mov r12, 0
        
        comparacion2:
        cmp r12, 4
        je finComparacion2

        pextrb r10, xmm1, 0
        cmp r10B, r11B
        je caso2
        inc r12
        psrldq xmm1, 4
        jmp comparacion2

        caso2:
        movd xmm0,[rdi + r12]
        pshufb xmm0, xmm8
        pextrd [rsi + r12], xmm0, 0
        add rsi, 4
        inc r12
        psrldq xmm1, 4
        jmp comparacion2

        finComparacion2:
        add rdi, 16
        add rsi, 16
        sub rdx, 4
        cmp rdx, 0
        jne ciclo

    pop rbp
    ret
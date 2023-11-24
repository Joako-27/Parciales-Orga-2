global combinarImagenes_asm


section .data

;blue_mask1: dq 0xFFFFFFFF0C080400, 0xFFFFFFFFFFFFFFFF
blue_mask1: dq 0xFFFFFFFFFFFF0400, 0xFFFFFFFFFFFFFFFF
;green_mask1: dq 0xFFFFFFFF0D090501, 0xFFFFFFFFFFFFFFFF
green_mask1: dq 0xFFFFFFFFFFFF0501, 0xFFFFFFFFFFFFFFFF
;red_mask1: dq 0xFFFFFFFF0E0A0602, 0xFFFFFFFFFFFFFFFF
red_mask1: dq 0xFFFFFFFFFFFF0602, 0xFFFFFFFFFFFFFFFF
alpha_mask: times 2 dq 0xFFFF000000000000

blue_mask2: dq 0xFFFFFF01FFFFFF00, 0xFFFFFF03FFFFFF02
green_mask2: dq 0xFFFFFFFF0100FFFF, 0xFFFFFFFF0302FFFF  ;este es diferente porque estoy moviendo words
red_mask2: dq 0xFF01FFFFFF00FFFF, 0xFF03FFFFFF02FFFF

word_a_byte: dq 0x0E0C0A0806040200, 0xFFFFFFFFFFFFFFFF

;########### SECCION DE TEXTO (PROGRAMA)
section .text

;void combinarImagenes(uint8_t *src1, uint8_t *src2, uint8_t *dst, uint32_t width, uint32_t height)
;RDI: *src1
;RSI: *src2
;RDX: *dst
;RCX: width
;R8: height
combinarImagenes_asm:
    push rbp
    mov rbp, rsp
    mov r9, rcx
    movdqu xmm6, [blue_mask1]
    movdqu xmm7, [green_mask1]
    movdqu xmm8, [red_mask1]
    movdqu xmm11, [blue_mask2]
    movdqu xmm12, [green_mask2]
    movdqu xmm13, [red_mask2]
    movdqu xmm15, [alpha_mask]

    .ciclo2:
    movdqu xmm0, [rdi]  ;guardo 4 pixeles de la primera imagen
    movdqu xmm1, [rsi]  ;guardo 4 pixeles de la segunda imagen

    ;pmovzxbw xmm0, xmm0    si paso a word entonces no puedo hacer shuffle a toda la info junta
    ;pmovzxbw xmm1, xmm1

    movdqa xmm2, xmm0   ;copia de pixeles de la primera imagen
    movdqa xmm3, xmm0   ;copia de pixeles de la primera imagen
    movdqa xmm4, xmm1   ;copia de pixeles de la segunda imagen
    movdqa xmm5, xmm1   ;copia de pixeles de la segunda imagen

    pshufb xmm0, xmm6   ; me separo los azules de la primera imagen
    pshufb xmm1, xmm6   ; me separo los azules de la segunda imagen

    pshufb xmm2, xmm7   ; verdes del primero
    pshufb xmm4, xmm7   ; verdes del segundo
    pmovzxbw xmm2, xmm2 ;convierto los pixeles de byte a word para que no haya problemas de signo en el cmp
    pmovzxbw xmm4, xmm4
    movdqa xmm9, xmm2   ; hago una copia de los verdes del primero
    movdqa xmm10, xmm2  ; otra copia 
    
    pshufb xmm3, xmm8   ; rojos del primero
    pshufb xmm5, xmm8   ; rojos del segundo

    paddusb xmm0, xmm5  ; sumo los azules del primero con los rojos del segundo
    pshufb xmm0, xmm11  ; dejo al resultado en la posicion de los azules
    pmovzxbw xmm0, xmm0 ; extiendo el resultado a word

    psubusb xmm1, xmm3  ; resto los azules del segundo con los rojos del primero
    pshufb xmm1, xmm13  ; dejo el resultado en la posicion de los rojos
    pmovzxbw xmm1, xmm1 ; extiendo el resultado a word

    pcmpgtw xmm2, xmm4  ;comparo los verdes del primero con los del segundo
    psubusw xmm9, xmm4  ;resto los verdes del primero con los del segundo
    andps xmm9, xmm2    ;solo los casos en los que G1 > G2 sobreviven
    pavgw xmm10, xmm4   ;hago el average entre los verdes del primero y el segundo
    movdqa xmm14, xmm2  ;duplico la mascara para no perderla
    pandn xmm14, xmm10  ;aca quedan los average que no cumplen que G1 > G2
    orps xmm9, xmm14    ;junto los resultados
    pshufb xmm9, xmm12  ;dejo el resultado en la posicion de los verdes

    orps xmm0, xmm1     ;junto los resultados de los azules con los rojos
    orps xmm0, xmm9     ;junto los resultados de los verdes con los demas
    orps xmm0, xmm15    ;le agrego el alpha

    movdqu xmm1, [word_a_byte]  ;me quede sin registros, no me queda de otra que ir a memoria en cada iteracion
    pshufb xmm0, xmm1   ; transformo las words a bytes otra vez
    
    movdqu [rdx], xmm0  ;guardo los resultados en la imagen destino


    add rdx, 4  ;no sé por qué hay que avanzar de a 4 si trabajo de a 2 pixeles, pero si avanzo de a 2 da resultados incorrectos
    add rdi, 4
    add rsi, 4
    sub rcx, 4
    cmp rcx, 0
    jg .ciclo2
    cmp r8, 0
    je .fin3
    dec r8
    add rcx, r9
    jmp .ciclo2
    
    .fin3:

    pop rbp
    ret
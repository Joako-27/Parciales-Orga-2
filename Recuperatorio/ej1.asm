; /** defines bool y puntero **/
%define NULL 0
%define TRUE 1
%define FALSE 0
%define FIRST_OFFSET 0
%define LAST_OFFSET 8
%define LIST_SIZE 16
%define NEXT_OFFSET 0
%define PREVIOUS_OFFSET 8
%define TYPE_OFFSET 16
%define HASH_OFFSET 24
%define NODO_SIZE 32

section .data

section .text

global string_proc_list_create_asm
global string_proc_node_create_asm
global string_proc_list_add_node_asm
global string_proc_list_concat_asm

; FUNCIONES auxiliares que pueden llegar a necesitar:
extern calloc
extern malloc
extern free
extern str_concat

;string_proc_list* string_proc_list_create_asm(void);
string_proc_list_create_asm:

push rbp
mov rbp, rsp

mov rdi, LIST_SIZE

call malloc 
mov rdi, NULL
mov [rax+FIRST_OFFSET], rdi
mov [rax+LAST_OFFSET], rdi
pop rbp
ret

;string_proc_node* string_proc_node_create_asm(uint8_t type, char* hash);
;DIL: type
;RSI: hash
string_proc_node_create_asm:
push rbp
mov rbp, rsp
push r12
push r13

xor r12, r12

mov r12b, dil
mov r13, rsi

mov rdi, NODO_SIZE
call malloc 

mov rdi, NULL
mov byte[rax+TYPE_OFFSET], r12b
mov [rax+HASH_OFFSET], r13
mov [rax+PREVIOUS_OFFSET], rdi
mov [rax+NEXT_OFFSET], rdi

pop r13
pop r12
pop rbp
ret

;void string_proc_list_add_node_asm(string_proc_list* list, uint8_t type, char* hash)
;RDI list
;SIL type
;RDX hash
string_proc_list_add_node_asm:
push rbp
mov rbp, rsp
push r12
sub rsp, 8

mov r12, rdi

mov dil, sil
mov rsi, rdx
call string_proc_node_create_asm ; creo el nodo con el hash y el type
mov r8, [r12 + LAST_OFFSET]
cmp r8, 0
je .EsPrimero

mov r8, [r12 + LAST_OFFSET]
mov [r8+NEXT_OFFSET], rax   ; actualizo en el ultimo nodo que el siguiente es el nuevo 
mov [rax+PREVIOUS_OFFSET], r8   ; actualizo en el nuevo nodo que el anterior es el que era ultimo antes

.EsPrimero:
mov [r12+LAST_OFFSET], rax      ; actualizo en la lista que ahora el nuevo nodo es el ultimo
mov r9, [r12+FIRST_OFFSET]
cmp r9, 0
jne .fin1
mov [r12+FIRST_OFFSET], rax      ; si la lista no tenia elementos, ahora el nuevo nodo es tambien el primero

.fin1:

add rsp, 8
pop r12
pop rbp
ret

;char* string_proc_list_concat_asm(string_proc_list* list, uint8_t type, char* hash)
;RDI list
;SIL type
;RDX hash

string_proc_list_concat_asm:
push rbp
mov rbp, rsp
push r12
push r13
push r14
push r15

xor r13, r13
mov r12, [rdi+FIRST_OFFSET] ;guardo el puntero al primer elemento
mov r13b, sil               ;guardo el type
mov r14, rdx                ;guardo el hash
mov r15, [rdi+LAST_OFFSET]  ;guardo el puntero al ultimo elemento

.ciclo:
mov r8b, byte[r12+TYPE_OFFSET]  ;guardo el tipo del nodo actual
cmp r8b, r13b                   ;me fijo si es el mismo tipo que el pasado por parametro
jne .noIguales
mov rdi, r14                    ;si son iguales, meto el hash actual a rdi
mov rsi, [r12+HASH_OFFSET]      ;meto el hash del nodo en rsi
call str_concat                 ;los concateno
mov r14, rax                    ;me guardo el string nuevo en r14

.noIguales:
;cmp r12, r15                    ;me fijo si el nodo actual es el ultimo
;jne .fin2                       ;si es, termino
mov r12, [r12+NEXT_OFFSET]      ;si no, voy al siguiente
cmp r12, 0
je .fin2
jmp .ciclo

.fin2:
mov rax, r14                    ;pongo el string concatenado en rax
pop r15
pop r14
pop r13
pop r12
pop rbp
ret

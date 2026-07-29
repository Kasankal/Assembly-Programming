
; procedures.asm — Task 5

global factorial
global str_len
global max3
global uint_to_dec
global sum_array

section .text


factorial:
    push rbx                ; ← CALLEE-SAVE: preserve caller's rbx
    mov  rbx, rdi           ; rbx = n  (will survive the recursive CALL)

    cmp  rdi, 1
    jle  .base              ; n <= 1: return 1

    dec  rdi                ; arg = n - 1
    call factorial          ; rax = (n-1)!   (recursive; factorial preserves rbx)
    imul rax, rbx           ; rax = n * (n-1)! = n!
    jmp  .done

.base:
    mov  rax, 1             ; 0! = 1! = 1

.done:
    pop  rbx                ; ← RESTORE caller's rbx
    ret


; 2. str_len(str: rdi) -> rax

str_len:
    xor  rax, rax           ; length = 0
.sl_loop:
    cmp  byte [rdi + rax], 0
    je   .sl_done
    inc  rax
    jmp  .sl_loop
.sl_done:
    ret


; 3. max3(a: rdi, b: rsi, c: rdx) -> rax

max3:
    mov  rax, rdi           ; assume a is maximum
    cmp  rsi, rax
    jle  .m3c
    mov  rax, rsi           ; b is larger
.m3c:
    cmp  rdx, rax
    jle  .m3done
    mov  rax, rdx           ; c is largest
.m3done:
    ret


; 4. uint_to_dec(n: rdi, buf: rsi) -> rax

uint_to_dec:
    push rbx                ; ← CALLEE-SAVE

    mov  r9, rsi            ; r9 = buf start (persists through div loop)

    test rdi, rdi           ; n == 0 ?
    jnz  .u2d_nonzero
    mov  byte [r9],     '0'
    mov  byte [r9 + 1], 0
    mov  rax, 1
    pop  rbx
    ret

.u2d_nonzero:
    lea  rbx, [r9 + 20]    ; rbx = one-past-end of 21-byte workspace
    mov  byte [rbx], 0     ; plant NUL terminator
    mov  rax, rdi          ; rax = n
    mov  rcx, 10           ; divisor (caller-saved: no push required)
    xor  r8,  r8           ; digit count = 0

.u2d_digit:
    xor  rdx, rdx
    div  rcx               ; rax = rax/10;  rdx = rax mod 10
    dec  rbx
    add  dl, '0'
    mov  [rbx], dl         ; store digit right-to-left
    inc  r8
    test rax, rax
    jnz  .u2d_digit

    ; Copy r8 bytes from rbx (first/most-significant digit) to r9 (buf start)
    mov  rcx, r8
.u2d_copy:
    mov  al,  [rbx]
    mov  [r9], al
    inc  rbx
    inc  r9
    dec  rcx
    jnz  .u2d_copy
    mov  byte [r9], 0      ; null-terminate

    mov  rax, r8           ; return digit count
    pop  rbx               ; ← RESTORE
    ret


; 5. sum_array(arr: rdi, n: rsi) -> rax


sum_array:
    xor  rax, rax           ; sum = 0
    test rsi, rsi
    jz   .sa_done           ; n == 0: return 0
    xor  rcx, rcx           ; index i = 0
.sa_loop:
    add  rax, [rdi + rcx*8] ; sum += arr[i]
    inc  rcx
    cmp  rcx, rsi           ; i < n ?
    jb   .sa_loop
.sa_done:
    ret
; Module 1: Input and data storage
; Excerpt from main.asm. Assemble and run main.asm, not this file.

; =====================================================
; MODULE 1: INPUT AND DATA STORAGE
; =====================================================
READ_INPUT PROC
    ; Time complexity: O(N) - one burst time is read for each process
    push ax
    push bx
    push cx
    push dx
    push si
    push di

; read number of processes
N_AGAIN:
    lea dx, MSG_N
    call PRINT_STR
    call READ_NUM
    cmp ax, 1               ; reject below 1
    jb N_BAD
    cmp ax, 5               ; reject above 5
    ja N_BAD
    mov N, al
    jmp N_OK
N_BAD:
    lea dx, MSG_BAD
    call PRINT_STR
    jmp N_AGAIN
N_OK:

; read burst time of each process
    xor si, si              ; process index
    xor di, di              ; word offset
B_LOOP:
    mov al, N
    cbw
    cmp si, ax
    jae B_DONE

    mov ax, si              ; set process ID
    inc al
    mov PROC_ID[si], al

B_AGAIN:
    lea dx, MSG_B1
    call PRINT_STR
    mov dl, PROC_ID[si]     ; print process number
    add dl, '0'
    call PRINT_CHAR
    lea dx, MSG_B2
    call PRINT_STR
    call READ_NUM
    cmp ax, 1               ; reject zero or negative
    jb B_BAD
    cmp ax, 99              ; reject too large
    ja B_BAD
    mov BURST[di], ax       ; store burst
    mov ORIG_BURST[di], ax  ; store reference copy
    inc si
    add di, 2
    jmp B_LOOP
B_BAD:
    lea dx, MSG_BAD
    call PRINT_STR
    jmp B_AGAIN
B_DONE:

; read time quantum
Q_AGAIN:
    lea dx, MSG_Q
    call PRINT_STR
    call READ_NUM
    cmp ax, 1
    jb Q_BAD
    cmp ax, 99
    ja Q_BAD
    mov QUANTUM, ax
    jmp Q_OK
Q_BAD:
    lea dx, MSG_BAD
    call PRINT_STR
    jmp Q_AGAIN
Q_OK:

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
READ_INPUT ENDP

; read a decimal number from keyboard, result in AX
; returns 0 if input is empty or not a number
READ_NUM PROC
    ; Time complexity: O(d) - d = digits typed
    push bx
    push cx
    push dx
    xor bx, bx              ; number
    xor cx, cx              ; bad input flag
RN_LOOP:
    mov ah, 08h             ; read one character (no echo)
    int 21h
    cmp al, 13              ; Enter ends input
    je RN_END
    mov dl, al              ; show the typed character
    call PRINT_CHAR
    cmp al, '0'
    jb RN_BADCHAR
    cmp al, '9'
    ja RN_BADCHAR
    sub al, '0'
    xor ah, ah
    mov dx, ax              ; digit
    mov ax, bx              ; number = number * 10
    shl bx, 1
    shl bx, 1
    add bx, ax
    shl bx, 1
    add bx, dx              ; number = number + digit
    cmp bx, 99              ; keep it small
    jbe RN_LOOP
    mov bx, 100
    jmp RN_LOOP
RN_BADCHAR:
    mov cx, 1
    jmp RN_LOOP
RN_END:
    lea dx, CRLF
    call PRINT_STR
    cmp cx, 0
    je RN_RET
    xor bx, bx              ; bad input gives 0
RN_RET:
    mov ax, bx
    pop dx
    pop cx
    pop bx
    ret
READ_NUM ENDP

; print string at DX (one DOS call for the whole message, fast)
PRINT_STR PROC
    push ax
    mov ah, 09h
    int 21h
    pop ax
    ret
PRINT_STR ENDP

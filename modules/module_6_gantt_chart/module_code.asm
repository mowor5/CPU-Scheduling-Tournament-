; Module 6: Gantt chart and final results
; Excerpt from main.asm. Assemble and run main.asm, not this file.

; =====================================================
; MODULE 6: SCREEN OUTPUT (TABLES, GANTT, RESULT)
; =====================================================
PRINT_RESULTS PROC
    ; Time complexity: O(N + S) - tables are O(N), the Round Robin chart is O(S)
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    ; input summary
    lea dx, T_INPUT
    call PRINT_STR
    call PRINT_INPUT
    lea dx, MSG_TC_IN
    call PRINT_STR

    ; ----- FCFS -----
    lea dx, T_FCFS
    call PRINT_STR
    lea dx, MSG_GANTT
    call PRINT_STR
    lea si, SEQ_FCFS
    lea di, END_FCFS
    mov cl, N
    xor ch, ch
    call PRINT_GANTT
    call NEWLINE
    lea si, WAIT_FCFS
    lea di, COMP_FCFS
    lea bx, PROC_ID
    call PRINT_TABLE
    mov ax, AVG_TAT_FCFS
    mov bx, AVG_WT_FCFS
    call PRINT_AVGS
    lea dx, MSG_TC_FCFS
    call PRINT_STR

    ; ----- SJF -----
    lea dx, T_SJF
    call PRINT_STR
    lea dx, MSG_GANTT
    call PRINT_STR
    lea si, SEQ_SJF
    lea di, END_SJF
    mov cl, N
    xor ch, ch
    call PRINT_GANTT
    call NEWLINE
    lea si, WAIT_SJF
    lea di, COMP_SJF
    lea bx, SORT_ID
    call PRINT_TABLE
    mov ax, AVG_TAT_SJF
    mov bx, AVG_WT_SJF
    call PRINT_AVGS
    lea dx, MSG_TC_SJF
    call PRINT_STR

    ; ----- Round Robin -----
    lea dx, T_RR
    call PRINT_STR
    lea dx, MSG_GANTT
    call PRINT_STR
    lea si, SEQ_RR
    lea di, RR_END
    mov cx, SLICES
    call PRINT_GANTT
    call NEWLINE
    lea si, WAIT_RR
    lea di, COMP_RR
    lea bx, PROC_ID
    call PRINT_TABLE
    mov ax, AVG_TAT_RR
    mov bx, AVG_WT_RR
    call PRINT_AVGS
    lea dx, MSG_TC_RR
    call PRINT_STR
    mov ax, SLICES
    call PRINT_NUM
    call NEWLINE

    ; ----- final comparison -----
    lea dx, T_FINAL
    call PRINT_STR
    lea dx, MSG_SUMH
    call PRINT_STR

    lea dx, N_FCFS
    call PRINT_STR
    mov ax, AVG_WT_FCFS
    mov dh, 14
    call PRINT_AVG_W
    mov ax, AVG_TAT_FCFS
    call PRINT_AVG
    call NEWLINE

    lea dx, N_SJF
    call PRINT_STR
    mov ax, AVG_WT_SJF
    mov dh, 14
    call PRINT_AVG_W
    mov ax, AVG_TAT_SJF
    call PRINT_AVG
    call NEWLINE

    lea dx, N_RR
    call PRINT_STR
    mov ax, AVG_WT_RR
    mov dh, 14
    call PRINT_AVG_W
    mov ax, AVG_TAT_RR
    call PRINT_AVG
    call NEWLINE

    call PRINT_BEST

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
PRINT_RESULTS ENDP

; show the burst times and the quantum that were entered
PRINT_INPUT PROC
    ; Time complexity: O(N)
    push ax
    push bx
    push cx
    push dx
    lea dx, MSG_HDR_IN
    call PRINT_STR
    xor bx, bx              ; word index
    mov cl, N
    xor ch, ch
PI_LOOP:
    lea dx, MSG_PROC
    call PRINT_STR
    mov ax, bx              ; process number = index / 2 + 1
    shr ax, 1
    inc ax
    mov dh, 9
    call PRINT_NUM_W
    mov ax, ORIG_BURST[bx]
    mov dh, 1
    call PRINT_NUM_W
    call NEWLINE
    add bx, 2
    loop PI_LOOP
    lea dx, MSG_QUANT
    call PRINT_STR
    mov ax, QUANTUM
    call PRINT_NUM
    call NEWLINE
    pop dx
    pop cx
    pop bx
    pop ax
    ret
PRINT_INPUT ENDP

; table for one algorithm
; SI = waiting array, DI = completion array, BX = list of process numbers in display order
PRINT_TABLE PROC
    ; Time complexity: O(N)
    push ax
    push bx
    push cx
    push dx
    mov T_ORD, bx           ; remember the display order
    mov T_POS, 0
    lea dx, MSG_HDR
    call PRINT_STR
    mov cl, N
    xor ch, ch
PT_LOOP:
    lea dx, MSG_PROC
    call PRINT_STR
    mov bx, T_ORD           ; next process number in the order list
    add bx, T_POS
    mov al, [bx]
    xor ah, ah
    push ax
    mov dh, 9
    call PRINT_NUM_W        ; print process number
    pop ax
    dec ax                  ; word index = (number - 1) x 2
    shl ax, 1
    mov bx, ax
    mov ax, ORIG_BURST[bx]  ; burst time
    mov dh, 8
    call PRINT_NUM_W
    mov ax, [bx+di]         ; completion time
    mov dh, 13
    call PRINT_NUM_W
    mov ax, [bx+di]         ; turnaround time (same as completion)
    mov dh, 13
    call PRINT_NUM_W
    mov ax, [bx+si]         ; waiting time
    mov dh, 1
    call PRINT_NUM_W
    call NEWLINE
    inc T_POS
    loop PT_LOOP
    pop dx
    pop cx
    pop bx
    pop ax
    ret
PRINT_TABLE ENDP

; text Gantt chart: SI = order array, DI = end time array, CX = blocks
PRINT_GANTT PROC
    ; Time complexity: O(S) - one block per slice
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov G_LEFT, cx
    mov G_PREV, 0           ; first block starts at time 0
G_NEXT_ROW:
    cmp G_LEFT, 0
    jne G_GO
    jmp G_EXIT
G_GO:
    mov cx, G_LEFT          ; at most 14 blocks per screen row
    cmp cx, 14
    jbe G_ROW_OK
    mov cx, 14
G_ROW_OK:
    sub G_LEFT, cx
    mov G_ROW, cx

    ; line 1: process blocks
    lea dx, MSG_IND
    call PRINT_STR
    mov bx, si
G_L1:
    mov dl, '|'
    call PRINT_CHAR
    mov dl, ' '
    call PRINT_CHAR
    mov dl, 'P'
    call PRINT_CHAR
    mov dl, [bx]            ; process number
    add dl, '0'
    call PRINT_CHAR
    mov dl, ' '
    call PRINT_CHAR
    inc bx
    loop G_L1
    mov dl, '|'
    call PRINT_CHAR
    call NEWLINE

    ; line 2: start and end times
    lea dx, MSG_IND
    call PRINT_STR
    mov ax, G_PREV
    mov dh, 5
    call PRINT_NUM_W
    mov cx, G_ROW
    mov bx, di
G_L2:
    mov ax, [bx]
    mov dh, 5
    call PRINT_NUM_W
    add bx, 2
    loop G_L2
    call NEWLINE

    ; move to the next row
    sub bx, 2
    mov ax, [bx]
    mov G_PREV, ax          ; next row starts where this one ended
    mov ax, G_ROW
    add si, ax
    shl ax, 1
    add di, ax
    jmp G_NEXT_ROW
G_EXIT:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
PRINT_GANTT ENDP

; print average turnaround (AX) and average waiting (BX)
PRINT_AVGS PROC
    push ax
    push bx
    push dx
    lea dx, MSG_ATAT
    call PRINT_STR
    call PRINT_AVG
    call NEWLINE
    lea dx, MSG_AWT
    call PRINT_STR
    mov ax, bx
    call PRINT_AVG
    call NEWLINE
    pop dx
    pop bx
    pop ax
    ret
PRINT_AVGS ENDP

; print the winner (a tie shows every winner)
PRINT_BEST PROC
    ; Time complexity: O(1)
    push ax
    push cx
    push dx
    lea dx, MSG_BEST
    call PRINT_STR
    xor cx, cx              ; winners printed so far
    mov ax, BEST_WT

    cmp ax, AVG_WT_FCFS
    jne PB_1
    lea dx, S_FCFS
    call PRINT_STR
    inc cx
PB_1:
    cmp ax, AVG_WT_SJF
    jne PB_2
    cmp cx, 0
    je PB_1P
    lea dx, S_AND
    call PRINT_STR
PB_1P:
    lea dx, S_SJF
    call PRINT_STR
    inc cx
PB_2:
    cmp ax, AVG_WT_RR
    jne PB_3
    cmp cx, 0
    je PB_2P
    lea dx, S_AND
    call PRINT_STR
PB_2P:
    lea dx, S_RR
    call PRINT_STR
    inc cx
PB_3:
    cmp cx, 1
    jbe PB_4
    lea dx, MSG_TIE
    call PRINT_STR
PB_4:
    lea dx, MSG_LOWEST
    call PRINT_STR
    pop dx
    pop cx
    pop ax
    ret
PRINT_BEST ENDP

; print AX (value x 100) as a number with 2 decimals, e.g. 1025 -> 10.25
PRINT_AVG PROC
    push ax
    push bx
    push dx
    xor dx, dx
    mov bx, 100
    div bx                  ; AX = whole part, DX = hundredths
    call PRINT_NUM
    push dx
    mov dl, '.'
    call PRINT_CHAR
    pop ax                  ; AX = hundredths (0 to 99)
    mov bl, 10
    div bl                  ; AL = tens digit, AH = ones digit
    push ax
    mov dl, al
    add dl, '0'
    call PRINT_CHAR
    pop ax
    mov dl, ah
    add dl, '0'
    call PRINT_CHAR
    pop dx
    pop bx
    pop ax
    ret
PRINT_AVG ENDP

; print average in AX, then spaces up to column width DH
PRINT_AVG_W PROC
    push cx
    push dx
    call PRINT_AVG
    mov cl, dh
    mov al, DIGITS
    add al, 3               ; digits + '.' + 2 decimals
    sub cl, al
    jbe PAW_END
    xor ch, ch
PAW_LOOP:
    mov dl, ' '
    call PRINT_CHAR
    loop PAW_LOOP
PAW_END:
    pop dx
    pop cx
    ret
PRINT_AVG_W ENDP

; print AX as a decimal number, DIGITS = how many digits
PRINT_NUM PROC
    push ax
    push bx
    push cx
    push dx
    xor cx, cx
    mov bx, 10
PN_DIV:
    xor dx, dx
    div bx                  ; remainder = last digit
    push dx
    inc cx
    cmp ax, 0
    jne PN_DIV
    mov DIGITS, cl
PN_OUT:
    pop dx                  ; digits come out in correct order
    add dl, '0'
    call PRINT_CHAR
    loop PN_OUT
    pop dx
    pop cx
    pop bx
    pop ax
    ret
PRINT_NUM ENDP

; print AX, then spaces up to column width DH
PRINT_NUM_W PROC
    push cx
    push dx
    call PRINT_NUM
    mov cl, dh
    sub cl, DIGITS
    jbe PW_END              ; already as wide as needed
    xor ch, ch
PW_LOOP:
    mov dl, ' '
    call PRINT_CHAR
    loop PW_LOOP
PW_END:
    pop dx
    pop cx
    ret
PRINT_NUM_W ENDP

; print character in DL
PRINT_CHAR PROC
    push ax
    push bx
    mov al, dl
    mov ah, 0Eh             ; BIOS: print one character
    mov bh, 0
    int 10h
    pop bx
    pop ax
    ret
PRINT_CHAR ENDP

; go to next line
NEWLINE PROC
    push dx
    lea dx, CRLF
    call PRINT_STR
    pop dx
    ret
NEWLINE ENDP

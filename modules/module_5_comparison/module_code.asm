; Module 5: Averages and comparison
; Excerpt from main.asm. Assemble and run main.asm, not this file.

; =====================================================
; MODULE 5: AVERAGES AND COMPARISON
; =====================================================
CALC_COMPARE PROC
    ; Time complexity: O(N) - three sums and averages
    push ax
    push si

    ; FCFS averages
    lea si, WAIT_FCFS
    call SUM_ARRAY
    call AVG_100
    mov AVG_WT_FCFS, ax
    lea si, COMP_FCFS       ; turnaround = completion (arrival is 0)
    call SUM_ARRAY
    call AVG_100
    mov AVG_TAT_FCFS, ax

    ; SJF averages
    lea si, WAIT_SJF
    call SUM_ARRAY
    call AVG_100
    mov AVG_WT_SJF, ax
    lea si, COMP_SJF
    call SUM_ARRAY
    call AVG_100
    mov AVG_TAT_SJF, ax

    ; Round Robin averages
    lea si, WAIT_RR
    call SUM_ARRAY
    call AVG_100
    mov AVG_WT_RR, ax
    lea si, COMP_RR
    call SUM_ARRAY
    call AVG_100
    mov AVG_TAT_RR, ax

    ; find the lowest average waiting time
    mov ax, AVG_WT_FCFS
    cmp ax, AVG_WT_SJF
    jbe CC_1
    mov ax, AVG_WT_SJF
CC_1:
    cmp ax, AVG_WT_RR
    jbe CC_2
    mov ax, AVG_WT_RR
CC_2:
    mov BEST_WT, ax

    pop si
    pop ax
    ret
CALC_COMPARE ENDP

; add up N words starting at SI, result in AX
SUM_ARRAY PROC
    ; Time complexity: O(N)
    push cx
    push si
    xor ax, ax
    mov cl, N
    xor ch, ch
SA_LOOP:
    add ax, [si]
    add si, 2
    loop SA_LOOP
    pop si
    pop cx
    ret
SUM_ARRAY ENDP

; AX = sum, returns AX = (sum x 100) / N, rounded
AVG_100 PROC
    ; Time complexity: O(1)
    push bx
    push cx
    push dx
    mov bx, 100
    mul bx                  ; DX:AX = sum x 100
    mov cl, N
    xor ch, ch
    mov bx, cx              ; BX = N
    shr cx, 1               ; CX = N / 2 (for rounding)
    add ax, cx
    adc dx, 0
    div bx                  ; AX = average x 100
    pop dx
    pop cx
    pop bx
    ret
AVG_100 ENDP

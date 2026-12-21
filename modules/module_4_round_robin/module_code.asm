; Module 4: Round Robin
; Excerpt from main.asm. Assemble and run main.asm, not this file.

; =====================================================
; MODULE 4: ROUND ROBIN
; =====================================================
CALC_RR PROC
    ; Time complexity: O(S) - each loop step is one slice, S = (sum of bursts / quantum) + N
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    ; copy burst times and fill the queue
    xor si, si
    xor di, di
    mov cl, N
    xor ch, ch
R_INIT:
    mov ax, ORIG_BURST[di]
    mov REMAIN[di], ax
    mov ax, si
    mov RR_QUEUE[si], al
    inc si
    add di, 2
    loop R_INIT

    mov Q_HEAD, 0
    mov al, N
    cmp al, 5
    jb R_TAIL
    xor al, al              ; tail wraps to 0 when queue is full
R_TAIL:
    mov Q_TAIL, al
    mov al, N
    mov Q_COUNT, al
    mov RR_TIME, 0
    mov SLICES, 0

R_LOOP:
    ; take process from front of queue
    mov bl, Q_HEAD
    xor bh, bh
    mov al, RR_QUEUE[bx]
    inc bl
    cmp bl, 5
    jb R_HEAD
    xor bl, bl
R_HEAD:
    mov Q_HEAD, bl
    dec Q_COUNT

    xor ah, ah
    mov si, ax              ; process index
    mov di, si
    shl di, 1               ; word index

    ; run time = smaller of quantum and remaining time
    mov ax, REMAIN[di]
    mov bx, QUANTUM
    cmp ax, bx
    jbe R_RUN
    mov ax, bx
R_RUN:
    add RR_TIME, ax         ; time moves forward
    sub REMAIN[di], ax      ; reduce remaining time

    ; record this slice for the Gantt chart
    mov bx, SLICES
    mov ax, si
    inc al
    mov SEQ_RR[bx], al      ; process ID of this slice
    mov dx, RR_TIME
    mov cx, bx
    shl bx, 1
    mov RR_END[bx], dx      ; end time of this slice
    inc cx
    mov SLICES, cx

    ; finished or back to queue
    cmp REMAIN[di], 0
    jne R_REQUEUE
    mov dx, RR_TIME
    mov COMP_RR[di], dx     ; completion time
    sub dx, ORIG_BURST[di]
    mov WAIT_RR[di], dx     ; waiting time
    jmp R_NEXT
R_REQUEUE:
    mov bl, Q_TAIL          ; put process at back of queue
    xor bh, bh
    mov ax, si
    mov RR_QUEUE[bx], al
    inc bl
    cmp bl, 5
    jb R_TAILSET
    xor bl, bl
R_TAILSET:
    mov Q_TAIL, bl
    inc Q_COUNT
R_NEXT:
    cmp Q_COUNT, 0
    je R_END                ; queue empty, all processes done
    jmp R_LOOP              ; otherwise take the next process
R_END:

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
CALC_RR ENDP

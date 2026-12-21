; Module 2: FCFS
; Excerpt from main.asm. Assemble and run main.asm, not this file.

; =====================================================
; MODULE 2: FCFS
; =====================================================
CALC_FCFS PROC
    ; Time complexity: O(N) - one pass over the processes
    push ax
    push bx
    push cx
    push si
    push di

    xor bx, bx              ; current time
    xor si, si              ; byte index
    xor di, di              ; word index
    mov cl, N
    xor ch, ch
F_LOOP:
    mov al, PROC_ID[si]     ; execution order = input order
    mov SEQ_FCFS[si], al
    mov WAIT_FCFS[di], bx   ; waiting time = start time
    add bx, ORIG_BURST[di]  ; run the process
    mov COMP_FCFS[di], bx   ; completion time
    mov END_FCFS[di], bx    ; end time of this block
    inc si
    add di, 2
    loop F_LOOP

    pop di
    pop si
    pop cx
    pop bx
    pop ax
    ret
CALC_FCFS ENDP

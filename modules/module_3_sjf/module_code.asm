; Module 3: SJF (non-preemptive)
; Excerpt from main.asm. Assemble and run main.asm, not this file.

; =====================================================
; MODULE 3: SJF (NON-PREEMPTIVE)
; =====================================================
; sort process IDs and burst times with bubble sort
SORT_SJF PROC
    ; Time complexity: O(N^2) - bubble sort, N-1 passes with up to N-1 comparisons
    push ax
    push bx
    push cx
    push si
    push di

    ; copy original data to working arrays
    xor si, si
    xor di, di
    mov cl, N
    xor ch, ch
S_COPY:
    mov al, PROC_ID[si]
    mov SORT_ID[si], al
    mov ax, ORIG_BURST[di]
    mov SORT_BURST[di], ax
    inc si
    add di, 2
    loop S_COPY

    ; bubble sort, N-1 passes
    mov cl, N
    xor ch, ch
    dec cx
    jz S_DONE               ; one process, nothing to sort
S_OUTER:
    push cx                 ; comparisons in this pass
    xor si, si
    xor di, di
S_INNER:
    mov ax, SORT_BURST[di]
    cmp ax, SORT_BURST[di+2]
    jbe S_NOSWAP            ; already in order
    mov bx, SORT_BURST[di+2]    ; swap burst times
    mov SORT_BURST[di], bx
    mov SORT_BURST[di+2], ax
    mov al, SORT_ID[si]         ; swap process IDs
    mov ah, SORT_ID[si+1]
    mov SORT_ID[si], ah
    mov SORT_ID[si+1], al
S_NOSWAP:
    inc si
    add di, 2
    loop S_INNER
    pop cx
    loop S_OUTER
S_DONE:
    pop di
    pop si
    pop cx
    pop bx
    pop ax
    ret
SORT_SJF ENDP

; walk the sorted list and calculate times
CALC_SJF PROC
    ; Time complexity: O(N) - one pass over the sorted list
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    xor dx, dx              ; current time
    xor si, si              ; position in sorted list
    xor di, di              ; word index in sorted list
    mov cl, N
    xor ch, ch
J_LOOP:
    mov al, SORT_ID[si]
    mov SEQ_SJF[si], al     ; execution order
    xor ah, ah
    dec ax                  ; process index = ID - 1
    shl ax, 1
    mov bx, ax              ; word offset of this process
    mov WAIT_SJF[bx], dx    ; waiting time = start time
    add dx, SORT_BURST[di]  ; run the process
    mov COMP_SJF[bx], dx    ; completion time
    mov END_SJF[di], dx     ; end time of this block
    inc si
    add di, 2
    loop J_LOOP

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
CALC_SJF ENDP

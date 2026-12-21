; CPU Scheduling Tournament - Modules 1 to 6
; 8086 Assembly, EMU8086
;
; TIME COMPLEXITY (N = number of processes, max 5)
;   Module 1 Input ........ O(N)
;   Module 2 FCFS ......... O(N)
;   Module 3 SJF .......... O(N^2)   bubble sort is the slowest part
;   Module 4 Round Robin .. O(S)     S = number of slices, about (sum of bursts / quantum) + N
;   Module 5 Comparison ... O(N)
;   Module 6 Output ....... O(N + S)
;   Whole program ......... O(N^2 + S)
;   Space: fixed arrays of size 5, plus the Round Robin slice list (S)

.MODEL SMALL
.STACK 100h

.DATA
; ---------- shared data (interface contract) ----------
N           db 0                    ; number of processes (1 to 5)
PROC_ID     db 1,2,3,4,5            ; process IDs
BURST       dw 5 dup(0)             ; burst times in input order
ORIG_BURST  dw 5 dup(0)             ; copy of burst times, never changed
REMAIN      dw 5 dup(0)             ; remaining time (Round Robin)
SORT_ID     db 5 dup(0)             ; sorted process IDs (SJF)
SORT_BURST  dw 5 dup(0)             ; sorted burst times (SJF)
SEQ_FCFS    db 5 dup(0)             ; FCFS execution order
SEQ_SJF     db 5 dup(0)             ; SJF execution order
SEQ_RR      db 500 dup(0)           ; Round Robin execution order
RR_END      dw 500 dup(0)           ; end time of each Round Robin slice
SLICES      dw 0                    ; number of Round Robin slices
WAIT_FCFS   dw 5 dup(0)             ; waiting times
WAIT_SJF    dw 5 dup(0)
WAIT_RR     dw 5 dup(0)
COMP_FCFS   dw 5 dup(0)             ; completion times
COMP_SJF    dw 5 dup(0)
COMP_RR     dw 5 dup(0)
QUANTUM     dw 0                    ; Round Robin time quantum

; ---------- Round Robin work variables ----------
RR_QUEUE    db 5 dup(0)             ; queue of process indexes
Q_HEAD      db 0                    ; front of queue
Q_TAIL      db 0                    ; back of queue
Q_COUNT     db 0                    ; items in queue
RR_TIME     dw 0                    ; current time

; ---------- results data ----------
END_FCFS    dw 5 dup(0)             ; end time of each FCFS block
END_SJF     dw 5 dup(0)             ; end time of each SJF block
AVG_WT_FCFS  dw 0                   ; average waiting time x100
AVG_WT_SJF   dw 0
AVG_WT_RR    dw 0
AVG_TAT_FCFS dw 0                   ; average turnaround time x100
AVG_TAT_SJF  dw 0
AVG_TAT_RR   dw 0
BEST_WT     dw 0                    ; lowest average waiting time x100
T_ORD       dw 0                    ; table: order list pointer
T_POS       dw 0                    ; table: position in order list
DIGITS      db 0                    ; digits printed by PRINT_NUM
G_LEFT      dw 0                    ; Gantt: blocks still to print
G_ROW       dw 0                    ; Gantt: blocks in current row
G_PREV      dw 0                    ; Gantt: start time of current row

; ---------- messages ----------
MSG_N       db '  Enter number of processes (1-5): $'
MSG_B1      db '  Enter burst time of P$'
MSG_B2      db ' (1-99): $'
MSG_Q       db '  Enter time quantum (1-99): $'
MSG_BAD     db '  Invalid input, try again.', 13, 10, '$'
CRLF        db 13, 10, '$'
MSG_IND     db '  $'

BANNER      db 13,10,'  ********************************************************',13,10
            db '  *                                                      *',13,10
            db '  *              CPU SCHEDULING TOURNAMENT               *',13,10
            db '  *            FCFS  vs  SJF  vs  Round Robin            *',13,10
            db '  *                                                      *',13,10
            db '  ********************************************************',13,10,'$'

T_ENTER     db 13,10,'  ============== ENTER INPUT ==============',13,10,13,10,'$'
T_INPUT     db 13,10,'  ============== INPUT SUMMARY ============',13,10,13,10,'$'
T_FCFS      db 13,10,'  ======= 1. FCFS (First Come First Serve) =======',13,10,13,10,'$'
T_SJF       db 13,10,'  ======= 2. SJF (Shortest Job First) ============',13,10,13,10,'$'
T_RR        db 13,10,'  ======= 3. ROUND ROBIN =========================',13,10,13,10,'$'
T_FINAL     db 13,10,'  ============== FINAL COMPARISON =========',13,10,13,10,'$'
MSG_ATAT    db 13,10,'  Average Turnaround Time : $'
MSG_AWT     db '  Average Waiting Time    : $'
MSG_SUMH    db '  Algorithm         Avg Waiting   Avg Turnaround',13,10
            db '  ------------------------------------------------',13,10,'$'
N_FCFS      db '  FCFS              $'
N_SJF       db '  SJF               $'
N_RR        db '  Round Robin       $'
MSG_BEST    db 13,10,'  ========================================================',13,10,'   WINNER: $'
S_FCFS      db 'FCFS$'
S_SJF       db 'SJF$'
S_RR        db 'Round Robin$'
S_AND       db ' & $'
MSG_TIE     db ' (tie)$'
MSG_LOWEST  db ' - lowest average waiting time',13,10
            db '  ========================================================',13,10,'$'
MSG_TC_IN   db 13,10,'  Time Complexity (Input): O(N) - one burst time per process',13,10,'$'
MSG_TC_FCFS db 13,10,'  Time Complexity: O(N) - one pass over the processes',13,10,'$'
MSG_TC_SJF  db 13,10,'  Time Complexity: O(N^2) - bubble sort, N-1 passes',13,10,'$'
MSG_TC_RR   db 13,10,'  Time Complexity: O(S) - S = slices = (sum of bursts / quantum) + N',13,10
            db '  Slices (S) = $'
MSG_GANTT   db '  Gantt Chart:',13,10,'$'
MSG_HDR     db '  Process   Burst   Completion   Turnaround   Waiting',13,10
            db '  ---------------------------------------------------',13,10,'$'
MSG_HDR_IN  db '  Process   Burst',13,10
            db '  ----------------',13,10,'$'
MSG_PROC    db '  P$'
MSG_QUANT   db 13,10,'  Time Quantum : $'

.CODE
MAIN PROC
    mov ax, @data
    mov ds, ax

    call CLEAR_SCREEN
    lea dx, BANNER          ; title banner
    call PRINT_STR
    lea dx, T_ENTER
    call PRINT_STR

    call READ_INPUT         ; Module 1
    call CALC_FCFS          ; Module 2
    call SORT_SJF           ; Module 3
    call CALC_SJF
    call CALC_RR            ; Module 4
    call CALC_COMPARE       ; Module 5
    call PRINT_RESULTS      ; Module 6

    mov ah, 4Ch             ; exit to DOS
    int 21h
MAIN ENDP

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

; ---------- small print helpers ----------
; clear the screen and put the cursor at the top left
CLEAR_SCREEN PROC
    ; Time complexity: O(1)
    push ax
    push bx
    push cx
    push dx
    mov ax, 0600h           ; BIOS: scroll the whole screen = clear it
    mov bh, 07h
    xor cx, cx
    mov dx, 184Fh
    int 10h
    mov ah, 02h             ; cursor to row 0, column 0
    xor bh, bh
    xor dx, dx
    int 10h
    pop dx
    pop cx
    pop bx
    pop ax
    ret
CLEAR_SCREEN ENDP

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

END MAIN

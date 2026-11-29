; HORI
mov ax, 0b800h
mov es, ax
mov si, 0

start:
    mov bp, 0


nextrow:
    mov di, bp
    mov ax, word ptr es:[di]
    push AX
    add di, 2
    mov cx, 79
; ; "Move Left to Right"
;   nextrow:
;     mov di, bp
;     add di, 158
;     mov ax, word ptr es:[di]
;     push ax
;     sub di, 2
;     mov cx, 79

forward:
    mov ax, word ptr es:[di]
    mov word ptr es:[di - 2], ax
    add di, 2
; forward:
;     mov ax, word ptr es:[di]
;     mov word ptr es:[di + 2], ax
;     sub di, 2

    loop forward

    pop ax

    mov di, BP ;remove this
    add di, 158 ; remove this
    mov word ptr es:[di], ax
    ; mov word ptr es:[bp], ax


    add bp, 160
    cmp bp, 4000
    jb nextrow
    mov dx, 5

delay:
    mov cx, 0ffffh

doit:
    dec cx
    cmp cx, 0
    ja doit

    dec dx
    cmp dx, 0
    ja delay

    inc si
    cmp si, 80
    jb start

    int 21h

;verti
mov ax, 0b800h
mov es, ax
mov si, 0

start:
    mov bp, 0                ; column offset (0,2,4,...158)

nextcol:
    mov di, BP
    mov ax, word ptr es:[di]
    push AX
    add di, 160
    mov cx, 24

; "Move Top to Bottom"
; nextcol:
;     mov di, bp
;     add di, 3840             ; last row (24 * 160)
;     mov ax, word ptr es:[di] ; save bottom cell
;     push ax
;     sub di, 160              ; row 23
;     mov cx, 24


rotate:
    mov ax, word ptr es:[di]
    mov word ptr es:[di - 160], ax      ;mov word ptr es:[di + 160], ax   ; move cell down one row
    add di, 160                         ;sub di, 160
    loop rotate

    pop ax

    mov di, BP ;rem these
    add di, 3840 ; rem these
    mov word ptr es:[di], ax ;mov word ptr es:[bp], ax ; bottom cell wraps to top


    add bp, 2                ; next column
    cmp bp, 160
    jb nextcol

    mov dx, 5
delay:
    mov cx, 0ffffh
doit:
    dec cx
    cmp cx, 0
    ja doit

    dec dx
    cmp dx, 0
    ja delay

    inc si
    cmp si, 25               ; 25 rows = one full cycle
    jb start

int 21h




;graph
; Switch to graphics mode 320x200, 256 colors
mov ax, 0013h
int 10h

mov ax, 0a000h
mov es, ax

; Initialize mouse
mov ax, 0
int 33h

main:
    ; --- check keyboard (non-blocking) ---
    mov ah, 1
    int 16h
    jz mouse_check
    mov ah, 0
    int 16h
    cmp al, '1'
    je set_red
    cmp al, '2'
    je set_green
    cmp al, '3'
    je set_blue
    cmp al, '4'
    je set_white
    cmp al, 27
    je done
    jmp mouse_check

set_red:
    mov b[color], 4
    jmp mouse_check

set_green:
    mov b[color], 2
    jmp mouse_check

set_blue:
    mov b[color], 1
    jmp mouse_check

set_white:
    mov b[color], 15
    jmp mouse_check

mouse_check:
    mov ax, 3
    int 33h
    test bx, 1
    jz main

    shr cx, 1
    mov ax, dx
    mov bx, 320
    mul bx
    add ax, cx
    mov di, ax

    mov al, [color]
    mov es:[di], al
    jmp main

done:
    mov ax, 0003h
    int 10h
    int 20h

color db 4


; ; Switch to graphics mode 320x200, 256 colors
; mov ax, 0013h
; int 10h

; mov ax, 0a000h
; mov es, ax

; ; Initialize mouse
; mov ax, 0
; int 33h

; main:
;     ; --- check keyboard (non-blocking) ---
;     mov ah, 1
;     int 16h
;     jz mouse_check          ; no key pressed
;     mov ah, 0
;     int 16h                 ; read key into al
;     cmp al, '1'
;     je set_red
;     cmp al, '2'
;     je set_green
;     cmp al, 27              ; ESC
;     je done
;     jmp mouse_check

; set_red:
;     mov b[color], 4         ; red
;     jmp mouse_check

; set_green:
;     mov b[color], 2         ; green

; mouse_check:
;     mov ax, 3
;     int 33h                 ; bx = buttons, cx = x, dx = y
;     test bx, 1              ; left button held?
;     jz main

;     ; di = y * 320 + x
;     shr cx, 1               ; in mode 13h, mouse x is 0-639, so divide by 2
;     mov ax, dx
;     mov bx, 320
;     mul bx                  ; ax = y * 320
;     add ax, cx
;     mov di, ax

;     mov al, [color]
;     mov es:[di], al         ; plot pixel
;     jmp main

; done:
;     mov ax, 0003h           ; back to text mode
;     int 10h
;     int 20h

; color db 4                  ; default: red






;mdas
        ORG 100h

START:
        MOV AH,9
        MOV DX,OFFSET MSG1
        INT 21h
        CALL READNUM
        MOV DI,AX          ; store first number in BX

        MOV AH,9
        MOV DX,OFFSET MSG2
        INT 21h
        MOV AH,1
        INT 21h
        XOR AH,AH
        MOV SI,AX           ; store operator in SI

        MOV AH,9
        MOV DX,OFFSET MSG3
        INT 21h
        CALL READNUM
        MOV CX,AX          ; store second number in CX

        MOV AX,DI
        CMP SI,'+'
        JE ADD_NUM
        CMP SI,'-'
        JE SUB_NUM
        CMP SI,'*'
        JE MUL_NUM
        CMP SI,'/'
        JE DIV_NUM
        JMP EXIT

ADD_NUM:
        ADD AX,CX
        JMP SHOW
SUB_NUM:
        CMP AX,CX
        JB NEGATIVE
        SUB AX,CX
        JMP SHOW
MUL_NUM:
        PUSH CX
        MUL CX
        POP CX
        JMP SHOW
DIV_NUM:
        CMP CX,0
        JE ZERO_DIV
        XOR DX,DX
        DIV CX
        JMP SHOW

SHOW:
        PUSH AX
        MOV AH,9
        MOV DX,OFFSET RESMSG
        INT 21h
        POP AX
        MOV BX,10
        XOR CX,CX
        XOR DX,DX
PUSH_LOOP:
        XOR DX,DX
        DIV BX
        PUSH DX
        INC CX
        CMP AX,0
        JNE PUSH_LOOP
POP_LOOP:
        POP DX
        ADD DL,'0'
        MOV AH,2
        INT 21h
        DEC CX
        JNZ POP_LOOP
        JMP EXIT

NEGATIVE:
        MOV AH,9
        MOV DX,OFFSET NEGMSG
        INT 21h
        JMP EXIT
ZERO_DIV:
        MOV AH,9
        MOV DX,OFFSET ZMSG
        INT 21h

EXIT:
        MOV AH,9
        MOV DX,OFFSET ENDMSG
        INT 21h
        MOV AH,4Ch
        MOV AL,0
        INT 21h

; --- READNUM: reads digits until Enter, returns number in AX ---
READNUM:
        XOR AX,AX
RLOOP:
        PUSH AX
        MOV AH,1
        INT 21h
        CMP AL,13
        JE RDONE
        SUB AL,'0'
        XOR AH,AH
        MOV BX,AX
        POP AX
        PUSH BX
        MOV BX,10
        MUL BX
        POP BX
        ADD AX,BX
        JMP RLOOP
RDONE:
        POP AX
        RET

MSG1    DB 'First number: $'
MSG2    DB 13,10,'Operator (+ - * /): $'
MSG3    DB 13,10,'Second number: $'
NEGMSG  DB 13,10,'Negative result not supported.$'
ZMSG    DB 13,10,'Cannot divide by zero.$'
ENDMSG  DB 13,10,'$'
RESMSG  DB 13,10,'Result: $'
;test
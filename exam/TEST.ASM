; ask for column 1-9, rotate only that column downward (wraps)

mov ah, 9
mov dx, offset msg
int 21h                     ; print the prompt

mov ah, 1
int 21h                     ; read one key into al
sub al, '0'
mov ah, 0
add ax, ax
mov bx, ax

; sub al, '0'
; mov ah, 0
; mov bx, 160
; mul bx
; mov bx, ax

mov ax, 0b800h
mov es, ax
mov si, 0

start:
    mov bp, 0                ; first column
nextcol:
    mov di, bp
    add di, 3840
    mov ax, word ptr es:[di]
    push ax
    sub di, 160
    mov cx, 24
; nextrow:
;     mov di, bp
;     add di, 158
;     mov ax, word ptr es:[di]
;     push ax
;     sub di, 2
;     mov cx, 79


rotate:
    mov ax, word ptr es:[di]
    mov word ptr es:[di + 160], ax
    sub di, 160
    loop rotate
; rotate:
;     mov ax, word ptr es:[di]
;     mov word ptr es:[di + 2], ax
;     sub di, 2
;     loop rotate

    pop ax
    mov word ptr es:[bp], ax
    add bp, 2
    cmp bp, bx
    jb nextcol
    ; pop ax
    ; mov word ptr es:[bp], ax
    ; add bp, 160
    ; cmp bp, bx
    ; jb nextrow


    mov dx, 1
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
    cmp si, 25          ;cmp si, 80     ; this is where to controll total rotations (25 is 1 full rotation)           
    jb start

int 20h

msg db 'Enter a Number (1 - 9): $'
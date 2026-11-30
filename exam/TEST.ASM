mov ax, 0b800h
mov es, ax
mov si, 0 

start:
    mov bp, 0

nextrow:
    mov di, BP
    mov ax, word ptr es:[di]
    push AX
    add di, 2
    mov cx, 79

forward:
    mov ax, word ptr es:[di]
    mov word ptr es:[di - 2], ax
    add di, 2 
    
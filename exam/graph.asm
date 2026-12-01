; Switch to graphics mode 320x200, 256 colors
mov ax, 0013h
int 10h

mov ax, 0a000h
mov es, ax

; Initialize mouse
mov ax, 0
int 33h

mov ax, 1        ; ← add this
int 33h          ; ← and this (shows mouse cursor)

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
    cmp al, '5'
    je set_purp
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

set_purp:
    mov b[color], 5 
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
    mov ax, 2
    int 33h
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
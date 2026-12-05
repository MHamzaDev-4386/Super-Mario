; off-screen buffer mein (x, y) par ek pixel draw karta hai
PutPixel:
    push bp
    mov bp, sp
    push ax
    push bx
    push di
    push es

    ; x aur y ko check karte hain ke screen (0..319, 0..199) ke andar hain ya nahi
    mov ax, [bp+8]
    cmp ax, 0
    jge .jt_1
    jmp .done
.jt_1:
    cmp ax, SCREEN_W
    jge .done

    mov bx, [bp+6]
    cmp bx, 0
    jl .done
    cmp bx, SCREEN_H
    jge .done

    ; y * 320 ko tez calculate karne ke liye shifts use karte hain: (y << 8) + (y << 6) = y*256 + y*64
    mov di, bx
    shl di, 8
    shl bx, 6
    add di, bx
    add di, ax

    mov es, [fb_seg]
    mov al, [bp+4]
    mov [es:di], al

.done:
    pop es
    pop di
    pop bx
    pop ax
    pop bp
    ret 6

; screen bounds check kar ke filled rectangle draw karta hai
FillRect:
    push bp
    mov bp, sp
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es

    mov si, [bp+12]
    mov dx, [bp+10]
    mov cx, [bp+8]
    mov bx, [bp+6]

    ; agar rectangle screen ke left/right/top/bottom se bahar ja raha ho to usay clip karte hain
    cmp si, 0
    jge .chk_right
    add cx, si
    xor si, si
.chk_right:
    cmp cx, 0
    jg .jt_2
    jmp .done
.jt_2:
    mov ax, si
    add ax, cx
    cmp ax, SCREEN_W
    jle .chk_top
    mov cx, SCREEN_W
    sub cx, si
    cmp cx, 0
    jg .jt_3
    jmp .done
.jt_3:

.chk_top:
    cmp dx, 0
    jge .chk_bot
    add bx, dx
    xor dx, dx
.chk_bot:
    cmp bx, 0
    jg .jt_4
    jmp .done
.jt_4:
    ; starting offset = y1 * 320 + x1 nikal kar har row ko REP STOSB se fill karte hain
    mov ax, dx
    add ax, bx
    cmp ax, SCREEN_H
    jle .draw_init
    mov bx, SCREEN_H
    sub bx, dx
    cmp bx, 0
    jg .jt_5
    jmp .done
.jt_5:

.draw_init:
    mov ax, dx
    mov di, ax
    shl di, 8
    shl ax, 6
    add di, ax
    add di, si

    mov es, [fb_seg]
    mov al, [bp+4]
    cld

.row_loop:
    push cx
    push di
    rep stosb
    pop di
    pop cx
    add di, SCREEN_W
    dec bx
    jnz .row_loop

.done:
    pop es
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 10

; menu aur dialogs ke liye 2px ka border draw karta hai
DrawBoxBorder:
    push bp
    mov bp, sp
    push ax

    push word [bp+12]
    push word [bp+10]
    push word [bp+8]
    push word 2
    push word [bp+4]
    call FillRect

    push word [bp+12]
    mov ax, [bp+10]
    add ax, [bp+6]
    sub ax, 2
    push ax
    push word [bp+8]
    push word 2
    push word [bp+4]
    call FillRect

    push word [bp+12]
    push word [bp+10]
    push word 2
    push word [bp+6]
    push word [bp+4]
    call FillRect

    mov ax, [bp+12]
    add ax, [bp+8]
    sub ax, 2
    push ax
    push word [bp+10]
    push word 2
    push word [bp+6]
    push word [bp+4]
    call FillRect

    pop ax
    pop bp
    ret 10

; background mein badal, pahad aur jhadiyan draw karta hai
DrawScenery:
    push ax
    push bx
    push cx
    push dx
    push si

    ; badal camera ki aadhi speed (camera_x / 2) par chalte hain taake parallax depth effect aaye
    mov bx, [camera_x]
    shr bx, 1
    mov si, cloud_table
    mov cx, 6
.cloud_loop:
    mov ax, [si]
    sub ax, bx
    cmp ax, -40
    jge .jt_6
    jmp .next_cloud
.jt_6:
    cmp ax, 330
    jle .jt_7
    jmp .next_cloud
.jt_7:
    mov dx, [si+2]
    push ax
    push dx
    push word 28
    push word 8
    push word COL_WHITE
    call FillRect
    mov ax, [si]
    sub ax, bx
    add ax, 6
    sub dx, 4
    push ax
    push dx
    push word 16
    push word 5
    push word COL_WHITE
    call FillRect
.next_cloud:
    add si, 4
    dec cx
    jz .jt_8
    jmp .cloud_loop
.jt_8:

    ; pahad full camera speed par scroll hote hain aur ground ke upar draw hote hain
    mov bx, [camera_x]
    mov si, hill_table
    mov cx, 5
.hill_loop:
    mov ax, [si]
    sub ax, bx
    cmp ax, -64
    jge .jt_9
    jmp .next_hill
.jt_9:
    cmp ax, 330
    jle .jt_10
    jmp .next_hill
.jt_10:
    push ax
    push word 148
    push word 48
    push word 12
    push word COL_GREEN
    call FillRect

    add ax, 8
    push ax
    push word 138
    push word 32
    push word 10
    push word COL_GREEN
    call FillRect

    add ax, 8
    push ax
    push word 132
    push word 16
    push word 6
    push word COL_GREEN
    call FillRect
.next_hill:
    add si, 2
    dec cx
    jz .jt_11
    jmp .hill_loop
.jt_11:

    ; sabz jhadiyan ground ke sath draw hoti hain
    mov si, bush_table
    mov cx, 5
.bush_loop:
    mov ax, [si]
    sub ax, bx
    cmp ax, -40
    jge .jt_12
    jmp .next_bush
.jt_12:
    cmp ax, 330
    jg .next_bush
    push ax
    push word 152
    push word 32
    push word 8
    push word COL_LGREEN
    call FillRect
    add ax, 6
    push ax
    push word 148
    push word 4
    push word 4
    push word COL_LGREEN
    call FillRect
.next_bush:
    add si, 2
    dec cx
    jz .jt_13
    jmp .bush_loop
.jt_13:

    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

cloud_table:
    dw 48, 32,  160, 44,  280, 28,  410, 40,  550, 30,  710, 38
hill_table:
    dw 16, 260, 520, 960, 1440
bush_table:
    dw 112, 370, 680, 1080, 1340

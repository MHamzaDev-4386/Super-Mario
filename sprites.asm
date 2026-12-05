; 32x32 sprite ko 16x16, 16x32 ya 32x32 mein flip aur clipping ke sath draw karta hai
DrawSprite:
    push bp
    mov bp, sp
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es

    ; flags dekh kar decide karte hain ke 16x16 (normal), 16x32 (Super Mario) ya 32x32 draw karna hai
    mov ax, [bp+4]
    test ax, SPR_FULL32
    jnz .mode_32x32
    test ax, SPR_TALL
    jnz .mode_16x32

    ; 32x32 array ko har 2nd pixel aur 2nd row parh kar 16x16 mein draw karte hain
    mov word [spr_w], 16
    mov word [spr_h], 16
    mov word [spr_sx], 2
    mov word [spr_row_step], 64
    jmp .start_draw

.mode_16x32:
    ; Super/Fire Mario ke liye width 16 (step 2) aur height 32 (har row) rakhte hain
    mov word [spr_w], 16
    mov word [spr_h], 32
    mov word [spr_sx], 2
    mov word [spr_row_step], 32
    jmp .start_draw

.mode_32x32:
    mov word [spr_w], 32
    mov word [spr_h], 32
    mov word [spr_sx], 1
    mov word [spr_row_step], 32

.start_draw:
    mov es, [fb_seg]
    mov si, [bp+6]
    mov dx, [bp+8]
    mov bx, [spr_h]

.row_loop:
    ; agar row screen ke upar ya neeche se bahar ho to skip kar dete hain
    cmp dx, 0
    jge .jt_1
    jmp .skip_row
.jt_1:
    cmp dx, SCREEN_H
    jl .jt_2
    jmp .done
.jt_2:

    push bx
    ; current row ka frame buffer address (y * 320) nikalte hain
    mov ax, dx
    mov di, ax
    shl di, 8
    shl ax, 6
    add di, ax

    mov cx, [bp+10]
    mov bx, [spr_w]

    ; agar Mario left dekh raha ho to sprite ko ulta (right-to-left) draw karte hain
    test word [bp+4], SPR_FLIP_H
    jz .jt_3
    jmp .col_flip_init
.jt_3:

    push si
.col_norm:
    mov al, [si]
    ; color 0x00 transparent hai isliye us pixel ko draw nahi karte
    cmp al, COL_TRANS
    jne .jt_4
    jmp .norm_next
.jt_4:
    cmp cx, 0
    jge .jt_5
    jmp .norm_next
.jt_5:
    cmp cx, SCREEN_W
    jge .norm_next
    ; agar Fire Mario ho to red ko white aur brown ko red mein badal dete hain
    test word [bp+4], SPR_FIRE_PAL
    jz .norm_put
    cmp al, COL_RED
    jne .norm_chk_brn
    mov al, COL_WHITE
    jmp .norm_put
.norm_chk_brn:
    cmp al, COL_BROWN
    jne .norm_put
    mov al, COL_RED
.norm_put:
    push di
    add di, cx
    mov [es:di], al
    pop di
.norm_next:
    add si, [spr_sx]
    inc cx
    dec bx
    jz .jt_6
    jmp .col_norm
.jt_6:
    pop si
    pop bx
    jmp .next_row

.col_flip_init:
    push si
    ; flip mode mein row ke aakhri pixel se shuru kar ke peeche ki taraf aate hain
    add si, 32
    sub si, [spr_sx]
.col_flip:
    mov al, [si]
    cmp al, COL_TRANS
    jne .jt_7
    jmp .flip_next
.jt_7:
    cmp cx, 0
    jge .jt_8
    jmp .flip_next
.jt_8:
    cmp cx, SCREEN_W
    jge .flip_next
    test word [bp+4], SPR_FIRE_PAL
    jz .flip_put
    cmp al, COL_RED
    jne .flip_chk_brn
    mov al, COL_WHITE
    jmp .flip_put
.flip_chk_brn:
    cmp al, COL_BROWN
    jne .flip_put
    mov al, COL_RED
.flip_put:
    push di
    add di, cx
    mov [es:di], al
    pop di
.flip_next:
    sub si, [spr_sx]
    inc cx
    dec bx
    jz .jt_9
    jmp .col_flip
.jt_9:
    pop si
    pop bx
    jmp .next_row

.skip_row:
.next_row:
    add si, [spr_row_step]
    inc dx
    dec bx
    jz .jt_10
    jmp .row_loop
.jt_10:

.done:
    pop es
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 8

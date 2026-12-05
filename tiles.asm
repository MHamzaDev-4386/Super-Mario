; world (px, py) se working_map ka tile code nikalta hai
GetTile:
    push bp
    mov bp, sp
    push bx
    push dx
    push si

    mov ax, [bp+6]
    cmp ax, 0
    jge .jt_1
    jmp .out_bounds
.jt_1:
    cmp ax, LEVEL_W_PX
    jl .jt_2
    jmp .out_bounds
.jt_2:

    mov dx, [bp+4]
    cmp dx, 0
    jge .jt_3
    jmp .out_bounds
.jt_3:
    cmp dx, 192
    jge .out_bounds

    ; pixel ko 16 se divide (shr 4) kar ke tile column aur row nikalte hain
    shr ax, 4
    shr dx, 4

    push ax
    ; 2D map ko 1D index mein badalte hain: index = row * LEVEL_COLS + col
    mov ax, dx
    mov bx, LEVEL_COLS
    mul bx
    pop bx
    add ax, bx
    mov si, ax
    mov al, [working_map + si]
    xor ah, ah
    jmp .done

.out_bounds:
    xor ax, ax

.done:
    pop si
    pop dx
    pop bx
    pop bp
    ret 4

; working_map mein (col, row) par naya tile code rakhta hai
SetTile:
    push bp
    mov bp, sp
    push ax
    push bx
    push dx
    push si

    mov ax, [bp+6]
    cmp ax, MAP_ROWS
    jae .done
    mov bx, [bp+8]
    cmp bx, LEVEL_COLS
    jae .done

    mov dx, LEVEL_COLS
    mul dx
    add ax, bx
    mov si, ax
    mov al, [bp+4]
    mov [working_map + si], al

.done:
    pop si
    pop dx
    pop bx
    pop ax
    pop bp
    ret 6

; REP MOVSB se original_map ko working_map mein wapis copy karta hai
ResetMap:
    push ax
    push cx
    push si
    push di
    push es

    mov ax, ds
    mov es, ax
    ; REP MOVSB se original_map ke saare 1200 bytes working_map mein restore ho jate hain
    mov si, original_map
    mov di, working_map
    mov cx, LEVEL_COLS * MAP_ROWS
    cld
    rep movsb

    pop es
    pop di
    pop si
    pop cx
    pop ax
    ret

; tile code ke hisab se ek 16x16 tile draw karta hai
DrawTile:
    push bp
    mov bp, sp
    push ax
    push bx

    mov ax, [bp+4]
    cmp al, TILE_SKY
    jne .jt_4
    jmp .done
.jt_4:

    cmp al, TILE_GROUND
    jne .chk_brick
    mov bx, ground_block_32x32
    jmp .draw_spr

.chk_brick:
    cmp al, TILE_BRICK
    jne .chk_qcoin
    mov bx, brick_block_32x32
    jmp .draw_spr

.chk_qcoin:
    cmp al, TILE_QCOIN
    je .use_qblock
    cmp al, TILE_QMUSH
    je .use_qblock
    cmp al, TILE_QFLOWER
    jne .chk_empty
.use_qblock:
    mov bx, question_block_32x32
    jmp .draw_spr

.chk_empty:
    cmp al, TILE_EMPTY
    jne .chk_stair
    mov bx, empty_block_32x32
    jmp .draw_spr

.chk_stair:
    cmp al, TILE_STAIR
    jne .chk_coin
    mov bx, hard_block_32x32
    jmp .draw_spr

.chk_coin:
    cmp al, TILE_COIN
    jne .chk_pipe_tl
    ; frame_counter ke bit 4 se coin ka simple aur flip sprite badalta rehta hai
    test byte [frame_counter], 0x10
    jnz .coin_flip
    mov bx, coin_simple_32x32
    jmp .draw_spr
.coin_flip:
    mov bx, coin_flip_32x32
    jmp .draw_spr

.chk_pipe_tl:
    cmp al, TILE_PIPE_TL
    je .jt_5
    jmp .chk_pipe_tr
.jt_5:
    push word [bp+8]
    push word [bp+6]
    push word 16
    push word 16
    push word COL_GREEN
    call FillRect
    push word [bp+8]
    push word [bp+6]
    push word 16
    push word 2
    push word COL_BLACK
    call FillRect
    mov ax, [bp+8]
    add ax, 3
    push ax
    push word [bp+6]
    push word 5
    push word 16
    push word COL_PIPEGRN
    call FillRect
    mov ax, [bp+8]
    add ax, 5
    push ax
    push word [bp+6]
    push word 2
    push word 16
    push word COL_WHITE
    call FillRect
    jmp .done

.chk_pipe_tr:
    cmp al, TILE_PIPE_TR
    je .jt_6
    jmp .chk_pipe_bl
.jt_6:
    push word [bp+8]
    push word [bp+6]
    push word 16
    push word 16
    push word COL_GREEN
    call FillRect
    push word [bp+8]
    push word [bp+6]
    push word 16
    push word 2
    push word COL_BLACK
    call FillRect
    mov ax, [bp+8]
    add ax, 14
    push ax
    push word [bp+6]
    push word 2
    push word 16
    push word COL_BLACK
    call FillRect
    jmp .done

.chk_pipe_bl:
    cmp al, TILE_PIPE_BL
    je .jt_7
    jmp .chk_pipe_br
.jt_7:
    mov ax, [bp+8]
    add ax, 2
    push ax
    push word [bp+6]
    push word 14
    push word 16
    push word COL_GREEN
    call FillRect
    add ax, 3
    push ax
    push word [bp+6]
    push word 4
    push word 16
    push word COL_PIPEGRN
    call FillRect
    jmp .done

.chk_pipe_br:
    cmp al, TILE_PIPE_BR
    je .jt_8
    jmp .chk_flag
.jt_8:
    push word [bp+8]
    push word [bp+6]
    push word 14
    push word 16
    push word COL_GREEN
    call FillRect
    mov ax, [bp+8]
    add ax, 12
    push ax
    push word [bp+6]
    push word 2
    push word 16
    push word COL_BLACK
    call FillRect
    jmp .done

.chk_flag:
    cmp al, TILE_FLAGPOLE
    je .jt_9
    jmp .chk_castle
.jt_9:
    mov ax, [bp+8]
    add ax, 7
    push ax
    push word [bp+6]
    push word 3
    push word 16
    push word COL_LGREEN
    call FillRect
    cmp word [bp+6], 32
    je .jt_10
    jmp .done
.jt_10:
    mov ax, [bp+8]
    add ax, 5
    push ax
    push word 28
    push word 7
    push word 5
    push word COL_YELLOW
    call FillRect
    mov ax, [bp+8]
    sub ax, 8
    push ax
    push word 34
    push word 15
    push word 10
    push word COL_WHITE
    call FillRect
    add ax, 2
    push ax
    push word 36
    push word 11
    push word 6
    push word COL_LGREEN
    call FillRect
    jmp .done

.chk_castle:
    cmp al, TILE_CASTLE
    jne .chk_door
    mov bx, brick_block_32x32
    jmp .draw_spr

.chk_door:
    cmp al, TILE_CASTLE_DR
    jne .done
    push word [bp+8]
    push word [bp+6]
    push word 16
    push word 16
    push word COL_BLACK
    call FillRect
    jmp .done

.draw_spr:
    push word [bp+8]
    push word [bp+6]
    push bx
    push word 0
    call DrawSprite

.done:
    pop bx
    pop ax
    pop bp
    ret 6

; camera_x ke mutabiq screen par nazar aane wale tiles draw karta hai
DrawMap:
    push ax
    push bx
    push cx
    push dx
    push si

    mov ax, [camera_x]
    ; camera_x / 16 se pehla visible column aur -(camera_x mod 16) se smooth 1-pixel scroll offset milta hai
    mov bx, ax
    shr bx, 4
    and ax, 15
    neg ax
    mov [map_start_sx], ax
    mov [map_start_col], bx

    mov dx, 1
.row_loop:
    mov ax, dx
    mov bx, LEVEL_COLS
    ; MUL instruction DX ko overwrite kar deti hai isliye row counter DX ko stack par save/restore karte hain
    push dx
    mul bx
    pop dx
    add ax, [map_start_col]
    mov si, ax

    mov cx, [map_start_sx]
    ; screen par 20 pure columns + 1 partial column draw karte hain
    mov bx, 21
    push dx
    shl dx, 4

.col_loop:
    mov al, [working_map + si]
    cmp al, TILE_SKY
    je .skip_tile
    xor ah, ah
    push cx
    push dx
    push ax
    call DrawTile
.skip_tile:
    inc si
    add cx, TILE_SIZE
    dec bx
    jnz .col_loop

    pop dx
    inc dx
    cmp dx, MAP_ROWS
    jge .jt_11
    jmp .row_loop
.jt_11:

    ; screen ke aakhri 8 pixels (y=192..199) black rakhte hain
    push word 0
    push word 192
    push word SCREEN_W
    push word 8
    push word COL_BLACK
    call FillRect

    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; check karta hai ke tile solid hai ya passable
IsSolidTile:
    push bp
    mov bp, sp

    mov al, [bp+4]
    cmp al, TILE_SKY
    je .not_solid
    cmp al, TILE_COIN
    je .not_solid
    ; flagpole touch hone par height ke points de kar WIN_SEQ state shuru karte hain
    cmp al, TILE_FLAGPOLE
    je .not_solid
    cmp al, TILE_CASTLE
    je .not_solid
    cmp al, TILE_CASTLE_DR
    je .not_solid

    mov ax, 1
    pop bp
    ret 2

.not_solid:
    xor ax, ax
    pop bp
    ret 2

; Mario ki height return karta hai (Small=16, Super/Fire=32)
GetMarioHeight:
    cmp byte [mario_form], FORM_SMALL
    je .small
    mov ax, 32
    ret
.small:
    mov ax, 16
    ret

; Mario ko X aur Y axis par move kar ke wall, floor, head-hit, pit aur flag check karta hai
MoveMarioWithCollision:
    push ax
    push bx
    push cx
    push dx

    call GetMarioHeight
    ; pichle frame ke feet Y save karte hain taake enemy stomp sahi detect ho
    add ax, [mario_y]
    mov [mario_prev_feet], ax

    ; 16.8 fixed point math: pehle fraction byte add hoti hai phir CBW aur ADC se carry pure pixel mein jama hoti hai
    mov ax, [mario_vx]
    add [mario_x_frac], al
    mov al, ah
    cbw
    adc [mario_x], ax

    cmp word [mario_x], 0
    jge .chk_h_dir
    mov word [mario_x], 0
    mov word [mario_vx], 0

.chk_h_dir:
    cmp word [mario_vx], 0
    jne .jt_1
    jmp .do_vertical
.jt_1:
    jge .jt_2
    jmp .chk_left_wall
.jt_2:

    ; right chalte waqt hitbox ke right edge par upar, darmiyan aur neeche solid tile check karte hain
    mov bx, [mario_x]
    add bx, 13
    mov dx, [mario_y]
    add dx, 2
    push bx
    push dx
    call GetTile
    push ax
    call IsSolidTile
    cmp al, 1
    jne .jt_3
    jmp .hit_right_wall
.jt_3:

    call GetMarioHeight
    mov dx, [mario_y]
    add dx, ax
    sub dx, 2
    push bx
    push dx
    call GetTile
    push ax
    call IsSolidTile
    cmp al, 1
    je .hit_right_wall

    cmp byte [mario_form], FORM_SMALL
    jne .jt_4
    jmp .do_vertical
.jt_4:
    mov dx, [mario_y]
    add dx, 16
    push bx
    push dx
    call GetTile
    push ax
    call IsSolidTile
    cmp al, 1
    je .jt_5
    jmp .do_vertical
.jt_5:

.hit_right_wall:
    ; wall lagne par Mario ko tile ke bilkul bahar align kar ke horizontal speed 0 kar dete hain
    mov ax, bx
    and ax, 0xFFF0
    sub ax, 14
    mov [mario_x], ax
    mov byte [mario_x_frac], 0
    mov word [mario_vx], 0
    jmp .do_vertical

.chk_left_wall:
    mov bx, [mario_x]
    add bx, 2
    mov dx, [mario_y]
    add dx, 2
    push bx
    push dx
    call GetTile
    push ax
    call IsSolidTile
    cmp al, 1
    jne .jt_6
    jmp .hit_left_wall
.jt_6:

    call GetMarioHeight
    mov dx, [mario_y]
    add dx, ax
    sub dx, 2
    push bx
    push dx
    call GetTile
    push ax
    call IsSolidTile
    cmp al, 1
    je .hit_left_wall

    cmp byte [mario_form], FORM_SMALL
    jne .jt_7
    jmp .do_vertical
.jt_7:
    mov dx, [mario_y]
    add dx, 16
    push bx
    push dx
    call GetTile
    push ax
    call IsSolidTile
    cmp al, 1
    jne .do_vertical

.hit_left_wall:
    mov ax, bx
    and ax, 0xFFF0
    add ax, 16
    sub ax, 2
    mov [mario_x], ax
    mov byte [mario_x_frac], 0
    mov word [mario_vx], 0

.do_vertical:
    ; horizontal move ke baad alag se vertical move karte hain taake Mario deewar ya floor ke andar na dhansay
    mov ax, [mario_vy]
    add [mario_y_frac], al
    mov al, ah
    cbw
    adc [mario_y], ax

    cmp word [mario_y], HUD_HEIGHT
    jge .chk_v_dir
    mov word [mario_y], HUD_HEIGHT
    mov word [mario_vy], 0

.chk_v_dir:
    cmp word [mario_vy], 0
    jge .jt_8
    jmp .chk_ceiling
.jt_8:

    mov byte [mario_on_ground], 0
    call GetMarioHeight
    mov dx, [mario_y]
    add dx, ax

    ; girte waqt dono pairon ke neeche solid floor check karte hain
    mov bx, [mario_x]
    add bx, 3
    push bx
    push dx
    call GetTile
    push ax
    call IsSolidTile
    cmp al, 1
    je .landed

    mov bx, [mario_x]
    add bx, 12
    push bx
    push dx
    call GetTile
    push ax
    call IsSolidTile
    cmp al, 1
    je .jt_9
    jmp .chk_specials
.jt_9:

.landed:
    mov ax, dx
    and ax, 0xFFF0
    push ax
    call GetMarioHeight
    mov cx, ax
    pop ax
    sub ax, cx
    mov [mario_y], ax
    mov byte [mario_y_frac], 0
    mov word [mario_vy], 0
    mov byte [mario_on_ground], 1
    ; zameen par utarne se consecutive stomp chain wapis 0 ho jati hai
    mov byte [stomp_chain], 0
    jmp .chk_specials

.chk_ceiling:
    mov dx, [mario_y]
    ; upar uchalte waqt sir ke bilkul center mein solid block check kar ke TriggerBlock chalate hain
    mov bx, [mario_x]
    add bx, 8
    push bx
    push dx
    call GetTile
    push ax
    call IsSolidTile
    cmp al, 1
    jne .jt_10
    jmp .hit_head
.jt_10:

    mov bx, [mario_x]
    add bx, 3
    push bx
    push dx
    call GetTile
    push ax
    call IsSolidTile
    cmp al, 1
    je .hit_head

    mov bx, [mario_x]
    add bx, 12
    push bx
    push dx
    call GetTile
    push ax
    call IsSolidTile
    cmp al, 1
    jne .chk_specials

.hit_head:
    push bx
    push dx
    call TriggerBlock

    mov ax, dx
    and ax, 0xFFF0
    add ax, 16
    mov [mario_y], ax
    mov byte [mario_y_frac], 0
    mov word [mario_vy], 0

.chk_specials:
    mov bx, [mario_x]
    add bx, 8
    mov dx, [mario_y]
    add dx, 8
    push bx
    push dx
    call CheckCollectCoin

    cmp byte [mario_form], FORM_SMALL
    je .chk_flag
    add dx, 14
    push bx
    push dx
    call CheckCollectCoin

.chk_flag:
    mov bx, [mario_x]
    add bx, 8
    mov dx, [mario_y]
    add dx, 8
    push bx
    push dx
    call GetTile
    cmp al, TILE_FLAGPOLE
    je .jt_11
    jmp .chk_pit
.jt_11:

    call GetMarioHeight
    add ax, [mario_y]
    push ax
    call AwardFlagPoints
    mov ax, bx
    and ax, 0xFFF0
    mov [mario_x], ax
    mov word [mario_vx], 0
    mov word [mario_vy], 0
    mov byte [win_phase], 0
    mov byte [state_timer], WIN_SLIDE_TICKS
    mov byte [game_state], STATE_WIN_SEQ
    push word 1100
    push word 12
    call PlayTone
    jmp .done

.chk_pit:
    ; agar Mario pit (y >= 192) mein gir jaye to har health par foran death hoti hai
    cmp word [mario_y], PIT_Y
    jl .done
    push word 1
    call KillMario

.done:
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; agar Mario coin ko touch kare to coin hata kar +200 score deta hai
CheckCollectCoin:
    push bp
    mov bp, sp
    push ax
    push bx
    push dx

    push word [bp+6]
    push word [bp+4]
    call GetTile
    cmp al, TILE_COIN
    je .jt_12
    jmp .done
.jt_12:

    mov ax, [bp+6]
    shr ax, 4
    mov dx, [bp+4]
    shr dx, 4
    push ax
    push dx
    push word TILE_SKY
    call SetTile

    push word 200
    call AddScore
    call AddCoin
    push word 1200
    push word 3
    call PlayTone

.done:
    pop dx
    pop bx
    pop ax
    pop bp
    ret 4

; do rectangles ke darmiyan collision overlap check karta hai
CheckRectOverlap:
    push bp
    mov bp, sp
    push bx

    mov ax, [bp+18]
    add ax, [bp+14]
    cmp ax, [bp+10]
    jg .jt_13
    jmp .no
.jt_13:

    mov ax, [bp+10]
    add ax, [bp+6]
    cmp ax, [bp+18]
    jle .no

    mov ax, [bp+16]
    add ax, [bp+12]
    cmp ax, [bp+8]
    jle .no

    mov ax, [bp+8]
    add ax, [bp+4]
    cmp ax, [bp+16]
    jle .no

    mov ax, 1
    pop bx
    pop bp
    ret 16

.no:
    xor ax, ax
    pop bx
    pop bp
    ret 16

; enemy lagne par Super ko Small karta hai ya Small Mario ko maar deta hai
HurtMario:
    push ax

    cmp byte [invuln_timer], 0
    ja .done

    cmp byte [mario_hp], 2
    jb .die

    ; Super/Fire Mario ko chot lagne par Small ho jata hai, pair fix rakhne ke liye y+16 aur 2s blink milta hai
    mov byte [mario_form], FORM_SMALL
    mov byte [mario_hp], 1
    add word [mario_y], 16
    mov byte [invuln_timer], INVULN_TICKS
    push word 4000
    push word 8
    call PlayTone
    jmp .done

.die:
    push word 0
    call KillMario

.done:
    pop ax
    ret

; Mario ki death animation aur DYING state shuru karta hai
KillMario:
    push bp
    mov bp, sp

    mov byte [mario_hp], 0
    mov word [mario_vx], 0
    mov byte [state_timer], DYING_TICKS
    mov byte [game_state], STATE_DYING

    cmp word [bp+4], 1
    je .pit_fall
    mov word [mario_vy], 0xFC00
    jmp .sfx
.pit_fall:
    mov word [mario_vy], 0x0100
.sfx:
    push word 5000
    push word 14
    call PlayTone

    pop bp
    ret 2

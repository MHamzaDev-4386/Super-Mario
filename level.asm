; map, enemies, clock, camera aur Mario ko level start par reset karta hai
ResetLevel:
    push ax
    push cx
    push di
    push es

    ; working_map ko original_map se restore kar ke saare enemies dobara set karte hain
    call ResetMap
    call InitEnemies

    ; Mario ko level ke shuru mein Small form aur full 300 second clock ke sath rakhte hain
    mov word [mario_x], 32
    mov word [mario_y], 144
    mov byte [mario_x_frac], 0
    mov byte [mario_y_frac], 0
    mov word [mario_vx], 0
    mov word [mario_vy], 0
    mov byte [mario_on_ground], 1
    mov byte [mario_facing], 1
    mov byte [mario_form], FORM_SMALL
    mov byte [mario_hp], 1
    mov byte [invuln_timer], 0
    mov byte [stomp_chain], 0
    mov byte [jump_locked], 0
    mov byte [mario_anim_tick], 0

    mov word [camera_x], 0
    mov word [time_left], START_TIME
    mov byte [sec_tick_accum], 0

    mov byte [item_type], ITEM_NONE
    mov ax, ds
    mov es, ax
    mov di, fireball_table
    xor al, al
    mov cx, MAX_FIREBALLS * 10
    cld
    rep stosb

    mov di, popup_table
    mov cx, MAX_POPUPS * 8
    rep stosb

    pop es
    pop di
    pop cx
    pop ax
    ret

; score, coins aur lives reset kar ke naya game shuru karta hai
NewGame:
    mov word [score_lo], 0
    mov word [score_hi], 0
    mov byte [coins], 0
    mov byte [lives], START_LIVES
    call ResetLevel
    mov byte [game_state], STATE_PLAYING
    ret

; ADD/ADC se 32-bit score mein points jama karta hai (max 999999)
AddScore:
    push bp
    mov bp, sp
    push ax

    mov ax, [bp+4]
    ; score 65535 se bara ho sakta hai isliye ADD aur ADC se 32-bit jama karte hain
    add [score_lo], ax
    adc word [score_hi], 0

    ; score ko 999999 (0x000F423F) par clamp karte hain
    cmp word [score_hi], 0x000F
    jb .done
    ja .clamp
    cmp word [score_lo], 0x423F
    jbe .done
.clamp:
    mov word [score_hi], 0x000F
    mov word [score_lo], 0x423F

.done:
    pop ax
    pop bp
    ret 2

; coin count barhata hai aur 100 coins par 1 extra life deta hai
AddCoin:
    push ax
    inc byte [coins]
    ; 100 coins pure hone par coins 0 ho jate hain aur 1 extra life milti hai
    cmp byte [coins], 100
    jb .done
    mov byte [coins], 0
    call AddLife
.done:
    pop ax
    ret

; Mario ki lives mein 1 ka izafa karta hai (max 99)
AddLife:
    cmp byte [lives], MAX_LIVES
    jae .done
    inc byte [lives]
    push word 900
    push word 6
    call PlayTone
.done:
    ret

; stomp chain table se points ya 1-UP deta hai
AwardStompPoints:
    push bp
    mov bp, sp
    push ax
    push bx

    mov al, [stomp_chain]
    cmp al, 10
    jae .one_up

    xor ah, ah
    ; stomp_chain ko 2 se multiply kar ke word table se 100..8000 points nikalte hain
    mov bx, ax
    shl bx, 1
    mov ax, [stomp_chain_table + bx]
    push ax
    call AddScore

    push word [bp+6]
    push word [bp+4]
    push ax
    call SpawnPopup
    jmp .inc_chain

.one_up:
    call AddLife
    push word [bp+6]
    push word [bp+4]
    push word 0
    call SpawnPopup

.inc_chain:
    cmp byte [stomp_chain], 20
    jae .done
    inc byte [stomp_chain]

.done:
    pop bx
    pop ax
    pop bp
    ret 4

; flagpole ki unchai ke hisab se points deta hai
AwardFlagPoints:
    push bp
    mov bp, sp
    push ax

    mov ax, [bp+4]
    ; Mario ke pairon ki row (feet_y / 16) se flagpole ke 100..5000 points milte hain
    shr ax, 4
    cmp ax, 3
    jbe .pts_5000
    cmp ax, 4
    je .pts_2000
    cmp ax, 5
    je .pts_800
    cmp ax, 7
    jbe .pts_400
    mov ax, 100
    jmp .apply
.pts_5000:
    mov ax, 5000
    jmp .apply
.pts_2000:
    mov ax, 2000
    jmp .apply
.pts_800:
    mov ax, 800
    jmp .apply
.pts_400:
    mov ax, 400
.apply:
    mov [last_flag_pts], ax
    push ax
    call AddScore

    push word [mario_x]
    push word [mario_y]
    push ax
    call SpawnPopup

    pop ax
    pop bp
    ret 2

; action ke upar floating score popup banata hai
SpawnPopup:
    push bp
    mov bp, sp
    push ax
    push cx
    push si

    mov si, popup_table
    mov cx, MAX_POPUPS
.find_slot:
    cmp byte [si], 0
    je .fill
    add si, 8
    dec cx
    jnz .find_slot
    mov si, popup_table
.fill:
    mov byte [si], 28
    mov ax, [bp+8]
    mov [si+2], ax
    mov ax, [bp+6]
    sub ax, 8
    mov [si+4], ax
    mov ax, [bp+4]
    mov [si+6], ax

    pop si
    pop cx
    pop ax
    pop bp
    ret 6

; active score popups ko upar move aur timer kam karta hai
UpdatePopups:
    push cx
    push si
    mov si, popup_table
    mov cx, MAX_POPUPS
.loop:
    cmp byte [si], 0
    je .next
    dec byte [si]
    dec word [si+4]
.next:
    add si, 8
    dec cx
    jnz .loop
    pop si
    pop cx
    ret

; screen par floating score popups draw karta hai
DrawPopups:
    push ax
    push cx
    push si
    mov si, popup_table
    mov cx, MAX_POPUPS
.loop:
    cmp byte [si], 0
    jne .jt_1
    jmp .next
.jt_1:
    mov ax, [si+2]
    sub ax, [camera_x]
    cmp ax, 0
    jge .jt_2
    jmp .next
.jt_2:
    cmp ax, 290
    jle .jt_3
    jmp .next
.jt_3:

    cmp word [si+6], 0
    je .draw_1up
    push ax
    push word [si+4]
    push word [si+6]
    push word 4
    push word COL_WHITE
    call DrawNumber
    jmp .next
.draw_1up:
    push ax
    push word [si+4]
    push word str_1up
    push word COL_LGREEN
    call DrawString
.next:
    add si, 8
    dec cx
    jz .jt_4
    jmp .loop
.jt_4:
    pop si
    pop cx
    pop ax
    ret

; screen ke upar score, coins, world, time, lives aur health hearts dikhata hai
DrawHUD:
    push ax

    push word 0
    push word 0
    push word SCREEN_W
    push word HUD_HEIGHT
    push word COL_BLACK
    call FillRect

    push word 4
    push word 1
    push word str_hud_score
    push word COL_WHITE
    call DrawString

    push word 4
    push word 9
    push word [score_hi]
    push word [score_lo]
    push word COL_WHITE
    call DrawScore32

    push word 54
    push word 1
    push word str_hud_coins
    push word COL_YELLOW
    call DrawString

    push word 56
    push word 9
    push word str_x
    push word COL_WHITE
    call DrawString

    xor ax, ax
    mov al, [coins]
    push word 62
    push word 9
    push ax
    push word 2
    push word COL_WHITE
    call DrawNumber

    push word 106
    push word 1
    push word str_hud_world
    push word COL_WHITE
    call DrawString

    push word 112
    push word 9
    push word str_world_11
    push word COL_WHITE
    call DrawString

    push word 160
    push word 1
    push word str_hud_time
    push word COL_WHITE
    call DrawString

    mov ax, COL_WHITE
    ; jab time 100 se kam ho to hurry warning ke liye red blink dikhate hain
    cmp word [time_left], 100
    jae .draw_time_val
    test byte [frame_counter], 0x08
    jz .draw_time_val
    mov ax, COL_RED
.draw_time_val:
    push word 163
    push word 9
    push word [time_left]
    push word 3
    push ax
    call DrawNumber

    push word 208
    push word 1
    push word str_hud_lives
    push word COL_WHITE
    call DrawString

    push word 212
    push word 9
    push word str_x
    push word COL_WHITE
    call DrawString

    xor ax, ax
    mov al, [lives]
    push word 218
    push word 9
    push ax
    push word 2
    push word COL_WHITE
    call DrawNumber

    push word 262
    push word 1
    push word str_hud_hp
    push word COL_WHITE
    call DrawString

    push word 268
    push word 9
    push word COL_RED
    call DrawHeart

    mov ax, COL_DGRAY
    ; HP 1 par 1 red + 1 gray heart aur HP 2 par dono red hearts draw hote hain
    cmp byte [mario_hp], 2
    jb .draw_h2
    mov ax, COL_RED
.draw_h2:
    push word 280
    push word 9
    push ax
    call DrawHeart

    pop ax
    ret

stomp_chain_table:
    dw 100, 200, 400, 500, 800, 1000, 2000, 4000, 5000, 8000

str_hud_score:  db 'SCORE', 0
str_hud_coins:  db 'COINS', 0
str_hud_world:  db 'WORLD', 0
str_hud_time:   db 'TIME', 0
str_hud_lives:  db 'LIVES', 0
str_hud_hp:     db 'HEALTH', 0
str_world_11:   db '1-1', 0
str_x:          db 'X', 0
str_1up:        db '1UP', 0

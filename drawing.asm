; level ke saare Goomba aur Koopa ko starting position par set karta hai
InitEnemies:
    push ax
    push bx
    push cx
    push si
    push di
    push es

    mov ax, ds
    mov es, ax
    mov di, enemy_table
    xor al, al
    mov cx, MAX_ENEMIES * ENEMY_SIZE
    cld
    rep stosb

    mov si, level_enemy_defs
    mov bx, enemy_table
    mov cx, level_enemy_count
.init_loop:
    mov al, [si]
    mov [bx+0], al
    mov byte [bx+1], ESTATE_SLEEP
    mov ax, [si+1]
    mov [bx+2], ax
    mov ax, [si+3]
    mov [bx+4], ax
    mov byte [bx+6], 0
    mov byte [bx+7], 0
    mov byte [bx+12], 0
    mov byte [bx+13], 0

    cmp byte [bx+0], ENEMY_GOOMBA
    je .set_goomba_spd
    mov word [bx+8], -PHYS_KOOPA_SPD
    jmp .next_e
.set_goomba_spd:
    mov word [bx+8], -PHYS_GOOMBA_SPD

.next_e:
    mov word [bx+10], 0
    add si, 5
    add bx, ENEMY_SIZE
    dec cx
    jz .jt_1
    jmp .init_loop
.jt_1:

    pop es
    pop di
    pop si
    pop cx
    pop bx
    pop ax
    ret

; enemies ki activation, chalna, murna, shell slide aur despawn handle karta hai
UpdateEnemies:
    push ax
    push bx
    push cx
    push dx
    push si

    mov si, enemy_table
    mov cx, MAX_ENEMIES
.loop:
    mov al, [si+1]
    cmp al, ESTATE_DEAD
    jne .jt_2
    jmp .next
.jt_2:

    cmp al, ESTATE_SLEEP
    jne .chk_flat
    ; enemy tab tak khara rehta hai jab tak screen se 1 tile (16px) ke faslay par na aa jaye
    mov ax, [camera_x]
    add ax, SCREEN_W + 16
    cmp [si+2], ax
    jle .jt_3
    jmp .next
.jt_3:
    mov byte [si+1], ESTATE_WALK
    jmp .next

.chk_flat:
    cmp al, ESTATE_FLAT
    jne .chk_grace
    cmp byte [si+13], 0
    jne .jt_4
    jmp .kill_e
.jt_4:
    dec byte [si+13]
    jmp .next

.chk_grace:
    cmp byte [si+13], 0
    je .chk_stationary
    dec byte [si+13]

.chk_stationary:
    cmp al, ESTATE_SHELL
    jne .jt_5
    jmp .chk_despawn
.jt_5:

    mov ax, [si+8]
    add [si+6], al
    mov al, ah
    cbw
    adc [si+2], ax

    mov bx, [si+2]
    cmp word [si+8], 0
    jl .wall_l
    add bx, 15
.wall_l:
    mov dx, [si+4]
    add dx, 8
    push bx
    push dx
    call GetTile
    push ax
    call IsSolidTile
    cmp al, 1
    jne .chk_koopa_ledge
    neg word [si+8]
    xor byte [si+12], 1
    jmp .do_gravity

.chk_koopa_ledge:
    ; Koopa Troopa platform ke kinare (ledge) par pohnch kar girne ke bajaye mur jata hai
    cmp byte [si+0], ENEMY_KOOPA
    je .jt_6
    jmp .do_gravity
.jt_6:
    cmp byte [si+1], ESTATE_WALK
    je .jt_7
    jmp .do_gravity
.jt_7:
    mov bx, [si+2]
    cmp word [si+8], 0
    jl .ledge_l
    add bx, 15
.ledge_l:
    mov dx, [si+4]
    add dx, 18
    push bx
    push dx
    call GetTile
    push ax
    call IsSolidTile
    cmp al, 1
    je .do_gravity
    neg word [si+8]
    xor byte [si+12], 1

.do_gravity:
    mov ax, [si+10]
    add ax, PHYS_GRAVITY
    cmp ax, PHYS_MAX_FALL
    jle .store_evy
    mov ax, PHYS_MAX_FALL
.store_evy:
    mov [si+10], ax
    add [si+7], al
    mov al, ah
    cbw
    adc [si+4], ax

    mov bx, [si+2]
    add bx, 8
    mov dx, [si+4]
    add dx, 16
    push bx
    push dx
    call GetTile
    push ax
    call IsSolidTile
    cmp al, 1
    jne .chk_shell_kills
    mov ax, dx
    and ax, 0xFFF0
    sub ax, 16
    mov [si+4], ax
    mov byte [si+7], 0
    mov word [si+10], 0

.chk_shell_kills:
    ; tezi se slide karta hua Koopa shell raste mein aane wale har enemy ko +500 points par maar deta hai
    cmp byte [si+1], ESTATE_SLIDE
    je .jt_8
    jmp .chk_despawn
.jt_8:
    push cx
    mov bx, enemy_table
    mov cx, MAX_ENEMIES
.sk_loop:
    cmp bx, si
    jne .jt_9
    jmp .sk_next
.jt_9:
    cmp byte [bx+1], ESTATE_WALK
    je .jt_10
    jmp .sk_next
.jt_10:
    push word [si+2]
    push word [si+4]
    push word 16
    push word 16
    push word [bx+2]
    push word [bx+4]
    push word 16
    push word 16
    call CheckRectOverlap
    cmp al, 1
    jne .sk_next
    mov byte [bx+1], ESTATE_DEAD
    push word 500
    call AddScore
    push word [bx+2]
    push word [bx+4]
    push word 500
    call SpawnPopup
    push word 2000
    push word 4
    call PlayTone
.sk_next:
    add bx, ENEMY_SIZE
    dec cx
    jz .jt_11
    jmp .sk_loop
.jt_11:
    pop cx

.chk_despawn:
    cmp word [si+4], PIT_Y
    jge .kill_e
    mov ax, [camera_x]
    sub ax, 32
    cmp [si+2], ax
    jge .next
.kill_e:
    mov byte [si+1], ESTATE_DEAD

.next:
    add si, ENEMY_SIZE
    dec cx
    jz .jt_12
    jmp .loop
.jt_12:

    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; Mario aur enemies ke darmiyan stomp, shell kick aur damage check karta hai
ResolveEnemyCollisions:
    push ax
    push bx
    push cx
    push dx
    push si

    mov si, enemy_table
    mov cx, MAX_ENEMIES
.loop:
    mov al, [si+1]
    cmp al, ESTATE_WALK
    je .test_overlap
    cmp al, ESTATE_SHELL
    je .test_overlap
    cmp al, ESTATE_SLIDE
    je .jt_13
    jmp .next
.jt_13:

.test_overlap:
    call GetMarioHeight
    mov bx, [mario_x]
    add bx, 2
    push bx
    push word [mario_y]
    push word 12
    push ax
    push word [si+2]
    push word [si+4]
    push word 16
    push word 16
    call CheckRectOverlap
    cmp al, 1
    je .jt_14
    jmp .next
.jt_14:

    ; ruke hue shell ko touch ya stomp karne par +400 points aur 8-frame grace ke sath kick hota hai
    cmp byte [si+1], ESTATE_SHELL
    je .jt_15
    jmp .chk_stomp
.jt_15:
    mov byte [si+1], ESTATE_SLIDE
    mov byte [si+13], SHELL_GRACE
    mov ax, [mario_x]
    cmp ax, [si+2]
    jl .kick_right
    mov word [si+8], -PHYS_SHELL_SPD
    mov byte [si+12], 0
    jmp .kick_score
.kick_right:
    mov word [si+8], PHYS_SHELL_SPD
    mov byte [si+12], 1
.kick_score:
    push word 400
    call AddScore
    push word [si+2]
    push word [si+4]
    push word 400
    call SpawnPopup
    push word 1800
    push word 4
    call PlayTone
    jmp .next

.chk_stomp:
    cmp byte [si+1], ESTATE_SLIDE
    jne .do_stomp_test
    cmp byte [si+13], 0
    jbe .jt_16
    jmp .next
.jt_16:

.do_stomp_test:
    ; stomp tabhi mana jata hai jab Mario neeche gir raha ho aur pichle frame mein pair enemy ke upar hon
    cmp word [mario_vy], 0
    jg .jt_17
    jmp .side_hit
.jt_17:
    mov ax, [si+4]
    add ax, 10
    cmp [mario_prev_feet], ax
    jle .jt_18
    jmp .side_hit
.jt_18:

    push word [si+2]
    push word [si+4]
    call AwardStompPoints

    ; enemy stomp karne par Mario upar bounce hota hai (Space dabane par zyada uncha)
    mov word [mario_vy], PHYS_STOMP_VEL
    cmp byte [key_state + KEY_SPACE], 1
    jne .stomp_sfx
    mov word [mario_vy], PHYS_STOMP_HI
.stomp_sfx:
    push word 2800
    push word 4
    call PlayTone

    cmp byte [si+0], ENEMY_GOOMBA
    je .flat_goomba
    mov byte [si+1], ESTATE_SHELL
    mov word [si+8], 0
    mov byte [si+13], SHELL_GRACE
    jmp .next

.flat_goomba:
    mov byte [si+1], ESTATE_FLAT
    mov byte [si+13], FLAT_TICKS
    mov word [si+8], 0
    jmp .next

.side_hit:
    call HurtMario
    cmp byte [game_state], STATE_PLAYING
    jne .done

.next:
    add si, ENEMY_SIZE
    dec cx
    jz .jt_19
    jmp .loop
.jt_19:

.done:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; screen par nazar aane wale saare enemies draw karta hai
DrawEnemies:
    push ax
    push bx
    push cx
    push dx
    push si

    mov si, enemy_table
    mov cx, MAX_ENEMIES
.loop:
    mov al, [si+1]
    cmp al, ESTATE_DEAD
    jne .jt_20
    jmp .next
.jt_20:
    cmp al, ESTATE_SLEEP
    jne .jt_21
    jmp .next
.jt_21:

    mov ax, [si+2]
    sub ax, [camera_x]
    cmp ax, -16
    jg .jt_22
    jmp .next
.jt_22:
    cmp ax, SCREEN_W
    jl .jt_23
    jmp .next
.jt_23:

    xor dx, dx
    cmp byte [si+12], 1
    jne .pick_spr
    mov dx, SPR_FLIP_H
.pick_spr:
    cmp byte [si+0], ENEMY_GOOMBA
    jne .is_koopa
    cmp byte [si+1], ESTATE_FLAT
    je .spr_flat
    mov bx, goomba_32x32
    jmp .do_draw
.spr_flat:
    mov bx, goomba_flat_32x32
    jmp .do_draw

.is_koopa:
    cmp byte [si+1], ESTATE_WALK
    je .spr_koopa
    mov bx, koopa_shell_32x32
    jmp .do_draw
.spr_koopa:
    mov bx, koopa_32x32

.do_draw:
    push ax
    push word [si+4]
    push bx
    push dx
    call DrawSprite

.next:
    add si, ENEMY_SIZE
    dec cx
    jz .jt_24
    jmp .loop
.jt_24:

    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

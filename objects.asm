; sir lagne par brick todta hai ya '?' block se coin/mushroom/flower nikalta hai
TriggerBlock:
    push bp
    mov bp, sp
    push ax
    push bx
    push dx

    mov bx, [bp+6]
    mov dx, [bp+4]
    push bx
    push dx
    call GetTile

    shr bx, 4
    shr dx, 4

    cmp al, TILE_BRICK
    je .hit_brick
    cmp al, TILE_QCOIN
    jne .jt_1
    jmp .hit_qcoin
.jt_1:
    cmp al, TILE_QMUSH
    jne .jt_2
    jmp .hit_qmush
.jt_2:
    cmp al, TILE_QFLOWER
    jne .jt_3
    jmp .hit_qflower
.jt_3:
    jmp .done

.hit_brick:
    ; brick sirf Super ya Fire Mario tod sakta hai (+50), Small sirf bump karta hai
    cmp byte [mario_form], FORM_SMALL
    jne .jt_4
    jmp .bump_only
.jt_4:
    push bx
    push dx
    push word TILE_SKY
    call SetTile
    push word 50
    call AddScore
    shl bx, 4
    shl dx, 4
    push bx
    push dx
    push word 50
    call SpawnPopup
    push word 3200
    push word 3
    call PlayTone
    jmp .done

.bump_only:
    push word 4500
    push word 2
    call PlayTone
    jmp .done

.hit_qcoin:
    push bx
    push dx
    push word TILE_EMPTY
    call SetTile
    push word 200
    call AddScore
    call AddCoin
    shl bx, 4
    shl dx, 4
    push bx
    push dx
    push word 200
    call SpawnPopup
    push word 1200
    push word 3
    call PlayTone
    jmp .done

.hit_qmush:
    push bx
    push dx
    push word TILE_EMPTY
    call SetTile
    shl bx, 4
    shl dx, 4
    sub dx, 16
    mov byte [item_type], ITEM_MUSHROOM
    mov [item_x], bx
    mov [item_y], dx
    mov byte [item_x_frac], 0
    mov byte [item_y_frac], 0
    mov word [item_vx], PHYS_MUSH_SPD
    mov word [item_vy], 0
    push word 1600
    push word 5
    call PlayTone
    jmp .done

.hit_qflower:
    push bx
    push dx
    push word TILE_EMPTY
    call SetTile
    shl bx, 4
    shl dx, 4
    sub dx, 16
    mov [item_x], bx
    mov [item_y], dx
    mov byte [item_x_frac], 0
    mov byte [item_y_frac], 0
    mov word [item_vy], 0
    ; asli Mario ki tarah agar Small ho to flower block se bhi mushroom nikalta hai
    cmp byte [mario_form], FORM_SMALL
    je .spawn_mush_instead
    mov byte [item_type], ITEM_FLOWER
    mov word [item_vx], 0
    jmp .flower_sfx
.spawn_mush_instead:
    mov byte [item_type], ITEM_MUSHROOM
    mov word [item_vx], PHYS_MUSH_SPD
.flower_sfx:
    push word 1400
    push word 6
    call PlayTone

.done:
    pop dx
    pop bx
    pop ax
    pop bp
    ret 4

; mushroom ki movement aur Mario ke power-up pakarne ka logic chalata hai
UpdateItem:
    push ax
    push bx
    push dx

    cmp byte [item_type], ITEM_NONE
    jne .jt_5
    jmp .done
.jt_5:

    cmp byte [item_type], ITEM_FLOWER
    jne .jt_6
    jmp .chk_pickup
.jt_6:

    mov ax, [item_vx]
    add [item_x_frac], al
    mov al, ah
    cbw
    adc [item_x], ax

    mov bx, [item_x]
    cmp word [item_vx], 0
    jl .chk_l
    add bx, 15
.chk_l:
    mov dx, [item_y]
    add dx, 8
    push bx
    push dx
    call GetTile
    push ax
    call IsSolidTile
    cmp al, 1
    jne .mush_grav
    ; deewar lagne par mushroom apni direction ulta kar leta hai
    neg word [item_vx]

.mush_grav:
    mov ax, [item_vy]
    add ax, PHYS_GRAVITY
    cmp ax, PHYS_MAX_FALL
    jle .store_ivy
    mov ax, PHYS_MAX_FALL
.store_ivy:
    mov [item_vy], ax
    add [item_y_frac], al
    mov al, ah
    cbw
    adc [item_y], ax

    mov bx, [item_x]
    add bx, 8
    mov dx, [item_y]
    add dx, 16
    push bx
    push dx
    call GetTile
    push ax
    call IsSolidTile
    cmp al, 1
    jne .chk_bounds
    mov ax, dx
    and ax, 0xFFF0
    sub ax, 16
    mov [item_y], ax
    mov byte [item_y_frac], 0
    mov word [item_vy], 0

.chk_bounds:
    cmp word [item_y], PIT_Y
    jl .jt_7
    jmp .remove_item
.jt_7:
    mov ax, [camera_x]
    sub ax, 32
    cmp [item_x], ax
    jge .jt_8
    jmp .remove_item
.jt_8:

.chk_pickup:
    call GetMarioHeight
    push word [mario_x]
    push word [mario_y]
    push word 16
    push ax
    push word [item_x]
    push word [item_y]
    push word 16
    push word 16
    call CheckRectOverlap
    cmp al, 1
    je .jt_9
    jmp .done
.jt_9:

    push word 1000
    call AddScore
    push word [item_x]
    push word [item_y]
    push word 1000
    call SpawnPopup
    push word 1000
    push word 8
    call PlayTone

    cmp byte [item_type], ITEM_FLOWER
    je .make_fire

    cmp byte [mario_form], FORM_SMALL
    jne .remove_item
    mov byte [mario_form], FORM_SUPER
    mov byte [mario_hp], 2
    ; mushroom pakarne par height 16 se 32 hoti hai isliye pair fix rakhne ke liye y_top se 16 minus karte hain
    sub word [mario_y], 16
    jmp .remove_item

.make_fire:
    cmp byte [mario_form], FORM_SMALL
    jne .set_fire
    sub word [mario_y], 16
.set_fire:
    mov byte [mario_form], FORM_FIRE
    mov byte [mario_hp], 2

.remove_item:
    mov byte [item_type], ITEM_NONE

.done:
    pop dx
    pop bx
    pop ax
    ret

; active mushroom ya fire flower screen par draw karta hai
DrawItem:
    push ax
    push bx

    cmp byte [item_type], ITEM_NONE
    jne .jt_10
    jmp .done
.jt_10:
    mov ax, [item_x]
    sub ax, [camera_x]
    cmp ax, -16
    jle .done
    cmp ax, SCREEN_W
    jge .done

    mov bx, super_mushroom_32x32
    cmp byte [item_type], ITEM_FLOWER
    jne .draw
    mov bx, fire_flower_32x32
.draw:
    push ax
    push word [item_y]
    push bx
    push word 0
    call DrawSprite

.done:
    pop bx
    pop ax
    ret

; Fire Mario ke aage bouncing fireball chhorta hai
SpawnFireball:
    push ax
    push cx
    push si

    mov si, fireball_table
    mov cx, MAX_FIREBALLS
.find:
    cmp byte [si], 0
    je .init
    add si, 10
    dec cx
    jnz .find
    jmp .done

.init:
    mov byte [si], 1
    mov ax, [mario_x]
    add ax, 8
    mov [si+2], ax
    mov ax, [mario_y]
    add ax, 10
    mov [si+4], ax
    mov ax, PHYS_FIRE_SPD
    cmp byte [mario_facing], 1
    je .dir_ok
    neg ax
.dir_ok:
    mov [si+6], ax
    mov word [si+8], 0x0100
    push word 1800
    push word 2
    call PlayTone

.done:
    pop si
    pop cx
    pop ax
    ret

; fireball ko bounce karwata hai aur enemy lagne par +100 score deta hai
UpdateFireballs:
    push ax
    push bx
    push cx
    push dx
    push si

    mov si, fireball_table
    mov cx, MAX_FIREBALLS
.loop:
    cmp byte [si], 0
    jne .jt_11
    jmp .next
.jt_11:

    mov ax, [si+6]
    sar ax, 8
    add [si+2], ax

    mov ax, [si+8]
    add ax, PHYS_GRAVITY
    mov [si+8], ax
    sar ax, 8
    add [si+4], ax

    mov ax, [si+2]
    sub ax, [camera_x]
    cmp ax, -8
    jge .jt_12
    jmp .kill_fb
.jt_12:
    cmp ax, SCREEN_W + 8
    jle .jt_13
    jmp .kill_fb
.jt_13:
    cmp word [si+4], PIT_Y
    jl .jt_14
    jmp .kill_fb
.jt_14:

    push word [si+2]
    push word [si+4]
    call GetTile
    push ax
    call IsSolidTile
    cmp al, 1
    jne .jt_15
    jmp .kill_fb
.jt_15:

    mov dx, [si+4]
    add dx, 6
    push word [si+2]
    push dx
    call GetTile
    push ax
    call IsSolidTile
    cmp al, 1
    jne .chk_enemies
    ; fireball zameen se takra kar wapis upar bounce hota hai
    mov word [si+8], 0xFE00

.chk_enemies:
    push cx
    push si
    mov bx, enemy_table
    mov cx, MAX_ENEMIES
.e_loop:
    cmp byte [bx+1], ESTATE_WALK
    jae .jt_16
    jmp .e_next
.jt_16:
    cmp byte [bx+1], ESTATE_FLAT
    jne .jt_17
    jmp .e_next
.jt_17:
    push word [si+2]
    push word [si+4]
    push word 6
    push word 6
    push word [bx+2]
    push word [bx+4]
    push word 16
    push word 16
    call CheckRectOverlap
    cmp al, 1
    jne .e_next
    mov byte [bx+1], ESTATE_DEAD
    mov byte [si], 0
    push word 100
    call AddScore
    push word [bx+2]
    push word [bx+4]
    push word 100
    call SpawnPopup
    push word 2600
    push word 3
    call PlayTone
    jmp .e_done
.e_next:
    add bx, ENEMY_SIZE
    dec cx
    jz .jt_18
    jmp .e_loop
.jt_18:
.e_done:
    pop si
    pop cx
    jmp .next

.kill_fb:
    mov byte [si], 0
.next:
    add si, 10
    dec cx
    jz .jt_19
    jmp .loop
.jt_19:

    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; active fireballs ko screen par draw karta hai
DrawFireballs:
    push ax
    push cx
    push dx
    push si

    mov si, fireball_table
    mov cx, MAX_FIREBALLS
.loop:
    cmp byte [si], 0
    jne .jt_20
    jmp .next
.jt_20:
    mov ax, [si+2]
    sub ax, [camera_x]
    push ax
    push word [si+4]
    push word 5
    push word 5
    push word COL_RED
    call FillRect
    inc ax
    mov dx, [si+4]
    inc dx
    push ax
    push dx
    push word 3
    push word 3
    push word COL_YELLOW
    call FillRect
.next:
    add si, 10
    dec cx
    jz .jt_21
    jmp .loop
.jt_21:

    pop si
    pop dx
    pop cx
    pop ax
    ret

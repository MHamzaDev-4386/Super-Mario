; arrow, shift aur space keys se Mario ki speed, jump aur gravity update karta hai
UpdateMarioPhysics:
    push ax
    push bx

    ; Left Shift dabane par max speed walk se barh kar run speed ho jati hai
    mov bx, PHYS_MAX_WALK
    cmp byte [key_state + KEY_LSHIFT], 1
    jne .chk_horiz
    mov bx, PHYS_MAX_RUN

.chk_horiz:
    cmp byte [key_state + KEY_RIGHT], 1
    jne .jt_1
    jmp .move_right
.jt_1:
    cmp byte [key_state + KEY_LEFT], 1
    jne .jt_2
    jmp .move_left
.jt_2:

    ; agar left/right key nahi dabi to friction speed ko ahista ahista 0 ki taraf laati hai
    mov ax, [mario_vx]
    cmp ax, 0
    jne .jt_3
    jmp .chk_jump
.jt_3:
    jg .fric_pos
    add ax, PHYS_FRICTION
    cmp ax, 0
    jg .jt_4
    jmp .store_vx
.jt_4:
    xor ax, ax
    jmp .store_vx
.fric_pos:
    sub ax, PHYS_FRICTION
    cmp ax, 0
    jl .jt_5
    jmp .store_vx
.jt_5:
    xor ax, ax
    jmp .store_vx

.move_right:
    mov byte [mario_facing], 1
    mov ax, [mario_vx]
    cmp ax, 0
    jl .brake_to_right
    add ax, PHYS_ACCEL
    jmp .clamp_right
.brake_to_right:
    ; ulta direction dabane par normal acceleration se tez braking hoti hai
    add ax, PHYS_BRAKE
.clamp_right:
    cmp ax, bx
    jle .store_vx
    mov ax, bx
    jmp .store_vx

.move_left:
    mov byte [mario_facing], 0
    mov ax, [mario_vx]
    cmp ax, 0
    jg .brake_to_left
    sub ax, PHYS_ACCEL
    jmp .clamp_left
.brake_to_left:
    sub ax, PHYS_BRAKE
.clamp_left:
    neg bx
    cmp ax, bx
    jge .store_vx
    mov ax, bx

.store_vx:
    mov [mario_vx], ax

.chk_jump:
    cmp byte [key_state + KEY_SPACE], 1
    jne .space_released

    ; jump sirf zameen par khare hone par shuru hota hai (double jump mana hai)
    cmp byte [mario_on_ground], 1
    je .jt_6
    jmp .apply_gravity
.jt_6:
    cmp byte [jump_locked], 1
    je .apply_gravity

    mov word [mario_vy], PHYS_JUMP_VEL
    mov byte [mario_on_ground], 0
    mov byte [jump_locked], 1
    push word 2200
    push word 4
    call PlayTone
    jmp .apply_gravity

.space_released:
    mov byte [jump_locked], 0
    mov ax, [mario_vy]
    ; agar upar jate waqt Space jaldi chhor dein to jump height kam ho jati hai
    cmp ax, PHYS_JUMP_CUT
    jge .apply_gravity
    mov word [mario_vy], PHYS_JUMP_CUT

.apply_gravity:
    mov ax, [mario_vy]
    ; har frame gravity add hoti hai aur girne ki speed max fall par limit hoti hai
    add ax, PHYS_GRAVITY
    cmp ax, PHYS_MAX_FALL
    jle .store_vy
    mov ax, PHYS_MAX_FALL
.store_vy:
    mov [mario_vy], ax

    cmp word [mario_vx], 0
    je .reset_anim
    inc byte [mario_anim_tick]
    jmp .chk_fire
.reset_anim:
    mov byte [mario_anim_tick], 0

.chk_fire:
    ; Fire Mario hone par F ya Left Ctrl dabane se fireball chhorta hai
    cmp byte [mario_form], FORM_FIRE
    jne .done
    push word KEY_F
    call KeyJustPressed
    cmp al, 1
    je .do_fire
    push word KEY_LCTRL
    call KeyJustPressed
    cmp al, 1
    jne .done
.do_fire:
    call SpawnFireball

.done:
    pop bx
    pop ax
    ret

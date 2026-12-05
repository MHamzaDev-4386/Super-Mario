; state number (0..8) se seedha sahi handler par jump karne ke liye jump table
state_jump_table:
    dw HandleStateTitle
    dw HandleStatePlaying
    dw HandleStatePaused
    dw HandleStateDying
    dw HandleStateLifeLost
    dw HandleStateWinSeq
    dw HandleStateLevelComplete
    dw HandleStateGameOver
    dw HandleStateExit

; sky, scenery, map, items, enemies, Mario aur HUD ko frame buffer mein draw karta hai
RenderWorld:
    push ax
    push bx
    push dx

    push word COL_SKY
    call ClearBuffer

    call DrawScenery

    call DrawMap

    call DrawItem
    call DrawFireballs
    call DrawEnemies

    ; chot lagne ke 2 second baad tak Mario har doosre frame par blink karta hai
    cmp byte [invuln_timer], 0
    je .draw_mario
    test byte [frame_counter], 0x02
    jz .jt_1
    jmp .after_mario
.jt_1:

.draw_mario:
    cmp byte [game_state], STATE_DYING
    je .pose_jump
    ; hawa mein jump sprite, chalne par 2-frame walk animation aur rukne par stand sprite chunte hain
    cmp byte [mario_on_ground], 0
    je .pose_jump
    cmp word [mario_vx], 0
    je .pose_stand
    test byte [mario_anim_tick], 0x04
    jnz .pose_walk2
    mov bx, mario_walk1_32x32
    jmp .build_flags
.pose_walk2:
    mov bx, mario_walk2_32x32
    jmp .build_flags
.pose_jump:
    mov bx, mario_jump_32x32
    jmp .build_flags
.pose_stand:
    mov bx, mario_stand_32x32

.build_flags:
    xor dx, dx
    cmp byte [mario_facing], 0
    jne .chk_tall
    or dx, SPR_FLIP_H
.chk_tall:
    cmp byte [mario_form], FORM_SMALL
    je .do_draw_mario
    or dx, SPR_TALL
    cmp byte [mario_form], FORM_FIRE
    jne .do_draw_mario
    or dx, SPR_FIRE_PAL

.do_draw_mario:
    mov ax, [mario_x]
    sub ax, [camera_x]
    push ax
    push word [mario_y]
    push bx
    push dx
    call DrawSprite

.after_mario:
    call DrawPopups
    call DrawHUD

    pop dx
    pop bx
    pop ax
    ret

; title screen ka menu input aur graphics handle karta hai
HandleStateTitle:
    push word KEY_UP
    call KeyJustPressed
    cmp al, 1
    jne .chk_down
    mov byte [menu_choice], 0
    push word 1500
    push word 2
    call PlayTone
.chk_down:
    push word KEY_DOWN
    call KeyJustPressed
    cmp al, 1
    jne .chk_enter
    mov byte [menu_choice], 1
    push word 1500
    push word 2
    call PlayTone
.chk_enter:
    push word KEY_ENTER
    call KeyJustPressed
    cmp al, 1
    jne .chk_esc
    cmp byte [menu_choice], 0
    jne .do_exit
    call NewGame
    ret
.chk_esc:
    push word KEY_ESC
    call KeyJustPressed
    cmp al, 1
    jne .draw_title
.do_exit:
    mov byte [game_state], STATE_EXIT
    ret

.draw_title:
    push word COL_SKY
    call ClearBuffer

    push word 0
    push word 0
    push word SCREEN_W
    push word 12
    push word COL_BROWN
    call FillRect
    push word 0
    push word 180
    push word SCREEN_W
    push word 20
    push word COL_GREEN
    call FillRect
    push word 0
    push word 188
    push word SCREEN_W
    push word 12
    push word COL_BROWN
    call FillRect

    push word 52
    push word 26
    push word 216
    push word 44
    push word COL_RED
    call FillRect
    push word 52
    push word 26
    push word 216
    push word 44
    push word COL_YELLOW
    call DrawBoxBorder

    push word 106
    push word 36
    push word str_title_main
    push word COL_WHITE
    call DrawString
    push word 112
    push word 52
    push word str_title_sub
    push word COL_YELLOW
    call DrawString

    push word 96
    push word 88
    push word 128
    push word 48
    push word COL_BLACK
    call FillRect
    push word 96
    push word 88
    push word 128
    push word 48
    push word COL_WHITE
    call DrawBoxBorder

    mov ax, COL_YELLOW
    cmp byte [menu_choice], 0
    je .c_start
    mov ax, COL_WHITE
.c_start:
    push word 124
    push word 98
    push word str_menu_start
    push ax
    call DrawString

    mov ax, COL_YELLOW
    cmp byte [menu_choice], 1
    je .c_exit
    mov ax, COL_WHITE
.c_exit:
    push word 124
    push word 116
    push word str_menu_exit
    push ax
    call DrawString

    mov ax, 98
    cmp byte [menu_choice], 0
    je .draw_ptr
    mov ax, 116
.draw_ptr:
    push word 112
    push ax
    push word str_ptr
    push word COL_YELLOW
    call DrawString

    push word 56
    push word 148
    push word mario_stand_32x32
    push word SPR_FULL32
    call DrawSprite

    push word 232
    push word 148
    push word goomba_32x32
    push word SPR_FULL32
    call DrawSprite

    push word 42
    push word 190
    push word str_title_hint
    push word COL_YELLOW
    call DrawString

    ret

; gameplay ka main frame order (physics, collision, enemies, timer, camera) chalata hai
HandleStatePlaying:
    push word KEY_P
    call KeyJustPressed
    cmp al, 1
    jne .chk_esc
    mov byte [game_state], STATE_PAUSED
    ret

.chk_esc:
    push word KEY_ESC
    call KeyJustPressed
    cmp al, 1
    jne .chk_debug
    mov byte [game_state], STATE_TITLE
    ret

.chk_debug:
    ; demo test ke liye debug keys: 1 se time 5s aur 2 se coins 99 ho jate hain
    push word KEY_1
    call KeyJustPressed
    cmp al, 1
    jne .chk_dbg2
    mov word [time_left], 5
.chk_dbg2:
    push word KEY_2
    call KeyJustPressed
    cmp al, 1
    jne .step3
    mov byte [coins], 99

.step3:
    call UpdateMarioPhysics
    call MoveMarioWithCollision
    cmp byte [game_state], STATE_PLAYING
    je .jt_2
    jmp .render
.jt_2:

    call UpdateEnemies
    call UpdateItem
    call UpdateFireballs
    call UpdatePopups

    call ResolveEnemyCollisions
    cmp byte [game_state], STATE_PLAYING
    je .jt_3
    jmp .render
.jt_3:

    cmp byte [invuln_timer], 0
    je .tick_clock
    dec byte [invuln_timer]

.tick_clock:
    ; 18 ticks pure hone par game clock 1 second kam hota hai aur 0 par Mario mar jata hai
    inc byte [sec_tick_accum]
    cmp byte [sec_tick_accum], TICKS_PER_SEC
    jb .step8
    mov byte [sec_tick_accum], 0
    cmp word [time_left], 0
    je .time_out
    dec word [time_left]
    cmp word [time_left], 0
    jne .step8
.time_out:
    push word 0
    call KillMario
    jmp .render

.step8:
    call UpdateCamera

.render:
    call RenderWorld
    ret

; game pause rakh kar PAUSED box dikhata hai
HandleStatePaused:
    push word KEY_P
    call KeyJustPressed
    cmp al, 1
    jne .chk_esc
    mov byte [game_state], STATE_PLAYING
    ret
.chk_esc:
    push word KEY_ESC
    call KeyJustPressed
    cmp al, 1
    jne .draw_pause
    mov byte [game_state], STATE_TITLE
    ret

.draw_pause:
    call RenderWorld

    push word 92
    push word 74
    push word 136
    push word 46
    push word COL_BLACK
    call FillRect
    push word 92
    push word 74
    push word 136
    push word 46
    push word COL_WHITE
    call DrawBoxBorder

    push word 140
    push word 84
    push word str_paused
    push word COL_YELLOW
    call DrawString
    push word 106
    push word 102
    push word str_resume
    push word COL_WHITE
    call DrawString
    ret

; Mario ki death animation chala kar life kam karta hai
HandleStateDying:
    mov ax, [mario_vy]
    add ax, PHYS_GRAVITY
    cmp ax, PHYS_MAX_FALL
    jle .st_vy
    mov ax, PHYS_MAX_FALL
.st_vy:
    mov [mario_vy], ax
    add [mario_y_frac], al
    mov al, ah
    cbw
    adc [mario_y], ax

    call RenderWorld

    dec byte [state_timer]
    jnz .done

    ; death animation khatam hone par 1 life kam hoti hai, 0 par Game Over warna Life Lost screen
    dec byte [lives]
    cmp byte [lives], 0
    je .go_gameover

    mov byte [state_timer], LIFELOST_TICKS
    mov byte [game_state], STATE_LIFE_LOST
    ret

.go_gameover:
    mov byte [game_state], STATE_GAME_OVER
.done:
    ret

; WORLD 1-1 aur baqi lives dikha kar level restart karta hai
HandleStateLifeLost:
    push word COL_BLACK
    call ClearBuffer
    call DrawHUD

    push word 126
    push word 68
    push word str_world_banner
    push word COL_WHITE
    call DrawString

    push word 124
    push word 92
    push word mario_stand_32x32
    push word 0
    call DrawSprite

    push word 152
    push word 96
    push word str_x
    push word COL_WHITE
    call DrawString

    xor ax, ax
    mov al, [lives]
    push word 164
    push word 96
    push ax
    push word 2
    push word COL_WHITE
    call DrawNumber

    push word 124
    push word 126
    push word str_lives_left
    push word COL_YELLOW
    call DrawString

    dec byte [state_timer]
    jnz .done
    call ResetLevel
    mov byte [game_state], STATE_PLAYING
.done:
    ret

; flagpole se neeche slide aur castle ki taraf chalne ki animation chalata hai
HandleStateWinSeq:
    cmp byte [win_phase], 0
    jne .phase_walk

    call GetMarioHeight
    mov bx, 160
    sub bx, ax
    cmp [mario_y], bx
    jge .slide_done
    add word [mario_y], 2
.slide_done:
    dec byte [state_timer]
    jz .jt_4
    jmp .render_win
.jt_4:
    mov byte [win_phase], 1
    mov byte [state_timer], WIN_WALK_TICKS
    jmp .render_win

.phase_walk:
    add word [mario_x], 2
    inc byte [mario_anim_tick]
    call UpdateCamera
    dec byte [state_timer]
    jnz .render_win

    ; level complete par bache hue seconds ko 50 se multiply kar ke score mein bonus add karte hain
    mov ax, [time_left]
    mov bx, 50
    mul bx
    mov [time_bonus], ax
    push ax
    call AddScore

    mov byte [game_state], STATE_LEVEL_COMPLETE
    ret

.render_win:
    call RenderWorld
    ret

; level complete par time bonus aur final score dikhata hai
HandleStateLevelComplete:
    push word KEY_ENTER
    call KeyJustPressed
    cmp al, 1
    jne .draw_lc
    mov byte [game_state], STATE_TITLE
    ret

.draw_lc:
    push word COL_DARKBLUE
    call ClearBuffer
    push word 20
    push word 16
    push word 280
    push word 168
    push word COL_BLACK
    call FillRect
    push word 20
    push word 16
    push word 280
    push word 168
    push word COL_YELLOW
    call DrawBoxBorder

    push word 112
    push word 30
    push word str_lvl_complete
    push word COL_YELLOW
    call DrawString

    push word 68
    push word 62
    push word str_hud_coins
    push word COL_WHITE
    call DrawString
    xor ax, ax
    mov al, [coins]
    push word 180
    push word 62
    push ax
    push word 2
    push word COL_WHITE
    call DrawNumber

    push word 68
    push word 82
    push word str_time_left
    push word COL_WHITE
    call DrawString
    push word 180
    push word 82
    push word [time_left]
    push word 3
    push word COL_WHITE
    call DrawNumber

    push word 68
    push word 102
    push word str_time_bonus
    push word COL_WHITE
    call DrawString
    push word 180
    push word 102
    push word [time_bonus]
    push word 5
    push word COL_LGREEN
    call DrawNumber

    push word 68
    push word 124
    push word str_final_score
    push word COL_YELLOW
    call DrawString
    push word 180
    push word 124
    push word [score_hi]
    push word [score_lo]
    push word COL_YELLOW
    call DrawScore32

    push word 84
    push word 158
    push word str_press_enter
    push word COL_CYAN
    call DrawString
    ret

; lives khatam hone par GAME OVER aur final score dikhata hai
HandleStateGameOver:
    push word KEY_ENTER
    call KeyJustPressed
    cmp al, 1
    jne .draw_go
    mov byte [game_state], STATE_TITLE
    ret

.draw_go:
    push word COL_BLACK
    call ClearBuffer
    push word 36
    push word 28
    push word 248
    push word 144
    push word COL_RED
    call DrawBoxBorder

    push word 130
    push word 52
    push word str_game_over
    push word COL_RED
    call DrawString

    push word 84
    push word 88
    push word str_final_score
    push word COL_WHITE
    call DrawString
    push word 174
    push word 88
    push word [score_hi]
    push word [score_lo]
    push word COL_YELLOW
    call DrawScore32

    push word 84
    push word 108
    push word str_hud_coins
    push word COL_WHITE
    call DrawString
    xor ax, ax
    mov al, [coins]
    push word 130
    push word 108
    push ax
    push word 2
    push word COL_YELLOW
    call DrawNumber

    push word 170
    push word 108
    push word str_hud_time
    push word COL_WHITE
    call DrawString
    push word 208
    push word 108
    push word [time_left]
    push word 3
    push word COL_YELLOW
    call DrawNumber

    push word 84
    push word 144
    push word str_press_enter
    push word COL_LGREEN
    call DrawString
    ret

; exit state ko handle karta hai
HandleStateExit:
    ret

str_title_main:   db 'SUPER MARIO ENGINE', 0
str_title_sub:    db 'COAL 16-BIT X86', 0
str_menu_start:   db 'START GAME', 0
str_menu_exit:    db 'EXIT', 0
str_ptr:          db '>', 0
str_title_hint:   db 'ARROWS:MOVE SHIFT:RUN SPACE:JUMP F:FIRE', 0
str_paused:       db 'PAUSED', 0
str_resume:       db 'PRESS P TO RESUME', 0
str_world_banner: db 'WORLD 1-1', 0
str_lives_left:   db 'LIVES LEFT', 0
str_lvl_complete: db 'LEVEL COMPLETE!', 0
str_time_left:    db 'TIME LEFT', 0
str_time_bonus:   db 'TIME BONUS', 0
str_final_score:  db 'FINAL SCORE', 0
str_game_over:    db 'GAME OVER', 0
str_press_enter:  db 'PRESS ENTER TO CONTINUE', 0

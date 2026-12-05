[org 0x0100]
jmp start
%include "config.asm"
%include "graphics/video.asm"
%include "graphics/fbuf.asm"
%include "graphics/drawing.asm"
%include "graphics/sprites.asm"
%include "graphics/tiles.asm"
%include "graphics/text.asm"
%include "input/keyboard.asm"
%include "intr/timer.asm"
%include "game/camera.asm"
%include "game/scoring.asm"
%include "game/physics.asm"
%include "game/collide.asm"
%include "game/objects.asm"
%include "game/enemies.asm"
%include "game/level.asm"
%include "game/states.asm"
%include "game/gameloop.asm"
; program ka entry point: video, keyboard aur timer setup kar ke game chalata hai aur clean exit karta hai
start:
    ; .COM program mein code aur data ek hi segment mein hote hain isliye DS aur ES ko CS ke barabar karte hain
    mov ax, cs
    mov ds, ax
    mov es, ax

    ; VGA Mode 13h (320x200) on kar ke frame buffer tayyar karte hain
    call SetVideoMode13h

    ; apna custom keyboard (INT 09h) aur timer (INT 1Ch) interrupt lagate hain
    call InstallKeyboardISR
    call InstallTimerISR

    ; game ko title screen state aur pehle menu option par set karte hain
    mov byte [game_state], STATE_TITLE
    mov byte [menu_choice], 0

    ; main game loop chalate hain jab tak user EXIT na kare
    call RunGameLoop

    ; exit se pehle timer, keyboard vectors aur text mode lazmi restore karte hain warna DOSBox hang ho jata hai
    call RestoreTimerISR
    call RestoreKeyboardISR
    call RestoreTextMode

    ; DOS interrupt 21h function 4Ch se program safai se band karte hain
    mov ax, 0x4C00
    int 0x21

; video aur sprite drawing ke variables
fb_seg:          dw 0
spr_w:           dw 0
spr_h:           dw 0
spr_sx:          dw 0
spr_row_step:    dw 0
map_start_sx:    dw 0
map_start_col:   dw 0

; purane interrupt vectors aur keyboard/timer ka data
old_kbd_off:     dw 0
old_kbd_seg:     dw 0
old_tmr_off:     dw 0
old_tmr_seg:     dw 0
timer_ticks:     dw 0
timer_chain_tog: db 0
sfx_timer:       db 0
key_state:       times 128 db 0
key_latch:        times 128 db 0

; Mario ki position (16-bit pixel + 8-bit fraction), speed, form aur health
mario_x:         dw 32
mario_y:         dw 144
mario_x_frac:    db 0
mario_y_frac:    db 0
mario_vx:        dw 0
mario_vy:        dw 0
mario_prev_feet: dw 160
mario_on_ground: db 1
mario_facing:    db 1
mario_form:      db FORM_SMALL
mario_hp:        db 1
invuln_timer:    db 0
stomp_chain:     db 0
jump_locked:     db 0
mario_anim_tick: db 0

; camera scroll, 32-bit score, coins, lives, clock aur state machine variables
camera_x:        dw 0
score_lo:        dw 0
score_hi:        dw 0
coins:           db 0
lives:           db START_LIVES
time_left:       dw START_TIME
sec_tick_accum:  db 0
time_bonus:      dw 0
last_flag_pts:   dw 0
game_state:      db STATE_TITLE
menu_choice:     db 0
state_timer:     db 0
win_phase:       db 0
frame_counter:   db 0

; active power-up (mushroom ya fire flower) ka data
item_type:       db ITEM_NONE
item_x:          dw 0
item_y:          dw 0
item_x_frac:     db 0
item_y_frac:     db 0
item_vx:         dw 0
item_vy:         dw 0

; enemies, fireballs aur floating score popups ke arrays
enemy_table:     times (MAX_ENEMIES * ENEMY_SIZE) db 0
fireball_table:  times (MAX_FIREBALLS * 10) db 0
popup_table:     times (MAX_POPUPS * 8) db 0

%include "assets/player.asm"
%include "assets/enmspr.asm"
%include "assets/tiledat.asm"
%include "assets/lvldat.asm"

; timer tick par state jump table chalata hai aur buffer VGA par copy karta hai
RunGameLoop:
    push ax
    push bx

.main_loop:
    ; har frame timer interrupt par lock rehta hai taake speed constant rahe
    call WaitNextTick
    inc byte [frame_counter]

    cmp byte [game_state], STATE_EXIT
    je .exit_loop

    ; game_state ko 2 se multiply kar ke jump table se current screen/state ka function call karte hain
    xor bh, bh
    mov bl, [game_state]
    shl bx, 1
    call [state_jump_table + bx]

    ; poora tayyar frame ek sath VGA memory mein bhej dete hain
    call CopyBufferToVGA

    jmp .main_loop

.exit_loop:
    pop bx
    pop ax
    ret

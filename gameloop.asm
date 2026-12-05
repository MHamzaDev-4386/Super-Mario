; timer tick par state jump table chalata hai aur buffer VGA par copy karta hai
RunGameLoop:
    push ax
    push bx

.main_loop:
    call WaitNextTick
    inc byte [frame_counter]

    cmp byte [game_state], STATE_EXIT
    je .exit_loop

    xor bh, bh
    mov bl, [game_state]
    shl bx, 1
    call [state_jump_table + bx]

    call CopyBufferToVGA

    jmp .main_loop

.exit_loop:
    pop bx
    pop ax
    ret

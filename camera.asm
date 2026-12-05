; Mario ke aage barhne par camera right scroll karta hai aur left wall rokta hai
UpdateCamera:
    push ax
    push bx

    mov ax, [mario_x]
    mov bx, [camera_x]
    sub ax, bx

    cmp ax, CAM_FOLLOW_X
    jle .chk_left_wall

    mov ax, [mario_x]
    sub ax, CAM_FOLLOW_X

    cmp ax, MAX_CAM_X
    jle .chk_monotonic
    mov ax, MAX_CAM_X

.chk_monotonic:
    cmp ax, [camera_x]
    jle .chk_left_wall
    mov [camera_x], ax

.chk_left_wall:
    mov ax, [mario_x]
    cmp ax, [camera_x]
    jge .chk_right_edge
    mov ax, [camera_x]
    mov [mario_x], ax
    mov byte [mario_x_frac], 0
    mov word [mario_vx], 0

.chk_right_edge:
    mov ax, LEVEL_W_PX - 16
    cmp [mario_x], ax
    jle .done
    mov [mario_x], ax
    mov byte [mario_x_frac], 0
    mov word [mario_vx], 0

.done:
    pop bx
    pop ax
    ret

; REP STOSW se pura off-screen buffer ek color se clear karta hai
ClearBuffer:
    push bp
    mov bp, sp
    push ax
    push cx
    push di
    push es

    ; ES ko frame buffer segment par aur DI ko 0 par set karte hain
    mov es, [fb_seg]
    xor di, di
    mov al, [bp+4]
    ; color byte ko AH aur AL dono mein rakh kar 2 pixels ek sath likhte hain
    mov ah, al
    ; 320x200 = 64000 bytes, yani 32000 words REP STOSW se foran fill ho jate hain
    mov cx, 32000
    cld
    rep stosw

    pop es
    pop di
    pop cx
    pop ax
    pop bp
    ret 2

; REP MOVSW se off-screen buffer ko VGA memory 0xA000 mein copy karta hai
CopyBufferToVGA:
    push ax
    push cx
    push si
    push di
    push ds
    push es

    ; ES = VGA video memory 0xA000 aur DS = apna off-screen buffer
    mov ax, 0xA000
    mov es, ax
    mov ds, [cs:fb_seg]
    xor si, si
    xor di, di
    mov cx, 32000
    cld
    ; pura frame ek hi block move mein screen par copy hota hai taake flicker na aaye
    rep movsw

    pop es
    pop ds
    pop di
    pop si
    pop cx
    pop ax
    ret

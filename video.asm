; VGA Mode 13h on karta hai aur frame buffer segment set karta hai
SetVideoMode13h:
    push ax
    ; BIOS INT 10h se 320x200 256-color graphics mode on karte hain
    mov ax, 0x0013
    int 0x10

    ; .COM segment se 64KB aage (CS + 0x1000) off-screen frame buffer ke liye reserve karte hain
    mov ax, cs
    add ax, 0x1000
    mov [fb_seg], ax
    pop ax
    ret

; screen ko wapis text mode 03h mein laata hai
RestoreTextMode:
    push ax
    mov ax, 0x0003
    int 0x10
    pop ax
    ret

; screen tearing se bachne ke liye vertical retrace ka wait karta hai
WaitVSync:
    push ax
    push dx
    ; VGA status port 0x03DA ka bit 3 check kar ke vertical retrace ka wait karte hain
    mov dx, 0x03DA
.wait_end:
    in al, dx
    test al, 0x08
    jnz .wait_end
.wait_start:
    in al, dx
    test al, 0x08
    jz .wait_start
    pop dx
    pop ax
    ret

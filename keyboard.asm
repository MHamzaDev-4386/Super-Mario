; purana INT 09h save kar ke apna keyboard handler lagata hai
InstallKeyboardISR:
    push ax
    push bx
    push cx
    push dx
    push di
    push es

    mov ax, ds
    mov es, ax
    ; shuru mein key_state aur key_latch dono tables (256 bytes) ko 0 karte hain
    mov di, key_state
    xor al, al
    mov cx, 256
    cld
    rep stosb

    ; DOS function 35h se purana INT 09h vector ES:BX mein save karte hain
    mov ax, 0x3509
    int 0x21
    mov [old_kbd_off], bx
    mov [old_kbd_seg], es

    ; interrupts band (CLI) kar ke apna KeyboardISR lagate hain phir STI se on karte hain
    cli
    mov ax, 0x2509
    mov dx, KeyboardISR
    int 0x21
    sti

    pop es
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; exit par purana INT 09h wapis restore karta hai
RestoreKeyboardISR:
    push ax
    push dx
    push ds

    cli
    mov dx, [old_kbd_off]
    mov ds, [old_kbd_seg]
    mov ax, 0x2509
    int 0x21
    sti

    pop ds
    pop dx
    pop ax
    ret

; port 60h se scan code parh kar key_state aur key_latch update karta hai
KeyboardISR:
    push ax
    push bx
    push ds

    mov ax, cs
    mov ds, ax

    ; hardware port 0x60 se keyboard ka scan code parhte hain
    in al, 0x60

    ; arrow keys se pehle extra 0xE0 byte aata hai jisay ignore karna zaroori hai
    cmp al, 0xE0
    je .send_eoi

    ; bit 7 agar 1 ho to key release hui hai, 0 ho to key press hui hai
    test al, 0x80
    jnz .key_release

    xor ah, ah
    mov bx, ax
    ; agar key pehle chhori hui thi to key_latch mein 1 save karte hain taake tez press miss na ho
    cmp byte [key_state + bx], 0
    jne .mark_held
    mov byte [key_latch + bx], 1
.mark_held:
    mov byte [key_state + bx], 1
    jmp .send_eoi

.key_release:
    and al, 0x7F
    xor ah, ah
    mov bx, ax
    mov byte [key_state + bx], 0

.send_eoi:
    ; PIC port 0x20 par EOI bhejna lazmi hai warna agli hardware interrupt nahi aati
    mov al, 0x20
    out 0x20, al

    pop ds
    pop bx
    pop ax
    iret

; check karta hai ke key abhi press hui hai ya nahi
KeyJustPressed:
    push bp
    mov bp, sp
    push bx

    mov bx, [bp+4]
    and bx, 0x007F
    xor ax, ax
    cmp byte [key_latch + bx], 1
    jne .done
    ; key parhne ke baad latch 0 kar dete hain taake ek press par ek hi dafa action ho
    mov byte [key_latch + bx], 0
    mov al, 1
.done:
    pop bx
    pop bp
    ret 2

; key_latch buffer ko zero kar deta hai
UpdatePrevKeys:
    push ax
    push cx
    push di
    push es

    mov ax, ds
    mov es, ax
    mov di, key_latch
    xor al, al
    mov cx, 128
    cld
    rep stosb

    pop es
    pop di
    pop cx
    pop ax
    ret

; purana INT 1Ch save kar ke apna 18.2 Hz timer handler lagata hai
InstallTimerISR:
    push ax
    push bx
    push dx
    push es

    mov word [timer_ticks], 0
    mov byte [sfx_timer], 0

    ; purana BIOS user timer vector INT 1Ch save karte hain
    mov ax, 0x351C
    int 0x21
    mov [old_tmr_off], bx
    mov [old_tmr_seg], es

    cli
    mov ax, 0x251C
    mov dx, TimerISR
    int 0x21
    sti

    pop es
    pop dx
    pop bx
    pop ax
    ret

; speaker band kar ke purana INT 1Ch restore karta hai
RestoreTimerISR:
    push ax
    push dx
    push ds

    call StopSound

    cli
    mov dx, [old_tmr_off]
    mov ds, [old_tmr_seg]
    mov ax, 0x251C
    int 0x21
    sti

    pop ds
    pop dx
    pop ax
    ret

; har tick par timer_ticks barhata hai aur sound timer handle karta hai
TimerISR:
    push ax
    push ds

    mov ax, cs
    mov ds, ax

    ; har 18.2 Hz tick par counter barhate hain taake game har PC par same speed se chale
    inc word [timer_ticks]

    ; agar sound baj raha ho to uska timer kam karte hain aur 0 hone par speaker band kar dete hain
    cmp byte [sfx_timer], 0
    je .chain_old
    dec byte [sfx_timer]
    jnz .chain_old
    in al, 0x61
    and al, 0xFC
    out 0x61, al

.chain_old:
    pop ds
    pop ax
    ; flags push kar ke purane INT 1Ch handler ko far call se chain karte hain
    pushf
    call far [cs:old_tmr_off]
    iret

; agle timer tick ka wait karta hai taake game speed fixed rahe
WaitNextTick:
    push ax
    ; jab tak timer_ticks badal na jaye tab tak loop wait karta hai (koi dummy delay loop nahi)
    sti
    mov ax, [timer_ticks]
.wait_loop:
    cmp ax, [timer_ticks]
    je .wait_loop
    pop ax
    ret

; PC speaker par di hui frequency aur duration ka sound bajata hai
PlayTone:
    push bp
    mov bp, sp
    push ax

    ; PIT channel 2 (port 42h) mein frequency divisor bhej kar port 61h se PC speaker on karte hain
    mov al, 0xB6
    out 0x43, al
    mov ax, [bp+6]
    out 0x42, al
    mov al, ah
    out 0x42, al

    in al, 0x61
    or al, 0x03
    out 0x61, al

    mov al, [bp+4]
    mov [sfx_timer], al

    pop ax
    pop bp
    ret 4

; PC speaker ka sound foran band karta hai
StopSound:
    push ax
    mov byte [sfx_timer], 0
    in al, 0x61
    and al, 0xFC
    out 0x61, al
    pop ax
    ret

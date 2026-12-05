; World 1-1 ka 100x12 map aur enemies ki starting positions


original_map:
times 100 db 0

times 100 db 0

times 91 db 0
db 12
times 8 db 0

times 16 db 0
db 3
times 25 db 0
db 2,2,2,2,2
times 44 db 0
db 12
times 8 db 0

times 43 db 0
db 11,11,11
times 45 db 0
db 12
times 8 db 0

times 36 db 0
db 11,11
times 19 db 0
db 3
times 6 db 0
db 11,11,11
times 24 db 0
db 12
times 8 db 0

times 10 db 0
db 3
times 3 db 0
db 2,4,2,3,2
times 22 db 0
db 13
times 12 db 0
db 2,4,2
times 2 db 0
db 3
times 11 db 0
db 2,2,3,2
times 11 db 0
db 10
times 4 db 0
db 12
times 2 db 0
db 14,14,14,14
times 2 db 0

times 25 db 0
db 6,7
times 4 db 0
db 6,7
times 38 db 0
db 10,0,0,10
times 10 db 0
db 10,10
times 4 db 0
db 12
times 2 db 0
db 14,14,14,14
times 2 db 0

times 20 db 0
db 6,7
times 3 db 0
db 8,9
times 4 db 0
db 8,9
times 37 db 0
db 10,10,0,0,10,10
times 3 db 0
db 6,7
times 3 db 0
db 10,10,10
times 4 db 0
db 12
times 2 db 0
db 14,15,15,14
times 2 db 0

times 12 db 0
db 11,11
times 6 db 0
db 8,9
times 3 db 0
db 8,9
times 4 db 0
db 8,9
times 15 db 0
db 11,11
times 19 db 0
db 10,10,10,0,0,10,10,10
times 2 db 0
db 8,9
times 2 db 0
db 10,10,10,10
times 4 db 0
db 10
times 2 db 0
db 14,15,15,14
times 2 db 0

times 36 db 1
db 0,0
times 26 db 1
db 0,0,0
times 33 db 1

times 36 db 1
db 0,0
times 26 db 1
db 0,0,0
times 33 db 1

working_map:
times (LEVEL_COLS * MAP_ROWS) db 0

level_enemy_count equ 10
level_enemy_defs:
    db ENEMY_GOOMBA
    dw 224, 144
    db ENEMY_GOOMBA
    dw 368, 144
    db ENEMY_GOOMBA
    dw 448, 144
    db ENEMY_GOOMBA
    dw 472, 144
    db ENEMY_GOOMBA
    dw 704, 144
    db ENEMY_KOOPA
    dw 800, 144
    db ENEMY_GOOMBA
    dw 896, 144
    db ENEMY_KOOPA
    dw 976, 144
    db ENEMY_GOOMBA
    dw 1168, 144
    db ENEMY_KOOPA
    dw 1232, 144

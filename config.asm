 ; game ke saare constants, colors, tiles, keys aur physics values


SCREEN_W        equ 320
SCREEN_H        equ 200
TILE_SIZE       equ 16
VIS_COLS        equ 20
MAP_ROWS        equ 12
HUD_HEIGHT      equ 16
GROUND_ROW      equ 10
LEVEL_COLS      equ 100
LEVEL_W_PX      equ 1600
MAX_CAM_X       equ 1280
CAM_FOLLOW_X    equ 160
PIT_Y           equ 192

COL_TRANS       equ 0x00
COL_DARKBLUE    equ 0x01
COL_GREEN       equ 0x02
COL_CYAN        equ 0x03
COL_DARKRED     equ 0x04
COL_BROWN       equ 0x06
COL_LGRAY       equ 0x07
COL_DGRAY       equ 0x08
COL_LGREEN      equ 0x0A
COL_WHITE       equ 0x0F
COL_BLACK       equ 0x10
COL_RED         equ 0x28
COL_PIPEGRN     equ 0x2A
COL_SKIN        equ 0x2B
COL_YELLOW      equ 0x2C
COL_SKY         equ 0x36

TILE_SKY        equ 0
TILE_GROUND     equ 1
TILE_BRICK      equ 2
TILE_QCOIN      equ 3
TILE_QMUSH      equ 4
TILE_EMPTY      equ 5
TILE_PIPE_TL    equ 6
TILE_PIPE_TR    equ 7
TILE_PIPE_BL    equ 8
TILE_PIPE_BR    equ 9
TILE_STAIR      equ 10
TILE_COIN       equ 11
TILE_FLAGPOLE   equ 12
TILE_QFLOWER    equ 13
TILE_CASTLE     equ 14
TILE_CASTLE_DR  equ 15

KEY_ESC         equ 0x01
KEY_1           equ 0x02
KEY_2           equ 0x03
KEY_P           equ 0x19
KEY_ENTER       equ 0x1C
KEY_LCTRL       equ 0x1D
KEY_F           equ 0x21
KEY_LSHIFT      equ 0x2A
KEY_SPACE       equ 0x39
KEY_UP          equ 0x48
KEY_LEFT        equ 0x4B
KEY_RIGHT       equ 0x4D
KEY_DOWN        equ 0x50

START_LIVES     equ 3
MAX_LIVES       equ 99
START_TIME      equ 300
TICKS_PER_SEC   equ 18
INVULN_TICKS    equ 36
FLAT_TICKS      equ 18
SHELL_GRACE     equ 8
DYING_TICKS     equ 27
LIFELOST_TICKS  equ 36
WIN_SLIDE_TICKS equ 18
WIN_WALK_TICKS  equ 18
MAX_ENEMIES     equ 12
MAX_POPUPS      equ 4
MAX_FIREBALLS   equ 2

PHYS_ACCEL      equ 0x0040
PHYS_BRAKE      equ 0x0080
PHYS_FRICTION   equ 0x0020
PHYS_MAX_WALK   equ 0x0240
PHYS_MAX_RUN    equ 0x0380
PHYS_GRAVITY    equ 0x0090
PHYS_JUMP_VEL   equ 0xF780
PHYS_JUMP_CUT   equ 0xFD00
PHYS_MAX_FALL   equ 0x0580
PHYS_STOMP_VEL  equ 0xFB80
PHYS_STOMP_HI   equ 0xF980
PHYS_GOOMBA_SPD equ 0x00C0
PHYS_KOOPA_SPD  equ 0x0120
PHYS_SHELL_SPD  equ 0x0400
PHYS_MUSH_SPD   equ 0x0180
PHYS_FIRE_SPD   equ 0x0380

FORM_SMALL      equ 0
FORM_SUPER      equ 1
FORM_FIRE       equ 2

ENEMY_NONE      equ 0
ENEMY_GOOMBA    equ 1
ENEMY_KOOPA     equ 2

ESTATE_DEAD     equ 0
ESTATE_SLEEP    equ 1
ESTATE_WALK     equ 2
ESTATE_FLAT     equ 3
ESTATE_SHELL    equ 4
ESTATE_SLIDE    equ 5

ENEMY_SIZE      equ 16

ITEM_NONE       equ 0
ITEM_MUSHROOM   equ 1
ITEM_FLOWER     equ 2

STATE_TITLE          equ 0
STATE_PLAYING        equ 1
STATE_PAUSED         equ 2
STATE_DYING          equ 3
STATE_LIFE_LOST      equ 4
STATE_WIN_SEQ        equ 5
STATE_LEVEL_COMPLETE equ 6
STATE_GAME_OVER      equ 7
STATE_EXIT           equ 8

SPR_FLIP_H      equ 0x01
SPR_TALL        equ 0x02
SPR_FIRE_PAL    equ 0x04
SPR_FULL32      equ 0x08

# Super Mario Engine — 16-bit x86 Assembly (NASM + DOSBox)

EL2003 — Computer Organization and Assembly Language Semester Project.

## Build & Run Steps (DOSBox)

1. Mount the `MARIO` folder in DOSBox:
   ```
   mount c C:\path\to\MARIO
   c:
   ```
2. Assemble `MARIO.COM` with NASM (or run `build.bat`):
   ```
   nasm -f bin main.asm -o MARIO.COM
   ```
3. Run the game:
   ```
   MARIO.COM
   ```

## Controls

| Key | Scan Code | Action |
| :--- | :--- | :--- |
| Left / Right Arrow | `4Bh` / `4Dh` | Move left / right |
| Left Shift | `2Ah` | Hold while moving to run faster (`2.5 px/frame`) |
| Space | `39h` | Jump (tap for short hop, hold for full jump) |
| F / Left Ctrl | `21h` / `1Dh` | Shoot fireball (when Fire Mario) |
| Up / Down Arrow | `48h` / `50h` | Navigate title menu |
| Enter | `1Ch` | Select menu option / continue on end screens |
| P | `19h` | Pause / resume |
| Esc | `01h` | Return to title / exit from title |
| `1` (Debug Key) | `02h` | Set remaining clock to `5` seconds (for live demo test #11) |
| `2` (Debug Key) | `03h` | Set coin counter to `99` (for live demo test #13) |

## Memory Architecture

- **Program Format**: Single-segment `.COM` binary (`[org 0x0100]`) with code, variables, 32×32 sprite bitmaps, and two copies of the 100×12 level map (`original_map` and `working_map`).
- **Off-Screen Frame Buffer**: Placed in the free 64 KB segment directly above the `.COM` segment (`fb_seg = CS + 0x1000`, 64,000 bytes). Every frame is cleared with `REP STOSW`, rendered off-screen, and copied to VGA video memory (`0xA000:0000`) in one `REP MOVSW` block move.
- **Map Restoration**: `ResetMap` restores `working_map` from `original_map` with `REP MOVSB`.

## Game States

Driven by `[game_state]` and `state_jump_table` in `game/states.asm`:

- `STATE_TITLE (0)`: Bordered title screen with `START GAME` / `EXIT`.
- `STATE_PLAYING (1)`: Executes the 10-step frame loop (input, physics, tile collision, enemies, power-ups, fireballs, timer, camera, render).
- `STATE_PAUSED (2)`: Freezes gameplay and clock while showing the `PAUSED` overlay.
- `STATE_DYING (3)`: 1.5-second death animation (hop + fall, or direct fall for pits).
- `STATE_LIFE_LOST (4)`: 2-second `WORLD 1-1` lives-remaining screen before restarting the level.
- `STATE_WIN_SEQ (5)`: Flagpole slide and walk to castle after touching the flagpole.
- `STATE_LEVEL_COMPLETE (6)`: Displays coins, remaining time, `time_left × 50` bonus, and final score.
- `STATE_GAME_OVER (7)`: Displays final score, coins, and time; `Enter` returns to Title.
- `STATE_EXIT (8)`: Silences speaker, restores PIT rate and `INT 08h`/`INT 09h` vectors, restores text mode `03h`, and exits via `INT 21h AH=4Ch`.

## Bonus Features Included

- **PC Speaker Sound Effects**: Non-blocking timer-driven tones via PIT Channel 2 (`0x42`) and Port `0x61`.
- **2-Frame Walking Animation**: Alternates `mario_walk1_32x32` and `mario_walk2_32x32` while running on ground.
- **Fire Flower & Bouncing Fireballs**: `?` block at column 41 grants Fire Mario (palette-swapped white/red) with bouncing fireballs (`F` / `Left Ctrl`).
- **Floating Score Pop-ups**: Displays points above stomps, bricks, coins, power-ups, and flagpole contact.
- **"Hurry" Blink**: HUD timer blinks red when below 100 seconds.

## Known Limitations

- Single-channel PC Speaker produces square-wave SFX rather than full polyphonic background music.
- One complete 100-tile World 1-1 level is included; additional levels can be added by extending `assets/lvldat.asm`.
- High score is tracked per session and not persisted to disk.

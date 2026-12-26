# Under the hood

## Rebuilding the tape

The tape is not distributed. With yours in the root as `camelot.tsx` (41,853 bytes, sha1 `22d106b263c56a8f473fea4b6518fc40384c74e8`):

    make              # trace, listings, the tape put together byte by byte and checks
    make test         # the tests
    make imagenes     # the pictures (needs PIL)
    make gif          # the games played and the GIFs
    make sonidos      # the MP3s (needs lameenc)
    make coteja       # what is drawn against what is run
    make web          # the pages, with Jekyll

`make verify` reassembles the four listings, puts the tape back together with them and compares all of it with the original.

## The figures

| | |
|---|---|
| bytes in the four files | 41,385 |
| of which, code | 8,197 |
| and data, all named | 33,188 |
| unidentified bytes | 0 |
| instructions | 3,956 |
| commented instructions | 1,981 (50.1%) |
| routines and labels | 469 |

The commented count includes about a thousand that only carry the name of the variable or routine they use. In the program, 719 are explained by hand.

The pace of the GIFs comes from counting cycles on our emulator, at 50 Hz: it has not been compared with an MSX. The joystick was read in the listing, but not played with.

## The tape

It loads with `BLOAD"CAS:",R`.

| File | Addresses | What it is |
|---|---|---|
| CAMCAR | 0xC9DA-0xCAFF | the loader |
| CABE | 0xCB00-0xE600 | the loading screen |
| CAMEL1 | 0x4100-0x9E20 | the drawings and the rooms: not one instruction |
| CAMEL2 | 0xA000-0xC860 | the program |

CAMEL1 falls where the MSX has BASIC, so the loader looks for RAM to put there (0xCA39 in `camcar.asm`). It tries slots 1 and 2 and, if it does not find it, settles for 3 without checking. If the tape fails, it carries on regardless.

## The program

It does not wait for the screen: each pass takes as long as it takes, two and a half frames on average.

| | |
|---|---|
| `menu` (0xA43D) | the menu |
| `carga_sala` (0xB02A) | builds a room |
| `lee_mando` (0xB8D9) | keyboard or joystick |
| `salta` (0xBCB2) and `salta_rana` (0xC47D) | the two jumps |
| `mueve_enemigos` (0xC257) | the enemies, and the bubbles |
| `toca_personaje` (0xC6F7) | whether an enemy touches the knight |
| `espada_da` (0xB1E7) | whether the sword hits |
| `mira_salidas` (0xC675) | going from one room to another |
| `coge_objeto` (0xB354) and `toca_altar` (0xC80F) | the objects and the striped tiles |
| `sala_final` (0xB842) | the bedroom at the end |

The enemies go from side to side, or diagonally, bouncing inside a rectangle. There is also a routine to move them vertically, but no room uses it (0xC333).

## The memory

| Area | What is there |
|---|---|
| 0x4100-0x5FFF | the knight, the frog and the enemies |
| 0x6100-0x79FC | the pieces of scenery |
| 0x7E00-0x9E19 | the rooms, their exits and their enemies |
| 0xA000-0xC860 | the program, the letters and the music |
| 0xED80-0xEEC2 | the variables |

## Does the Spectrum show?

The loading screen has one colour for each eight by eight square, which is how the Spectrum arranges them; the MSX allows more. That it comes from there is a guess: the rest of the game does not show it, and the tape does not say so.

# Secrets and bugs

Found by reading the listing and checked by running the game, except where stated.

## The room that swallows ten lives

![the deadly entrance](imagenes/entrada_mortal.gif)

On dying you go back to the room just as you entered it, **jump included** (0xC774). If you enter room 02 in the middle of a jump that lands right on the tortoise, you die; you come in again on the same jump, and die again. And so all ten. Nothing can be done in the air.

## Going up and appearing in the first room

![from the castle to the forest](imagenes/por_arriba_a_la_1.gif)

In room 17, already in the castle, there is a gap in the ceiling. If you jump through it, you sometimes appear **in the first room of the game**.

The jump rises four dots at a time. If it overshoots the top edge, the height wraps round to more than 250, which to the program means being at the very bottom (0xC698). It then uses the lower exit, and that room's was never meant to be used: it leads to number 1.

## The walls hidden in the colours

The game does not keep a separate record of what is wall and what is not: **it asks the colour** (0xBF07). The MSX has two blacks, real black and transparent. Where the background is transparent you can pass; where it is black, there is a wall. To the eye they are the same.

It gives itself away when an object is taken: the screen flashes, the transparent parts take on colour and the walls stay black.

![the flash](imagenes/espejo.gif)

## The programmers' cheats

The game loop still has a key that **switched collisions off**, and another that switched them back on (0xB6D4). A jump placed on top always skips them. The one to switch them off was N; of the other only a piece is left. There are remains of two more test keys, with nothing behind them. We read this, we did not try it.

## The sword does not always cut

- It does not reach what walks on the ground: tortoises, balls and creatures are too low (0xB1F0).
- In rooms 0D and 14 it does nothing: the program leaves without looking (0xB1EA).

## The wrong note

The jump sounds with two notes that should rise and fall together. In one of them two letters are swapped, `ld a,l` for `ld l,a`, and instead of its tone it plays **the memory address** the program has got to (0xB2D9).

## A creature without a room

![the hairy creature](imagenes/hoja_bicho_sin_sala.png)

*A hairy animal, with five drawings, that appears in none of the 30 rooms (0x5CC0).*

![the spare scenery](imagenes/hoja_decorado_sin_sala.png)

*And ten pieces of scenery nobody uses.*

## Others

- The light bulb is not used up: the other three objects are marked as delivered, and it is not (0xC82B).
- Landing plays eleven values from a list of ten: the last is already an instruction of the program (0xBFC4).
- The bubbles come out from behind the water thanks to four transparent sprites. The MSX only paints four per line, and the bubble is the fifth until it rises (0xB183).
- When the knight stands still, the game wastes time on purpose so that the enemies do not run faster (0xC454).

## The other editions

We compared the programs of two other tapes (`tools/ediciones.py`), without running them.

- **The one in the small plastic case**: the game is the same. The loader changes, and looks for memory in more places.
- **The English one**: only the texts and the year, 1987, change. In the dump available, the loading screen is not a picture and the loader does not show it. We do not know whether the tape that was sold was like that.

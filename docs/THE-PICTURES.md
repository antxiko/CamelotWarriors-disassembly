# The pictures

Drawn from the tape's bytes (`tools/imagenes.py`). The loading screen, the 30 rooms, the menu, the messages and the ending come out identical, byte by byte, to those of the running game.

## The knight and the frog

![the knight](imagenes/hoja_caballero.png)

*Walking, the sword, jumping, the blade of the sword and the stairs (0x4100).*

![the frog](imagenes/hoja_rana.png)

*The frog, facing right and left (0x4AC0).*

## The enemies

![the small ones](imagenes/hoja_enemigos_pequenos.png)

*Butterfly, ball with legs, creature of the stairs, spiny fish, tortoise, sparks and bubble (0x4E00).*

![the large ones](imagenes/hoja_enemigos_grandes.png)

*Winged snail, facing each way; fish, ghost and octopus (0x5640).*

The names are ours. The colour changes from one room to another. And they are not the only ones that kill: so do the plants, the fires, the candles and even the bubbles of the cauldron (0xC7B5).

## The scenery

[![the scenery](imagenes/hoja_decorado.png)](imagenes/hoja_decorado.png)

*The pieces all the rooms are built from, each with its address (0x6100-0x79FC).*

Each room is a list of 8 to 40 pieces: which drawing, where, how many times it repeats and in what colour. The shortest takes 80 bytes.

## The screens

![the menu](imagenes/menu.png)

*The menu.*

![the fire](imagenes/mensaje_fuego.png)

![the mirror](imagenes/mensaje_espejo.png)

![the elixir](imagenes/mensaje_elixir.png)

![the voice](imagenes/mensaje_voz.png)

*What the game says on taking each object. The translations are in [The texts](THE-TEXTS.html).*

![the letters](imagenes/hoja_letras.png)

*The letters (0xA74D). The W is out of place: it comes at the end.*

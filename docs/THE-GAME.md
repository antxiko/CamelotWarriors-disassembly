# The game

![the loading screen](imagenes/pantalla_carga.png)

*The loading screen (0xCB00 in `cabe.asm`).*

A knight travels through 30 rooms spread over four worlds: a forest, the bottom of the sea, a cave and a castle. Along the way he finds things that have no business being there: a light bulb, a television set, a can of soft drink and a telephone.

![starting up](imagenes/arranque.gif)

*First the shapes are painted and then the colours. After that, the menu.*

## The controls

In the menu, 1 for the cursors and 2 for the joystick.

| | |
|---|---|
| Left and right | walk |
| Up | jump, always forwards. There is no straight jump |
| Space or button | draw the sword, only while standing still |
| F1 | abandon the game |
| M | change the volume of the music, where there is any |

![the knight](imagenes/caballero.gif)

*Walking, the sword, jumping and turning round.*

If nothing is touched in the menu, after fifteen seconds the game shows the rooms one by one (0xB85E).

![the demonstration](imagenes/demostracion.gif)

## What has to be done

Each world has an object and a character. You take the object, carry it to the striped tile beside the character, and move on to the next world.

| World | The object | What the game calls it | Who it is taken to |
|---|---|---|---|
| Forest | a light bulb | EL FUEGO QUE NO QUEMA, "the fire that does not burn" | the wizard with the cauldron |
| Sea | a television set | EL ESPEJO DE LA SABIDURIA, "the mirror of wisdom" | the king with the trident |
| Cave | a can | EL ELIXIR DE LA VIDA, "the elixir of life" | the dragon |
| Castle | a telephone | LA VOZ DE OTRO MUNDO, "the voice from another world" | the king |

![the light bulb](imagenes/fuego.gif)

![the wizard](imagenes/altar_merlin.gif)

*The light bulb, and the wizard, who turns the knight **into a frog**: that is how the sea can be crossed.*

![the frog](imagenes/rana.gif)

*The frog jumps higher, but has no sword.*

![the television set](imagenes/espejo.gif)

![the king of the sea](imagenes/altar_neptuno.gif)

*The television set, and the king of the sea, who gives him back his shape.*

![the can](imagenes/elixir.gif)

![the dragon](imagenes/altar_dragon.gif)

*The can, and the dragon. You have to get there before he breathes fire.*

![the telephone](imagenes/voz.gif)

![the king and the ending](imagenes/altar_rey_y_final.gif)

*The telephone, the king and the ending: the telephone rings, the knight opens his eyes and it was all a nightmare.*

![the ending](imagenes/final.png)

*All four objects are in the bedroom: the bulbs in the lamp, the can, the telephone and the television. And the dragon's head, hanging on the wall.*

## The lives

![a death](imagenes/muerte.gif)

![the sign](imagenes/vidas.png)

There are ten, and no more can be won. On dying you go back to the room **exactly as you entered it**, and that [has its dangers](SECRETS-AND-BUGS.html). When they run out there is no sign: the loading screen comes back.

![the sword](imagenes/espada_mata.gif)

*The sword kills, but only what flies at its height. Those that walk on the ground have to be jumped over.*

![the dragon breathes fire](imagenes/dragon.gif)

*The dragon's fire.*

![the wall](imagenes/muro_mata.gif)

*The wall that goes up and down in room 14 kills too.*

The scenes on this site are played with the keys. In six of them (the knight and the frog on their own, the bubbles, the dragon's fire and the two of the wall) we **wrote into memory** the room where they start, and in some we removed the collisions so that they last.

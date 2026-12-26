# The sound

The MP3s come from running the game and synthesising what it writes to the sound chip (`tools/sonidos.py`): they are not recorded from an MSX.

| | |
|---|---|
| The music (0xAA0E) | <audio controls src="audio/musica.mp3"></audio> |
| Walking (0xA0C1) | <audio controls src="audio/paso.mp3"></audio> |
| The frog walking | <audio controls src="audio/paso_rana.mp3"></audio> |
| Jumping (0xB2A4) | <audio controls src="audio/salto.mp3"></audio> |
| The frog jumping (0xB2BD) | <audio controls src="audio/salto_rana.mp3"></audio> |
| Falling (0xBF29) | <audio controls src="audio/caida.mp3"></audio> |
| The sword (0xA61C) | <audio controls src="audio/espada.mp3"></audio> |
| Dying, and also taking an object (0xA3D8) | <audio controls src="audio/muerte.mp3"></audio> |
| The telephone at the end (0xB45F) | <audio controls src="audio/telefono.mp3"></audio> |

There is a single tune, in three voices, 17 seconds long. It plays after loading, between games, in the last two rooms of the castle and at the end. **There is no music in the rest of the game** (0xB5C5). In those two rooms it is the other way round: the music plays and the steps and jumps go silent.

The tape also holds a second music routine, for a single voice, that nobody calls (0xAB58).

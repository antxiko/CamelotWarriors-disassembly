# El sonido

Los MP3 salen de ejecutar el juego y sintetizar lo que escribe en el chip de sonido (`tools/sonidos.py`): no están grabados de un MSX.

| | |
|---|---|
| La música (0xAA0E) | <audio controls src="../audio/musica.mp3"></audio> |
| Andar (0xA0C1) | <audio controls src="../audio/paso.mp3"></audio> |
| La rana, al andar | <audio controls src="../audio/paso_rana.mp3"></audio> |
| Saltar (0xB2A4) | <audio controls src="../audio/salto.mp3"></audio> |
| La rana, al saltar (0xB2BD) | <audio controls src="../audio/salto_rana.mp3"></audio> |
| Caer (0xBF29) | <audio controls src="../audio/caida.mp3"></audio> |
| La espada (0xA61C) | <audio controls src="../audio/espada.mp3"></audio> |
| Morir, y también coger un objeto (0xA3D8) | <audio controls src="../audio/muerte.mp3"></audio> |
| El teléfono del final (0xB45F) | <audio controls src="../audio/telefono.mp3"></audio> |

Hay una sola melodía, a tres voces, de 17 segundos. Suena después de cargar, entre partidas, en las dos últimas salas del castillo y al final. **En el resto del juego no hay música** (0xB5C5). En esas dos salas es al revés: suena la música y se callan los pasos y los saltos.

En la cinta hay también una segunda rutina de música, de una sola voz, que no llama nadie (0xAB58).

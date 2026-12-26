# Por dentro

## Rehacer la cinta

La cinta no se distribuye. Con la tuya en la raíz como `camelot.tsx` (41.853 bytes, sha1 `22d106b263c56a8f473fea4b6518fc40384c74e8`):

    make              # trazado, listados, la cinta montada byte a byte y comprobaciones
    make test         # las pruebas
    make imagenes     # las imágenes (necesita PIL)
    make gif          # las partidas y los GIF
    make sonidos      # los MP3 (necesita lameenc)
    make coteja       # lo dibujado contra lo ejecutado
    make web          # las páginas, con Jekyll

`make verify` reensambla los cuatro listados, vuelve a montar la cinta con ellos y la compara entera con la original.

## Las cifras

| | |
|---|---|
| bytes de los cuatro ficheros | 41.385 |
| de ellos, código | 8.197 |
| y datos, con nombre | 33.188 |
| bytes sin identificar | 0 |
| instrucciones | 3.956 |
| instrucciones comentadas | 1.981 (50,1 %) |
| rutinas y etiquetas | 469 |

En la cuenta de comentadas entran unas mil que solo llevan el nombre de la variable o de la rutina que usan. En el programa hay 719 explicadas a mano.

El ritmo de los GIF sale de contar ciclos en nuestro emulador, a 50 Hz: no está comparado con un MSX. El joystick está leído en el listado, pero no se ha jugado con él.

## La cinta

Se carga con `BLOAD"CAS:",R`.

| Fichero | Direcciones | Qué es |
|---|---|---|
| CAMCAR | 0xC9DA-0xCAFF | el cargador |
| CABE | 0xCB00-0xE600 | la pantalla de carga |
| CAMEL1 | 0x4100-0x9E20 | los dibujos y las salas: ni una instrucción |
| CAMEL2 | 0xA000-0xC860 | el programa |

CAMEL1 cae donde el MSX tiene el BASIC, así que el cargador busca RAM para ponerla ahí (0xCA39 de `camcar.asm`). Mira en las ranuras 1 y 2 y, si no la encuentra, se queda con la 3 sin comprobarla. Si la cinta falla, sigue como si nada.

## El programa

No espera a la pantalla: cada pasada tarda lo que tarda, dos cuadros y medio de media.

| | |
|---|---|
| `menu` (0xA43D) | el menú |
| `carga_sala` (0xB02A) | monta una sala |
| `lee_mando` (0xB8D9) | teclado o joystick |
| `salta` (0xBCB2) y `salta_rana` (0xC47D) | los dos saltos |
| `mueve_enemigos` (0xC257) | los enemigos, y las burbujas |
| `toca_personaje` (0xC6F7) | si un enemigo toca al caballero |
| `espada_da` (0xB1E7) | si la espada acierta |
| `mira_salidas` (0xC675) | pasar de una sala a otra |
| `coge_objeto` (0xB354) y `toca_altar` (0xC80F) | los objetos y las baldosas rayadas |
| `sala_final` (0xB842) | la habitación del final |

Los enemigos van de lado a lado, o en diagonal rebotando dentro de un rectángulo. Hay también una rutina para moverlos en vertical, pero ninguna sala la usa (0xC333).

## La memoria

| Zona | Qué hay |
|---|---|
| 0x4100-0x5FFF | el caballero, la rana y los enemigos |
| 0x6100-0x79FC | los trozos de decorado |
| 0x7E00-0x9E19 | las salas, sus salidas y sus enemigos |
| 0xA000-0xC860 | el programa, las letras y la música |
| 0xED80-0xEEC2 | las variables |

## ¿Se nota el Spectrum?

La pantalla de carga lleva un color por cada casilla de ocho por ocho, que es como los organiza el Spectrum; el MSX permite más. Que venga de allí es una suposición: en el resto del juego no se nota, y la cinta no lo dice.

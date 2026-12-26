# Los dibujos

Dibujados con los bytes de la cinta (`tools/imagenes.py`). La pantalla de carga, las 30 salas, el menú, los mensajes y el final salen iguales, byte a byte, que en el juego ejecutado.

## El caballero y la rana

![el caballero](../imagenes/hoja_caballero.png)

*Andar, la espada, saltar, la hoja de la espada y la escalera (0x4100).*

![la rana](../imagenes/hoja_rana.png)

*La rana (0x4AC0).*

## Los enemigos

![los pequeños](../imagenes/hoja_enemigos_pequenos.png)

*Mariposa, bola con patas, bicho de las escaleras, pez de pinchos, tortuga, chispas y burbuja (0x4E00).*

![los grandes](../imagenes/hoja_enemigos_grandes.png)

*Caracol con alas, hacia cada lado; pez, fantasma y pulpo (0x5640).*

Los nombres son nuestros. El color cambia de una sala a otra. Y no son los únicos que matan: también las plantas, los fuegos, las velas y hasta las burbujas del caldero (0xC7B5).

## El decorado

[![el decorado](../imagenes/hoja_decorado.png)](../imagenes/hoja_decorado.png)

*Los trozos con los que se montan todas las salas, cada uno con su dirección (0x6100-0x79FC).*

Cada sala es una lista de entre 8 y 40 trozos: qué dibujo, dónde, cuántas veces se repite y de qué color. La más corta ocupa 80 bytes.

## Las pantallas

![el menú](../imagenes/menu.png)

*El menú.*

![el fuego](../imagenes/mensaje_fuego.png)

![el espejo](../imagenes/mensaje_espejo.png)

![el elixir](../imagenes/mensaje_elixir.png)

![la voz](../imagenes/mensaje_voz.png)

*Lo que dice el juego al coger cada objeto.*

![las letras](../imagenes/hoja_letras.png)

*Las letras (0xA74D). La W no está en su sitio: va al final.*

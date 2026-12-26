# Secretos y fallos

Encontrados leyendo el listado y comprobados ejecutando el juego, salvo donde se dice.

## La sala que se traga las diez vidas

![la entrada mortal](../imagenes/entrada_mortal.gif)

Al morir se vuelve a la sala tal como se entró, **salto incluido** (0xC774). Si se entra en la sala 02 en mitad de un salto que cae justo encima de la tortuga, se muere; se vuelve a entrar en el mismo salto, y se muere otra vez. Así las diez. En el aire no se puede hacer nada.

## Subir y aparecer en la primera sala

![del castillo al bosque](../imagenes/por_arriba_a_la_1.gif)

En la sala 17, ya en el castillo, hay un hueco en el techo. Si se salta por él, a veces se aparece **en la primera sala del juego**.

El salto sube de cuatro en cuatro puntos. Si se pasa del borde de arriba, la altura da la vuelta y pasa de 250, que para el programa es estar abajo del todo (0xC698). Usa entonces la salida de abajo, y la de esa sala no se pensaba usar nunca: lleva a la 1.

## Las paredes escondidas en los colores

El juego no guarda aparte qué es pared y qué no: **lo pregunta al color** (0xBF07). En el MSX hay dos negros, el negro de verdad y el transparente. Donde el fondo es transparente se puede pasar; donde es negro, hay pared. A la vista son iguales.

Se descubre al coger un objeto: la pantalla destella, lo transparente se colorea y las paredes se quedan negras.

![el destello](../imagenes/espejo.gif)

## Los trucos de los programadores

En el bucle del juego sigue estando una tecla que **quitaba los choques**, y otra que los devolvía (0xB6D4). Un salto puesto encima las esquiva siempre. La de quitarlos era la N; de la otra solo queda un trozo. Hay restos de otras dos teclas de prueba, sin nada detrás. Esto lo hemos leído, no probado.

## La espada no siempre corta

- No llega a lo que anda por el suelo: tortugas, bolas y bichos quedan demasiado abajo (0xB1F0).
- En las salas 0D y 14 no hace nada: el programa se va sin mirar (0xB1EA).

## El tono equivocado

El salto suena con dos notas que deberían subir y bajar a la vez. En una hay dos letras cambiadas, `ld a,l` por `ld l,a`, y en vez de su tono toca **la dirección de memoria** por la que va el programa (0xB2D9).

## Un bicho sin sala

![el bicho peludo](../imagenes/hoja_bicho_sin_sala.png)

*Un animal peludo, con cinco dibujos, que no sale en ninguna de las 30 salas (0x5CC0).*

![el decorado que sobra](../imagenes/hoja_decorado_sin_sala.png)

*Y diez trozos de decorado que nadie usa.*

## Otros

- La bombilla no se gasta: los otros tres objetos quedan marcados como entregados, y ella no (0xC82B).
- Al aterrizar suenan once valores de una lista de diez: el último es ya una instrucción del programa (0xBFC4).
- Las burbujas salen de detrás del agua gracias a cuatro sprites transparentes. El MSX solo pinta cuatro por línea, y la burbuja es la quinta hasta que sube (0xB183).
- Cuando el caballero está quieto, el juego pierde el tiempo a propósito para que los enemigos no corran más (0xC454).

## Las otras ediciones

Hemos comparado los programas de otras dos cintas (`tools/ediciones.py`), sin ejecutarlos.

- **La de caja de plástico pequeña**: el juego es el mismo. Cambia el cargador, que busca la memoria en más sitios.
- **La inglesa**: solo cambian los textos y el año, 1987. En el volcado que hay, la pantalla de carga no es un dibujo y el cargador no la enseña. No sabemos si la cinta que se vendió era así.

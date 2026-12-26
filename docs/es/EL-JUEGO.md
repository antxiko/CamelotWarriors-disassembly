# El juego

![la pantalla de carga](../imagenes/pantalla_carga.png)

*La pantalla de carga (0xCB00 de `cabe.asm`).*

Un caballero recorre 30 salas repartidas en cuatro mundos: un bosque, el fondo del mar, una cueva y un castillo. Por el camino encuentra cosas que allí no pintan nada: una bombilla, un televisor, una lata de refresco y un teléfono.

![el arranque](../imagenes/arranque.gif)

*Primero se pintan las formas y luego los colores. Después, el menú.*

## Los mandos

En el menú, 1 para los cursores y 2 para el joystick.

| | |
|---|---|
| Izquierda y derecha | andar |
| Arriba | saltar, siempre hacia delante. No hay salto recto |
| Espacio o botón | sacar la espada, solo estando quieto |
| F1 | abandonar la partida |
| M | cambiar el volumen de la música, donde la hay |

![el caballero](../imagenes/caballero.gif)

*Andar, la espada, saltar y darse la vuelta.*

Si en el menú no se toca nada, a los quince segundos el juego enseña las salas una a una (0xB85E).

![la demostración](../imagenes/demostracion.gif)

## Lo que hay que hacer

En cada mundo hay un objeto y un personaje. Se coge el objeto, se lleva hasta la baldosa rayada que hay junto al personaje, y se pasa al mundo siguiente.

| Mundo | El objeto | Cómo lo llama el juego | A quién se lleva |
|---|---|---|---|
| Bosque | una bombilla | EL FUEGO QUE NO QUEMA | al mago del caldero |
| Mar | un televisor | EL ESPEJO DE LA SABIDURIA | al rey del tridente |
| Cueva | una lata | EL ELIXIR DE LA VIDA | al dragón |
| Castillo | un teléfono | LA VOZ DE OTRO MUNDO | al rey |

![la bombilla](../imagenes/fuego.gif)

![el mago](../imagenes/altar_merlin.gif)

*La bombilla, y el mago, que convierte al caballero **en rana**: así se puede cruzar el mar.*

![la rana](../imagenes/rana.gif)

*La rana salta más alto, pero no tiene espada.*

![el televisor](../imagenes/espejo.gif)

![el rey del mar](../imagenes/altar_neptuno.gif)

*El televisor, y el rey del mar, que lo devuelve a su forma.*

![la lata](../imagenes/elixir.gif)

![el dragón](../imagenes/altar_dragon.gif)

*La lata, y el dragón. Hay que llegar antes de que eche fuego.*

![el teléfono](../imagenes/voz.gif)

![el rey y el final](../imagenes/altar_rey_y_final.gif)

*El teléfono, el rey y el final: el teléfono suena, el caballero abre los ojos y todo era una pesadilla.*

![el final](../imagenes/final.png)

*En la habitación están los cuatro objetos: las bombillas en la lámpara, la lata, el teléfono y el televisor. Y la cabeza del dragón, colgada en la pared.*

## Las vidas

![una muerte](../imagenes/muerte.gif)

![el letrero](../imagenes/vidas.png)

Son diez, y no se ganan más. Al morir se vuelve a la sala **exactamente como se entró** en ella, y eso [tiene su peligro](SECRETOS-Y-FALLOS.html). Al acabarse no hay ningún letrero: vuelve la pantalla de carga.

![la espada](../imagenes/espada_mata.gif)

*La espada mata, pero solo a lo que vuela a su altura. A los que andan por el suelo hay que saltarlos.*

![el dragón echa fuego](../imagenes/dragon.gif)

*El fuego del dragón.*

![el muro](../imagenes/muro_mata.gif)

*El muro que sube y baja en la sala 14 también mata.*

Las escenas de esta web están jugadas con las teclas. En seis de ellas (el caballero y la rana sueltos, las burbujas, el fuego del dragón y las dos del muro) hemos **escrito en la memoria** la sala en la que empiezan, y en algunas hemos quitado los choques para que duren.

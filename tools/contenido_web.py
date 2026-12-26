#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Camelot Warriors'
EDITOR = 'Dinamic'
ANIO = 1986
REPOSITORIO = 'https://github.com/antxiko/CamelotWarriors-disassembly'
SHA1 = '22d106b263c56a8f473fea4b6518fc40384c74e8'
TAM = 41385
CODIGO = 8197
DATOS = 33188
RUTINAS = 469
INSTRUCCIONES = 3956
COMENTARIOS = 1981


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Camelot Warriors</em> es un juego de Dinamic de 1986 para MSX. Todos los derechos sobre el juego siguen siendo de '
       'sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>Camelot Warriors</em> is a 1986 Dinamic game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Camelot Warriors - desensamblado comentado',
        'claim': 'Un caballero en un mundo donde no pintan nada una bombilla, un televisor y un tel&eacute;fono. Aqu&iacute; '
                 'est&aacute;n el mapa, las 30 salas y la partida entera, <b>sin perder ninguna de las diez vidas</b>. Y sus '
                 'secretos: <b>una sala que se las traga todas</b>, un salto que devuelve del castillo al principio y <b>unas '
                 'paredes escondidas en los colores</b>.',
        'ficha': ['Dinamic Soft - <b>(c) 1986</b>',
                  'versi&oacute;n MSX de <b>El&iacute;as Camina</b> y <b>Gervasio Marcos</b>',
                  'cinta de <b>41.853 bytes</b>',
                  '<b>MSX</b>, 64 KB',
                  'Volcado <b>22d106b2...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>los datos de la cinta</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro, y las partidas est&aacute;n jugadas con las teclas.'},
 'en': {'titulo': 'Camelot Warriors - commented disassembly',
        'claim': 'A knight in a world where a light bulb, a television set and a telephone have no business being. Here are the '
                 'map, the 30 rooms and the whole game, <b>without losing any of the ten lives</b>. And its secrets: <b>a room '
                 'that swallows them all</b>, a jump that takes you from the castle back to the start and <b>walls hidden in the '
                 'colours</b>.',
        'ficha': ['Dinamic Soft - <b>(c) 1986</b>',
                  'MSX version by <b>El&iacute;as Camina</b> and <b>Gervasio Marcos</b>',
                  '<b>41,853-byte</b> tape',
                  '<b>MSX</b>, 64 KB',
                  'Dump <b>22d106b2...</b>'],
        'aviso': "<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>the tape's own "
                 'data</b> or from <b>running it</b> on an emulator of ours, and the games are played with the keys.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'the controls, the four objects and the frog',
   'los mandos, los cuatro objetos y la rana'),
  ('THE-ROOMS.html', 'LAS-SALAS.html', 'The rooms', 'Las salas', 'the map and the 30 rooms', 'el mapa y las 30 salas'),
  ('THE-SOLUTION.html',
   'LA-SOLUCION.html',
   'The solution',
   'La soluci&oacute;n',
   'the whole game without losing a life',
   'la partida entera sin perder una vida'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   'the knight, the frog, the enemies and the scenery',
   'el caballero, la rana, los enemigos y el decorado'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'the tune and eight effects, in MP3',
   'la melod&iacute;a y ocho efectos, en MP3'),
  ('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'everything it writes, translated, and who signs it',
   'todo lo que escribe, traducido, y qui&eacute;n lo firma')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the room that swallows ten lives, the jump back to the start and the hidden walls',
   'la sala que se traga diez vidas, el salto al principio y las paredes escondidas')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'the tape, the routines and the memory',
   'la cinta, las rutinas y la memoria')]]

VIEJAS = {}

LOGOTIPO = 'pantalla_carga.png'

# Camelot Warriors - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Camelot Warriors** (Dinamic, 1986) para MSX, una cinta con un cargador, una pantalla de carga, los dibujos y el juego.

- **100 %** del binario explicado: 8.197 bytes de código y 33.188 de datos con nombre; ni un byte sin asignar.
- **50,1 %** de las instrucciones comentadas, 469 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- El mapa y las 30 salas: [LAS SALAS](docs/es/LAS-SALAS.md). La partida entera sin perder una vida: [LA SOLUCIÓN](docs/es/LA-SOLUCION.md).
- La sala que se traga las diez vidas, las paredes escondidas en los colores y otros hallazgos: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la cinta o de ejecutarla en nuestro propio emulador.

La web: <https://antxiko.github.io/CamelotWarriors-disassembly/es/>
(en inglés: <https://antxiko.github.io/CamelotWarriors-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `camelot.tsx` (sha1 `22d106b2...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).

# Camelot Warriors - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Camelot Warriors** (Dinamic, 1986) for the MSX, a tape with a loader, a loading screen, the drawings and the game.

- **100 %** of the binary explained: 8,197 bytes of code and 33,188 of named data; not one byte unassigned.
- **50.1 %** of the instructions commented, 469 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The map and the 30 rooms: [THE ROOMS](docs/THE-ROOMS.md). The whole game without losing a life: [THE SOLUTION](docs/THE-SOLUTION.md).
- The room that swallows ten lives, the walls hidden in the colours and other finds: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the tape or running it on our own emulator.

The site: <https://antxiko.github.io/CamelotWarriors-disassembly/>
(in Spanish: <https://antxiko.github.io/CamelotWarriors-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `camelot.tsx` (sha1 `22d106b2...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).

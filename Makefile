# Camelot Warriors (Dinamic, 1986, MSX) - desensamblado
#
# Una cinta con cuatro ficheros BIN: CAMCAR (el cargador, 0xC9DA), CABE (la pantalla de carga, 0xCB00), CAMEL1 (dibujos,
# mapa y enemigos, 0x4100) y CAMEL2 (el programa, 0xA000). Ninguno se mueve ni se descifra: cada listado va donde carga.
#
# `make` saca los ficheros, traza el codigo, genera los listados y comprueba que al ensamblarlos y montar la cinta sale
# EXACTAMENTE la original, byte a byte. La cinta no se distribuye: hace falta en la raiz como camelot.tsx.

TSX  = camelot.tsx
SHA  = 0443a180f3a111f5b5750f55adcee6a9615425965b360394776083b62e759032
WORK = work
MODS = camcar cabe camel1 camel2
W    = work
PY   ?= python3
PYIMG ?= /c/Users/Antxiko/AppData/Local/Programs/Python/Python313/python.exe
MSX_BIOS ?= C:/Users/Antxiko/Documents/openMSX/share/systemroms/vg8020_basic-bios1.rom
SALIDA ?= work/web
export MSX_BIOS W

all: listado verify sanity

$(TSX):
	@echo "Falta $@, que este repositorio NO distribuye: Camelot Warriors (Dinamic, 1986) para MSX en TSX,"
	@echo "la edicion en caja clam case. sha256: $(SHA)"
	@false

comprueba: $(TSX)
	@echo "$(SHA)  $(TSX)" | shasum -a 256 -c -

cinta: comprueba
	@mkdir -p $(W)/cinta
	@$(PY) tools/tsx_parse.py $(TSX) $(W)/cinta --manifest >/dev/null
	@$(PY) tools/modulos.py saca

$(W)/juego.raw: $(TSX) tools/tsx_parse.py tools/modulos.py
	@$(MAKE) --no-print-directory cinta

# Las notas: lo escrito a mano (src/*.mano) y el nombre de las variables donde se usan (src/variables.txt)
trace: $(W)/juego.raw
	@$(PY) tools/modulos.py traza

notas: trace
	@$(PY) tools/anota.py

listado: notas
	@$(PY) tools/modulos.py listado

# La prueba que decide: los cuatro listados dan los cuatro ficheros, y con ellos sale la cinta entera.
verify: comprueba
	@mkdir -p $(W)/monta
	@for m in $(MODS); do sh tools/verify_build.sh src/$$m.asm $(W)/$$m.raw - sin $(W)/monta || exit 1; done
	@echo "== la cinta, montada con lo reensamblado =="
	@$(PY) tools/monta_cinta.py $(W)/monta $(SHA)

# Lo que el reensamblado no puede cazar: datos leidos como codigo, o bytes sin explicar.
sanity: trace
	@$(PY) tools/check_trace.py $(W)/juego.trace.json src/juego.nocode
	@$(PY) tools/check_trace.py $(W)/camcar.trace.json src/camcar.nocode
	@for m in $(MODS); do JUEGO=$$m $(PY) tools/check_datos_como_codigo.py $(W) src || exit 1; done
	@cat src/camel1.notes src/camel2.notes > $(W)/juego.notes
	@$(PY) tools/check_entradas.py src/juego.entries $(W)/juego.notes src/juego.nocode
	@$(PY) tools/check_entradas.py src/camcar.entries src/camcar.notes src/camcar.nocode
	@for m in camcar camel2; do $(PY) tools/check_notas.py src/$$m.notes src/$$m.asm || exit 1; done
	@for m in $(MODS); do echo "== $$m: ni un byte sin asignar"; \
	  JUEGO=$$m ORG=`$(PY) -c "import sys;sys.path.insert(0,'tools');from modulos import *;print(hex(MODULOS['$$m']['org']))"` \
	  TAM=`wc -c < $(W)/$$m.raw` $(PY) tools/presupuesto.py $(W) src || exit 1; done

densidad:
	@for m in camcar camel2; do echo "== $$m"; $(PY) tools/densidad.py src/$$m.asm; done

test:
	$(PY) -m unittest tests.test_listado -v
	$(PYIMG) -W ignore -m unittest tests.test_juego -v

imagenes:
	$(PYIMG) tools/imagenes.py $(SALIDA)/imagenes

gif:
	$(PYIMG) tools/escenas.py $(SALIDA)/gif

sonidos:
	$(PYIMG) tools/sonidos.py $(SALIDA)/audio

coteja:
	$(PYIMG) tools/coteja.py

ediciones:
	$(PY) tools/ediciones.py

.PHONY: all comprueba cinta trace notas listado verify sanity densidad test imagenes gif sonidos coteja ediciones

JEKYLL ?= C:/msys64/mingw64/bin/ruby C:/msys64/mingw64/bin/jekyll
web:
	python3 tools/jekyll.py docs
	python3 tools/make_web.py docs/imagenes docs/index.html en
	python3 tools/make_web.py docs/imagenes docs/es/index.html es
	rm -rf $(WORK)/_site
	$(JEKYLL) build -s docs -d $(WORK)/_site
	python3 tools/check_enlaces.py $(WORK)/_site

.PHONY: web

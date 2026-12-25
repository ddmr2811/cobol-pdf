#!/usr/bin/env bash
# Compila el lector en build/cobolpdf. Usa el GnuCOBOL de $GNUCOBOL, el de
# build/gnucobol (lo crea terceros/gnucobol.sh) o el cobc del sistema.
#
#     ./compilar.sh             el lector
#     ./compilar.sh pruebas     tambien los programas de prueba
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build/copias
base="${GNUCOBOL:-$PWD/build/gnucobol}"
enlace=()
if [ -x "$base/bin/cobc" ]; then
    export PATH="$base/bin:$PATH"
    enlace=(-Q "-Wl,-rpath,$base/lib")
fi
# Un cobc para ARM sin el cambio de terceros/gnucobol.sh recorta a 32 bits los
# numeros de las tablas: compila sin quejas, pero dibuja mal.
cat > build/copias/ancho.cob << 'FIN'
identification division.
program-id. ancho.
data division.
working-storage section.
01  tabla.
    05 numero               binary-double occurs 2.
01  valor                   binary-double value 0.
01  valor-p redefines valor usage pointer.
01  nada                    based.
    05 en-nada              pic x occurs 9.
procedure division.
    set valor-p to address of en-nada(numero(2) + 1)
    goback.
FIN
cobc -free -C -o build/copias/ancho.c build/copias/ancho.cob
if grep -q cob_get_int build/copias/ancho.c; then
    echo "Este GnuCOBOL recorta los numeros de 64 bits. Usa terceros/gnucobol.sh" >&2
    exit 1
fi
# El programa busca sus fuentes y tablas en esta carpeta.
{
    echo "78  ruta-fuentes            value \"$PWD/recursos/fuentes/\"."
    echo "78  ruta-recursos           value \"$PWD/recursos/cmap/\"."
    # Lo que cambia de un sistema a otro.
    if [ "$(uname)" = Darwin ]; then
        echo "78  clave-nucleos           value 58."
        echo "78  mapa-compartido         value 4097."
        echo "78  mapa-propio             value 4098."
        echo "78  ruta-sistema            value \"/System/Library/Fonts/Supplemental/\"."
    else
        echo "78  clave-nucleos           value 84."
        echo "78  mapa-compartido         value 33."
        echo "78  mapa-propio             value 34."
        echo "78  ruta-sistema            value \" \"."
    fi
} > build/copias/rutas.cpy
opciones=(-free -x -O2 -fnotrunc -I src -I build/copias ${enlace[@]+"${enlace[@]}"})
cobc "${opciones[@]}" -o build/cobolpdf src/cobolpdf.cob src/inflar.cob src/descifrar.cob \
    src/fax.cob src/jbig2.cob src/jpx.cob
if [ "${1:-}" = pruebas ]; then
    cobc "${opciones[@]}" -o build/prueba_inflar pruebas/prueba_inflar.cob src/inflar.cob
    cobc "${opciones[@]}" -o build/prueba_descifrar pruebas/prueba_descifrar.cob src/descifrar.cob
fi
echo "Compilado: $PWD/build/cobolpdf"

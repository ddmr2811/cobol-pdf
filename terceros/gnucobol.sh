#!/usr/bin/env bash
# Baja y compila GnuCOBOL 3.2 y GMP 6.3.0 en una carpeta propia. No instala nada
# en el sistema. Hacen falta un compilador de C, make y curl: en un Mac, las
# herramientas de linea de ordenes de Xcode.
#
#     terceros/gnucobol.sh [CARPETA]      por defecto, build/gnucobol
set -euo pipefail
cd "$(dirname "$0")/.."
destino="${1:-$PWD/build/gnucobol}"
if [ -f "$destino/con-arm64" ]; then
    echo "Ya esta en $destino"
    exit 0
fi
mkdir -p "$destino/fuente"
destino="$(cd "$destino" && pwd)"
tareas="$(getconf _NPROCESSORS_ONLN 2> /dev/null || echo 4)"

bajar() { # fichero, huella SHA-256, direccion
    local fichero="$destino/fuente/$1"
    [ -f "$fichero" ] || curl -sSfL -o "$fichero" "$3"
    local huella
    huella="$( (sha256sum "$fichero" 2> /dev/null || shasum -a 256 "$fichero") | cut -d' ' -f1)"
    if [ "$huella" != "$2" ]; then
        echo "La huella de $1 no es la esperada" >&2
        exit 1
    fi
    tar -xf "$fichero" -C "$destino/fuente"
}

if ! command -v m4 > /dev/null; then
    bajar m4-1.4.19.tar.xz 63aede5c6d33b6d9b13511cd0be2cac046f2e70fd0a07aa9573a04a82783af96 \
        https://ftp.gnu.org/gnu/m4/m4-1.4.19.tar.xz
    (
        cd "$destino/fuente/m4-1.4.19"
        ./configure --prefix="$destino/fuente/m4" > configurar.txt 2>&1
        make -j"$tareas" > compilar.txt 2>&1
        make install > instalar.txt 2>&1
    )
    export PATH="$destino/fuente/m4/bin:$PATH"
fi

bajar gmp-6.3.0.tar.xz a3c2b80201b89e68616f4ad30bc66aee4927c3ce50e33929ca819d5c43538898 \
    https://ftp.gnu.org/gnu/gmp/gmp-6.3.0.tar.xz
bajar gnucobol-3.2.tar.gz 29f30a77176015847f0afb2e22939e39798bb4d98c7c7a26f6765930b4553c52 \
    https://ftp.gnu.org/gnu/gnucobol/gnucobol-3.2.tar.gz

export CC="${CC:-cc} -std=gnu17"
(
    cd "$destino/fuente/gmp-6.3.0"
    ./configure --prefix="$destino" --disable-static > configurar.txt
    make -j"$tareas" > compilar.txt 2>&1
    make install > instalar.txt 2>&1
)
(
    cd "$destino/fuente/gnucobol-3.2"
    # En ARM, cobc evita leer datos desalineados y, de paso, recorta a 32 bits
    # los numeros de 64 que estan en tablas. ARM de 64 bits no lo necesita.
    sed 's/^#elif !defined(__i386__) &&/& !defined(__aarch64__) \&\&/' cobc/cobc.h > cobc.nuevo
    if cmp -s cobc.nuevo cobc/cobc.h; then
        echo "No se ha podido adaptar GnuCOBOL a ARM" >&2
        exit 1
    fi
    mv cobc.nuevo cobc/cobc.h
    export CPPFLAGS="-I$destino/include" LDFLAGS="-L$destino/lib -Wl,-rpath,$destino/lib"
    ./configure --prefix="$destino" --disable-static --disable-nls --without-db \
        --without-xml2 --without-json --without-curses > configurar.txt 2>&1
    make -j"$tareas" > compilar.txt 2>&1
    make install > instalar.txt 2>&1
)
rm -rf "$destino/fuente"
touch "$destino/con-arm64"
"$destino/bin/cobc" --version | head -1

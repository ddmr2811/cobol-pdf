*> Imagenes de fax (ITU-T T.4 y T.6), escrito en COBOL.
*> Lee zona(fx-ini..fx-fin) y deja en fx-sal fx-filas filas de un bit por
*> pixel, cada una en octetos completos. Lo que falte sale blanco.
identification division.
program-id. fax.

data division.
working-storage section.
copy "fax-tablas.cpy".
01  preparado               binary-long value 0.
*> Producto de 64 bits con subindices: se explica en datos.cpy.
01  nada                    based.
    05 en-nada              pic x occurs 268435456.
01  nulo                    binary-double value 0.
01  nulo-p redefines nulo   usage pointer.

*> Indexadas por los 16 bits siguientes. Largo 0: codigo invalido.
01  tablas-tirada.
    05 tabla-color          occurs 2.
       10 una-tirada        occurs 65536.
          15 tira-largo     binary-short.
          15 tira-valor     binary-short.
*> Modos: 1 a 7, vertical de -3 a +3. 8, paso. 9, horizontal.
01  tabla-modos.
    05 un-modo              occurs 256.
       10 modo-largo        binary-short.
       10 modo-valor        binary-short.
01  modos-texto             pic x(81) value
    "0000010  000010   010      1        011      000011   0000011  0001     001      ".
01  redefines modos-texto.
    05 codigo-modo          pic x(9) occurs 9.

*> Lector de bits: vista-16 y vista-8 son los bits que vienen.
01  bit-lugar               binary-long.
01  bit-resto               binary-long.
01  bits-crudos             binary-double value 0.
01  redefines bits-crudos.
    05 bit-crudo            pic x occurs 8.
01  bits-listos             binary-double.
01  bits-listos-p redefines bits-listos usage pointer.
01  redefines bits-listos.
    05 filler               pic x(6).
    05 vista-16             binary-short unsigned.
01  redefines bits-listos.
    05 filler               pic x(7).
    05 vista-8              binary-char unsigned.
01  potencias.
    05 potencia             binary-long occurs 16.
01  cuantos-bits            binary-long.

*> Posiciones donde cambia el color, de la fila de arriba y de la actual.
*> Caben las tiras de JBIG2 con miles de simbolos seguidos. La memoria se
*> pide a calloc, que solo gasta la que se toca.
78  max-columnas            value 4000000.
01  arriba-n                binary-long.
01  arriba-tabla            based.
    05 arriba               binary-long occurs 4000100.
01  actual-n                binary-long.
01  actual-tabla            based.
    05 actual               binary-long occurs 4000100.
01  puntero                 usage pointer.
01  reserva                 binary-double.
01  uno-largo               binary-double value 1.
01  punto                   binary-long.
01  sitio                   binary-long.
01  arriba-i                binary-long.
01  matiz                   binary-long.
01  modo                    binary-long.
01  tirada                  binary-long.
01  una-parte               binary-long.
01  dos-dimensiones         binary-long.
01  fila                    binary-long.
01  fila-mal                binary-long.
01  acabado                 binary-long.
01  saltos                  binary-long.

01  ancho-octetos           binary-long.
01  total-octetos           binary-long.
01  fila-lugar              binary-long.
01  octeto-a                binary-long.
01  octeto-b                binary-long.
01  bit-a                   binary-long.
01  bit-b                   binary-long.
01  relleno                 binary-long.
01  suma                    binary-long.
*> desde-bit(b + 1): los bits del b al final. hasta-bit(b + 1): los de antes.
01  mascaras-texto          pic x(48) value
    "255127063031015007003001000128192224240248252254".
01  redefines mascaras-texto.
    05 desde-dig            pic 9(3) occurs 8.
    05 hasta-dig            pic 9(3) occurs 8.
01  mascaras.
    05 desde-bit            binary-long occurs 8.
    05 hasta-bit            binary-long occurs 8.
01  reparto                 based.
    05 occurs 4000100.
       10 col-octeto        binary-long.
       10 col-bit           binary-long.
01  reparto-n               binary-long value 0.

01  num                     binary-long.
01  otro                    binary-long.
01  largo                   binary-long.
01  codigo                  pic x(13).
01  primero                 binary-long.
01  cuantos                 binary-long.

linkage section.
01  zona.
    05 zona-octeto          binary-char unsigned occurs 268435456.
01  redefines zona.
    05 zona-texto           pic x(268435456).
01  redefines zona.
    05 zona-car             pic x occurs 268435456.
copy "fax-datos.cpy".

procedure division using zona fax-datos.
principal.
    if preparado = 0
        perform preparar-tablas
    end-if
    move 0 to fx-filas-hechas acabado bit-resto
    move fx-ini to bit-lugar fx-sigue
    if fx-columnas < 1 or fx-columnas > max-columnas or fx-filas < 1
        goback
    end-if
    compute ancho-octetos = (fx-columnas + 7) / 8
    compute total-octetos = ancho-octetos * fx-filas
    move low-values to zona-texto(fx-sal:total-octetos)
    perform varying num from reparto-n by 1 until num > fx-columnas
        divide num by 8 giving col-octeto(num + 1)
            remainder col-bit(num + 1)
    end-perform
    if num > reparto-n
        move num to reparto-n
    end-if
    move 0 to arriba-n
    perform cerrar-arriba
    move fx-sal to fila-lugar
    perform varying fila from 1 by 1 until fila > fx-filas or acabado = 1
        perform leer-fila
        if acabado = 0
            perform pintar-fila
            add 1 to fx-filas-hechas
            perform subir-fila
            add ancho-octetos to fila-lugar
        end-if
    end-perform
    if fx-k < 0
        perform saltar-cierre
    end-if
    move bit-lugar to fx-sigue
    if bit-resto > 0
        add 1 to fx-sigue
    end-if
    if fx-negro-uno = 0
        call "CBL_NOT" using zona-texto(fx-sal:1) by value total-octetos
    end-if
    goback.

preparar-tablas.
    move 1 to preparado potencia(1)
    compute reserva = 4 * 4000100
    perform pedir-memoria
    set address of arriba-tabla to puntero
    perform pedir-memoria
    set address of actual-tabla to puntero
    compute reserva = 8 * 4000100
    perform pedir-memoria
    set address of reparto to puntero
    set address of nada to nulo-p
    perform varying num from 2 by 1 until num > 16
        compute potencia(num) = potencia(num - 1) * 2
    end-perform
    perform varying num from 1 by 1 until num > 8
        move desde-dig(num) to desde-bit(num)
        move hasta-dig(num) to hasta-bit(num)
    end-perform
    initialize tablas-tirada tabla-modos
    perform varying num from 1 by 1 until num > 104
        move num to tirada
        if num > 64
            compute tirada = (num - 64) * 64 + 1
        end-if
        subtract 1 from tirada
        move codigo-blanco(num) to codigo
        move 1 to matiz
        perform guardar-codigo
        move codigo-negro(num) to codigo
        move 2 to matiz
        perform guardar-codigo
    end-perform
    perform varying num from 1 by 1 until num > 9
        move codigo-modo(num) to codigo
        perform medir-codigo
        compute primero = primero / 256
        compute cuantos = cuantos / 256
        perform varying otro from primero by 1
                until otro >= primero + cuantos
            move largo to modo-largo(otro + 1)
            move num to modo-valor(otro + 1)
        end-perform
    end-perform.

pedir-memoria.
    call "calloc" using by value reserva uno-largo returning puntero
    if puntero = null
        display "sin memoria" upon syserr
        stop run returning 1
    end-if.

guardar-codigo.
    perform medir-codigo
    compute punto = primero + cuantos
    perform varying otro from primero by 1 until otro >= punto
        move largo to tira-largo(matiz otro + 1)
        move tirada to tira-valor(matiz otro + 1)
    end-perform.

*> Primer valor de 16 bits que empieza por codigo, y cuantos hay.
medir-codigo.
    move 0 to largo primero
    move 65536 to cuantos
    perform until codigo(largo + 1:1) = space
        divide 2 into cuantos
        if codigo(largo + 1:1) = "1"
            add cuantos to primero
        end-if
        add 1 to largo
        if largo = 13
            exit perform
        end-if
    end-perform.

*> ================================================================== Bits
mirar-bits.
    move zona-car(bit-lugar) to bit-crudo(8)
    move zona-car(bit-lugar + 1) to bit-crudo(7)
    move zona-car(bit-lugar + 2) to bit-crudo(6)
    set bits-listos-p to address of
        en-nada(bits-crudos * potencia(bit-resto + 1) + 1).

gastar-bits.
    add cuantos-bits to bit-resto
    perform until bit-resto < 8
        subtract 8 from bit-resto
        add 1 to bit-lugar
    end-perform
    if bit-lugar > fx-fin
        move fx-fin to bit-lugar
        add 1 to bit-lugar
        move 0 to bit-resto
        add 1 to saltos
        if saltos > 2
            move 1 to acabado fila-mal
        end-if
    end-if.

*> ================================================================= Filas
leer-fila.
    move 0 to fila-mal actual-n
    if bit-lugar > fx-fin
        move 1 to acabado
        exit paragraph
    end-if
    if fx-alinear = 1 and bit-resto > 0
        move 0 to bit-resto
        add 1 to bit-lugar
    end-if
    move 0 to saltos
    if fx-k < 0
        move 1 to dos-dimensiones
        perform mirar-bits
        if vista-16 < 32
            move 1 to acabado
            exit paragraph
        end-if
    else
        perform saltar-fin-de-linea
        if acabado = 1
            exit paragraph
        end-if
        move 0 to dos-dimensiones
        if fx-k > 0
            perform mirar-bits
            if vista-8 < 128
                move 1 to dos-dimensiones
            end-if
            move 1 to cuantos-bits
            perform gastar-bits
        end-if
    end-if
    move 0 to saltos
    if dos-dimensiones = 1
        perform fila-de-dos
    else
        perform fila-de-una
    end-if
    if fila-mal = 1
        if fx-k < 0
            move 1 to acabado
            if actual-n > 0
                move 0 to acabado
                move fx-fin to bit-lugar
                add 1 to bit-lugar
            end-if
        else
            move 0 to acabado
            perform buscar-fin-de-linea
        end-if
    end-if.

*> Once ceros o mas y un uno. Dos seguidos cierran la imagen.
saltar-fin-de-linea.
    move 0 to otro
    perform forever
        perform mirar-bits
        if vista-16 > 31
            exit perform
        end-if
        perform until vista-16 > 0 or acabado = 1
            move 8 to cuantos-bits
            perform gastar-bits
            perform mirar-bits
        end-perform
        if acabado = 1
            exit perform
        end-if
        perform until vista-8 >= 128 or acabado = 1
            move 1 to cuantos-bits
            perform gastar-bits
            perform mirar-bits
        end-perform
        if acabado = 1
            exit perform
        end-if
        move 1 to cuantos-bits
        perform gastar-bits
        add 1 to otro
        if otro > 1
            move 1 to acabado
            exit perform
        end-if
        if fx-k > 0
            perform mirar-bits
            if vista-16 >= 32768 and vista-16 < 32784
                move 1 to cuantos-bits
                perform gastar-bits
            end-if
        end-if
    end-perform.

*> Tras una fila danada, sigue desde el proximo fin de linea.
buscar-fin-de-linea.
    move 0 to saltos
    perform until acabado = 1
        perform mirar-bits
        if vista-16 < 32
            exit perform
        end-if
        move 1 to cuantos-bits
        perform gastar-bits
    end-perform
    if bit-lugar <= fx-fin
        move 0 to acabado
    end-if.

*> El grupo 4 acaba con dos fines de linea.
saltar-cierre.
    move 0 to saltos
    perform 2 times
        perform mirar-bits
        if vista-16 >= 16 and vista-16 < 32
            move 12 to cuantos-bits
            perform gastar-bits
        end-if
    end-perform.

fila-de-una.
    move 0 to punto
    move 1 to matiz
    perform until punto >= fx-columnas or fila-mal = 1
        perform leer-tirada
        add tirada to punto
        perform apuntar-cambio
        compute matiz = 3 - matiz
    end-perform.

*> Suma de tramos multiplos de 64 y un final menor.
leer-tirada.
    move 0 to tirada
    perform forever
        perform mirar-bits
        move tira-largo(matiz vista-16 + 1) to cuantos-bits
        if cuantos-bits = 0
            move 1 to fila-mal
            exit perform
        end-if
        move tira-valor(matiz vista-16 + 1) to una-parte
        add una-parte to tirada
        perform gastar-bits
        if una-parte < 64
            exit perform
        end-if
        if tirada > fx-columnas
            move fx-columnas to tirada
        end-if
    end-perform.

apuntar-cambio.
    if punto > fx-columnas
        move fx-columnas to punto
    end-if
    if actual-n < 4000090
        add 1 to actual-n
        move punto to actual(actual-n)
    end-if.

*> La posicion -1 es el blanco imaginario de antes del primer pixel.
fila-de-dos.
    move -1 to punto
    move 1 to matiz
    move 1 to arriba-i
    perform until punto >= fx-columnas or fila-mal = 1
        perform until arriba(arriba-i) > punto
                or arriba(arriba-i) >= fx-columnas
            add 2 to arriba-i
        end-perform
        perform mirar-bits
        move modo-largo(vista-8 + 1) to cuantos-bits
        if cuantos-bits = 0
            move 1 to fila-mal
            exit perform
        end-if
        move modo-valor(vista-8 + 1) to modo
        perform gastar-bits
        evaluate modo
            when 8
                move arriba(arriba-i + 1) to punto
            when 9
                if punto < 0
                    move 0 to punto
                end-if
                perform leer-tirada
                add tirada to punto
                perform apuntar-cambio
                compute matiz = 3 - matiz
                if fila-mal = 0
                    perform leer-tirada
                    add tirada to punto
                    perform apuntar-cambio
                end-if
                compute matiz = 3 - matiz
            when other
                move arriba(arriba-i) to sitio
                add modo to sitio
                subtract 4 from sitio
                if sitio < 0 or sitio < punto
                    move 1 to fila-mal
                else
                    move sitio to punto
                    perform apuntar-cambio
                    compute matiz = 3 - matiz
                    if arriba-i > 1
                        subtract 1 from arriba-i
                    else
                        add 1 to arriba-i
                    end-if
                end-if
        end-evaluate
    end-perform.

subir-fila.
    move actual-n to arriba-n
    if actual-n > 0
        compute num = actual-n * 4
        move actual-tabla(1:num) to arriba-tabla(1:num)
    end-if
    perform cerrar-arriba.

cerrar-arriba.
    move arriba-n to num
    perform 4 times
        add 1 to num
        move fx-columnas to arriba(num)
    end-perform.

*> El negro va de cada cambio impar al par siguiente.
pintar-fila.
    move fx-columnas to actual(actual-n + 1)
    perform varying num from 1 by 2 until num > actual-n
        if actual(num) < actual(num + 1)
            move col-octeto(actual(num) + 1) to octeto-a
            move col-bit(actual(num) + 1) to bit-a
            move col-octeto(actual(num + 1) + 1) to octeto-b
            move col-bit(actual(num + 1) + 1) to bit-b
            if octeto-a = octeto-b
                move desde-bit(bit-a + 1) to suma
                subtract desde-bit(bit-b + 1) from suma
                add suma to zona-octeto(fila-lugar + octeto-a)
            else
                add desde-bit(bit-a + 1) to zona-octeto(fila-lugar + octeto-a)
                move octeto-b to relleno
                subtract octeto-a from relleno
                subtract 1 from relleno
                if relleno > 0
                    move high-values to
                        zona-texto(fila-lugar + octeto-a + 1:relleno)
                end-if
                if bit-b > 0
                    add hasta-bit(bit-b + 1)
                        to zona-octeto(fila-lugar + octeto-b)
                end-if
            end-if
        end-if
    end-perform.

end program fax.

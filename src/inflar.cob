*> Descompresor zlib/deflate (RFC 1950 y 1951) escrito en COBOL.
*> Lee entradas(ent-ini..ent-fin) y escribe desde zona(sal-ini) hasta sal-max.
*> Devuelve en sal-fin el ultimo byte escrito.
*> estado: 0 bien, 1 datos danados, 2 datos cortados, 3 salida demasiado grande.
*> modo 0: todo de una vez. Por trozos, 1 empieza y 2 sigue: para poco despues
*> de sal-meta y deja en ent-ini el siguiente octeto de entrada y en modo un 3
*> si ya ha terminado. Los 32768 octetos anteriores a sal-ini, o los que haya
*> hasta entonces (historia), deben ser los ultimos que salieron.
*> Para repartir el trabajo, por bloques y desde corte: 4 y 5 paran en el
*> primer bloque que empiece en co-meta o despues y dicen cual es. 5 es desde
*> la cabecera. 4 es desde un bloque suelto, sin saber lo que hay antes: cada
*> octeto sale con dos, y los que dependan de la historia, con un numero desde
*> 32768 que dice cual era. Con 4, las posiciones de zona cuentan de dos en
*> dos. 6 busca donde puede empezar un bloque: estado 1, ahi no; 2, no hay.
identification division.
program-id. inflar.

data division.
working-storage section.
01  preparado               binary-long value 0.
*> Por octeto: cada bit, y sus primeros bits como numero, solos o por 256.
01  bits-tabla.
    05 bits-octeto          occurs 256.
       10 bit-de            binary-long occurs 8.
       10 bajo-de           binary-long occurs 8.
       10 alto-de           binary-long occurs 8.
01  potencias.
    05 potencia             binary-double occurs 33.
01  redefines potencias.
    05 filler               occurs 33.
       10 potencia-corta    binary-long.
       10 filler            binary-long.
*> Producto de 64 bits con subindices: se explica en datos.cpy.
01  nada                    based.
    05 en-nada              pic x occurs 268435456.
01  nulo                    binary-double value 0.
01  nulo-p redefines nulo   usage pointer.

*> Los codigos de cada bloque: 1 literales y largos, 2 distancias. Por largo,
*> cuantos hay, y los simbolos en el orden de sus codigos.
01  codigos.
    05 un-codigo            occurs 2.
       10 cuenta            binary-long occurs 15.
       10 orden-simbolo     binary-long occurs 320.
*> Que hacer segun los 11 bits que vienen: lo que vale el simbolo, los bits
*> que gasta con los que lleva detras y, en extra, cuantos son esos. Si caben
*> un largo y su distancia, van juntos: copia es el largo. En extra, 100 es un
*> literal, 101 el final del bloque, 102 un codigo mas largo o invalido y 103
*> un largo suelto, con sus bits de detras en copia.
78  bits-rapidos            value 11.
78  es-literal              value 100.
78  es-final                value 101.
78  es-lento                value 102.
78  es-largo                value 103.
01  rapidas.
    05 una-rapida           occurs 2.
       10 rapida            pic x(8) occurs 2048.
01  redefines rapidas.
    05 una-rapida-texto     pic x(16384) occurs 2.
01  por-simbolo.
    05 de-un-arbol          occurs 2.
       10 de-un-simbolo     occurs 320.
          15 si-base        binary-short unsigned.
          15 filler         pic x.
          15 si-extra       binary-char unsigned.
          15 si-copia       binary-short unsigned.
          15 filler         pic xx.
01  cual                    based.
    05 cu-base              binary-short unsigned.
    05 redefines cu-base.
       10 cu-octeto         pic x.
    05 cu-base-texto redefines cu-base pic xx.
    05 cu-bits              binary-char unsigned.
    05 cu-bits-octeto redefines cu-bits pic x.
    05 cu-extra             binary-char unsigned.
    05 cu-copia             binary-short unsigned.
    05 cu-copia-texto redefines cu-copia pic xx.
    05 filler               pic xx.
01  otra                    based.
    05 ot-base              binary-short unsigned.
    05 ot-bits              binary-char unsigned.
    05 ot-extra             binary-char unsigned.
*> Los largos de hasta 8 bits y sin bits detras, para juntarlos.
01  juntables-n             binary-long.
01  juntables.
    05 juntable             occurs 29.
       10 ju-codigo         binary-long.
       10 ju-bits           binary-long.
       10 ju-copia          pic xx.
01  arbol                   binary-long.
01  codigo                  binary-long.
01  primero                 binary-long.
01  indice                  binary-long.
01  peso                    binary-long.
01  puestos                 binary-long.
01  sobran                  binary-long.
01  inicios.
    05 inicio-largo         binary-long occurs 16.
01  sin-rapida              binary-long value 0.
01  ancho                   binary-long value 0.
01  buscando                binary-long value 0.
*> Cabeceras de bloque posibles, por sus dos primeros octetos, y lo que ocupa
*> cada largo de codigo en un arbol completo de 128.
01  cabezas-hechas          binary-long value 0.
01  cabezas.
    05 cabeza               binary-long occurs 256.
    05 segunda              binary-long occurs 256.
01  huecos-de-largo.
    05 hueco-de-largo       binary-long occurs 8.
01  huecos                  binary-long.
01  quedan-bits             binary-long.
01  octavo                  binary-long.
01  mira                    binary-long.
01  mira-bit                binary-long.
01  primera-salida          binary-long.
01  hay-fijos               binary-long.

01  longitudes.
    05 longitud             binary-long occurs 340.
01  base-largo-texto.
    05 pic x(45) value "003004005006007008009010011013015017019023027".
    05 pic x(42) value "031035043051059067083099115131163195227258".
01  redefines base-largo-texto.
    05 base-largo-dig       pic 9(3) occurs 29.
01  extra-largo-texto       pic x(29)
                            value "00000000111122223333444455550".
01  redefines extra-largo-texto.
    05 extra-largo-dig      pic 9 occurs 29.
01  base-dist-texto.
    05 pic x(50) value "00001000020000300004000050000700009000130001700025".
    05 pic x(50) value "00033000490006500097001290019300257003850051300769".
    05 pic x(50) value "01025015370204903073040970614508193122891638524577".
01  redefines base-dist-texto.
    05 base-dist-dig        pic 9(5) occurs 30.
01  extra-dist-texto.
    05 pic x(30) value "000000000101020203030404050506".
    05 pic x(30) value "060707080809091010111112121313".
01  redefines extra-dist-texto.
    05 extra-dist-dig       pic 9(2) occurs 30.
01  orden-texto             pic x(38)
                            value "16171800080709061005110412031302140115".
01  redefines orden-texto.
    05 orden-dig            pic 9(2) occurs 19.
01  tablas-binarias.
    05 base-largo           binary-long occurs 29.
    05 extra-largo          binary-long occurs 29.
    05 base-dist            binary-long occurs 30.
    05 extra-dist           binary-long occurs 30.

01  entrada                 binary-long.
01  salida                  binary-long.
01  origen                  binary-long.
01  tope-entrada            binary-long.
01  tope-salida             binary-long.
01  trozo                   binary-long.
*> Los 16 bits que vienen son vista-baja y vista-alta. bit-resto: cuantos
*> bits del octeto de entrada ya se han gastado.
01  bit-resto               binary-long.
01  bits-crudos             binary-double value 0.
01  redefines bits-crudos.
    05 bit-crudo            pic x occurs 8.
01  bits-listos             binary-double.
01  bits-listos-p redefines bits-listos usage pointer.
01  redefines bits-listos.
    05 filler               pic x.
    05 vista-baja           binary-char unsigned.
    05 vista-alta           binary-char unsigned.
01  bit-valor               binary-long.
01  bits-pedidos            binary-long.
01  valor                   binary-long.
01  valor-b                 binary-long.
01  ultimo                  binary-long.
01  tipo-bloque             binary-long.
01  simbolo                 binary-long.
01  redefines simbolo.
    05 simbolo-octeto       pic x.
01  redefines simbolo.
    05 simbolo-dos          pic xx.
01  long-desde              binary-long.
01  long-cuantas            binary-long.
01  num-literales           binary-long.
01  num-distancias          binary-long.
01  num-codigos             binary-long.
01  total-longitudes        binary-long.
01  copia                   binary-long.
01  distancia               binary-long.
01  repeticion              binary-long.
01  largo                   binary-long.
01  redefines largo.
    05 largo-octeto         pic x.
01  puesto                  binary-long.
01  num                     binary-long.
*> Bucle rapido: 64 bits de la entrada, y en prod-alto los 32 que siguen a
*> los bit-resto ya gastados.
01  crudo                   binary-double.
01  redefines crudo.
    05 crudo-texto          pic x(8).
01  prod                    binary-double value 0.
01  prod-p redefines prod   usage pointer.
01  redefines prod.
    05 prod-bajo            binary-long unsigned.
    05 prod-alto            binary-long unsigned.
01  redefines prod.
    05 filler               pic x(4).
    05 prod-corto           binary-short unsigned.
01  redefines prod.
    05 filler               pic x(4).
    05 prod-uno             binary-char unsigned.
    05 prod-otro            binary-char unsigned.
01  suma-64                 binary-double value 0.
01  suma-p redefines suma-64 usage pointer.
01  suma redefines suma-64  binary-long.
01  seguro-entrada          binary-long.
01  seguro-salida           binary-long.
01  fin-bloque              binary-long.
01  ocho                    based pic x(8).
01  dieciseis               based pic x(16).
01  de-dieciseis            based pic x(16).

*> Donde para el bucle principal, y si se paro a mitad de un bloque.
01  meta                    binary-long.
01  en-bloque               binary-long.

linkage section.
01  entradas.
    05 entrada-car          pic x occurs 268435456.
01  redefines entradas.
    05 entrada-byte         binary-char unsigned occurs 268435456.
01  redefines entradas.
    05 entrada-texto        pic x(268435456).
01  zona.
    05 zona-texto           pic x(268435456).
01  redefines zona.
    05 zona-car             pic x occurs 268435456.
01  redefines zona.
    05 zona-dos             pic xx occurs 134217728.
01  ent-ini                 binary-double.
01  ent-fin                 binary-double.
01  sal-ini                 binary-double.
01  sal-max                 binary-double.
01  sal-fin                 binary-double.
01  estado                  binary-long.
01  modo                    binary-long.
01  sal-meta                binary-double.
01  historia                binary-double.
01  corte.
    05 co-octeto            binary-double.
    05 co-meta              binary-double.
    05 co-bit               binary-long.

procedure division using entradas zona ent-ini ent-fin sal-ini sal-max sal-fin
        estado modo sal-meta historia corte.
principal.
    if preparado = 0
        perform preparar-tablas
    end-if
    move 0 to estado
    move ent-ini to entrada
    move sal-ini to salida primera-salida
    move ent-fin to tope-entrada
    move sal-max to tope-salida
    compute seguro-entrada = ent-fin - 40
    compute seguro-salida = sal-max - 400
    compute sal-fin = sal-ini - 1
    move 0 to ancho buscando
    if modo > 3
        perform por-bloques
        perform terminar
    end-if
    if modo = 0
        move 2147483647 to meta
    else
        move sal-meta to meta
        subtract historia from primera-salida
        if seguro-salida > meta
            move meta to seguro-salida
        end-if
    end-if
    if modo < 2
        move 0 to hay-fijos en-bloque bit-resto ultimo
        perform leer-cabecera
    end-if
    perform until (ultimo = 1 and en-bloque = 0) or salida >= meta
        if en-bloque = 0
            perform empezar-bloque
        end-if
        if en-bloque = 1
            perform bloque-comprimido
            compute en-bloque = 1 - fin-bloque
        end-if
    end-perform
    if ultimo = 1 and en-bloque = 0
        move 3 to modo
    else
        move 2 to modo
    end-if
    perform terminar.

por-bloques.
    move 2147483647 to meta
    move 0 to hay-fijos en-bloque bit-resto ultimo
    if modo = 6
        perform buscar-bloque
        exit paragraph
    end-if
    if modo = 5
        perform leer-cabecera
    else
        move 1 to ancho primera-salida
        move co-octeto to entrada
        move co-bit to bit-resto
    end-if
    perform until ultimo = 1 or entrada >= co-meta
        perform empezar-bloque
        if en-bloque = 1
            perform bloque-comprimido
            move 0 to en-bloque
        end-if
    end-perform
    move entrada to co-octeto
    move bit-resto to co-bit
    compute modo = 2 + ultimo.

*> Prueba bit a bit. Casi todos caen por los dos primeros octetos o porque el
*> arbol de los largos no esta completo.
buscar-bloque.
    if cabezas-hechas = 0
        perform preparar-cabezas
    end-if
    move 1 to buscando
    move co-bit to mira-bit
    perform varying mira from co-octeto by 1
            until mira >= co-meta or mira > tope-entrada - 400
        set address of ocho to address of entrada-car(mira)
        move ocho to crudo-texto
        perform varying mira-bit from mira-bit by 1 until mira-bit > 7
            set prod-p to address of
                en-nada(crudo * potencia(33 - mira-bit) + 1)
            if cabeza(prod-uno + 1) = 1
                if segunda(prod-otro + 1) = 1
                    perform probar-cabeza
                    if huecos = 128
                        move mira to co-octeto entrada
                        move mira-bit to co-bit bit-resto
                        move 3 to bits-pedidos
                        perform leer-bits
                        perform arboles-dinamicos
                        exit paragraph
                    end-if
                end-if
            end-if
        end-perform
        move 0 to mira-bit
    end-perform
    move 2 to estado.

preparar-cabezas.
    move 1 to cabezas-hechas
    perform varying num from 0 by 1 until num > 255
        move 0 to cabeza(num + 1) segunda(num + 1)
        if function mod(num 8) = 4 and num < 240
            move 1 to cabeza(num + 1)
        end-if
        if function mod(num 32) < 30
            move 1 to segunda(num + 1)
        end-if
    end-perform
    move 0 to hueco-de-largo(1)
    move 64 to peso
    perform varying num from 2 by 1 until num > 8
        move peso to hueco-de-largo(num)
        compute peso = peso / 2
    end-perform.

*> De 4 a 19 largos de tres bits, detras de 17 bits.
probar-cabeza.
    set suma-p to address of en-nada(prod-alto / 8192 + 1)
    set suma-p to address of en-nada(suma - suma / 16 * 16 + 5)
    move suma to quedan-bits
    move 0 to huecos
    set address of ocho to address of entrada-car(mira + 2)
    move ocho to crudo-texto
    set prod-p to address of en-nada(crudo * potencia(32 - mira-bit) + 1)
    if quedan-bits > 10
        perform sumar-largos 10 times
        set address of ocho to address of entrada-car(mira + 5)
        move ocho to crudo-texto
        set prod-p to address of en-nada(crudo * potencia(26 - mira-bit) + 1)
        subtract 10 from quedan-bits
    end-if
    perform sumar-largos quedan-bits times
    set address of ocho to address of entrada-car(mira)
    move ocho to crudo-texto.

sumar-largos.
    set suma-p to address of en-nada(prod-alto / 8 + 1)
    move suma to octavo
    set suma-p to address of en-nada(prod-alto - suma * 8 + 1)
    add hueco-de-largo(suma + 1) to huecos
    move octavo to prod-alto.

empezar-bloque.
    move 1 to bits-pedidos
    perform leer-bits
    move valor to ultimo
    move 2 to bits-pedidos
    perform leer-bits
    move valor to tipo-bloque
    evaluate tipo-bloque
        when 0
            perform bloque-guardado
        when 1
            perform arboles-fijos
            move 1 to en-bloque
        when 2
            perform arboles-dinamicos
            move 1 to en-bloque
        when other
            move 1 to estado
            perform terminar
    end-evaluate.

terminar.
    if modo > 0
        move entrada to ent-ini
    end-if
    compute sal-fin = salida - 1
    goback.

preparar-tablas.
    set address of nada to nulo-p
    perform varying num from 1 by 1 until num > 256
        compute valor = num - 1
        move 128 to valor-b
        perform varying puesto from 8 by -1 until puesto < 1
            move 0 to bit-de(num puesto)
            if valor >= valor-b
                move 1 to bit-de(num puesto)
                subtract valor-b from valor
            end-if
            set nulo-p to address of en-nada(valor-b / 2 + 1)
            move nulo to valor-b
        end-perform
        move 0 to valor
        move 1 to valor-b
        perform varying puesto from 1 by 1 until puesto > 8
            if bit-de(num puesto) = 1
                add valor-b to valor
            end-if
            add valor-b to valor-b
            move valor to bajo-de(num puesto)
            set nulo-p to address of en-nada(valor * 256 + 1)
            move nulo to alto-de(num puesto)
        end-perform
    end-perform
    move 0 to nulo
    move 1 to potencia(1)
    perform varying num from 2 by 1 until num > 33
        compute potencia(num) = potencia(num - 1) * 2
    end-perform
    perform varying num from 1 by 1 until num > 29
        move base-largo-dig(num) to base-largo(num)
        move extra-largo-dig(num) to extra-largo(num)
    end-perform
    perform varying num from 1 by 1 until num > 30
        move base-dist-dig(num) to base-dist(num)
        move extra-dist-dig(num) to extra-dist(num)
    end-perform
    perform varying num from 1 by 1 until num > 320
        move 0 to si-base(1 num) si-base(2 num) si-copia(1 num) si-copia(2 num)
        move es-lento to si-extra(1 num) si-extra(2 num)
        evaluate true
            when num <= 256
                compute si-base(1 num) = num - 1
                move es-literal to si-extra(1 num)
            when num = 257
                move es-final to si-extra(1 num)
            when num <= 286
                move base-largo(num - 257) to si-base(1 num)
                move extra-largo(num - 257) to si-copia(1 num)
                move es-largo to si-extra(1 num)
        end-evaluate
        if num <= 30
            move base-dist(num) to si-base(2 num)
            move extra-dist(num) to si-extra(2 num)
        end-if
    end-perform
    move 1 to preparado.

leer-cabecera.
    if ent-fin - ent-ini < 2
        move 2 to estado
        perform terminar
    end-if
    compute valor = entrada-byte(entrada) * 256 + entrada-byte(entrada + 1)
    if function mod(entrada-byte(entrada) 16) not = 8
            or function mod(valor 31) not = 0
            or entrada-byte(entrada) >= 128
            or bit-de(entrada-byte(entrada + 1) + 1 6) = 1
        move 1 to estado
        perform terminar
    end-if
    add 2 to entrada.

*> ------------------------------------------------------------------ Bits
mirar-bits.
    move entrada-car(entrada) to bit-crudo(1)
    move entrada-car(entrada + 1) to bit-crudo(2)
    move entrada-car(entrada + 2) to bit-crudo(3)
    set bits-listos-p to address of
        en-nada(bits-crudos * potencia(9 - bit-resto) + 1).

gastar-bits.
    add bits-pedidos to bit-resto
    perform until bit-resto < 8
        subtract 8 from bit-resto
        add 1 to entrada
    end-perform
    if entrada > tope-entrada
        if entrada > tope-entrada + 1 or bit-resto > 0
            move 2 to estado
            perform terminar
        end-if
    end-if.

leer-bits.
    perform mirar-bits
    if bits-pedidos > 8
        move alto-de(vista-alta + 1 bits-pedidos - 8) to valor
        add vista-baja to valor
    else
        move bajo-de(vista-baja + 1 bits-pedidos) to valor
    end-if
    perform gastar-bits.

*> Bit a bit, de menor a mayor largo.
leer-simbolo.
    perform mirar-bits
    move 0 to codigo primero indice
    perform varying bits-pedidos from 1 by 1 until bits-pedidos > 15
        if bits-pedidos > 8
            add bit-de(vista-alta + 1 bits-pedidos - 8) to codigo
        else
            add bit-de(vista-baja + 1 bits-pedidos) to codigo
        end-if
        move cuenta(arbol bits-pedidos) to largo
        subtract primero from codigo
        if codigo < largo
            exit perform
        end-if
        add largo to indice
        add primero to codigo
        add largo to primero
        add primero to primero
        add codigo to codigo
    end-perform
    if bits-pedidos > 15
        move 1 to estado
        perform terminar
    end-if
    add codigo to indice
    move orden-simbolo(arbol indice + 1) to simbolo
    perform gastar-bits.

*> --------------------------------------------------------------- Codigos
*> Reparte codigos canonicos: por largo y, dentro de cada largo, por simbolo.
*> La tabla rapida se dobla con cada largo y luego recibe sus simbolos. Los
*> codigos se leen del reves, asi que sumar uno empieza por el bit mas alto.
construir-codigo.
    move low-values to un-codigo(arbol)
    perform varying num from 1 by 1 until num > long-cuantas
        move longitud(long-desde + num) to largo
        if largo > 0
            add 1 to cuenta(arbol largo)
        end-if
    end-perform
    move 1 to sobran
    move 1 to inicio-largo(1)
    perform varying largo from 1 by 1 until largo > 15
        add sobran to sobran
        subtract cuenta(arbol largo) from sobran
        if sobran < 0
            move 1 to estado
            perform terminar
        end-if
        move inicio-largo(largo) to inicio-largo(largo + 1)
        add cuenta(arbol largo) to inicio-largo(largo + 1)
    end-perform
    if buscando = 1 and sobran > 0 and arbol = 1
        move 1 to estado
        perform terminar
    end-if
    perform varying num from 1 by 1 until num > long-cuantas
        move longitud(long-desde + num) to largo
        if largo > 0
            move inicio-largo(largo) to puesto
            move num to orden-simbolo(arbol puesto)
            subtract 1 from orden-simbolo(arbol puesto)
            add 1 to inicio-largo(largo)
        end-if
    end-perform
    if sin-rapida = 1
        exit paragraph
    end-if
    set address of cual to address of rapida(arbol 1)
    move es-lento to cu-extra
    move 0 to codigo
    move 1 to puesto
    move 8 to puestos
    perform varying largo from 1 by 1 until largo > bits-rapidos
        move una-rapida-texto(arbol)(1:puestos)
            to una-rapida-texto(arbol)(puestos + 1:puestos)
        add puestos to puestos
        perform cuenta(arbol largo) times
            move orden-simbolo(arbol puesto) to simbolo
            add 1 to puesto
            perform poner-rapida
        end-perform
    end-perform.

poner-rapida.
    move de-un-simbolo(arbol simbolo + 1) to rapida(arbol codigo + 1)
    set address of cual to address of rapida(arbol codigo + 1)
    move largo-octeto to cu-bits-octeto
    if cu-extra < es-literal
        add cu-extra to cu-bits
    end-if
    if cu-extra = es-largo
        add cu-copia to cu-bits
        if cu-copia = 0 and largo <= 8
            add 1 to juntables-n
            move codigo to ju-codigo(juntables-n)
            move largo to ju-bits(juntables-n)
            move cu-base-texto to ju-copia(juntables-n)
        end-if
    end-if
    move potencia-corta(largo) to peso
    perform until codigo < peso or peso = 0
        subtract peso from codigo
        set suma-p to address of en-nada(peso / 2 + 1)
        move suma to peso
    end-perform
    add peso to codigo.

arboles-fijos.
    if hay-fijos = 1
        exit paragraph
    end-if
    move 1 to hay-fijos
    perform varying num from 1 by 1 until num > 288
        evaluate true
            when num <= 144 move 8 to longitud(num)
            when num <= 256 move 9 to longitud(num)
            when num <= 280 move 7 to longitud(num)
            when other      move 8 to longitud(num)
        end-evaluate
    end-perform
    perform varying num from 289 by 1 until num > 320
        move 5 to longitud(num)
    end-perform
    move 288 to num-literales
    move 32 to num-distancias
    perform construir-pareja.

construir-pareja.
    move 0 to juntables-n
    move 1 to arbol
    move 0 to long-desde
    move num-literales to long-cuantas
    perform construir-codigo
    move 2 to arbol
    move num-literales to long-desde
    move num-distancias to long-cuantas
    perform construir-codigo
    perform juntar-largo varying num from 1 by 1 until num > juntables-n.

*> Detras del codigo de un largo puede venir cualquier distancia.
juntar-largo.
    move ju-codigo(num) to codigo
    add 1 to codigo
    move ju-bits(num) to largo
    move potencia-corta(largo + 1) to peso
    move bits-rapidos to sobran
    subtract largo from sobran
    move 1 to indice
    perform until codigo > 2048
        set address of otra to address of rapida(2 indice)
        if ot-extra < es-literal
            set suma-p to address of en-nada(ot-bits - ot-extra + 1)
            if suma <= sobran
                set address of cual to address of rapida(1 codigo)
                move rapida(2 indice) to rapida(1 codigo)
                add largo to cu-bits
                move ju-copia(num) to cu-copia-texto
            end-if
        end-if
        add peso to codigo
        add 1 to indice
    end-perform.

arboles-dinamicos.
    move 0 to hay-fijos
    move 5 to bits-pedidos
    perform leer-bits
    compute num-literales = valor + 257
    perform leer-bits
    compute num-distancias = valor + 1
    move 4 to bits-pedidos
    perform leer-bits
    compute num-codigos = valor + 4
    if num-literales > 286 or num-distancias > 30
        move 1 to estado
        perform terminar
    end-if
    move low-values to longitudes
    move 3 to bits-pedidos
    perform varying num from 1 by 1 until num > num-codigos
        perform leer-bits
        move valor to longitud(orden-dig(num) + 1)
    end-perform
    move 1 to arbol
    move 0 to long-desde
    move 19 to long-cuantas
    move 1 to sin-rapida
    perform construir-codigo
    move 0 to sin-rapida

    compute total-longitudes = num-literales + num-distancias
    move 0 to num
    perform until num >= total-longitudes
        perform leer-simbolo
        if simbolo < 16
            add 1 to num
            move simbolo to longitud(num)
        else
            perform repetir-longitud
        end-if
    end-perform
    if longitud(257) = 0
        move 1 to estado
        perform terminar
    end-if
    perform construir-pareja.

repetir-longitud.
    move 0 to valor-b
    evaluate simbolo
        when 16
            if num = 0
                move 1 to estado
                perform terminar
            end-if
            move longitud(num) to valor-b
            move 2 to bits-pedidos
            perform leer-bits
            compute repeticion = valor + 3
        when 17
            move 3 to bits-pedidos
            perform leer-bits
            compute repeticion = valor + 3
        when other
            move 7 to bits-pedidos
            perform leer-bits
            compute repeticion = valor + 11
    end-evaluate
    if num + repeticion > total-longitudes
        move 1 to estado
        perform terminar
    end-if
    perform repeticion times
        add 1 to num
        move valor-b to longitud(num)
    end-perform.

*> --------------------------------------------------------------- Bloques
bloque-guardado.
    if bit-resto > 0
        move 0 to bit-resto
        add 1 to entrada
    end-if
    move 16 to bits-pedidos
    perform leer-bits
    move valor to copia
    perform leer-bits
    if copia + valor not = 65535
        move 1 to estado
        perform terminar
    end-if
    if entrada + copia - 1 > tope-entrada
        move 2 to estado
        perform terminar
    end-if
    if salida + copia - 1 > tope-salida
        move 3 to estado
        perform terminar
    end-if
    if ancho = 1
        perform copia times
            move entrada-byte(entrada) to simbolo
            move simbolo-dos to zona-dos(salida)
            add 1 to entrada
            add 1 to salida
        end-perform
        exit paragraph
    end-if
    if copia > 0
        move entrada-texto(entrada:copia)
            to zona-texto(salida:copia)
        add copia to entrada
        add copia to salida
    end-if.

*> Lejos de los bordes va el bucle rapido. Lo que no entiende, y lo que queda
*> cerca de ellos, se lee simbolo a simbolo.
bloque-comprimido.
    move 0 to fin-bloque
    perform until fin-bloque = 1 or salida >= meta
        if entrada < seguro-entrada and salida < seguro-salida
            if ancho = 1
                perform bucle-ancho
            else
                perform bucle-rapido
            end-if
        end-if
        if fin-bloque = 0
            perform un-simbolo
        end-if
    end-perform.

un-simbolo.
    move 1 to arbol
    perform leer-simbolo
    evaluate true
        when simbolo < 256
            if salida > tope-salida
                move 3 to estado
                perform terminar
            end-if
            if ancho = 1
                move simbolo-dos to zona-dos(salida)
            else
                move simbolo-octeto to zona-car(salida)
            end-if
            add 1 to salida
        when simbolo = 256
            move 1 to fin-bloque
        when other
            perform copiar-anterior
    end-evaluate.

*> Cada vuelta lee 64 bits y saca de ellos dos simbolos. Los bits que siguen a
*> un codigo se separan con dos productos: el primero tira los de arriba y el
*> segundo deja en prod-alto solo los pedidos.
bucle-rapido.
    copy "inflar-bucle.cpy" replacing ==sitio== by ==zona-car==
        ==lo-que-vale== by ==cu-octeto==
        ==traer-dieciseis== by ==move de-dieciseis to dieciseis==.
    continue.

*> Igual, con dos octetos por cada uno. Los ocho primeros van delante por si
*> la copia se pisa.
bucle-ancho.
    copy "inflar-bucle.cpy" replacing ==sitio== by ==zona-dos==
        ==lo-que-vale== by ==cu-base-texto==
        ==traer-dieciseis== by ==perform traer-en-dos-veces==.
    continue.

traer-en-dos-veces.
    move de-dieciseis to dieciseis
    if cu-copia > 8
        set address of de-dieciseis to address of zona-dos(suma + 8)
        set address of dieciseis to address of zona-dos(salida + 8)
        move de-dieciseis to dieciseis
    end-if.

*> Final de bloque, codigos lentos y largos sueltos. cu-extra sigue diciendo
*> cual de los tres era.
simbolo-raro.
    evaluate cu-extra
        when es-largo
            move 0 to copia
            add cu-base to copia
            add cu-bits to bit-resto
            set prod-p to address of
                en-nada(prod-alto * potencia(33 - cu-bits) + 1)
            set prod-p to address of
                en-nada(prod-bajo * potencia(cu-copia + 1) + 1)
            add prod-alto to copia
            perform avanzar-entrada
            perform leer-distancia
            move salida to origen
            subtract distancia from origen
            if origen < primera-salida
                move 1 to estado
                perform terminar
            end-if
            perform copiar-tramo
        when es-final
            move 1 to fin-bloque
            add cu-bits to bit-resto
            perform avanzar-entrada
        when other
            perform avanzar-entrada
    end-evaluate.

avanzar-entrada.
    set suma-p to address of en-nada(bit-resto / 8 + 1)
    add suma to entrada
    set suma-p to address of en-nada(bit-resto - suma * 8 + 1)
    move suma to bit-resto.

copiar-anterior.
    subtract 256 from simbolo
    if simbolo > 29
        move 1 to estado
        perform terminar
    end-if
    move base-largo(simbolo) to copia
    if extra-largo(simbolo) > 0
        move extra-largo(simbolo) to bits-pedidos
        perform leer-bits
        add valor to copia
    end-if
    perform leer-distancia
    move salida to origen
    subtract distancia from origen
    if origen < primera-salida
        move 1 to estado
        perform terminar
    end-if
    if salida + copia - 1 > tope-salida
        move 3 to estado
        perform terminar
    end-if
    perform copiar-tramo.

leer-distancia.
    move 2 to arbol
    perform leer-simbolo
    add 1 to simbolo
    if simbolo > 30
        move 1 to estado
        perform terminar
    end-if
    move base-dist(simbolo) to distancia
    if extra-dist(simbolo) > 0
        move extra-dist(simbolo) to bits-pedidos
        perform leer-bits
        add valor to distancia
    end-if.

copia-delicada.
    move 0 to copia
    add cu-copia to copia
    move salida to origen
    subtract distancia from origen
    if origen < primera-salida
        move 1 to estado
        perform terminar
    end-if
    perform copiar-tramo.

copiar-tramo.
    if ancho = 1
        perform copiar-tramo-ancho
        exit paragraph
    end-if
    if copia < 12
        perform copia times
            move zona-car(origen) to zona-car(salida)
            add 1 to origen
            add 1 to salida
        end-perform
        exit paragraph
    end-if
*>  Si se solapan, cada vuelta copia el doble que la anterior.
    move distancia to trozo
    perform until copia = 0
        if trozo > copia
            move copia to trozo
        end-if
        move zona-texto(origen:trozo) to zona-texto(salida:trozo)
        add trozo to salida
        subtract trozo from copia
        add trozo to trozo
    end-perform.

copiar-tramo-ancho.
    if copia < 8
        perform copia times
            move zona-dos(origen) to zona-dos(salida)
            add 1 to origen
            add 1 to salida
        end-perform
        exit paragraph
    end-if
    move distancia to trozo
    perform until copia = 0
        if trozo > copia
            move copia to trozo
        end-if
        move zona-texto(origen * 2 - 1:trozo * 2)
            to zona-texto(salida * 2 - 1:trozo * 2)
        add trozo to salida
        subtract trozo from copia
        add trozo to trozo
    end-perform.

end program inflar.

*> Descompresor zlib/deflate (RFC 1950 y 1951) escrito en COBOL.
*> Lee zona(ent-ini..ent-fin) y escribe desde zona(sal-ini) hasta sal-max.
*> Devuelve en sal-fin el ultimo byte escrito.
*> estado: 0 bien, 1 datos danados, 2 datos cortados, 3 salida demasiado grande.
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
    05 potencia             binary-long occurs 16.
*> Producto de 64 bits con subindices: se explica en datos.cpy.
01  nada                    based.
    05 en-nada              pic x occurs 268435456.
01  nulo                    binary-double value 0.
01  nulo-p redefines nulo   usage pointer.

*> Dos arboles binarios. Cada nodo ocupa dos casillas: rama 0 y rama 1.
*> Positivo: siguiente nodo. Negativo: -(simbolo + 1). Cero: codigo invalido.
01  arboles.
    05 hijo                 binary-long occurs 20000.
78  raiz-literal            value 1.
78  raiz-distancia          value 10001.
*> Donde se llega con los 10 bits siguientes, y cuantos se gastan de verdad.
01  atajos.
    05 un-atajo             occurs 2.
       10 atajo-nodo        binary-long occurs 1024.
       10 atajo-largo       binary-long occurs 1024.
01  arbol                   binary-long.
01  atajo-n                 binary-long.
01  atajo-i                 binary-long.
01  atajo-j                 binary-long.
01  profundo                binary-long.
01  hay-fijos               binary-long.

01  longitudes.
    05 longitud             binary-long occurs 340.
01  cuentas.
    05 cuenta               binary-long occurs 15.
01  codigo-actual.
    05 codigo-bit           binary-long occurs 15.
01  codigo-lleno            binary-long.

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
01  nodo                    binary-long.
01  casilla                 binary-long.
01  simbolo                 binary-long.
01  redefines simbolo.
    05 simbolo-octeto       pic x.
01  raiz                    binary-long.
01  siguiente               binary-long.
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
01  puesto                  binary-long.
01  num                     binary-long.

linkage section.
01  zona.
    05 zona-byte            binary-char unsigned occurs 268435456.
01  redefines zona.
    05 zona-texto           pic x(268435456).
01  redefines zona.
    05 zona-car             pic x occurs 268435456.
01  ent-ini                 binary-double.
01  ent-fin                 binary-double.
01  sal-ini                 binary-double.
01  sal-max                 binary-double.
01  sal-fin                 binary-double.
01  estado                  binary-long.

procedure division using zona ent-ini ent-fin sal-ini sal-max sal-fin estado.
principal.
    if preparado = 0
        perform preparar-tablas
    end-if
    move 0 to estado
    move ent-ini to entrada
    move sal-ini to salida
    move ent-fin to tope-entrada
    move sal-max to tope-salida
    move 0 to hay-fijos
    compute sal-fin = sal-ini - 1
    perform leer-cabecera
    move 0 to bit-resto
    move 0 to ultimo
    perform until ultimo = 1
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
                perform bloque-comprimido
            when 2
                perform arboles-dinamicos
                perform bloque-comprimido
            when other
                move 1 to estado
                perform terminar
        end-evaluate
    end-perform
    perform terminar.

terminar.
    compute sal-fin = salida - 1
    goback.

preparar-tablas.
    perform varying num from 1 by 1 until num > 256
        compute valor = num - 1
        perform varying puesto from 1 by 1 until puesto > 8
            divide valor by 2 giving valor remainder bit-de(num puesto)
        end-perform
        move 0 to valor
        move 1 to valor-b
        perform varying puesto from 1 by 1 until puesto > 8
            if bit-de(num puesto) = 1
                add valor-b to valor
            end-if
            add valor-b to valor-b
            move valor to bajo-de(num puesto)
            compute alto-de(num puesto) = valor * 256
        end-perform
    end-perform
    set address of nada to nulo-p
    move 1 to valor
    perform varying num from 1 by 1 until num > 16
        move valor to potencia(num)
        add valor to valor
    end-perform
    perform varying num from 1 by 1 until num > 29
        move base-largo-dig(num) to base-largo(num)
        move extra-largo-dig(num) to extra-largo(num)
    end-perform
    perform varying num from 1 by 1 until num > 30
        move base-dist-dig(num) to base-dist(num)
        move extra-dist-dig(num) to extra-dist(num)
    end-perform
    move 1 to preparado.

leer-cabecera.
    if ent-fin - ent-ini < 2
        move 2 to estado
        perform terminar
    end-if
    compute valor = zona-byte(entrada) * 256 + zona-byte(entrada + 1)
    if function mod(zona-byte(entrada) 16) not = 8
            or function mod(valor 31) not = 0
            or zona-byte(entrada) >= 128
            or bit-de(zona-byte(entrada + 1) + 1 6) = 1
        move 1 to estado
        perform terminar
    end-if
    add 2 to entrada.

*> ------------------------------------------------------------------ Bits
mirar-bits.
    move zona-car(entrada) to bit-crudo(1)
    move zona-car(entrada + 1) to bit-crudo(2)
    move zona-car(entrada + 2) to bit-crudo(3)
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

leer-simbolo.
    perform mirar-bits
    move alto-de(vista-alta + 1 2) to atajo-i
    add vista-baja to atajo-i
    move atajo-nodo(arbol atajo-i + 1) to nodo
    move atajo-largo(arbol atajo-i + 1) to bits-pedidos
    perform until nodo <= 0
        move nodo to casilla
        add bit-de(vista-alta + 1 bits-pedidos - 7) to casilla
        move hijo(casilla) to nodo
        add 1 to bits-pedidos
    end-perform
    if nodo = 0
        move 1 to estado
        perform terminar
    end-if
    perform gastar-bits
    move -1 to simbolo
    subtract nodo from simbolo.

*> --------------------------------------------------------------- Arboles
*> Atajos del arbol de raiz: se baja un nivel cada vez, copiando lo ya hecho.
preparar-atajos.
    move raiz to atajo-nodo(arbol 1)
    move 0 to atajo-largo(arbol 1)
    move 1 to atajo-n
    perform varying profundo from 1 by 1 until profundo > 10
        move atajo-n to atajo-j
        perform varying atajo-i from 1 by 1 until atajo-i > atajo-n
            add 1 to atajo-j
            move atajo-nodo(arbol atajo-i) to nodo
            if nodo > 0
                move hijo(nodo) to atajo-nodo(arbol atajo-i)
                move hijo(nodo + 1) to atajo-nodo(arbol atajo-j)
                move profundo to atajo-largo(arbol atajo-i)
                move profundo to atajo-largo(arbol atajo-j)
            else
                move nodo to atajo-nodo(arbol atajo-j)
                move atajo-largo(arbol atajo-i) to atajo-largo(arbol atajo-j)
            end-if
        end-perform
        add atajo-n to atajo-n
    end-perform.

*> Reparte codigos canonicos: por largo y, dentro de cada largo, por simbolo.
construir-arbol.
    initialize cuentas codigo-actual
    move raiz to siguiente
    move 0 to hijo(raiz) hijo(raiz + 1) codigo-lleno
    perform varying num from 1 by 1 until num > long-cuantas
        move longitud(long-desde + num) to largo
        if largo > 0
            add 1 to cuenta(largo)
        end-if
    end-perform
    perform varying largo from 1 by 1 until largo > 15
        if cuenta(largo) > 0
            perform varying num from 1 by 1 until num > long-cuantas
                if longitud(long-desde + num) = largo
                    perform colgar-simbolo
                end-if
            end-perform
        end-if
    end-perform
    perform preparar-atajos.

colgar-simbolo.
    if codigo-lleno = 1
        move 1 to estado
        perform terminar
    end-if
    move raiz to nodo
    perform varying puesto from 1 by 1 until puesto >= largo
        move nodo to casilla
        add codigo-bit(puesto) to casilla
        if hijo(casilla) = 0
            add 2 to siguiente
            move siguiente to hijo(casilla)
            move 0 to hijo(siguiente) hijo(siguiente + 1)
        end-if
        move hijo(casilla) to nodo
    end-perform
    move nodo to casilla
    add codigo-bit(largo) to casilla
    compute hijo(casilla) = - num
    move largo to puesto
    perform until puesto = 0
        if codigo-bit(puesto) = 0
            move 1 to codigo-bit(puesto)
            exit perform
        end-if
        move 0 to codigo-bit(puesto)
        subtract 1 from puesto
    end-perform
    if puesto = 0
        move 1 to codigo-lleno
    end-if.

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
    move 1 to arbol
    move raiz-literal to raiz
    move 0 to long-desde
    move num-literales to long-cuantas
    perform construir-arbol
    move 2 to arbol
    move raiz-distancia to raiz
    move num-literales to long-desde
    move num-distancias to long-cuantas
    perform construir-arbol.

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
    initialize longitudes
    move 3 to bits-pedidos
    perform varying num from 1 by 1 until num > num-codigos
        perform leer-bits
        move valor to longitud(orden-dig(num) + 1)
    end-perform
    move 1 to arbol
    move raiz-literal to raiz
    move 0 to long-desde
    move 19 to long-cuantas
    perform construir-arbol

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
    if copia > 0
        move zona-texto(entrada:copia) to zona-texto(salida:copia)
        add copia to entrada
        add copia to salida
    end-if.

bloque-comprimido.
    perform forever
        move 1 to arbol
        perform leer-simbolo
        if simbolo < 256
            if salida > tope-salida
                move 3 to estado
                perform terminar
            end-if
            move simbolo-octeto to zona-car(salida)
            add 1 to salida
        else
            if simbolo = 256
                exit perform
            end-if
            perform copiar-anterior
        end-if
    end-perform.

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
    end-if
    move salida to origen
    subtract distancia from origen
    if origen < sal-ini
        move 1 to estado
        perform terminar
    end-if
    if salida + copia - 1 > tope-salida
        move 3 to estado
        perform terminar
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

end program inflar.

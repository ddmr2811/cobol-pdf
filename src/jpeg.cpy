*> ================================================================= JPEG
*> Entra datos-ini..datos-fin. Deja un plano por componente en la zona y
*> sus medidas en jp-comp. Si la imagen se va a ver pequena (img-tw por
*> img-th), cada bloque de 8 x 8 se calcula ya reducido a 4, 2 o 1.
descodificar-jpeg.
    move 0 to jp-mal jp-nc jp-progresivo jp-intervalo
    move -1 to jp-transforma
    if jp-hay-tablas = 0
        move 1 to jp-hay-tablas
        perform varying jp-i from 1 by 1 until jp-i > 64
            move zz(jp-i) to zn(jp-i)
        end-perform
    end-if
    move datos-ini to jp-p
    move datos-fin to jp-fin
    perform until jp-p >= jp-fin or jp-mal = 1
        if doc-byte(jp-p) not = 255
            add 1 to jp-p
        else
            move doc-byte(jp-p + 1) to jp-marca
            evaluate true
                when jp-marca = 255
                    add 1 to jp-p
                when jp-marca < 2
                when jp-marca > 207 and jp-marca < 217
                    add 2 to jp-p
                when jp-marca = 217
                    exit perform
                when other
                    perform leer-segmento-jpeg
            end-evaluate
        end-if
    end-perform
    if jp-nc = 0
        move 1 to jp-mal
    end-if
    if jp-mal = 1
        move "imagen JPEG no admitida" to fallo-detalle
        perform avisar
        exit paragraph
    end-if
    if jp-progresivo = 1
        perform montar-progresivo
    end-if.

leer-segmento-jpeg.
    add 2 to jp-p
    compute jp-sig = jp-p + doc-byte(jp-p) * 256 + doc-byte(jp-p + 1)
    add 2 to jp-p
    evaluate jp-marca
        when 192
        when 193
        when 194
            perform leer-cuadro-jpeg
        when 196
            perform leer-huffman
        when 219
            perform leer-cuantizacion
        when 221
            compute jp-intervalo = doc-byte(jp-p) * 256 + doc-byte(jp-p + 1)
        when 238
            if doc(jp-p:5) = "Adobe"
                move doc-byte(jp-p + 11) to jp-transforma
            end-if
        when 218
            if jp-nc = 0
                move 1 to jp-mal
            else
                perform hacer-barrido
            end-if
        when 195
        when 197 thru 203
        when 205 thru 207
            move 1 to jp-mal
    end-evaluate
    move jp-sig to jp-p.

leer-cuantizacion.
    perform until jp-p >= jp-sig
        move doc-byte(jp-p) to jp-j
        add 1 to jp-p
        move 0 to jp-k
        if jp-j > 15
            move 1 to jp-k
            subtract 16 from jp-j
        end-if
        if jp-j > 3
            move 1 to jp-mal
            exit perform
        end-if
        perform varying jp-i from 1 by 1 until jp-i > 64
            if jp-k = 1
                compute cq(jp-j + 1 jp-i) = (doc-byte(jp-p) * 256
                    + doc-byte(jp-p + 1)) * 32
                add 2 to jp-p
            else
                compute cq(jp-j + 1 jp-i) = doc-byte(jp-p) * 32
                add 1 to jp-p
            end-if
        end-perform
    end-perform.

*> Cada codigo de l bits ocupa 2 ** (16 - l) casillas seguidas.
leer-huffman.
    perform until jp-p >= jp-sig
        move doc-byte(jp-p) to jp-j
        add 1 to jp-p
        evaluate true
            when jp-j < 4
                compute ht = jp-j + 1
            when jp-j > 15 and jp-j < 20
                compute ht = jp-j - 11
            when other
                move 1 to jp-mal
                exit perform
        end-evaluate
        perform varying jp-i from 1 by 1 until jp-i > 16
            move doc-byte(jp-p) to ht-cuenta(jp-i)
            add 1 to jp-p
        end-perform
        move low-values to ht-tabla(ht)
        move 1 to ht-lugar
        perform varying ht-largo-codigo from 1 by 1
                until ht-largo-codigo > 16
            move ht-cuenta(ht-largo-codigo) to jp-i
            perform jp-i times
                move doc-byte(jp-p) to ht-valor
                add 1 to jp-p
                divide ht-valor by 16 giving jb-salto remainder jb-s
                move pot-dos(17 - ht-largo-codigo) to jp-k
                if ht-lugar + jp-k > 65537
                    move 0 to jp-k
                end-if
                if jp-k > 0
                    move ht-largo-codigo to ht-largo(ht ht-lugar)
                    move jb-salto to ht-salto(ht ht-lugar)
                    move jb-s to ht-talla(ht ht-lugar)
                    perform llenar-casillas
                    add jp-k to ht-lugar
                end-if
            end-perform
        end-perform
    end-perform.

*> Repite la casilla ht-lugar hasta jp-k, que es potencia de dos.
llenar-casillas.
    move 1 to ht-hechas
    perform until ht-hechas >= jp-k
        compute ht-octetos = ht-hechas * 3
        move ht-entrada(ht ht-lugar)(1:ht-octetos)
            to ht-entrada(ht ht-lugar + ht-hechas)(1:ht-octetos)
        add ht-hechas to ht-hechas
    end-perform.

*> Medidas de la imagen y sitio para sus planos.
leer-cuadro-jpeg.
    if jp-nc > 0 or doc-byte(jp-p) not = 8
        move 1 to jp-mal
        exit paragraph
    end-if
    if jp-marca = 194
        move 1 to jp-progresivo
    end-if
    compute jp-h = doc-byte(jp-p + 1) * 256 + doc-byte(jp-p + 2)
    compute jp-w = doc-byte(jp-p + 3) * 256 + doc-byte(jp-p + 4)
    if ima-h > 0 and (jp-h = 0 or jp-h > ima-h * 4)
        move ima-h to jp-h
    end-if
    move doc-byte(jp-p + 5) to jp-nc
    add 6 to jp-p
    if jp-w = 0 or jp-h = 0 or jp-nc = 0 or jp-nc = 2 or jp-nc > 4
        move 1 to jp-mal
        exit paragraph
    end-if
    move 1 to jp-hmax jp-vmax
    move spaces to jp-letras
    perform varying jp-c from 1 by 1 until jp-c > jp-nc
        move doc-byte(jp-p) to jc-id(jp-c)
        if jp-c < 4
            move doc(jp-p:1) to jp-letras(jp-c:1)
        end-if
        divide doc-byte(jp-p + 1) by 16 giving jc-h(jp-c)
            remainder jc-v(jp-c)
        compute jc-tq(jp-c) = doc-byte(jp-p + 2) + 1
        add 3 to jp-p
        if jc-h(jp-c) < 1 or jc-h(jp-c) > 4 or jc-v(jp-c) < 1
                or jc-v(jp-c) > 4 or jc-tq(jp-c) > 4
            move 1 to jp-mal
            exit paragraph
        end-if
        if jc-h(jp-c) > jp-hmax
            move jc-h(jp-c) to jp-hmax
        end-if
        if jc-v(jp-c) > jp-vmax
            move jc-v(jp-c) to jp-vmax
        end-if
    end-perform
    move 8 to jp-n
    perform until jp-n = 1
        compute jp-i = jp-w * jp-n / 2
        compute jp-j = jp-h * jp-n / 2
        if jp-i < img-tw * 8 or jp-j < img-th * 8
            exit perform
        end-if
        divide 2 into jp-n
    end-perform
    compute jp-mcux = (jp-w + 8 * jp-hmax - 1) / (8 * jp-hmax)
    compute jp-mcuy = (jp-h + 8 * jp-vmax - 1) / (8 * jp-vmax)
    perform preparar-salida
    move 0 to jp-total
    perform varying jp-c from 1 by 1 until jp-c > jp-nc
        compute jc-bw(jp-c) = jp-mcux * jc-h(jp-c)
        compute jc-bh(jp-c) = jp-mcuy * jc-v(jp-c)
        compute jp-i = (jp-w * jc-h(jp-c) + jp-hmax - 1) / jp-hmax
        compute jp-j = (jp-h * jc-v(jp-c) + jp-vmax - 1) / jp-vmax
        compute jc-cols(jp-c) = (jp-i + 7) / 8
        compute jc-rows(jp-c) = (jp-j + 7) / 8
        compute jc-w(jp-c) = (jp-i * jp-n + 7) / 8
        compute jc-alto(jp-c) = (jp-j * jp-n + 7) / 8
        compute jc-fila(jp-c) = jc-bw(jp-c) * jp-n
        move salida-pos to jc-ini(jp-c)
        move jp-total to jc-coef(jp-c)
        compute jp-total = jp-total + jc-bw(jp-c) * jc-bh(jp-c) * 64
        compute salida-pos = salida-pos
            + jc-fila(jp-c) * jc-bh(jp-c) * jp-n
    end-perform
    if salida-pos > salida-max - 1000000
            or jp-progresivo = 1 and jp-total > 133000000
        move 1 to jp-mal
        exit paragraph
    end-if
    compute punto = salida-pos - salida-ini
    move all x"80" to doc(salida-ini:punto)
    compute zona-fin = salida-pos - 1
    if jp-progresivo = 1
        perform reservar-coeficientes
    end-if.

reservar-coeficientes.
    if jp-reservado > 0
        set puntero to address of coeficientes
        call "free" using by value puntero
    end-if
    compute jp-reservado = jp-total * 2
    call "calloc" using by value jp-reservado uno-largo returning puntero
    set address of coeficientes to puntero.

*> ------------------------------------------------------------- Barridos
hacer-barrido.
    move doc-byte(jp-p) to ba-n
    add 1 to jp-p
    if ba-n < 1 or ba-n > 4
        move 1 to jp-mal
        exit paragraph
    end-if
    perform varying ba-i from 1 by 1 until ba-i > ba-n
        move 0 to ba-c(ba-i)
        perform varying jp-c from 1 by 1 until jp-c > jp-nc
            if jc-id(jp-c) = doc-byte(jp-p)
                move jp-c to ba-c(ba-i)
                divide doc-byte(jp-p + 1) by 16 giving jc-td(jp-c)
                    remainder jc-ta(jp-c)
                add 1 to jc-td(jp-c)
                add 5 to jc-ta(jp-c)
                if jc-td(jp-c) > 4 or jc-ta(jp-c) > 8
                    move 1 to jp-mal
                end-if
            end-if
        end-perform
        add 2 to jp-p
        if ba-c(ba-i) = 0
            move 1 to jp-mal
        end-if
    end-perform
    move doc-byte(jp-p) to ba-ss
    move doc-byte(jp-p + 1) to ba-se
    divide doc-byte(jp-p + 2) by 16 giving ba-ah remainder ba-al
    if jp-mal = 1 or ba-ss > 63 or ba-se > 63 or ba-al > 13
        move 1 to jp-mal
        exit paragraph
    end-if
    add 1 to ba-ss
    add 1 to ba-se
    move pot-dos(ba-al + 1) to ba-suma
    move zona-fin to ba-guarda
    perform limpiar-tramos
    if ba-n = 1
        move ba-c(1) to jp-c
        move jc-cols(jp-c) to ba-cols
        move jc-rows(jp-c) to ba-rows
    else
        move jp-mcux to ba-cols
        move jp-mcuy to ba-rows
    end-if
    move 0 to ba-tramo
    perform abrir-tramo
    move 0 to ba-y
    perform until ba-y >= ba-rows
        move 0 to ba-x
        perform until ba-x >= ba-cols
            if jp-intervalo > 0 and ba-cuenta = jp-intervalo
                perform abrir-tramo
                if ba-tramo > ba-tramos-n
                    move ba-rows to ba-y
                    exit perform
                end-if
            end-if
            if ba-n = 1
                move ba-x to ba-bx
                move ba-y to ba-by
                perform hacer-bloque
            else
                perform hacer-grupo-de-bloques
            end-if
            add 1 to ba-cuenta
            add 1 to ba-x
        end-perform
        add 1 to ba-y
    end-perform
    move ba-guarda to zona-fin.

hacer-grupo-de-bloques.
    perform varying ba-i from 1 by 1 until ba-i > ba-n
        move ba-c(ba-i) to jp-c
        perform varying ba-v from 0 by 1 until ba-v >= jc-v(jp-c)
            perform varying ba-h from 0 by 1 until ba-h >= jc-h(jp-c)
                compute ba-bx = ba-x * jc-h(jp-c) + ba-h
                compute ba-by = ba-y * jc-v(jp-c) + ba-v
                perform hacer-bloque
            end-perform
        end-perform
    end-perform.

*> Quita los ceros de relleno tras FF y apunta donde empieza cada tramo.
limpiar-tramos.
    perform preparar-salida
    move 1 to ba-tramos-n
    move salida-pos to ba-tramo-ini(1)
    move jp-sig to jp-p
    perform until jp-p > jp-fin or salida-pos > salida-max
        if doc-byte(jp-p) not = 255
            move doc-byte(jp-p) to doc-byte(salida-pos)
            add 1 to salida-pos
            add 1 to jp-p
        else
            move doc-byte(jp-p + 1) to jp-j
            evaluate true
                when jp-j = 0
                    move x"FF" to doc(salida-pos:1)
                    add 1 to salida-pos
                    add 2 to jp-p
                when jp-j = 255
                    add 1 to jp-p
                when jp-j > 207 and jp-j < 216
                    add 2 to jp-p
                    if jp-intervalo > 0 and ba-tramos-n < 300000
                        move low-values to doc(salida-pos:8)
                        add 8 to salida-pos
                        add 1 to ba-tramos-n
                        move salida-pos to ba-tramo-ini(ba-tramos-n)
                    end-if
                when other
                    exit perform
            end-evaluate
        end-if
    end-perform
    move jp-p to jp-sig
    move salida-pos to jb-tope
    move low-values to doc(salida-pos:200)
    compute zona-fin = salida-pos + 200.

abrir-tramo.
    add 1 to ba-tramo
    if ba-tramo <= ba-tramos-n
        move ba-tramo-ini(ba-tramo) to jb-p
    end-if
    move 0 to jb-off ba-cuenta ba-eob
    move 0 to jc-pred(1) jc-pred(2) jc-pred(3) jc-pred(4).

*> ----------------------------------------------------------------- Bits
*> jb-16 queda con los 16 bits siguientes.
mirar-bits.
    move 0 to jb-ventana
    move doc(jb-p:1) to jb-4
    move doc(jb-p + 1:1) to jb-3
    move doc(jb-p + 2:1) to jb-2
    if jb-off > 0
        set jb-ventana-p to address of
            en-nada(jb-ventana * pot-dos(jb-off + 1) + 1)
    end-if.

avanzar-bits.
    perform until jb-off < 8
        subtract 8 from jb-off
        add 1 to jb-p
    end-perform.

*> Simbolo de la tabla ht: jb-salto (4 bits altos) y jb-s (4 bajos).
leer-simbolo.
    perform mirar-bits
    move 1 to jb-indice
    add jb-16 to jb-indice
    move ht-largo(ht jb-indice) to jb-largo
    move ht-salto(ht jb-indice) to jb-salto
    move ht-talla(ht jb-indice) to jb-s
    if jb-largo = 0
        move 16 to jb-largo
    end-if
    add jb-largo to jb-off
    perform avanzar-bits.

*> Los jb-s bits siguientes, sin signo.
leer-bits.
    if jb-s = 0
        move 0 to jb-valor
    else
        perform mirar-bits
        compute jb-producto = jb-16 * pot-dos(jb-s + 1)
        move jb-alto to jb-valor
        add jb-s to jb-off
        perform avanzar-bits
    end-if.

leer-con-signo.
    perform leer-bits
    if jb-s > 0
        if jb-valor < pot-dos(jb-s)
            subtract pot-dos(jb-s + 1) from jb-valor
            add 1 to jb-valor
        end-if
    end-if.

*> --------------------------------------------------------------- Bloques
hacer-bloque.
    if jb-p > jb-tope
        move jb-tope to jb-p
        if jp-progresivo = 0
            exit paragraph
        end-if
    end-if
    if jp-progresivo = 0
        perform leer-bloque-base
        perform poner-bloque
        exit paragraph
    end-if
    compute jp-cb = jc-coef(jp-c) + (ba-by * jc-bw(jp-c) + ba-bx) * 64
    evaluate true
        when ba-ss = 1 and ba-ah = 0
            move jc-td(jp-c) to ht
            perform leer-simbolo
            perform leer-con-signo
            add jb-valor to jc-pred(jp-c)
            compute co(jp-cb + 1) = jc-pred(jp-c) * ba-suma
        when ba-ss = 1
            move 1 to jb-s
            perform leer-bits
            if jb-valor = 1
                add ba-suma to co(jp-cb + 1)
            end-if
        when ba-ah = 0
            perform primera-pasada-ac
        when other
            perform afinar-ac
    end-evaluate.

leer-bloque-base.
    move low-values to bloque
    move jc-td(jp-c) to ht
    perform leer-simbolo
    perform leer-con-signo
    add jb-valor to jc-pred(jp-c)
    compute bl(1) = jc-pred(jp-c) * cq(jc-tq(jp-c) 1)
    move 1 to bloque-ultimo
    move jc-ta(jp-c) to ht
    move 2 to jp-k
    perform until jp-k > 64
        perform leer-simbolo
        if jb-s = 0
            if jb-salto not = 15
                exit perform
            end-if
            add 16 to jp-k
        else
            add jb-salto to jp-k
            perform leer-con-signo
            if jp-k > 64
                exit perform
            end-if
            compute bl(zn(jp-k)) = jb-valor * cq(jc-tq(jp-c) jp-k)
            move jp-k to bloque-ultimo
            add 1 to jp-k
        end-if
    end-perform.

primera-pasada-ac.
    if ba-eob > 0
        subtract 1 from ba-eob
        exit paragraph
    end-if
    move jc-ta(jp-c) to ht
    move ba-ss to jp-k
    perform until jp-k > ba-se
        perform leer-simbolo
        if jb-s = 0
            if jb-salto < 15
                move jb-salto to jb-s ba-r
                perform leer-bits
                compute ba-eob = pot-dos(ba-r + 1) - 1 + jb-valor
                exit perform
            end-if
            add 16 to jp-k
        else
            add jb-salto to jp-k
            perform leer-con-signo
            if jp-k > 64
                exit perform
            end-if
            move jp-cb to jp-ca
            set jp-ca-p to address of en-nada(jp-ca + zn(jp-k) + 1)
            compute co(jp-ca) = jb-valor * ba-suma
            add 1 to jp-k
        end-if
    end-perform.

*> Un bit mas para los coeficientes ya conocidos y alguno nuevo.
afinar-ac.
    move ba-ss to jp-k
    if ba-eob = 0
        move jc-ta(jp-c) to ht
        perform until jp-k > ba-se
            perform leer-simbolo
            move jb-salto to ba-r
            move 0 to ba-nuevo
            if jb-s = 0
                if ba-r < 15
                    move ba-r to jb-s
                    perform leer-bits
                    compute ba-eob = pot-dos(ba-r + 1) + jb-valor
                    exit perform
                end-if
            else
                move 1 to jb-s
                perform leer-bits
                if jb-valor = 1
                    move ba-suma to ba-nuevo
                else
                    compute ba-nuevo = - ba-suma
                end-if
            end-if
            perform until jp-k > ba-se
                move jp-cb to jp-ca
                set jp-ca-p to address of en-nada(jp-ca + zn(jp-k) + 1)
                if co(jp-ca) not = 0
                    perform afinar-uno
                else
                    if ba-r = 0
                        if ba-nuevo not = 0
                            move ba-nuevo to co(jp-ca)
                        end-if
                        exit perform
                    end-if
                    subtract 1 from ba-r
                end-if
                add 1 to jp-k
            end-perform
            add 1 to jp-k
        end-perform
    end-if
    if ba-eob > 0
        perform until jp-k > ba-se
            move jp-cb to jp-ca
            set jp-ca-p to address of en-nada(jp-ca + zn(jp-k) + 1)
            if co(jp-ca) not = 0
                perform afinar-uno
            end-if
            add 1 to jp-k
        end-perform
        subtract 1 from ba-eob
    end-if.

afinar-uno.
    move 1 to jb-s
    perform leer-bits
    if jb-valor = 1
        if co(jp-ca) > 0
            add ba-suma to co(jp-ca)
        else
            subtract ba-suma from co(jp-ca)
        end-if
    end-if.

montar-progresivo.
    perform varying jp-c from 1 by 1 until jp-c > jp-nc
        perform varying ba-by from 0 by 1 until ba-by >= jc-bh(jp-c)
            perform varying ba-bx from 0 by 1 until ba-bx >= jc-bw(jp-c)
                compute jp-cb = jc-coef(jp-c)
                    + (ba-by * jc-bw(jp-c) + ba-bx) * 64
                move low-values to bloque
                move 1 to bloque-ultimo
                perform varying jp-k from 1 by 1 until jp-k > 64
                    move jp-cb to jp-ca
                    add zn(jp-k) to jp-ca
                    if co(jp-ca) not = 0
                        compute bl(zn(jp-k)) = co(jp-ca)
                            * cq(jc-tq(jp-c) jp-k)
                        move jp-k to bloque-ultimo
                    end-if
                end-perform
                perform poner-bloque
            end-perform
        end-perform
    end-perform.

*> ------------------------------------------- Transformada inversa entera
*> Entrada por 32, constantes por 65536. Primera pasada: baja 16 bits;
*> segunda: baja 24 (los 16, los 5 de la entrada y los 3 de dividir por 8).
poner-bloque.
    set id-destino-p to address of
        en-nada(jc-ini(jp-c) + (ba-by * jc-fila(jp-c) + ba-bx) * jp-n + 1)
    evaluate true
        when bloque-ultimo = 1 or jp-n = 1
            set en-p(1) to address of en-nada(bl(1) + 1)
            set sa-p(1) to address of
                en-nada(en(1) * 65536 + redondeo-final + 1)
            move sa-24(1) to id-valor
            perform acotar-muestra
            move id-octeto to id-ocho(1:1)
            move id-ocho(1:1) to id-ocho(2:1)
            move id-ocho(1:2) to id-ocho(3:2)
            move id-ocho(1:4) to id-ocho(5:4)
            perform jp-n times
                move id-ocho(1:jp-n) to doc(id-destino:jp-n)
                set id-destino-p to address of
                    en-nada(id-destino + jc-fila(jp-c) + 1)
            end-perform
        when jp-n = 8
            perform bloque-de-ocho
        when jp-n = 4
            perform bloque-de-cuatro
        when other
            perform bloque-de-dos
    end-evaluate.

acotar-muestra.
    if id-valor < 0
        move 0 to id-valor
    end-if
    if id-valor > 255
        move 255 to id-valor
    end-if.

bloque-de-ocho.
    move 32768 to id-redondeo
    perform varying id-i from 1 by 1 until id-i > 8
        if bl(id-i + 8) = 0 and bl(id-i + 16) = 0 and bl(id-i + 24) = 0
                and bl(id-i + 32) = 0 and bl(id-i + 40) = 0
                and bl(id-i + 48) = 0 and bl(id-i + 56) = 0
            move bl(id-i) to mbl(id-i) mbl(id-i + 8) mbl(id-i + 16)
                mbl(id-i + 24) mbl(id-i + 32) mbl(id-i + 40)
                mbl(id-i + 48) mbl(id-i + 56)
        else
            set en-p(1) to address of en-nada(bl(id-i) + 1)
            set en-p(2) to address of en-nada(bl(id-i + 8) + 1)
            set en-p(3) to address of en-nada(bl(id-i + 16) + 1)
            set en-p(4) to address of en-nada(bl(id-i + 24) + 1)
            set en-p(5) to address of en-nada(bl(id-i + 32) + 1)
            set en-p(6) to address of en-nada(bl(id-i + 40) + 1)
            set en-p(7) to address of en-nada(bl(id-i + 48) + 1)
            set en-p(8) to address of en-nada(bl(id-i + 56) + 1)
            perform transformar-ocho
            move sa-16(1) to mbl(id-i)
            move sa-16(2) to mbl(id-i + 8)
            move sa-16(3) to mbl(id-i + 16)
            move sa-16(4) to mbl(id-i + 24)
            move sa-16(5) to mbl(id-i + 32)
            move sa-16(6) to mbl(id-i + 40)
            move sa-16(7) to mbl(id-i + 48)
            move sa-16(8) to mbl(id-i + 56)
        end-if
    end-perform
    move redondeo-final to id-redondeo
    move 0 to id-i
    perform 8 times
        set en-p(1) to address of en-nada(mbl(id-i + 1) + 1)
        set en-p(2) to address of en-nada(mbl(id-i + 2) + 1)
        set en-p(3) to address of en-nada(mbl(id-i + 3) + 1)
        set en-p(4) to address of en-nada(mbl(id-i + 4) + 1)
        set en-p(5) to address of en-nada(mbl(id-i + 5) + 1)
        set en-p(6) to address of en-nada(mbl(id-i + 6) + 1)
        set en-p(7) to address of en-nada(mbl(id-i + 7) + 1)
        set en-p(8) to address of en-nada(mbl(id-i + 8) + 1)
        perform transformar-ocho
        move id-destino to id-q
        perform varying id-j from 1 by 1 until id-j > 8
            move sa-24(id-j) to id-valor
            if id-valor < 0
                move 0 to id-valor
            end-if
            if id-valor > 255
                move 255 to id-valor
            end-if
            move id-octeto to doc(id-q:1)
            add 1 to id-q
        end-perform
        set id-destino-p to address of en-nada(id-destino + jc-fila(jp-c) + 1)
        add 8 to id-i
    end-perform.

*> Algoritmo de Loeffler, Ligtenberg y Moschytz: 11 productos por linea.
transformar-ocho.
    set id-z1-p to address of en-nada((en(3) + en(7)) * 35468 + 1)
    set id-t2-p to address of en-nada(id-z1 - en(7) * 121095 + 1)
    set id-t3-p to address of en-nada(id-z1 + en(3) * 50159 + 1)
    set id-t0-p to address of
        en-nada((en(1) + en(5)) * 65536 + id-redondeo + 1)
    set id-t1-p to address of
        en-nada((en(1) - en(5)) * 65536 + id-redondeo + 1)
    set id-e0-p to address of en-nada(id-t0 + id-t3 + 1)
    set id-e3-p to address of en-nada(id-t0 - id-t3 + 1)
    set id-e1-p to address of en-nada(id-t1 + id-t2 + 1)
    set id-e2-p to address of en-nada(id-t1 - id-t2 + 1)
    if en(2) = 0 and en(4) = 0 and en(6) = 0 and en(8) = 0
        move id-e0 to sa(1) sa(8)
        move id-e1 to sa(2) sa(7)
        move id-e2 to sa(3) sa(6)
        move id-e3 to sa(4) sa(5)
        exit paragraph
    end-if
    set id-z1-p to address of en-nada(en(8) + en(2) + 1)
    set id-z2-p to address of en-nada(en(6) + en(4) + 1)
    set id-z3-p to address of en-nada(en(8) + en(4) + 1)
    set id-z4-p to address of en-nada(en(6) + en(2) + 1)
    set id-z5-p to address of en-nada((id-z3 + id-z4) * 77062 + 1)
    compute id-z1 = - id-z1 * 58981
    compute id-z2 = - id-z2 * 167963
    set id-z3-p to address of en-nada(id-z5 - id-z3 * 128553 + 1)
    set id-z4-p to address of en-nada(id-z5 - id-z4 * 25571 + 1)
    set id-t0-p to address of en-nada(en(8) * 19571 + id-z1 + id-z3 + 1)
    set id-t1-p to address of en-nada(en(6) * 134553 + id-z2 + id-z4 + 1)
    set id-t2-p to address of en-nada(en(4) * 201373 + id-z2 + id-z3 + 1)
    set id-t3-p to address of en-nada(en(2) * 98391 + id-z1 + id-z4 + 1)
    set sa-p(1) to address of en-nada(id-e0 + id-t3 + 1)
    set sa-p(8) to address of en-nada(id-e0 - id-t3 + 1)
    set sa-p(2) to address of en-nada(id-e1 + id-t2 + 1)
    set sa-p(7) to address of en-nada(id-e1 - id-t2 + 1)
    set sa-p(3) to address of en-nada(id-e2 + id-t1 + 1)
    set sa-p(6) to address of en-nada(id-e2 - id-t1 + 1)
    set sa-p(4) to address of en-nada(id-e3 + id-t0 + 1)
    set sa-p(5) to address of en-nada(id-e3 - id-t0 + 1).

*> A mitad de tamano bastan los 4 x 4 coeficientes de menor frecuencia.
bloque-de-cuatro.
    move 32768 to id-redondeo
    perform varying id-i from 1 by 1 until id-i > 4
        set en-p(1) to address of en-nada(bl(id-i) + 1)
        set en-p(2) to address of en-nada(bl(id-i + 8) + 1)
        set en-p(3) to address of en-nada(bl(id-i + 16) + 1)
        set en-p(4) to address of en-nada(bl(id-i + 24) + 1)
        perform transformar-cuatro
        move sa-16(1) to mbl(id-i)
        move sa-16(2) to mbl(id-i + 8)
        move sa-16(3) to mbl(id-i + 16)
        move sa-16(4) to mbl(id-i + 24)
    end-perform
    move redondeo-final to id-redondeo
    move 0 to id-i
    perform 4 times
        set en-p(1) to address of en-nada(mbl(id-i + 1) + 1)
        set en-p(2) to address of en-nada(mbl(id-i + 2) + 1)
        set en-p(3) to address of en-nada(mbl(id-i + 3) + 1)
        set en-p(4) to address of en-nada(mbl(id-i + 4) + 1)
        perform transformar-cuatro
        move id-destino to id-q
        perform varying id-j from 1 by 1 until id-j > 4
            move sa-24(id-j) to id-valor
            perform acotar-muestra
            move id-octeto to doc(id-q:1)
            add 1 to id-q
        end-perform
        set id-destino-p to address of en-nada(id-destino + jc-fila(jp-c) + 1)
        add 8 to id-i
    end-perform.

transformar-cuatro.
    set id-e0-p to address of
        en-nada((en(1) + en(3)) * 65536 + id-redondeo + 1)
    set id-e1-p to address of
        en-nada((en(1) - en(3)) * 65536 + id-redondeo + 1)
    set id-d0-p to address of en-nada(en(2) * 85627 + en(4) * 35468 + 1)
    set id-d1-p to address of en-nada(en(2) * 35468 - en(4) * 85627 + 1)
    set sa-p(1) to address of en-nada(id-e0 + id-d0 + 1)
    set sa-p(4) to address of en-nada(id-e0 - id-d0 + 1)
    set sa-p(2) to address of en-nada(id-e1 + id-d1 + 1)
    set sa-p(3) to address of en-nada(id-e1 - id-d1 + 1).

bloque-de-dos.
    compute sa(1) = (bl(1) + bl(2) + bl(9) + bl(10)) * 65536 + 2155872256
    compute sa(2) = (bl(1) - bl(2) + bl(9) - bl(10)) * 65536 + 2155872256
    compute sa(3) = (bl(1) + bl(2) - bl(9) - bl(10)) * 65536 + 2155872256
    compute sa(4) = (bl(1) - bl(2) - bl(9) + bl(10)) * 65536 + 2155872256
    perform varying id-j from 1 by 1 until id-j > 4
        move sa-24(id-j) to id-valor
        perform acotar-muestra
        move id-octeto to doc(id-destino:1)
        if id-j = 2
            compute id-destino = id-destino + jc-fila(jp-c) - 1
        else
            add 1 to id-destino
        end-if
    end-perform.

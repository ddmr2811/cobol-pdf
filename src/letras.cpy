*> ================================================= Contornos de letras
*> Entra fu y gid. Deja en letra el contorno, leido una sola vez.
preparar-contorno.
    if gid < 0 or gid > 65535
        move 0 to gid
    end-if
    move glifo-hecho(fu gid + 1) to letra
    if letra > 0
        exit paragraph
    end-if
    if hecha-n < 60000
        add 1 to hecha-n
    end-if
    move hecha-n to letra glifo-hecho(fu gid + 1)
    compute hecha-ini(letra) = contorno-n + 1
    if contorno-n < max-contorno - 100000
        move 0 to desvio-x desvio-y acento-nivel
        evaluate fu-tipo(fu)
            when 1
                perform cargar-letra-tt
            when 2
                perform cargar-letra-cff
            when 3
                perform cargar-letra-type1
        end-evaluate
    end-if
    move contorno-n to hecha-fin(letra)
    move 0 to hecha-caja(letra)
    move 0 to hecha-x0(letra) hecha-x1(letra) hecha-y0(letra)
        hecha-y1(letra)
    perform varying contorno-i from hecha-ini(letra) by 1
            until contorno-i > hecha-fin(letra)
        if con-x(contorno-i) < hecha-x0(letra)
            move con-x(contorno-i) to hecha-x0(letra)
        end-if
        if con-x(contorno-i) > hecha-x1(letra)
            move con-x(contorno-i) to hecha-x1(letra)
        end-if
        if con-y(contorno-i) < hecha-y0(letra)
            move con-y(contorno-i) to hecha-y0(letra)
        end-if
        if con-y(contorno-i) > hecha-y1(letra)
            move con-y(contorno-i) to hecha-y1(letra)
        end-if
    end-perform.

contorno-mover.
    if contorno-n < max-contorno
        add 1 to contorno-n
    end-if
    move 1 to con-op(contorno-n)
    move pluma-x to con-x(contorno-n)
    move pluma-y to con-y(contorno-n)
    add desvio-x to con-x(contorno-n)
    add desvio-y to con-y(contorno-n).

contorno-linea.
    perform contorno-mover
    move 2 to con-op(contorno-n).

*> ------------------------------------------------------------- TrueType
cargar-letra-tt.
    move 1 to tt-n
    move 0 to tt-pasos
    move gid to tt-gid(1)
    move 0 to tt-nivel(1)
    move 1000000000 to tt-m(1 1) tt-m(1 4)
    move 0 to tt-m(1 2) tt-m(1 3) tt-m(1 5) tt-m(1 6)
*>  Una letra hecha de tantas piezas es que se contiene a si misma.
    perform until tt-n = 0 or tt-pasos > 1000
        add 1 to tt-pasos
        move tt-uno(tt-n) to tt-actual
        subtract 1 from tt-n
        perform abrir-letra-tt
    end-perform.

abrir-letra-tt.
    if tta-gid >= fu-glifos-n(fu) or fu-loca(fu) = 0
        exit paragraph
    end-if
    if fu-loca-largo(fu) = 1
        compute fp = fu-loca(fu) + tta-gid * 4
        perform leer-u32
        move u32 to tabla-desplaz
        perform leer-u32
    else
        compute fp = fu-loca(fu) + tta-gid * 2
        perform leer-u16
        compute tabla-desplaz = u16 * 2
        perform leer-u16
        compute u32 = u16 * 2
    end-if
    if u32 = tabla-desplaz
        exit paragraph
    end-if
    compute fp = fu-glyf(fu) + tabla-desplaz
    if fp + 12 > fu-fin(fu)
        exit paragraph
    end-if
    perform leer-s16
    move s16 to tt-contornos
    add 8 to fp
    evaluate true
        when tt-contornos > 0 and tt-contornos <= 5000
            perform letra-simple-tt
        when tt-contornos < 0
            perform letra-compuesta-tt
    end-evaluate.

letra-simple-tt.
    perform varying tt-i from 1 by 1 until tt-i > tt-contornos
        perform leer-u16
        compute tt-final(tt-i) = u16 + 1
        if tt-i > 1
            if tt-final(tt-i) < tt-final(tt-i - 1)
                exit paragraph
            end-if
        end-if
    end-perform
    move tt-final(tt-contornos) to tt-puntos
    if tt-puntos > 40000
        exit paragraph
    end-if
    perform leer-u16
    add u16 to fp
    move 1 to tt-i
    perform until tt-i > tt-puntos or fp > fu-fin(fu)
        perform leer-u8
        move u8 to tt-bandera
        add 1 to tt-bandera
        move tt-bandera to tt-marca(tt-i)
        add 1 to tt-i
        if bandera-bit(tt-bandera 4) = 1
            perform leer-u8
            move u8 to tt-repite
            perform until tt-repite = 0 or tt-i > tt-puntos
                move tt-bandera to tt-marca(tt-i)
                add 1 to tt-i
                subtract 1 from tt-repite
            end-perform
        end-if
    end-perform
    if fp > fu-fin(fu)
        exit paragraph
    end-if
    move 0 to tt-x tt-y
    perform varying tt-i from 1 by 1 until tt-i > tt-puntos
        move tt-marca(tt-i) to tt-bandera
        if bandera-bit(tt-bandera 2) = 1
            perform leer-u8
            if bandera-bit(tt-bandera 5) = 1
                add u8 to tt-x
            else
                subtract u8 from tt-x
            end-if
        else
            if bandera-bit(tt-bandera 5) = 0
                perform leer-s16
                add s16 to tt-x
            end-if
        end-if
        move tt-x to tt-px(tt-i)
    end-perform
    perform varying tt-i from 1 by 1 until tt-i > tt-puntos
        move tt-marca(tt-i) to tt-bandera
        if bandera-bit(tt-bandera 3) = 1
            perform leer-u8
            if bandera-bit(tt-bandera 6) = 1
                add u8 to tt-y
            else
                subtract u8 from tt-y
            end-if
        else
            if bandera-bit(tt-bandera 6) = 0
                perform leer-s16
                add s16 to tt-y
            end-if
        end-if
        move tt-y to tt-py(tt-i)
    end-perform
    perform varying tt-i from 1 by 1 until tt-i > tt-puntos
        if tta-nivel = 0
            compute tt-px(tt-i) = tt-px(tt-i) * 64
            compute tt-py(tt-i) = tt-py(tt-i) * 64
        else
            move tt-px(tt-i) to tt-x
            move tt-py(tt-i) to tt-y
            compute tt-px(tt-i) = (tta-m(1) * tt-x + tta-m(3) * tt-y
                + tta-m(5)) * 64 / 1000000000
            compute tt-py(tt-i) = (tta-m(2) * tt-x + tta-m(4) * tt-y
                + tta-m(6)) * 64 / 1000000000
        end-if
    end-perform
    move 1 to tt-ini
    perform varying tt-i from 1 by 1 until tt-i > tt-contornos
        move tt-final(tt-i) to tt-fin
        if tt-fin > tt-ini
            perform poner-contorno-tt
        end-if
        compute tt-ini = tt-fin + 1
    end-perform.

*> Entre dos puntos de control seguidos hay un punto real implicito.
poner-contorno-tt.
    move tt-ini to tt-j
    compute tt-cuantos = tt-fin - tt-ini + 1
    if bandera-bit(tt-marca(tt-ini) 1) = 1
        move tt-px(tt-ini) to tt-inicio-x
        move tt-py(tt-ini) to tt-inicio-y
        add 1 to tt-j
        subtract 1 from tt-cuantos
    else
        if bandera-bit(tt-marca(tt-fin) 1) = 1
            move tt-px(tt-fin) to tt-inicio-x
            move tt-py(tt-fin) to tt-inicio-y
            subtract 1 from tt-cuantos
        else
            compute tt-inicio-x = (tt-px(tt-ini) + tt-px(tt-fin)) / 2
            compute tt-inicio-y = (tt-py(tt-ini) + tt-py(tt-fin)) / 2
        end-if
    end-if
    move tt-inicio-x to pluma-x tt-cabo-x
    move tt-inicio-y to pluma-y tt-cabo-y
    perform contorno-mover
    move 0 to tt-control
    perform tt-cuantos times
        if bandera-bit(tt-marca(tt-j) 1) = 1
            move tt-px(tt-j) to tt-nx
            move tt-py(tt-j) to tt-ny
            if tt-control = 1
                perform poner-parabola
                move 0 to tt-control
            else
                move tt-nx to pluma-x tt-cabo-x
                move tt-ny to pluma-y tt-cabo-y
                perform contorno-linea
            end-if
        else
            if tt-control = 1
                compute tt-nx = (tt-cx + tt-px(tt-j)) / 2
                compute tt-ny = (tt-cy + tt-py(tt-j)) / 2
                perform poner-parabola
            end-if
            move tt-px(tt-j) to tt-cx
            move tt-py(tt-j) to tt-cy
            move 1 to tt-control
        end-if
        add 1 to tt-j
    end-perform
    if tt-control = 1
        move tt-inicio-x to tt-nx
        move tt-inicio-y to tt-ny
        perform poner-parabola
    end-if.

*> Parabola de cabo a (nx, ny) con control (cx, cy), como curva cubica.
poner-parabola.
    compute pluma-x = (tt-cabo-x + 2 * tt-cx) / 3
    compute pluma-y = (tt-cabo-y + 2 * tt-cy) / 3
    perform contorno-mover
    move 3 to con-op(contorno-n)
    compute pluma-x = (tt-nx + 2 * tt-cx) / 3
    compute pluma-y = (tt-ny + 2 * tt-cy) / 3
    perform contorno-mover
    move 4 to con-op(contorno-n)
    move tt-nx to pluma-x tt-cabo-x
    move tt-ny to pluma-y tt-cabo-y
    perform contorno-mover
    move 5 to con-op(contorno-n).

letra-compuesta-tt.
    move 1 to tt-repite
    perform until tt-repite = 0 or tt-n > 190 or fp > fu-fin(fu)
        perform leer-u16
        move u16 to tt-bandera
        perform leer-u16
        add 1 to tt-n
        move u16 to tt-gid(tt-n)
        compute tt-nivel(tt-n) = tta-nivel + 1
        move matriz-identidad to matriz-a
        if function mod(tt-bandera, 2) = 1
            perform leer-s16
            compute ma(5) = s16 * 1000000000
            perform leer-s16
            compute ma(6) = s16 * 1000000000
        else
            perform leer-s8
            compute ma(5) = s16 * 1000000000
            perform leer-s8
            compute ma(6) = s16 * 1000000000
        end-if
        if function mod(tt-bandera, 4) < 2
            move 0 to ma(5) ma(6)
        end-if
        evaluate true
            when function mod(tt-bandera, 16) > 7
                perform leer-s16
                compute ma(1) = s16 * 1000000000 / 16384
                move ma(1) to ma(4)
            when function mod(tt-bandera, 128) > 63
                perform leer-s16
                compute ma(1) = s16 * 1000000000 / 16384
                perform leer-s16
                compute ma(4) = s16 * 1000000000 / 16384
            when function mod(tt-bandera, 256) > 127
                perform leer-s16
                compute ma(1) = s16 * 1000000000 / 16384
                perform leer-s16
                compute ma(2) = s16 * 1000000000 / 16384
                perform leer-s16
                compute ma(3) = s16 * 1000000000 / 16384
                perform leer-s16
                compute ma(4) = s16 * 1000000000 / 16384
        end-evaluate
        perform varying tt-i from 1 by 1 until tt-i > 6
            move tta-m(tt-i) to mb(tt-i)
        end-perform
        perform multiplicar-matrices
        perform varying tt-i from 1 by 1 until tt-i > 6
            move mc(tt-i) to tt-m(tt-n tt-i)
        end-perform
        if tta-nivel > 6
            subtract 1 from tt-n
        end-if
        if function mod(tt-bandera, 64) < 32
            move 0 to tt-repite
        end-if
    end-perform.

leer-s8.
    perform leer-u8
    move u8 to s16
    if s16 > 127
        subtract 256 from s16
    end-if.

*> ------------------------------------------------- Letras CFF (Type 2)
cargar-letra-cff.
    perform elegir-fd
    perform preparar-letra-cff
    perform ejecutar-type2.

preparar-letra-cff.
    move fu-letras(fu) to ind-pos
    perform abrir-indice
    move gid to ind-elegido
    perform elemento-de-indice
    move ele-ini to fp
    move ele-fin to letra-fin
    move 0 to lp-n pluma-x pluma-y abierta pistas-n letra-nivel letra-acaba
    move 0 to letra-pasos.

*> Cada letra de una fuente CID puede usar otro grupo de subrutinas.
elegir-fd.
    move 0 to fd-elegido
    if fu-fdselect(fu) > 0
        move fu-fdselect(fu) to fp
        perform leer-u8
        if u8 = 0
            add gid to fp
            perform leer-u8
            move u8 to fd-elegido
        else
            perform leer-u16
            move u16 to tablas-n
            perform tablas-n times
                perform leer-u16
                if u16 > gid
                    exit perform
                end-if
                perform leer-u8
                move u8 to fd-elegido
            end-perform
        end-if
    end-if
    move fu-globales(fu) to sub-global
    move 0 to sub-local
    if fu-fd-ini(fu) + fd-elegido + 1 <= fd-n
        set ahi-p to address of en-nada(fu-fd-ini(fu) + fd-elegido + 2)
        move fd-sub(ahi) to sub-local
    end-if.

ejecutar-type2.
    perform until letra-acaba = 1 or letra-pasos > 200000
        add 1 to letra-pasos
        if fp > letra-fin
            if letra-nivel = 0
                exit perform
            end-if
            perform volver-de-subrutina
        else
            perform leer-u8
            if u8 > 31 or u8 = 28
                perform apilar-numero-letra
            else
                move u8 to letra-op
                perform operar-type2
            end-if
        end-if
    end-perform.

volver-de-subrutina.
    if letra-nivel > 0
        move letra-vuelta(letra-nivel) to fp
        move letra-hasta(letra-nivel) to letra-fin
        subtract 1 from letra-nivel
    else
        move 1 to letra-acaba
    end-if.

*> Los numeros entran multiplicados por 64.
apilar-numero-letra.
    if u8 = 255
        perform leer-u32
        if u32 > 2147483647
            subtract 4294967296 from u32
        end-if
        if fu-tipo(fu) = 2
            divide u32 by 1024 giving tt-valor
        else
            compute tt-valor = u32 * 64
        end-if
    else
        perform leer-entero-cff
        add tt-valor to tt-valor
        add tt-valor to tt-valor
        add tt-valor to tt-valor
        add tt-valor to tt-valor
        add tt-valor to tt-valor
        add tt-valor to tt-valor
    end-if
    if lp-n < 250
        add 1 to lp-n
    end-if
    move tt-valor to lp(lp-n).

operar-type2.
    evaluate letra-op
        when 21
            if lp-n > 1
                add lp(lp-n - 1) to pluma-x
                add lp(lp-n) to pluma-y
            end-if
            perform contorno-mover
            move 0 to lp-n
        when 22
            if lp-n > 0
                add lp(lp-n) to pluma-x
            end-if
            perform contorno-mover
            move 0 to lp-n
        when 4
            if lp-n > 0
                add lp(lp-n) to pluma-y
            end-if
            perform contorno-mover
            move 0 to lp-n
        when 5
            move 1 to lp-i
            perform lineas-relativas
            move 0 to lp-n
        when 6
            move 1 to horizontal
            perform lineas-alternas
        when 7
            move 0 to horizontal
            perform lineas-alternas
        when 8
            move 1 to lp-i
            perform until lp-i + 5 > lp-n
                perform curva-de-seis
            end-perform
            move 0 to lp-n
        when 24
            move 1 to lp-i
            perform until lp-i + 7 > lp-n
                perform curva-de-seis
            end-perform
            perform lineas-relativas
            move 0 to lp-n
        when 25
            move 1 to lp-i
            perform until lp-i + 7 > lp-n
                add lp(lp-i) to pluma-x
                add lp(lp-i + 1) to pluma-y
                perform contorno-linea
                add 2 to lp-i
            end-perform
            perform curva-de-seis
            move 0 to lp-n
        when 26
            perform curvas-verticales
        when 27
            perform curvas-horizontales
        when 30
            move 0 to horizontal
            perform curvas-alternas
        when 31
            move 1 to horizontal
            perform curvas-alternas
        when 1
        when 3
        when 18
        when 23
            compute pistas-n = pistas-n + lp-n / 2
            move 0 to lp-n
        when 19
        when 20
            compute pistas-n = pistas-n + lp-n / 2
            move 0 to lp-n
            compute fp = fp + (pistas-n + 7) / 8
        when 10
            move sub-local to ind-pos
            perform llamar-subrutina
        when 29
            move sub-global to ind-pos
            perform llamar-subrutina
        when 11
            perform volver-de-subrutina
        when 14
            if lp-n >= 4 and acento-nivel = 0
                perform acento-type2
            else
                move 1 to letra-acaba
            end-if
        when 12
            perform leer-u8
            perform operar-type2-doble
        when other
            move 0 to lp-n
    end-evaluate.

llamar-subrutina.
    if ind-pos = 0 or lp-n = 0 or letra-nivel >= 20
        move 1 to letra-acaba
        exit paragraph
    end-if
    move fp to t1-destino
    perform abrir-indice
    evaluate true
        when ind-n < 1240  move 107 to sub-numero
        when ind-n < 33900 move 1131 to sub-numero
        when other         move 32768 to sub-numero
    end-evaluate
    compute ind-elegido = sub-numero + lp(lp-n) / 64
    subtract 1 from lp-n
    perform elemento-de-indice
    add 1 to letra-nivel
    move t1-destino to letra-vuelta(letra-nivel)
    move letra-fin to letra-hasta(letra-nivel)
    move ele-ini to fp
    move ele-fin to letra-fin.

lineas-relativas.
    perform until lp-i + 1 > lp-n
        add lp(lp-i) to pluma-x
        add lp(lp-i + 1) to pluma-y
        perform contorno-linea
        add 2 to lp-i
    end-perform.

lineas-alternas.
    perform varying lp-i from 1 by 1 until lp-i > lp-n
        if horizontal = 1
            add lp(lp-i) to pluma-x
            move 0 to horizontal
        else
            add lp(lp-i) to pluma-y
            move 1 to horizontal
        end-if
        perform contorno-linea
    end-perform
    move 0 to lp-n.

curva-de-seis.
    move lp(lp-i) to de-x(1)
    move lp(lp-i + 1) to de-y(1)
    move lp(lp-i + 2) to de-x(2)
    move lp(lp-i + 3) to de-y(2)
    move lp(lp-i + 4) to de-x(3)
    move lp(lp-i + 5) to de-y(3)
    add 6 to lp-i
    perform curva-relativa.

curva-relativa.
    add de-x(1) to pluma-x
    add de-y(1) to pluma-y
    perform contorno-mover
    move 3 to con-op(contorno-n)
    add de-x(2) to pluma-x
    add de-y(2) to pluma-y
    perform contorno-mover
    move 4 to con-op(contorno-n)
    add de-x(3) to pluma-x
    add de-y(3) to pluma-y
    perform contorno-mover
    move 5 to con-op(contorno-n).

curvas-verticales.
    move 1 to lp-i
    move 0 to de-x(1)
    if function mod(lp-n, 4) = 1
        move lp(1) to de-x(1)
        move 2 to lp-i
    end-if
    perform until lp-i + 3 > lp-n
        move lp(lp-i) to de-y(1)
        move lp(lp-i + 1) to de-x(2)
        move lp(lp-i + 2) to de-y(2)
        move 0 to de-x(3)
        move lp(lp-i + 3) to de-y(3)
        perform curva-relativa
        move 0 to de-x(1)
        add 4 to lp-i
    end-perform
    move 0 to lp-n.

curvas-horizontales.
    move 1 to lp-i
    move 0 to de-y(1)
    if function mod(lp-n, 4) = 1
        move lp(1) to de-y(1)
        move 2 to lp-i
    end-if
    perform until lp-i + 3 > lp-n
        move lp(lp-i) to de-x(1)
        move lp(lp-i + 1) to de-x(2)
        move lp(lp-i + 2) to de-y(2)
        move lp(lp-i + 3) to de-x(3)
        move 0 to de-y(3)
        perform curva-relativa
        move 0 to de-y(1)
        add 4 to lp-i
    end-perform
    move 0 to lp-n.

*> Curvas que salen en horizontal y llegan en vertical, y al reves.
curvas-alternas.
    move 1 to lp-i
    perform until lp-i + 3 > lp-n
        move 0 to lp-extra
        if lp-n - lp-i = 4
            move lp(lp-n) to lp-extra
        end-if
        move lp(lp-i + 1) to de-x(2)
        move lp(lp-i + 2) to de-y(2)
        if horizontal = 1
            move lp(lp-i) to de-x(1)
            move 0 to de-y(1)
            move lp-extra to de-x(3)
            move lp(lp-i + 3) to de-y(3)
            move 0 to horizontal
        else
            move 0 to de-x(1)
            move lp(lp-i) to de-y(1)
            move lp(lp-i + 3) to de-x(3)
            move lp-extra to de-y(3)
            move 1 to horizontal
        end-if
        perform curva-relativa
        add 4 to lp-i
    end-perform
    move 0 to lp-n.

operar-type2-doble.
    evaluate u8
        when 35
            move 1 to lp-i
            perform curva-de-seis
            perform curva-de-seis
            move 0 to lp-n
        when 34
            move lp(1) to de-x(1)
            move 0 to de-y(1)
            move lp(2) to de-x(2)
            move lp(3) to de-y(2)
            move lp(4) to de-x(3)
            move 0 to de-y(3)
            perform curva-relativa
            move lp(5) to de-x(1)
            move 0 to de-y(1)
            move lp(6) to de-x(2)
            compute de-y(2) = - lp(3)
            move lp(7) to de-x(3)
            move 0 to de-y(3)
            perform curva-relativa
            move 0 to lp-n
        when 36
            move lp(1) to de-x(1)
            move lp(2) to de-y(1)
            move lp(3) to de-x(2)
            move lp(4) to de-y(2)
            move lp(5) to de-x(3)
            move 0 to de-y(3)
            perform curva-relativa
            move lp(6) to de-x(1)
            move 0 to de-y(1)
            move lp(7) to de-x(2)
            move lp(8) to de-y(2)
            move lp(9) to de-x(3)
            compute de-y(3) = - (lp(2) + lp(4) + lp(8))
            perform curva-relativa
            move 0 to lp-n
        when 37
            perform flexo-uno
        when 12
            if lp-n > 1
                subtract 1 from lp-n
                if lp(lp-n + 1) not = 0
                    compute lp(lp-n) = lp(lp-n) * 64 / lp(lp-n + 1)
                end-if
            end-if
        when 10
            if lp-n > 1
                subtract 1 from lp-n
                add lp(lp-n + 1) to lp(lp-n)
            end-if
        when 11
            if lp-n > 1
                subtract 1 from lp-n
                subtract lp(lp-n + 1) from lp(lp-n)
            end-if
        when 14
            compute lp(lp-n) = - lp(lp-n)
        when 24
            if lp-n > 1
                subtract 1 from lp-n
                compute lp(lp-n) = lp(lp-n) * lp(lp-n + 1) / 64
            end-if
        when 18
            if lp-n > 0
                subtract 1 from lp-n
            end-if
        when other
            move 0 to lp-n
    end-evaluate.

*> El ultimo punto vuelve a la altura (o a la columna) del primero.
flexo-uno.
    compute tt-x = lp(1) + lp(3) + lp(5) + lp(7) + lp(9)
    compute tt-y = lp(2) + lp(4) + lp(6) + lp(8) + lp(10)
    move 1 to lp-i
    perform curva-de-seis
    move lp(7) to de-x(1)
    move lp(8) to de-y(1)
    move lp(9) to de-x(2)
    move lp(10) to de-y(2)
    if function abs(tt-x) > function abs(tt-y)
        move lp(11) to de-x(3)
        compute de-y(3) = - tt-y
    else
        compute de-x(3) = - tt-x
        move lp(11) to de-y(3)
    end-if
    perform curva-relativa
    move 0 to lp-n.

*> endchar con cuatro numeros: una letra base mas un acento desplazado.
acento-type2.
    move lp(lp-n - 3) to acento-x
    move lp(lp-n - 2) to acento-y
    compute base-codigo = lp(lp-n - 1) / 64
    compute acento-codigo = lp(lp-n) / 64
    move 1 to acento-nivel
    move base-codigo to tab-i
    perform glifo-estandar-cff
    if gid > 0
        perform preparar-letra-cff
        perform ejecutar-type2
    end-if
    move acento-codigo to tab-i
    perform glifo-estandar-cff
    if gid > 0
        move acento-x to desvio-x
        move acento-y to desvio-y
        perform preparar-letra-cff
        perform ejecutar-type2
    end-if
    move 1 to letra-acaba.

*> Letra del codigo tab-i de la codificacion estandar, por su charset.
glifo-estandar-cff.
    move 0 to gid
    if tab-i < 0 or tab-i > 255
        exit paragraph
    end-if
    perform varying cff-sid from 1 by 1 until cff-sid > 391
        if cff-nombre(cff-sid) = estandar-de(tab-i + 1)
            exit perform
        end-if
    end-perform
    subtract 1 from cff-sid
    move cff-sid to gid
    if fu-charset(fu) > 0
        perform buscar-en-charset
    end-if.

buscar-en-charset.
    move cff-sid to tab-suma
    move fu-charset(fu) to fp
    move 0 to gid
    perform leer-u8
    move u8 to cff-formato
    move 1 to tab-j
    perform until tab-j >= fu-glifos-n(fu)
        perform leer-u16
        move 0 to cff-restan
        move u16 to cff-sid
        evaluate cff-formato
            when 1
                perform leer-u8
                move u8 to cff-restan
            when 2
                perform leer-u16
                move u16 to cff-restan
        end-evaluate
        if tab-suma >= cff-sid and tab-suma <= cff-sid + cff-restan
            compute gid = tab-j + tab-suma - cff-sid
            exit perform
        end-if
        compute tab-j = tab-j + cff-restan + 1
    end-perform.

*> --------------------------------------------------------- Letras Type1
cargar-letra-type1.
    move 0 to pluma-x pluma-y
    perform preparar-letra-type1
    perform ejecutar-type1.

preparar-letra-type1.
    move 1 to fp
    move 0 to letra-fin
    if gid < fu-glifos-n(fu)
        compute t1-indice = fu-t1-letras(fu) + gid + 1
        move t1-ini(t1-indice) to fp
        compute letra-fin = fp + t1-largo(t1-indice) - 1
    end-if
    move 0 to lp-n letra-nivel letra-acaba letra-pasos t1-otros-n t1-flexo.

ejecutar-type1.
    perform until letra-acaba = 1 or letra-pasos > 200000
        add 1 to letra-pasos
        if fp > letra-fin
            if letra-nivel = 0
                exit perform
            end-if
            perform volver-de-subrutina
        else
            perform leer-u8
            if u8 > 31
                perform apilar-numero-letra
            else
                move u8 to letra-op
                perform operar-type1
            end-if
        end-if
    end-perform.

operar-type1.
    evaluate letra-op
        when 13
            move lp(1) to pluma-x acento-lateral
            move 0 to pluma-y lp-n
        when 21
            add lp(1) to pluma-x
            add lp(2) to pluma-y
            perform mover-type1
        when 22
            add lp(1) to pluma-x
            perform mover-type1
        when 4
            add lp(1) to pluma-y
            perform mover-type1
        when 5
            move 1 to lp-i
            perform lineas-relativas
            move 0 to lp-n
        when 6
            add lp(1) to pluma-x
            perform contorno-linea
            move 0 to lp-n
        when 7
            add lp(1) to pluma-y
            perform contorno-linea
            move 0 to lp-n
        when 8
            move 1 to lp-i
            perform curva-de-seis
            move 0 to lp-n
        when 30
            move 0 to horizontal
            move 4 to lp-n
            perform curvas-alternas
        when 31
            move 1 to horizontal
            move 4 to lp-n
            perform curvas-alternas
        when 10
            perform llamar-subrutina-type1
        when 11
            perform volver-de-subrutina
        when 14
            move 1 to letra-acaba
        when 12
            perform leer-u8
            perform operar-type1-doble
        when other
            move 0 to lp-n
    end-evaluate.

*> Dentro de un flexo los movimientos solo anotan puntos.
mover-type1.
    if t1-flexo = 1
        if t1-flexo-n < 9
            add 1 to t1-flexo-n
            move pluma-x to t1-fx(t1-flexo-n)
            move pluma-y to t1-fy(t1-flexo-n)
        end-if
    else
        perform contorno-mover
    end-if
    move 0 to lp-n.

llamar-subrutina-type1.
    if lp-n = 0 or letra-nivel >= 20
        move 1 to letra-acaba
        exit paragraph
    end-if
    compute sub-numero = lp(lp-n) / 64
    subtract 1 from lp-n
    if sub-numero >= 0 and sub-numero < fu-t1-sub-n(fu)
        add 1 to letra-nivel
        move fp to letra-vuelta(letra-nivel)
        move letra-fin to letra-hasta(letra-nivel)
        compute t1-indice = fu-t1-sub(fu) + sub-numero + 1
        if t1-largo(t1-indice) > 0
            move t1-ini(t1-indice) to fp
            compute letra-fin = fp + t1-largo(t1-indice) - 1
        else
            move 1 to fp
            move 0 to letra-fin
        end-if
    end-if.

operar-type1-doble.
    evaluate u8
        when 12
            if lp-n > 1
                subtract 1 from lp-n
                if lp(lp-n + 1) not = 0
                    compute lp(lp-n) = lp(lp-n) * 64 / lp(lp-n + 1)
                end-if
            end-if
        when 16
            perform otra-subrutina
        when 17
            if lp-n < 250
                add 1 to lp-n
            end-if
            move 0 to lp(lp-n)
            if t1-otros-n > 0
                move t1-otro(t1-otros-n) to lp(lp-n)
                subtract 1 from t1-otros-n
            end-if
        when 7
            move lp(1) to pluma-x acento-lateral
            move lp(2) to pluma-y
            move 0 to lp-n
        when 6
            perform acento-type1
        when other
            move 0 to lp-n
    end-evaluate.

*> Subrutinas de PostScript: flexos (0, 1, 2) y cambio de pistas (3).
otra-subrutina.
    if lp-n < 2
        move 0 to lp-n
        exit paragraph
    end-if
    compute sub-numero = lp(lp-n) / 64
    compute tt-cuantos = lp(lp-n - 1) / 64
    subtract 2 from lp-n
    move 0 to t1-otros-n
    if tt-cuantos < 0 or tt-cuantos > lp-n or tt-cuantos > 40
        move lp-n to tt-cuantos
    end-if
    perform tt-cuantos times
        add 1 to t1-otros-n
        move lp(lp-n) to t1-otro(t1-otros-n)
        subtract 1 from lp-n
    end-perform
    evaluate sub-numero
        when 1
            move 1 to t1-flexo
            move 0 to t1-flexo-n
        when 0
            move 0 to t1-flexo
            if t1-flexo-n >= 7
                perform varying lp-j from 2 by 1 until lp-j > 7
                    move t1-fx(lp-j) to pluma-x
                    move t1-fy(lp-j) to pluma-y
                    perform contorno-mover
                    compute con-op(contorno-n) =
                        3 + function mod(lp-j - 2, 3)
                end-perform
            end-if
    end-evaluate.

*> seac: lateral ax ay base acento.
acento-type1.
    if acento-nivel > 0 or lp-n < 5
        move 1 to letra-acaba
        exit paragraph
    end-if
    compute acento-x = lp(2) - lp(1)
    move lp(3) to acento-y
    compute base-codigo = lp(4) / 64
    compute acento-codigo = lp(5) / 64
    move acento-lateral to base-lateral
    move 1 to acento-nivel
    move base-codigo to tab-i
    perform glifo-estandar-type1
    if gid >= 0
        perform preparar-letra-type1
        perform ejecutar-type1
    end-if
    move acento-codigo to tab-i
    perform glifo-estandar-type1
    if gid >= 0
        compute desvio-x = acento-x + base-lateral
        move acento-y to desvio-y
        move 2 to acento-nivel
        perform preparar-letra-type1
        perform ejecutar-type1
    end-if
    move 1 to letra-acaba.

*> El nombre se compara con los que se guardaron al abrir la fuente.
glifo-estandar-type1.
    move -1 to gid
    if tab-i < 0 or tab-i > 255
        exit paragraph
    end-if
    perform varying tab-j from 1 by 1 until tab-j > fu-glifos-n(fu)
        if t1-nombre(fu-t1-letras(fu) + tab-j) = estandar-de(tab-i + 1)
            compute gid = tab-j - 1
            exit perform
        end-if
    end-perform.

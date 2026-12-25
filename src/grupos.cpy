*> ========================================================= Transparencia
leer-modo-mezcla.
    move "BM" to clave
    perform buscar-valor
    if val-pos = 0
        exit paragraph
    end-if
    perform leer-nombre-mezcla
    evaluate tok-texto
        when "Normal"     move 0 to eg-mezcla
        when "Compatible" move 0 to eg-mezcla
        when "Multiply"   move 1 to eg-mezcla
        when "Screen"     move 2 to eg-mezcla
        when "Darken"     move 3 to eg-mezcla
        when "Lighten"    move 4 to eg-mezcla
        when "Overlay"    move 5 to eg-mezcla
        when "Difference" move 6 to eg-mezcla
        when "HardLight"  move 7 to eg-mezcla
        when "ColorDodge" move 8 to eg-mezcla
        when "ColorBurn"  move 9 to eg-mezcla
        when "SoftLight"  move 10 to eg-mezcla
        when "Exclusion"  move 11 to eg-mezcla
        when "Hue"        move 12 to eg-mezcla
        when "Saturation" move 13 to eg-mezcla
        when "Color"      move 14 to eg-mezcla
        when "Luminosity" move 15 to eg-mezcla
        when other
            move 0 to eg-mezcla
            move "modo de mezcla no admitido" to fallo-detalle
            perform avisar
    end-evaluate.

*> El nombre que hay en val-pos. De una lista vale el primero conocido.
leer-nombre-mezcla.
    move val-pos to lugar
    perform leer-token
    if not es-lista-abre
        exit paragraph
    end-if
    perform until lugar > lim
        perform leer-token
        if not es-nombre
            move "Normal" to tok-texto
            set es-nombre to true
            exit perform
        end-if
        evaluate tok-texto
            when "Normal"
            when "Compatible"
            when "Multiply"
            when "Screen"
            when "Darken"
            when "Lighten"
            when "Overlay"
            when "Difference"
            when "HardLight"
            when "ColorDodge"
            when "ColorBurn"
            when "SoftLight"
            when "Exclusion"
            when "Hue"
            when "Saturation"
            when "Color"
            when "Luminosity"
                exit perform
        end-evaluate
    end-perform.

*> ----------------------------------------------------------------- Capas
*> dic-pos es el formulario. Abre una capa si su grupo la necesita.
abrir-grupo.
    move "Group" to clave
    perform buscar-valor
    if val-pos = 0 or eg-rec-x0 >= eg-rec-x1 or capa-n > 38
        exit paragraph
    end-if
    move val-pos to dic-pos
    move "S" to clave
    perform buscar-valor
    if val-pos = 0
        exit paragraph
    end-if
    move "I" to clave
    perform buscar-logico
    move logico to nueva-aislada
    move "K" to clave
    perform buscar-logico
    move logico to nueva-calada
    if nueva-aislada = 0 and nueva-calada = 0 and eg-alfa-rell = 255
            and eg-mezcla = 0 and eg-suave = 0 and calada-ya = 0
        move 255 to eg-alfa-traz
        exit paragraph
    end-if
    perform abrir-capa
    move eg-alfa-rell to capa-alfa(capa-n)
    move eg-mezcla to capa-mezcla(capa-n)
    move eg-mascara to capa-mascara(capa-n)
    move eg-suave to capa-suave(capa-n)
    move 0 to eg-mezcla eg-mascara eg-suave
    move 255 to eg-alfa-rell eg-alfa-traz
    move 1 to capa-abierta.

abrir-capa.
    add 1 to capa-n
    if capa-color(capa-n) = null
        allocate total-bytes characters returning capa-color(capa-n)
        allocate total-px characters returning capa-tapa(capa-n)
    end-if
    move 0 to capa-con-forma(capa-n)
    if capa-n > 1
        if capa-calada(capa-n - 1) = 1 and capa-aislada(capa-n - 1) = 1
            move 1 to nueva-aislada
        end-if
        if capa-calada(capa-n - 1) = 1 or capa-con-forma(capa-n - 1) = 1
            move 1 to capa-con-forma(capa-n)
            if capa-forma(capa-n) = null
                allocate total-px characters returning capa-forma(capa-n)
            end-if
        end-if
    end-if
    move nueva-aislada to capa-aislada(capa-n)
    move nueva-calada to capa-calada(capa-n)
    move 0 to capa-base-hecha(capa-n)
    move eg-rec-x0 to capa-x0(capa-n)
    move eg-rec-y0 to capa-y0(capa-n)
    move eg-rec-x1 to capa-x1(capa-n)
    move eg-rec-y1 to capa-y1(capa-n)
    perform apuntar-capa
    compute tirada = eg-rec-x1 - eg-rec-x0
    if tirada > 0
        perform varying fila from eg-rec-y0 by 1 until fila >= eg-rec-y1
          if fila-mia(fila + 1) = 1
            compute octeto-px = fila * ancho-px + eg-rec-x0
            move low-values to tp-texto(octeto-px + 1:tirada)
            if forma-ya = 1
                move low-values to fp-texto(octeto-px + 1:tirada)
            end-if
            compute octeto-px = octeto-px * 3 + 1
            move low-values to lienzo-texto(octeto-px:tirada * 3)
          end-if
        end-perform
    end-if.

apuntar-capa.
    if capa-n = 0
        set address of lienzo to hoja-puntero
        move 0 to calada-ya aislada-ya forma-ya
        exit paragraph
    end-if
    set address of lienzo to capa-color(capa-n)
    set address of tapa to capa-tapa(capa-n)
    move capa-calada(capa-n) to calada-ya
    move capa-aislada(capa-n) to aislada-ya
    move capa-con-forma(capa-n) to forma-ya
    if forma-ya = 1
        set address of formas to capa-forma(capa-n)
    end-if
    if capa-base-hecha(capa-n) = 1
        set address of base-lienzo to capa-base-color(capa-n)
        set address of base-tapa to capa-base-tapa(capa-n)
    end-if.

*> Deja la capa terminada en hecha-lienzo y hecha-tapa.
cerrar-capa.
    set address of hecha-lienzo to capa-color(capa-n)
    set address of hecha-tapa to capa-tapa(capa-n)
    subtract 1 from capa-n
    perform apuntar-capa.

cerrar-grupo.
    perform cerrar-capa
    add 1 to capa-n giving capa-i
    if capa-alfa(capa-i) > 0
        perform fusionar-capa
    end-if.

fusionar-capa.
    move capa-mezcla(capa-i) to eg-mezcla
    perform varying fila from capa-y0(capa-i) by 1
            until fila >= capa-y1(capa-i)
        if fila-mia(fila + 1) = 1
            compute desplaz-fila = fila * ancho-px
            compute tapa-px = desplaz-fila + capa-x0(capa-i) + 1
            compute tirada = capa-x1(capa-i) - capa-x0(capa-i)
            if ht-texto(tapa-px:tirada) not = low-values
                perform fusionar-fila
            end-if
        end-if
    end-perform.

fusionar-fila.
    compute octeto-px = (tapa-px - 1) * 3 + 1
    compute mascara-px = (capa-mascara(capa-i) - 1) * total-px + tapa-px
    compute suave-px = (capa-suave(capa-i) - 1) * total-px + tapa-px
    perform tirada times
        if ha(tapa-px) > 0
            move capa-alfa(capa-i) to opaca
            move 255 to forma
            if capa-mascara(capa-i) > 0
                move mk(mascara-px) to forma
                move prod(opaca + 1 forma + 1) to opaca
            end-if
            if capa-suave(capa-i) > 0
                move mk(suave-px) to num-doble
                move prod(opaca + 1 num-doble + 1) to opaca
            end-if
            move ha(tapa-px) to alfa
            evaluate true
                when opaca = 0
                    continue
                when eg-mezcla not = 0 or calada-ya = 1 or forma-ya = 1
                    perform fusionar-pixel-modo
                when opaca = 255 and alfa = 255
                    set address of seis-de to address of hz(octeto-px)
                    set address of seis-a to address of lz(octeto-px)
                    move seis-de to seis-a
                    if capa-n > 0
                        move 255 to tp(tapa-px)
                    end-if
                when other
                    move prod(alfa + 1 opaca + 1) to alfa
                    perform fusionar-pixel
            end-evaluate
        end-if
        add 1 to tapa-px
        add 1 to mascara-px
        add 1 to suave-px
        add 3 to octeto-px
    end-perform.

fusionar-pixel.
    move 256 to resto-alfa
    subtract alfa from resto-alfa
    move 0 to mezcla
    add prod(opaca + 1 hz(octeto-px) + 1) to mezcla
    add prod(resto-alfa lz(octeto-px) + 1) to mezcla
    move mezcla-octeto to lz(octeto-px)
    move 0 to mezcla
    add prod(opaca + 1 hz(octeto-px + 1) + 1) to mezcla
    add prod(resto-alfa lz(octeto-px + 1) + 1) to mezcla
    move mezcla-octeto to lz(octeto-px + 1)
    move 0 to mezcla
    add prod(opaca + 1 hz(octeto-px + 2) + 1) to mezcla
    add prod(resto-alfa lz(octeto-px + 2) + 1) to mezcla
    move mezcla-octeto to lz(octeto-px + 2)
    if capa-n > 0
        perform sumar-tapa
    end-if.

*> Recupera el color sin multiplicar y lo pinta como un punto suelto.
fusionar-pixel-modo.
    perform varying canal from 1 by 1 until canal > 3
        set ahi-p to address of en-nada(octeto-px + canal)
        set mez-r-p to address of en-nada(
            (hz(ahi) * 255 + alfa / 2) / alfa + 1)
        if mez-r > 255
            move 255 to mez-r
        end-if
        move mez-r to pinta-canal(canal)
    end-perform
    if capa-con-forma(capa-i) = 1
        set address of formas to capa-forma(capa-i)
        move prod(fo-px(tapa-px) + 1 forma + 1) to forma
        if forma-ya = 1
            set address of formas to capa-forma(capa-n)
        end-if
    else
        move prod(alfa + 1 forma + 1) to forma
    end-if
    move prod(alfa + 1 opaca + 1) to alfa
    if eg-mezcla = 0
        perform poner-pixel
    else
        perform mezclar-pixel-modo
    end-if.

*> ------------------------------------------------- Puntos en las capas
sumar-tapa.
    move alfa to mezcla
    add prod(256 - alfa tp(tapa-px) + 1) to mezcla
    move mezcla-octeto to tp(tapa-px).

*> En un grupo calado cada objeto sustituye a los anteriores.
poner-pixel.
    if forma-ya = 1
        move forma to mezcla
        add prod(256 - forma fo-px(tapa-px) + 1) to mezcla
        move mezcla-octeto to fo-px(tapa-px)
    end-if
    if calada-ya = 0
        perform mezclar-pixel
        if capa-n > 0
            perform sumar-tapa
        end-if
        exit paragraph
    end-if
    perform varying canal from 1 by 1 until canal > 3
        move 0 to mezcla
        add prod(alfa + 1 pinta-canal(canal) + 1) to mezcla
        set ahi-p to address of en-nada(octeto-px + canal)
        add prod(256 - forma lz(ahi) + 1) to mezcla
        move mezcla-octeto to lz(ahi)
    end-perform
    move alfa to mezcla
    add prod(256 - forma tp(tapa-px) + 1) to mezcla
    move mezcla-octeto to tp(tapa-px).

*> Calcula las bases que falten, de fuera adentro.
preparar-bases.
    perform varying capa-i from 1 by 1 until capa-i > capa-n
        if capa-aislada(capa-i) = 0 and capa-base-hecha(capa-i) = 0
            evaluate true
                when capa-i = 1
                    set capa-base-color(1) to hoja-puntero
                    set capa-base-tapa(1) to null
                when capa-calada(capa-i - 1) = 1
                    set capa-base-color(capa-i)
                        to capa-base-color(capa-i - 1)
                    set capa-base-tapa(capa-i)
                        to capa-base-tapa(capa-i - 1)
                when capa-aislada(capa-i - 1) = 1
                    set capa-base-color(capa-i) to capa-color(capa-i - 1)
                    set capa-base-tapa(capa-i) to capa-tapa(capa-i - 1)
                when other
                    perform juntar-base
            end-evaluate
            move 1 to capa-base-hecha(capa-i)
        end-if
    end-perform
    perform apuntar-capa.

*> La capa de encima con su propia base, en memoria aparte.
juntar-base.
    if capa-propia-c(capa-i) = null
        allocate total-bytes characters returning capa-propia-c(capa-i)
        allocate total-px characters returning capa-propia-t(capa-i)
    end-if
    set capa-base-color(capa-i) to capa-propia-c(capa-i)
    set capa-base-tapa(capa-i) to capa-propia-t(capa-i)
    set address of hecha-lienzo to capa-propia-c(capa-i)
    set address of hecha-tapa to capa-propia-t(capa-i)
    set address of lienzo to capa-color(capa-i - 1)
    set address of tapa to capa-tapa(capa-i - 1)
    set address of base-lienzo to capa-base-color(capa-i - 1)
    set address of base-tapa to capa-base-tapa(capa-i - 1)
    perform varying mez-s from capa-y0(capa-i) by 1
            until mez-s >= capa-y1(capa-i)
        compute mez-b = mez-s * ancho-px + capa-x0(capa-i) + 1
        compute mez-min = (mez-b - 1) * 3 + 1
        compute mez-sat = (capa-x1(capa-i) - capa-x0(capa-i))
            * fila-mia(mez-s + 1)
        perform mez-sat times
            subtract tp(mez-b) from 256 giving mez-max
            perform 3 times
                move lz(mez-min) to mezcla
                add prod(mez-max bz(mez-min) + 1) to mezcla
                move mezcla-octeto to hz(mez-min)
                add 1 to mez-min
            end-perform
            if capa-base-tapa(capa-i - 1) = null
                move 255 to ha(mez-b)
            else
                move tp(mez-b) to mezcla
                add prod(mez-max ba-tapa(mez-b) + 1) to mezcla
                move mezcla-octeto to ha(mez-b)
            end-if
            add 1 to mez-b
        end-perform
    end-perform.

*> El color que hay debajo del punto, en fon-c, y su opacidad en fon-a.
mirar-fondo.
    if capa-n = 0
        move 255 to fon-a
        move lz(octeto-px) to fon-c(1)
        move lz(octeto-px + 1) to fon-c(2)
        move lz(octeto-px + 2) to fon-c(3)
        exit paragraph
    end-if
    if aislada-ya = 0
        if capa-base-hecha(capa-n) = 0
            move capa-i to opaca-ini
            perform preparar-bases
            move opaca-ini to capa-i
            set address of hecha-lienzo to capa-color(capa-n + 1)
            set address of hecha-tapa to capa-tapa(capa-n + 1)
        end-if
        move 255 to fon-a
        if capa-base-tapa(capa-n) not = null
            move ba-tapa(tapa-px) to fon-a
        end-if
        if calada-ya = 1
            move bz(octeto-px) to fon-c(1)
            move bz(octeto-px + 1) to fon-c(2)
            move bz(octeto-px + 2) to fon-c(3)
        else
            subtract tp(tapa-px) from 256 giving mez-max
            move prod(mez-max fon-a + 1) to fon-a
            add tp(tapa-px) to fon-a
            perform varying canal from 1 by 1 until canal > 3
                set ahi-p to address of en-nada(octeto-px + canal)
                move lz(ahi) to fon-c(canal)
                add prod(mez-max bz(ahi) + 1)
                    to fon-c(canal)
            end-perform
        end-if
    else
        if calada-ya = 1
            move 0 to fon-a
        else
            move tp(tapa-px) to fon-a
            move lz(octeto-px) to fon-c(1)
            move lz(octeto-px + 1) to fon-c(2)
            move lz(octeto-px + 2) to fon-c(3)
        end-if
    end-if
    if fon-a > 0 and fon-a < 255
        perform varying canal from 1 by 1 until canal > 3
            set mez-r-p to address of en-nada(fon-c(canal) * 255 / fon-a + 1)
            if mez-r > 255
                move 255 to mez-r
            end-if
            move mez-r to fon-c(canal)
        end-perform
    end-if.

*> Convierte el color de pintar segun el fondo y despues mezcla.
mezclar-pixel-modo.
    move pinta-rgb-num to pinta-guardada origen-pixel
    perform mirar-fondo
    if fon-a > 0
        if eg-mezcla < 12
            perform varying canal from 1 by 1 until canal > 3
                move ori-c(canal) to mez-s
                move fon-c(canal) to mez-b
                perform mezclar-canal
                move mez-r to res-c(canal)
            end-perform
        else
            perform mezclar-tono
        end-if
        if fon-a < 255
            perform varying canal from 1 by 1 until canal > 3
                move 0 to num-corto
                add prod(fon-a + 1 res-c(canal) + 1) to num-corto
                add prod(256 - fon-a ori-c(canal) + 1) to num-corto
                move num-corto to res-c(canal)
            end-perform
        end-if
        move resultado-pixel to pinta-rgb-num
    end-if
    perform poner-pixel
    move pinta-guardada to pinta-rgb-num.

*> mez-r = mezcla de mez-s (lo nuevo) sobre mez-b (lo que hay).
mezclar-canal.
    evaluate eg-mezcla
        when 1
            move prod(mez-s + 1 mez-b + 1) to mez-r
        when 2
            set mez-r-p to address of
                en-nada(mez-s + mez-b - prod(mez-s + 1 mez-b + 1) + 1)
        when 3
            move mez-s to mez-r
            if mez-b < mez-s
                move mez-b to mez-r
            end-if
        when 4
            move mez-s to mez-r
            if mez-b > mez-s
                move mez-b to mez-r
            end-if
        when 5
            move mez-s to num-doble
            move mez-b to mez-s
            move num-doble to mez-b
            perform mezclar-luz-fuerte
        when 6
            subtract mez-b from mez-s giving mez-r
            if mez-r < 0
                subtract mez-s from mez-b giving mez-r
            end-if
        when 7
            perform mezclar-luz-fuerte
        when 8
            evaluate true
                when mez-b = 0
                    move 0 to mez-r
                when mez-b >= 255 - mez-s
                    move 255 to mez-r
                when other
                    set mez-r-p to address of
                        en-nada(mez-b * 255 / (255 - mez-s) + 1)
            end-evaluate
        when 9
            evaluate true
                when mez-b = 255
                    move 255 to mez-r
                when 255 - mez-b >= mez-s
                    move 0 to mez-r
                when other
                    set mez-r-p to address of
                        en-nada(255 - (255 - mez-b) * 255 / mez-s + 1)
            end-evaluate
        when 10
            perform mezclar-luz-suave
        when 11
            set mez-r-p to address of
                en-nada(mez-s + mez-b - 2 * mez-s * mez-b / 255 + 1)
        when other
            move mez-s to mez-r
    end-evaluate.

mezclar-luz-fuerte.
    if mez-s < 128
        set mez-r-p to address of en-nada(2 * mez-s * mez-b / 255 + 1)
    else
        set mez-r-p to address of en-nada(
            255 - 2 * (255 - mez-s) * (255 - mez-b) / 255 + 1)
    end-if.

mezclar-luz-suave.
    if mez-s < 128
        set mez-r-p to address of en-nada(mez-b
            - (255 - 2 * mez-s) * mez-b / 255 * (255 - mez-b) / 255 + 1)
        exit paragraph
    end-if
    if mez-b < 64
        set mez-d-p to address of en-nada(
            ((16 * mez-b - 3060) * mez-b / 255 + 1020) * mez-b / 255 + 1)
    else
        compute raiz-de = mez-b * 255
        perform raiz-entera
        move raiz to mez-d
    end-if
    set mez-r-p to address of
        en-nada(mez-b + (2 * mez-s - 255) * (mez-d - mez-b) / 255 + 1).

*> Modos que mezclan tono, saturacion y brillo.
mezclar-tono.
    evaluate eg-mezcla
        when 12
            move fondo-pixel to resultado-pixel
            perform medir-saturacion
            move origen-pixel to resultado-pixel
            perform poner-saturacion
            move fondo-pixel to origen-pixel
        when 13
            move origen-pixel to resultado-pixel
            perform medir-saturacion
            move fondo-pixel to resultado-pixel
            perform poner-saturacion
            move fondo-pixel to origen-pixel
        when 14
            move origen-pixel to resultado-pixel
            move fondo-pixel to origen-pixel
        when other
            move fondo-pixel to resultado-pixel
    end-evaluate
    set mez-luz-p to address of en-nada((77 * ori-c(1) + 151 * ori-c(2)
        + 28 * ori-c(3)) / 256 + 1)
    move pinta-guardada to origen-pixel
    perform poner-brillo.

medir-saturacion.
    perform extremos-de-color
    subtract mez-min from mez-max giving mez-sat.

extremos-de-color.
    move res-c(1) to mez-min mez-max
    perform varying canal from 2 by 1 until canal > 3
        if res-c(canal) < mez-min
            move res-c(canal) to mez-min
        end-if
        if res-c(canal) > mez-max
            move res-c(canal) to mez-max
        end-if
    end-perform.

poner-saturacion.
    perform extremos-de-color
    perform varying canal from 1 by 1 until canal > 3
        if mez-max = mez-min
            move 0 to res-c(canal)
        else
            set mez-r-p to address of en-nada((res-c(canal) - mez-min)
                * mez-sat / (mez-max - mez-min) + 1)
            move mez-r to res-c(canal)
        end-if
    end-perform.

poner-brillo.
    set mez-d-p to address of en-nada(mez-luz - (77 * res-c(1)
        + 151 * res-c(2) + 28 * res-c(3)) / 256 + 1)
    perform varying canal from 1 by 1 until canal > 3
        add mez-d to res-c(canal)
    end-perform
    perform extremos-de-color
    perform varying canal from 1 by 1 until canal > 3
        move res-c(canal) to mez-r
        if mez-min < 0
            set mez-r-p to address of en-nada(mez-luz
                + (mez-r - mez-luz) * mez-luz / (mez-luz - mez-min) + 1)
        end-if
        if mez-max > 255
            set mez-r-p to address of en-nada(mez-luz
                + (mez-r - mez-luz) * (255 - mez-luz)
                / (mez-max - mez-luz) + 1)
        end-if
        if mez-r < 0
            move 0 to mez-r
        end-if
        if mez-r > 255
            move 255 to mez-r
        end-if
        move mez-r to res-c(canal)
    end-perform.

*> ------------------------------------------------- Mascara suave (gs)
*> Dibuja el grupo en una capa y usa su brillo o su opacidad como mascara.
leer-mascara-suave.
    move "SMask" to clave
    perform buscar-valor
    if val-pos = 0
        exit paragraph
    end-if
    move val-pos to suave-pos lugar
    perform leer-token
    if not es-dic-abre
        move 0 to eg-suave
        exit paragraph
    end-if
    if fr-apuntando = 1
        move 20 to fr-mal
        exit paragraph
    end-if
    if eg-mascara-tope >= max-mascaras or llamada-n >= 24 or capa-n > 36
        exit paragraph
    end-if
    add 1 to suave-n
    move suave-pos to dic-pos
    move 0 to sua-alfa(suave-n) sua-fondo(suave-n) sua-funcion(suave-n)
    move "S" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to lugar
        perform leer-token
        if tok-texto = "Alpha"
            move 1 to sua-alfa(suave-n)
        end-if
    end-if
    move "TR" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to fun-pos
        perform preparar-funcion
        if fn-tipo(fn-raiz) not = 8
            move fn-raiz to sua-funcion(suave-n)
        end-if
    end-if
    move suave-pos to dic-pos
    move "G" to clave
    perform buscar-valor
    if val-pos = 0
        subtract 1 from suave-n
        exit paragraph
    end-if
    move val-pos to stream-dic
    if sua-alfa(suave-n) = 0
        perform fondo-de-mascara
    end-if
    perform guardar-estado
    move 0 to eg-mascara eg-suave eg-rell-patron eg-traz-patron eg-mezcla
    move 0 to eg-color-fijo
    move 1 to eg-rell-esp eg-traz-esp
    move 255 to eg-alfa-rell eg-alfa-traz
    initialize eg-rell-col eg-traz-col
    move 1 to nueva-aislada sin-capa
    move 0 to nueva-calada
    perform abrir-capa
    perform dibujar-formulario
    perform cerrar-capa
    move pila-eg(eg-n) to eg
    subtract 1 from eg-n
    compute mascara-nueva = eg-mascara-tope + 1
    perform pasar-a-mascara
    move mascara-nueva to eg-suave eg-mascara-tope
    subtract 1 from suave-n.

*> El brillo de /BC, que es negro si no se dice nada.
fondo-de-mascara.
    move suave-pos to dic-pos
    move "BC" to clave
    move 32 to lista-pedidos
    perform leer-lista-numeros
    if lista-n = 0
        exit paragraph
    end-if
    move lista-numeros(1:256) to componentes
    evaluate lista-n
        when 3     move 2 to esp-indice
        when 4     move 3 to esp-indice
        when other move 1 to esp-indice
    end-evaluate
    move stream-dic to dic-pos
    move "Group" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to dic-pos
        move "CS" to clave
        perform buscar-valor
        if val-pos not = 0
            perform espacio-en-val
        end-if
    end-if
    perform convertir-color
    compute sua-fondo(suave-n) = (77 * color-r + 151 * color-g
        + 28 * color-b) / 256.

pasar-a-mascara.
    perform varying canal from 1 by 1 until canal > 256
        if sua-funcion(suave-n) = 0
            compute sua-valor(canal) = canal - 1
        else
            compute fun-ent(1) = (canal - 1) * 1000000000 / 255
            move sua-funcion(suave-n) to fn-i
            perform evaluar-en-tabla
            compute num-corto = fun-sal(1) * 255 / 1000000000
            if num-corto < 0
                move 0 to num-corto
            end-if
            if num-corto > 255
                move 255 to num-corto
            end-if
            move num-corto to sua-valor(canal)
        end-if
    end-perform
    move sua-valor(sua-fondo(suave-n) + 1) to num-corto
    compute tirada = eg-rec-x1 - eg-rec-x0
    if tirada < 1
        exit paragraph
    end-if
    perform varying fila from eg-rec-y0 by 1 until fila >= eg-rec-y1
        if fila-mia(fila + 1) = 0
            exit perform cycle
        end-if
        compute tapa-px = fila * ancho-px + eg-rec-x0 + 1
        compute mascara-px = (mascara-nueva - 1) * total-px + tapa-px
        if ht-texto(tapa-px:tirada) = low-values
            move num-corto to mk(mascara-px)
            move 1 to tirada-ini
            perform until tirada-ini >= tirada
                move tirada-ini to num-doble
                if num-doble > tirada - tirada-ini
                    subtract tirada-ini from tirada giving num-doble
                end-if
                move mk-texto(mascara-px:num-doble)
                    to mk-texto(mascara-px + tirada-ini:num-doble)
                add num-doble to tirada-ini
            end-perform
        else
            compute octeto-px = (tapa-px - 1) * 3 + 1
            perform tirada times
                move ha(tapa-px) to alfa
                if sua-alfa(suave-n) = 0
                    set mez-luz-p to address of en-nada((77 * hz(octeto-px)
                        + 151 * hz(octeto-px + 1)
                        + 28 * hz(octeto-px + 2)) / 256
                        + prod(256 - alfa sua-fondo(suave-n) + 1) + 1)
                    if mez-luz > 255
                        move 255 to mez-luz
                    end-if
                    move sua-valor(mez-luz + 1) to mk(mascara-px)
                else
                    move sua-valor(alfa + 1) to mk(mascara-px)
                end-if
                add 3 to octeto-px
                add 1 to tapa-px
                add 1 to mascara-px
            end-perform
        end-if
    end-perform.

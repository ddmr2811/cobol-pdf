*> ================================================== Matrices y caminos
*> Coordenadas del PDF y matrices: enteros por mil millones.
*> Coordenadas de la imagen: enteros con 16 bits de fraccion.

*> ctm = operando-matriz x ctm
multiplicar-ctm.
    if eg-grande = 1
        perform multiplicar-enorme
        exit paragraph
    end-if
    move eg-matriz to matriz-b
    move 0 to sp-mas
    move ma(1) to sp-a
    move mb(1) to sp-b
    move ma(2) to sp-c
    move mb(3) to sp-d
    perform sumar-productos
    move sp-r to ctm(1)
    move ma(1) to sp-a
    move mb(2) to sp-b
    move ma(2) to sp-c
    move mb(4) to sp-d
    perform sumar-productos
    move sp-r to ctm(2)
    move ma(3) to sp-a
    move mb(1) to sp-b
    move ma(4) to sp-c
    move mb(3) to sp-d
    perform sumar-productos
    move sp-r to ctm(3)
    move ma(3) to sp-a
    move mb(2) to sp-b
    move ma(4) to sp-c
    move mb(4) to sp-d
    perform sumar-productos
    move sp-r to ctm(4)
    move ma(5) to sp-a
    move mb(1) to sp-b
    move ma(6) to sp-c
    move mb(3) to sp-d
    move mb(5) to sp-mas
    perform sumar-productos
    move sp-r to ctm(5)
    move ma(5) to sp-a
    move mb(2) to sp-b
    move ma(6) to sp-c
    move mb(4) to sp-d
    move mb(6) to sp-mas
    perform sumar-productos
    move sp-r to ctm(6).

sumar-productos.
    if sp-a > sp-tope or sp-a < sp-suelo or sp-b > sp-tope or sp-b < sp-suelo
            or sp-c > sp-tope or sp-c < sp-suelo
            or sp-d > sp-tope or sp-d < sp-suelo
        compute sp-r = (sp-a * sp-b + sp-c * sp-d) / 1000000000 + sp-mas
        move 0 to sp-resto
        exit paragraph
    end-if
    set sp-ah-p to address of en-nada(sp-a / 1000000000 + 1)
    set sp-bh-p to address of en-nada(sp-b / 1000000000 + 1)
    set sp-ch-p to address of en-nada(sp-c / 1000000000 + 1)
    set sp-dh-p to address of en-nada(sp-d / 1000000000 + 1)
    set sp-resto-p to address of en-nada(
        (sp-a - sp-ah * 1000000000) * (sp-b - sp-bh * 1000000000)
        + (sp-c - sp-ch * 1000000000) * (sp-d - sp-dh * 1000000000) + 1)
    set sp-r-p to address of en-nada(sp-mas + sp-ah * sp-b
        + (sp-a - sp-ah * 1000000000) * sp-bh + sp-ch * sp-d
        + (sp-c - sp-ch * 1000000000) * sp-dh + sp-resto / 1000000000 + 1)
    set sp-resto-p to address of
        en-nada(sp-resto - sp-resto / 1000000000 * 1000000000 + 1)
    if sp-r > 0 and sp-resto < 0
        subtract 1 from sp-r
        add 1000000000 to sp-resto
    end-if
    if sp-r < 0 and sp-resto > 0
        add 1 to sp-r
        subtract 1000000000 from sp-resto
    end-if.

*> usu-x, usu-y -> pun-x, pun-y. Se acota a 16000 pixeles.
*> Cada producto se parte en cuatro para no pasar de 64 bits.
transformar-punto.
    if eg-grande = 1
        perform transformar-enorme
        exit paragraph
    end-if
    set usu-xe-p to address of en-nada(usu-x / 1000000000 + 1)
    set usu-xr-p to address of en-nada(usu-x - usu-xe * 1000000000 + 1)
    set usu-ye-p to address of en-nada(usu-y / 1000000000 + 1)
    set usu-yr-p to address of en-nada(usu-y - usu-ye * 1000000000 + 1)
    set pun-largo-x-p to address of en-nada(ctm(5)
        + ctm(1) * usu-xe + ctm(3) * usu-ye
        + ctm(1) / 1000000000 * usu-xr + ctm(3) / 1000000000 * usu-yr
        + ((ctm(1) - ctm(1) / 1000000000 * 1000000000) * usu-xr
        + (ctm(3) - ctm(3) / 1000000000 * 1000000000) * usu-yr)
        / 1000000000 + 1)
    set pun-largo-y-p to address of en-nada(ctm(6)
        + ctm(2) * usu-xe + ctm(4) * usu-ye
        + ctm(2) / 1000000000 * usu-xr + ctm(4) / 1000000000 * usu-yr
        + ((ctm(2) - ctm(2) / 1000000000 * 1000000000) * usu-xr
        + (ctm(4) - ctm(4) / 1000000000 * 1000000000) * usu-yr)
        / 1000000000 + 1)
    if pun-largo-x > 16000000000000
        move 16000000000000 to pun-largo-x
    end-if
    if pun-largo-x < -16000000000000
        move -16000000000000 to pun-largo-x
    end-if
    if pun-largo-y > 16000000000000
        move 16000000000000 to pun-largo-y
    end-if
    if pun-largo-y < -16000000000000
        move -16000000000000 to pun-largo-y
    end-if
    set pun-largo-x-p to address of
        en-nada(pun-largo-x * 65536 / 1000000000 + 1)
    set pun-largo-y-p to address of
        en-nada(pun-largo-y * 65536 / 1000000000 + 1)
    move pun-corto-x to pun-x
    move pun-corto-y to pun-y.

acotar-punto.
    if pun-largo-x > 1048576000
        move 1048576000 to pun-largo-x
    end-if
    if pun-largo-x < -1048576000
        move -1048576000 to pun-largo-x
    end-if
    if pun-largo-y > 1048576000
        move 1048576000 to pun-largo-y
    end-if
    if pun-largo-y < -1048576000
        move -1048576000 to pun-largo-y
    end-if
    move pun-corto-x to pun-x
    move pun-corto-y to pun-y.

*> ruta-tipo: 1 inicio, 0 vertice, 2 punto interior de curva, 4 cierre.
ruta-mover.
    if ruta-n > 0
        if ruta-tipo(ruta-n) = 1
            subtract 1 from ruta-n
        end-if
    end-if
    if ruta-n < max-ruta
        add 1 to ruta-n
    end-if
    move pun-x to ruta-x(ruta-n) inicio-x
    move pun-y to ruta-y(ruta-n) inicio-y
    move 1 to ruta-tipo(ruta-n)
    if eg-grande = 1
        move punto-gran to actual-gran inicio-gran
    end-if.

ruta-asegurar-inicio.
    if ruta-n = 0
        move 1 to ruta-n
        move pun-x to ruta-x(1) inicio-x
        move pun-y to ruta-y(1) inicio-y
        move 1 to ruta-tipo(1)
    else
        if ruta-tipo(ruta-n) = 4 and ruta-n < max-ruta
            add 1 to ruta-n
            move inicio-x to ruta-x(ruta-n)
            move inicio-y to ruta-y(ruta-n)
            move 1 to ruta-tipo(ruta-n)
        end-if
    end-if.

ruta-linea.
    if eg-grande = 1
        perform linea-enorme
        exit paragraph
    end-if
    perform ruta-asegurar-inicio
    if ruta-n < max-ruta
        add 1 to ruta-n
    else
        move "figura con demasiados puntos" to fallo-detalle
        perform avisar
    end-if
    move pun-x to ruta-x(ruta-n)
    move pun-y to ruta-y(ruta-n)
    move 0 to ruta-tipo(ruta-n).

ruta-cerrar.
    if eg-grande = 1 and ruta-n > 0
        if ruta-tipo(ruta-n) not = 4
            move inicio-gran to punto-gran
            perform linea-enorme
        end-if
    end-if
    if ruta-n > 0
        if ruta-tipo(ruta-n) not = 4
            if ruta-n < max-ruta
                add 1 to ruta-n
            end-if
            move inicio-x to ruta-x(ruta-n)
            move inicio-y to ruta-y(ruta-n)
            move 4 to ruta-tipo(ruta-n)
        end-if
    end-if.

*> Curva de Bezier desde el ultimo punto con controles cur-x/y(2..4).
*> Diferencias hacia delante con 32 bits extra: el punto es la mitad alta.
*> Los tramos se separan de la curva un octavo de pixel como mucho.
ruta-curva.
    move cur-x(2) to pun-x
    move cur-y(2) to pun-y
    perform ruta-asegurar-inicio
    move ruta-x(ruta-n) to cur-x(1)
    move ruta-y(ruta-n) to cur-y(1)
    move 0 to flecha
    perform varying eje from 1 by 1 until eje > 2
        set segunda-p to address of
            en-nada(cur(eje 1) - 2 * cur(eje 2) + cur(eje 3) + 1)
        perform medir-flecha
        set segunda-p to address of
            en-nada(cur(eje 2) - 2 * cur(eje 3) + cur(eje 4) + 1)
        perform medir-flecha
    end-perform
    evaluate true
        when flecha < 11000    move 0 to orden-curva
        when flecha < 44000    move 1 to orden-curva
        when flecha < 176000   move 2 to orden-curva
        when flecha < 704000   move 3 to orden-curva
        when flecha < 2816000  move 4 to orden-curva
        when flecha < 11264000 move 5 to orden-curva
        when other            move 6 to orden-curva
    end-evaluate
    if orden-curva = 0
        move cur-x(4) to pun-x
        move cur-y(4) to pun-y
        perform ruta-linea
        exit paragraph
    end-if
    move potencia-curva(orden-curva 1) to paso-1
    move potencia-curva(orden-curva 2) to paso-2
    move potencia-curva(orden-curva 3) to paso-3
    perform varying eje from 1 by 1 until eje > 2
        set coef-c-p to address of
            en-nada(3 * (cur(eje 2) - cur(eje 1)) + 1)
        set coef-b-p to address of
            en-nada(3 * (cur(eje 3) - cur(eje 2)) - coef-c + 1)
        set coef-a-p to address of
            en-nada(cur(eje 4) - cur(eje 1) - coef-b - coef-c + 1)
        compute dif-0(eje) = cur(eje 1) * 4294967296 + 2147483648
        set dif-3-p(eje) to address of en-nada(6 * coef-a * paso-3 + 1)
        set dif-2-p(eje) to address of
            en-nada(dif-3(eje) + 2 * coef-b * paso-2 + 1)
        set dif-1-p(eje) to address of en-nada(
            coef-a * paso-3 + coef-b * paso-2 + coef-c * paso-1 + 1)
    end-perform
    move pot-dos(orden-curva + 1) to tramos
    perform varying tramo from 1 by 1 until tramo >= tramos
        perform varying eje from 1 by 1 until eje > 2
            set dif-0-p(eje) to address of
                en-nada(dif-0(eje) + dif-1(eje) + 1)
            set dif-1-p(eje) to address of
                en-nada(dif-1(eje) + dif-2(eje) + 1)
            set dif-2-p(eje) to address of
                en-nada(dif-2(eje) + dif-3(eje) + 1)
        end-perform
        if ruta-n < max-ruta
            add 1 to ruta-n
        end-if
        move dif-alta(1) to ruta-x(ruta-n)
        move dif-alta(2) to ruta-y(ruta-n)
        move 2 to ruta-tipo(ruta-n)
    end-perform
    move cur-x(4) to pun-x
    move cur-y(4) to pun-y
    perform ruta-linea.

medir-flecha.
    if segunda < 0
        set segunda-p to address of en-nada(0 - segunda + 1)
    end-if
    if segunda > flecha
        move segunda to flecha
    end-if.

*> ============================================================== Figuras
*> Una figura es un conjunto de aristas repartidas por subfila de inicio.
*> Hay 8 subfilas por pixel y 256 pasos horizontales.
iniciar-figura.
    move 0 to arista-n figura-bordes
    move 999999 to figura-ini
    move -1 to figura-fin
    if eg-recorte-caja not = recorte-ultimo
        move eg-recorte-caja to recorte-ultimo
        compute recorte-sub-ini = eg-rec-y0 * 8
        compute recorte-sub-fin = eg-rec-y1 * 8
        compute recorte-xa = eg-rec-x0 * 65536
        compute recorte-xb = eg-rec-x1 * 65536
    end-if.

*> Arista de (ari-xa, ari-ya) a (ari-xb, ari-yb).
anadir-arista.
    if ari-ya = ari-yb
        exit paragraph
    end-if
    move 1 to ari-giro
    if ari-ya > ari-yb
        move -1 to ari-giro
        move ari-xa to num-doble
        move ari-xb to ari-xa
        move num-doble to ari-xb
        move ari-ya to num-doble
        move ari-yb to ari-ya
        move num-doble to ari-yb
    end-if
    set producto-p to address of en-nada((ari-ya + cero) * 8 + 32761)
    move producto-alto to sub-a
    set producto-p to address of en-nada((ari-yb + cero) * 8 + 32761)
    move producto-alto to sub-b
    if sub-a < recorte-sub-ini
        move recorte-sub-ini to sub-a
    end-if
    if sub-b > recorte-sub-fin
        move recorte-sub-fin to sub-b
    end-if
    if sub-a >= sub-b or arista-n >= max-aristas
        exit paragraph
    end-if
    add 1 to arista-n
    if ari-xa = ari-xb
        move ari-xa to ar-x(arista-n)
        set ar-dx-p(arista-n) to null
    else
        set ari-alto-p to address of en-nada(ari-yb + cero - ari-ya + 1)
        set ari-ancho-p to address of en-nada(ari-xb + cero - ari-xa + 1)
        set producto-p to address of en-nada(ari-xa
            + (sub-a * 8192 + 4096 - ari-ya) * ari-ancho / ari-alto + 1)
        move producto-bajo to ar-x(arista-n)
        set ar-dx-p(arista-n) to null
        move sub-a to ahi
        add 1 to ahi
        if sub-b > ahi
            if ari-ancho < 0
                set ar-dx-p(arista-n) to address of en-nada(
                    (ari-ancho * 536870912 - ari-alto / 2)
                    / ari-alto + 1)
            else
                set ar-dx-p(arista-n) to address of en-nada(
                    (ari-ancho * 536870912 + ari-alto / 2)
                    / ari-alto + 1)
            end-if
        end-if
    end-if
    move sub-b to ar-fin(arista-n)
    move ari-giro to ar-giro(arista-n)
    add sub-b to figura-bordes
    subtract sub-a from figura-bordes
    move cubo(sub-a + 1) to ar-sig(arista-n)
    move arista-n to cubo(sub-a + 1)
    if sub-a < figura-ini
        move sub-a to figura-ini
    end-if
    if sub-b > figura-fin
        move sub-b to figura-fin
    end-if.

*> Todas las subrutas se cierran para rellenar.
figura-desde-ruta.
    perform iniciar-figura
    move 0 to ini-tramo
    perform varying ruta-i from 1 by 1 until ruta-i > ruta-n
        if ruta-tipo(ruta-i) = 1
            perform cerrar-subruta-figura
            move ruta-i to ini-tramo
        else
            move ruta-x(ruta-i - 1) to ari-xa
            move ruta-y(ruta-i - 1) to ari-ya
            move ruta-x(ruta-i) to ari-xb
            move ruta-y(ruta-i) to ari-yb
            perform anadir-arista
        end-if
    end-perform
    perform cerrar-subruta-figura.

cerrar-subruta-figura.
    if ini-tramo > 0
        move ruta-x(ruta-i - 1) to ari-xa
        move ruta-y(ruta-i - 1) to ari-ya
        move ruta-x(ini-tramo) to ari-xb
        move ruta-y(ini-tramo) to ari-yb
        perform anadir-arista
    end-if.

*> Dos lados derechos y filas enteras, con un color opaco: todas las filas son
*> iguales y la cobertura se calcula una vez. Deja entera = 1 si vale.
llenar-entera.
    move 0 to entera
    if arista-n not = 2 or destino not = 1 or pintura not = 1
            or eg-mascara not = 0 or pinta-alfa not = 255
            or eg-mezcla not = 0 or eg-suave not = 0 or calada-ya not = 0
            or forma-ya not = 0 or capa-n not = 0
        exit paragraph
    end-if
    divide figura-ini by 8 giving fila remainder sub-a
    divide figura-fin by 8 giving entera-fin remainder sub-b
    if sub-a not = 0 or sub-b not = 0
            or ar-fin(1) not = ar-fin(2) or ar-sig(1) not = 0
            or ar-sig(2) not = 1 or ar-dx-p(1) not = null
            or ar-dx-p(2) not = null
        exit paragraph
    end-if
    compute tramo-xa = function max(recorte-xa
        function min(ar-x(1) ar-x(2)))
    compute tramo-xb = function min(recorte-xb
        function max(ar-x(1) ar-x(2)))
    if tramo-xa >= tramo-xb or tramo-xa-ent = tramo-xb-ent
        exit paragraph
    end-if
    move 1 to entera
    move 0 to cubo(figura-ini + 1)
    perform preparar-fila-color
    move tramo-xa-ent to entera-de
    move tramo-xb-ent to entera-a
    if tramo-xa-frac not = 0
        add 1 to entera-de
    end-if
    compute tirada = (entera-a - entera-de) * 3
    perform until fila >= entera-fin
        if fila-mia(fila + 1) = 1
            compute octeto-px = (fila * ancho-px + entera-de) * 3 + 1
            if tirada > 0
                move fila-color(1:tirada) to lienzo-texto(octeto-px:tirada)
            end-if
            if tramo-xa-frac not = 0
                subtract 3 from octeto-px
                compute cubierto = (256 - tramo-xa-frac) * 8
                move alfa-de(cubierto + 1) to alfa
                perform mezclar-pixel
                add 3 to octeto-px
            end-if
            if tramo-xb-frac not = 0
                add tirada to octeto-px
                compute cubierto = tramo-xb-frac * 8
                move alfa-de(cubierto + 1) to alfa
                perform mezclar-pixel
            end-if
        end-if
        add 1 to fila
    end-perform.

*> regla-par: 0 nonzero, 1 even-odd. Pinta segun destino y pintura.
rasterizar.
    if figura-fin < 0
        exit paragraph
    end-if
    move 0 to activa-n desorden densa revuelta
    set ahi-p to address of en-nada(figura-ini / 8 + 1)
    move ahi to fila
    set ahi-p to address of en-nada(figura-ini - ahi * 8 + 1)
    move ahi to sub-en-fila
    move figura-ini to subfila
    move 999999 to toca-min
    move -1 to toca-max
    if arista-n > 20000
        perform mirar-reparto
    end-if
    move fila-mia(fila + 1) to esta-fila-mia
    perform until subfila >= figura-fin
        move activa-n to viejas-n
        if revuelta = 1
            move 0 to viejas-n revuelta
        end-if
        move cubo(subfila + 1) to arista
        if arista not = 0
            move 1 to desorden
            move 0 to cubo(subfila + 1)
            perform until arista = 0
                add 1 to activa-n
                move ar-x(arista) to act-x(activa-n)
                move 32768 to act-x-resto(activa-n)
                set act-dx-p(activa-n) to ar-dx-p(arista)
                move ar-fin(arista) to act-fin(activa-n)
                move ar-giro(arista) to act-giro(activa-n)
                move ar-sig(arista) to arista
            end-perform
        end-if
        if activa-n > 1 and esta-fila-mia = 1
            if activa-n > max-ordenadas
                move 1 to densa
            end-if
            if densa = 1
                perform cubrir-densa
            else
                if desorden = 1
                    perform ordenar-activas
                end-if
                perform cubrir-subfila
            end-if
        end-if
        add 1 to subfila
        move 0 to queda-n desorden
        move x-minima to ultima-x
        move cubo(subfila + 1) to arista
        perform varying activa from 1 by 1 until activa > activa-n
            if act-fin(activa) <= subfila
*>              La que empieza a menos de un pixel de donde otra acaba es
*>              su continuacion: en su hueco no hay que ordenar. Con muchas
*>              a la vez puede ser casualidad, y se ordenan aparte.
                move 0 to ahi-64
                if arista not = 0 and activa-n < 64
                    set ahi-p to address of en-nada(ar-x(arista) + cero
                        - act-x(activa) + 65536 + 1)
                end-if
                if ahi-64 > 0 and ahi-64 < 131072
                    add 1 to queda-n
                    move ar-x(arista) to act-x(queda-n)
                    move 32768 to act-x-resto(queda-n)
                    set act-dx-p(queda-n) to ar-dx-p(arista)
                    move ar-fin(arista) to act-fin(queda-n)
                    move ar-giro(arista) to act-giro(queda-n)
                    move ar-sig(arista) to arista
                    if act-x(queda-n) < ultima-x
                        move 1 to desorden
                    end-if
                    move act-x(queda-n) to ultima-x
                end-if
            else
                add 1 to queda-n
                if queda-n not = activa
                    move act(activa) to act(queda-n)
                end-if
                set act-x-p(queda-n) to address of en-nada(
                    act-x-fina(queda-n) + act-dx(queda-n) + 1)
                if act-x(queda-n) < ultima-x
                    move 1 to desorden
                end-if
                move act-x(queda-n) to ultima-x
            end-if
        end-perform
        move queda-n to activa-n
        move arista to cubo(subfila + 1)
        add 1 to sub-en-fila
        if sub-en-fila = 8 or subfila >= figura-fin
            if toca-max >= 0
                perform emitir-fila
                move 999999 to toca-min
                move -1 to toca-max
            end-if
            move 0 to sub-en-fila
            add 1 to fila
            move esta-fila-mia to otra-fila-mia
            move fila-mia(fila + 1) to esta-fila-mia
*>          Tras las filas de otros procesos nada garantiza el orden.
            if esta-fila-mia = 1 and otra-fila-mia = 0
                move 1 to desorden revuelta
            end-if
        end-if
    end-perform.

*> Entre subfilas vecinas el orden casi no cambia, asi que basta insertar. Las
*> aristas que empiezan se ordenan aparte y se intercalan.
ordenar-activas.
    move 1 to orden-ini
    move viejas-n to orden-fin
    perform insertar-activas
    if viejas-n = activa-n
        exit paragraph
    end-if
    move viejas-n to orden-ini
    add 1 to orden-ini
    move activa-n to orden-fin
    move orden-ini to ahi
    add 24 to ahi
    if orden-fin > ahi
        move 1093 to hueco
        perform until hueco < 4
            if hueco < orden-fin - orden-ini
                perform acercar-activas
            end-if
            set ahi-p to address of en-nada(hueco / 3 + 1)
            move ahi to hueco
        end-perform
    end-if
    perform insertar-activas
    if viejas-n = 0
        exit paragraph
    end-if
    if act-x(viejas-n) <= act-x(viejas-n + 1)
        exit paragraph
    end-if
    move activa-n to nueva
    subtract viejas-n from nueva
    perform varying activa from 1 by 1 until activa > nueva
        move act(viejas-n + activa) to act-nueva(activa)
    end-perform
    move viejas-n to previa
    move activa-n to activa
    perform until nueva = 0 or previa = 0
        if act-x(previa) > nueva-x(nueva)
            move act(previa) to act(activa)
            subtract 1 from previa
        else
            move act-nueva(nueva) to act(activa)
            subtract 1 from nueva
        end-if
        subtract 1 from activa
    end-perform
    perform until nueva = 0
        move act-nueva(nueva) to act(nueva)
        subtract 1 from nueva
    end-perform.

*> Una pasada del metodo de Shell: compara cada arista con las de hueco en
*> hueco, para que la insercion final apenas tenga que moverlas.
acercar-activas.
    move orden-ini to activa
    add hueco to activa
    perform until activa > orden-fin
        move activa to previa
        subtract hueco from previa
        if act-x(previa) > act-x(activa)
            move act(activa) to act-suelta
            perform until previa < orden-ini
                if act-x(previa) <= suelta-x
                    exit perform
                end-if
                move act(previa) to act(previa + hueco)
                subtract hueco from previa
            end-perform
            move act-suelta to act(previa + hueco)
        end-if
        add 1 to activa
    end-perform.

insertar-activas.
    move orden-ini to activa
    add 1 to activa
    perform until activa > orden-fin
        move activa to previa
        subtract 1 from previa
        if act-x(previa) > act-x(activa)
            move act(activa) to act-suelta
            perform until previa < orden-ini
                if act-x(previa) <= suelta-x
                    exit perform
                end-if
                move act(previa) to act(previa + 1)
                subtract 1 from previa
            end-perform
            move act-suelta to act(previa + 1)
        end-if
        add 1 to activa
    end-perform.

*> Suma en acum la parte de cada pixel que cubren los tramos interiores.
cubrir-subfila.
    if activa-n = 2
        move act-x(1) to tramo-xa
        move act-x(2) to tramo-xb
        if tramo-xa < recorte-xa
            move recorte-xa to tramo-xa
        end-if
        if tramo-xb > recorte-xb
            move recorte-xb to tramo-xb
        end-if
        if tramo-xb > tramo-xa
            perform sumar-tramo
        end-if
        exit paragraph
    end-if
    move 0 to giros
    perform varying activa from 1 by 1 until activa > activa-n
        if giros = 0
            move act-x(activa) to tramo-xa
            if regla-par = 1
                move 1 to giros
            else
                add act-giro(activa) to giros
            end-if
        else
            if regla-par = 1
                move 0 to giros
            else
                add act-giro(activa) to giros
            end-if
            if giros = 0
                move act-x(activa) to tramo-xb
                if tramo-xa < recorte-xa
                    move recorte-xa to tramo-xa
                end-if
                if tramo-xb > recorte-xb
                    move recorte-xb to tramo-xb
                end-if
                if tramo-xb > tramo-xa
                    move 1 to celda
                    add tramo-xa-ent to celda
                    if celda <= toca-min
                        move celda to toca-min
                    end-if
                    add 256 to acum(celda)
                    subtract tramo-xa-frac from acum(celda)
                    add tramo-xa-frac to acum(celda + 1)
                    move 1 to celda
                    add tramo-xb-ent to celda
                    if celda > toca-max
                        move celda to toca-max
                    end-if
                    subtract 256 from acum(celda)
                    add tramo-xb-frac to acum(celda)
                    subtract tramo-xb-frac from acum(celda + 1)
                end-if
            end-if
        end-if
    end-perform.

cubrir-densa.
    divide recorte-xa by 256 giving cubeta-ini
    divide recorte-xb by 256 giving cubeta-fin
    perform varying activa from 1 by 1 until activa > activa-n
        move act-x(activa) to tramo-xa
        if tramo-xa < recorte-xa
            move recorte-xa to tramo-xa
        end-if
        if tramo-xa > recorte-xb
            move recorte-xb to tramo-xa
        end-if
        set cubeta-p to address of en-nada(tramo-xa / 256 + 2)
        if regla-par = 1
            add 1 to giro-en(cubeta)
        else
            add act-giro(activa) to giro-en(cubeta)
        end-if
    end-perform
    move 0 to giros
    add 1 to cubeta-ini cubeta-fin
    perform varying cubeta from cubeta-ini by 1 until cubeta > cubeta-fin
        if giro-en(cubeta) not = 0
            if giros = 0
                set producto-p to address of en-nada(cubeta * 256 - 255)
                move producto-bajo to tramo-xa
                add giro-en(cubeta) to giros
                perform reducir-giros
            else
                add giro-en(cubeta) to giros
                perform reducir-giros
                if giros = 0
                    set producto-p to address of
                        en-nada(cubeta * 256 - 255)
                    move producto-bajo to tramo-xb
                    perform sumar-tramo
                end-if
            end-if
            move 0 to giro-en(cubeta)
        end-if
    end-perform.

reducir-giros.
    if regla-par = 1
        set ahi-p to address of en-nada((giros b-and 1) + 1)
        move ahi to giros
    end-if.

*> Lo mismo que hace cubrir-subfila con cada tramo, ya recortado.
sumar-tramo.
    move 1 to celda
    add tramo-xa-ent to celda
    if celda <= toca-min
        move celda to toca-min
    end-if
    add 256 to acum(celda)
    subtract tramo-xa-frac from acum(celda)
    add tramo-xa-frac to acum(celda + 1)
    move 1 to celda
    add tramo-xb-ent to celda
    if celda > toca-max
        move celda to toca-max
    end-if
    subtract 256 from acum(celda)
    add tramo-xb-frac to acum(celda)
    subtract tramo-xb-frac from acum(celda + 1).

*> Recorre los pixeles tocados de la fila y pinta los que tienen cobertura.
emitir-fila.
    move 0 to cubierto
    set ahi-p to address of en-nada(fila * ancho-px + 1)
    move ahi to desplaz-fila
    evaluate true
        when destino = 2
            perform emitir-fila-mascara
        when destino = 3
            perform emitir-fila-aplazada
        when pintura = 1 and eg-mascara = 0 and pinta-alfa = 255
                and eg-mezcla = 0 and eg-suave = 0 and calada-ya = 0
                and forma-ya = 0
            perform emitir-fila-lisa
        when other
            perform emitir-fila-general
    end-evaluate
    move 0 to acum(toca-max + 1) acum(toca-max + 2).

emitir-fila-lisa.
    move desplaz-fila to octeto-px
    add toca-min to octeto-px
    subtract 1 from octeto-px
    move octeto-px to num-doble
    add num-doble to octeto-px
    add num-doble to octeto-px
    add 1 to octeto-px
    move toca-min to celda
    perform until celda > toca-max
        add acum(celda) to cubierto
        move 0 to acum(celda)
        if cubierto = 2048
            move celda to tirada-ini
            add 1 to celda
            perform saltar-iguales
            move celda to tirada
            subtract tirada-ini from tirada
            if capa-n > 0
                move desplaz-fila to tapa-px
                add tirada-ini to tapa-px
                move all x"FF" to tp-texto(tapa-px:tirada)
            end-if
            if tirada < 6
                perform tirada times
                    move pinta-rgb to lienzo-texto(octeto-px:3)
                    add 3 to octeto-px
                end-perform
            else
                move tirada to num-doble
                add num-doble to tirada
                add num-doble to tirada
                perform preparar-fila-color
                move fila-color(1:tirada) to lienzo-texto(octeto-px:tirada)
                add tirada to octeto-px
            end-if
        else
            if cubierto > 0
                move alfa-de(cubierto + 1) to alfa
                perform mezclar-pixel
                if capa-n > 0
                    move desplaz-fila to tapa-px
                    add celda to tapa-px
                    perform sumar-tapa
                end-if
                add 3 to octeto-px
                add 1 to celda
            else
                move celda to tirada-ini
                add 1 to celda
                perform saltar-iguales
                move celda to tirada
                subtract tirada-ini from tirada
                move tirada to num-doble
                add num-doble to tirada
                add num-doble to tirada
                add tirada to octeto-px
            end-if
        end-if
    end-perform.

*> Lleva celda al siguiente cambio de cobertura, o detras de la figura.
saltar-iguales.
    set ahi-p to address of en-nada((toca-max - 1) / 8 + 2)
    move ahi to acum-bloque-fin
    perform until celda > toca-max
        if acum(celda) not = 0
            exit paragraph
        end-if
        add 1 to celda
        set ahi-p to address of en-nada((celda b-and 7) + 1)
        if ahi = 1
            set ahi-p to address of en-nada(celda / 8 + 2)
            move ahi to acum-bloque
            perform until acum-bloque > acum-bloque-fin
                if acum-ocho(acum-bloque) not = ocho-ceros
                    exit perform
                end-if
                add 1 to acum-bloque
            end-perform
            set ahi-p to address of en-nada(acum-bloque * 8 - 6)
            move ahi to celda
        end-if
    end-perform
    move toca-max to celda
    add 1 to celda.

*> Una fila entera ya pintada del color actual, para copiar tiradas.
preparar-fila-color.
    if pinta-rgb not = fila-color-rgb
        move pinta-rgb to fila-color-rgb
        move pinta-rgb to fila-color(1:3)
        move 3 to num-corto
        perform until num-corto > 6144
            move fila-color(1:num-corto) to fila-color(num-corto + 1:num-corto)
            add num-corto to num-corto
        end-perform
    end-if.

*> lienzo = color * alfa + lienzo * (1 - alfa), con tabla de productos.
mezclar-pixel.
    move 256 to resto-alfa
    subtract alfa from resto-alfa
    move 0 to mezcla fondo
    add lz(octeto-px) to fondo
    add prod(alfa + 1 pinta-r + 1) to mezcla
    add prod(resto-alfa fondo + 1) to mezcla
    move mezcla-octeto to lz(octeto-px)
    move 0 to mezcla fondo
    add lz(octeto-px + 1) to fondo
    add prod(alfa + 1 pinta-g + 1) to mezcla
    add prod(resto-alfa fondo + 1) to mezcla
    move mezcla-octeto to lz(octeto-px + 1)
    move 0 to mezcla fondo
    add lz(octeto-px + 2) to fondo
    add prod(alfa + 1 pinta-b + 1) to mezcla
    add prod(resto-alfa fondo + 1) to mezcla
    move mezcla-octeto to lz(octeto-px + 2).

emitir-fila-general.
    set ahi-p to address of en-nada((desplaz-fila + toca-min - 1) * 3 + 2)
    move ahi to octeto-px
    set ahi-p to address of en-nada((eg-mascara - 1) * (total-px + cero)
        + desplaz-fila + toca-min + 1)
    move ahi to mascara-px
    set ahi-p to address of en-nada((eg-suave - 1) * (total-px + cero)
        + desplaz-fila + toca-min + 1)
    move ahi to suave-px
    move desplaz-fila to tapa-px
    add toca-min to tapa-px
    if pintura not = 1
        perform preparar-fila-pintura
    end-if
    perform varying celda from toca-min by 1 until celda > toca-max
        add acum(celda) to cubierto
        move 0 to acum(celda)
        if cubierto > 0
            move alfa-de(cubierto + 1) to alfa
            if eg-mascara not = 0
                move 1 to num-doble
                add mk(mascara-px) to num-doble
                move 0 to num-corto
                add prod(alfa + 1 num-doble) to num-corto
                move num-corto to alfa
            end-if
            if pintura not = 1 and alfa > 0
                perform tomar-color-pixel
            end-if
            move alfa to forma
            if eg-suave not = 0
                move 1 to num-doble
                add mk(suave-px) to num-doble
                move 0 to num-corto
                add prod(alfa + 1 num-doble) to num-corto
                move num-corto to alfa
            end-if
            if pinta-alfa not = 255
                move 0 to num-corto
                add prod(alfa + 1 pinta-alfa + 1) to num-corto
                move num-corto to alfa
            end-if
            if alfa > 0
                evaluate true
                    when eg-mezcla not = 0
                        perform mezclar-pixel-modo
                    when capa-n > 0
                        perform poner-pixel
                    when other
                        perform mezclar-pixel
                end-evaluate
            end-if
        end-if
        add 3 to octeto-px
        add 1 to mascara-px
        add 1 to suave-px
        add 1 to tapa-px
    end-perform.

*> La mascara nueva es la cobertura por la mascara anterior.
emitir-fila-mascara.
    set ahi-p to address of en-nada((mascara-nueva - 1) * (total-px + cero)
        + desplaz-fila + toca-min + 1)
    move ahi to octeto-px
    set ahi-p to address of en-nada((eg-mascara - 1) * (total-px + cero)
        + desplaz-fila + toca-min + 1)
    move ahi to mascara-px
    if pintura = 3
        perform preparar-fila-pintura
    end-if
    perform varying celda from toca-min by 1 until celda > toca-max
        add acum(celda) to cubierto
        move 0 to acum(celda)
        if cubierto > 0
            move alfa-de(cubierto + 1) to alfa
            if pintura = 3
                perform tomar-pixel-imagen
            end-if
            if eg-mascara not = 0
                move 1 to num-doble
                add mk(mascara-px) to num-doble
                move prod(alfa + 1 num-doble) to mk(octeto-px)
            else
                move alfa-octeto to mk(octeto-px)
            end-if
        end-if
        add 1 to octeto-px
        add 1 to mascara-px
    end-perform.

*> ============================================================== Recorte
*> Recorta con la ruta actual. Un rectangulo recto solo ajusta los limites.
recortar-con-ruta.
    if apl-activa = 1
        perform es-ruta-rectangulo
        if es-rectangulo = 1 or ruta-n = 0
                or eg-mascara <= eg-mascara-base
            perform soltar-aplazado
        end-if
    end-if
    perform ajustar-recorte
    if eg-rec-x1 = 0
        perform soltar-aplazado
        exit paragraph
    end-if
    perform es-ruta-rectangulo
    if es-rectangulo = 1
        exit paragraph
    end-if
    move 1 to apl-recortado
    if apl-activa = 1
        perform figura-desde-ruta
        perform recortar-aplazado
        exit paragraph
    end-if
    if eg-mascara-tope >= max-mascaras and eg-mascara-libre = 0
        move "demasiados recortes anidados" to fallo-detalle
        perform avisar
        exit paragraph
    end-if
    perform figura-desde-ruta
    perform recortar-con-figura.

ajustar-recorte.
    perform medir-ruta
    if caja-x0 > eg-rec-x0 move caja-x0 to eg-rec-x0 end-if
    if caja-y0 > eg-rec-y0 move caja-y0 to eg-rec-y0 end-if
    if caja-x1 < eg-rec-x1 move caja-x1 to eg-rec-x1 end-if
    if caja-y1 < eg-rec-y1 move caja-y1 to eg-rec-y1 end-if
    if eg-rec-x0 >= eg-rec-x1 or eg-rec-y0 >= eg-rec-y1
        move 0 to eg-rec-x0 eg-rec-x1 eg-rec-y0 eg-rec-y1
    end-if.

*> La figura ya preparada pasa a ser la mascara de recorte.
recortar-con-figura.
    if eg-mascara-libre > 0
        move eg-mascara-libre to mascara-nueva
    else
        compute mascara-nueva = eg-mascara-tope + 1
    end-if
    compute tirada = eg-rec-x1 - eg-rec-x0
    perform varying fila from eg-rec-y0 by 1 until fila >= eg-rec-y1
        if fila-mia(fila + 1) = 1
            set ahi-p to address of en-nada((mascara-nueva - 1)
                * (total-px + cero) + fila * ancho-px + eg-rec-x0 + 2)
            move ahi to octeto-px
            move low-values to mk-texto(octeto-px:tirada)
        end-if
    end-perform
    move 2 to destino
    perform rasterizar
    move 1 to destino
    move 0 to eg-mascara-libre
    if eg-mascara > eg-mascara-base
        move eg-mascara to eg-mascara-libre
    end-if
    move mascara-nueva to eg-mascara
    if mascara-nueva > eg-mascara-tope
        move mascara-nueva to eg-mascara-tope
    end-if.

*> Limites de la ruta en pixeles enteros, hacia fuera.
medir-ruta.
    move x-maxima to min-x min-y
    move x-minima to max-x max-y
    perform varying ruta-i from 1 by 1 until ruta-i > ruta-n
        if ruta-x(ruta-i) < min-x move ruta-x(ruta-i) to min-x end-if
        if ruta-x(ruta-i) > max-x move ruta-x(ruta-i) to max-x end-if
        if ruta-y(ruta-i) < min-y move ruta-y(ruta-i) to min-y end-if
        if ruta-y(ruta-i) > max-y move ruta-y(ruta-i) to max-y end-if
    end-perform
    if ruta-n = 0
        move 0 to caja-x0 caja-y0 caja-x1 caja-y1
        exit paragraph
    end-if
    set producto-p to address of en-nada(min-x + cero + 67)
    move producto-alto to caja-x0
    set producto-p to address of en-nada(min-y + cero + 67)
    move producto-alto to caja-y0
    set producto-p to address of en-nada(max-x + cero + 65470)
    move producto-alto to caja-x1
    set producto-p to address of en-nada(max-y + cero + 65470)
    move producto-alto to caja-y1.

es-ruta-rectangulo.
    move 0 to es-rectangulo
    if ruta-n < 4 or ruta-n > 6
        exit paragraph
    end-if
    perform varying ruta-i from 2 by 1 until ruta-i > ruta-n
        if ruta-tipo(ruta-i) = 1 or ruta-tipo(ruta-i) = 2
            exit paragraph
        end-if
        if ruta-x(ruta-i) not = ruta-x(ruta-i - 1)
                and ruta-y(ruta-i) not = ruta-y(ruta-i - 1)
            exit paragraph
        end-if
    end-perform
    if ruta-x(ruta-n) not = ruta-x(1) and ruta-y(ruta-n) not = ruta-y(1)
        exit paragraph
    end-if
    if ruta-x(1) not = ruta-x(3) and ruta-y(1) not = ruta-y(3)
        move 1 to es-rectangulo
    end-if.

*> =============================================================== Trazos
*> Cada segmento, union y remate es un poligono con el mismo sentido de
*> giro, y la regla nonzero los junta en una sola figura.
figura-de-trazo.
    move 0 to obl-ruta
    if filas-fondo not = grosor-fondo
        move filas-fondo to grosor-fondo
        move -1 to gro-ancho
        move low-values to gro-matriz
        move fino to grano
        if filas-fondo > 0
            move 1 to grano
        end-if
    end-if
    if eg(1:32) = gro-matriz and eg-ancho = gro-ancho
        move gro-medio to medio-ancho
        move gro-oblicuo to oblicuo
    else
        perform medir-grosor
    end-if
    if recorte-pendiente > 0 and (oblicuo = 1 or eg-disc-n > 0)
        move 1 to obl-ruta
        perform guardar-ruta
    end-if
    if oblicuo = 1
        perform enderezar-ruta
    end-if
    perform preparar-circulo
    if eg-disc-n > 0
        perform partir-en-guiones
    end-if
    perform iniciar-figura
    move 1 to ruta-i
    perform until ruta-i > ruta-n
        move ruta-i to tra-ini
        add 1 to ruta-i
        perform until ruta-i > ruta-n
            if ruta-tipo(ruta-i) = 1
                exit perform
            end-if
            add 1 to ruta-i
        end-perform
        move ruta-i to tra-fin
        subtract 1 from tra-fin
        perform trazar-subruta
    end-perform
    move 0 to oblicuo
    if obl-ruta = 1
        perform reponer-ruta
    end-if.

medir-grosor.
    if eg(1:32) not = gro-matriz
        compute escala-trazo = function sqrt(function abs(
            (ctm(1) * ctm(4) - ctm(2) * ctm(3)) / 1000000000)
            / 1000000000) * 1000000000
        move 0 to gro-ejes
        if escala-trazo > 0
            perform mirar-si-oblicuo
        end-if
        move eg(1:32) to gro-matriz
    end-if
    compute medio-ancho = eg-ancho * escala-trazo / 30517578125000
    move 0 to oblicuo
*>  Grosor cero es un pixel. Lo muy fino se aclara, pero sin desaparecer.
    if eg-ancho <= 0 or medio-ancho <= 0
        multiply 32768 by grano giving medio-ancho
    else
        if medio-ancho < 5900 * grano
            multiply 5900 by grano giving medio-ancho
        else
            move gro-ejes to oblicuo
        end-if
    end-if
    move eg-ancho to gro-ancho
    move medio-ancho to gro-medio
    move oblicuo to gro-oblicuo.

*> gro-ejes = 1 si el trazo se deforma. Los ejes son iguales si miden lo mismo y forman angulo recto.
mirar-si-oblicuo.
    compute rad-px = (ctm(1) / 1000000000) ** 2 + (ctm(2) / 1000000000) ** 2
    compute rad-py = (ctm(3) / 1000000000) ** 2 + (ctm(4) / 1000000000) ** 2
    compute rad-t = (ctm(1) / 1000000000) * (ctm(3) / 1000000000)
        + (ctm(2) / 1000000000) * (ctm(4) / 1000000000)
    if function abs(rad-px - rad-py) < (rad-px + rad-py) / 100
            and function abs(rad-t) < (rad-px + rad-py) / 100
        exit paragraph
    end-if
    if rad-px > rad-py * 1000000 or rad-py > rad-px * 1000000
        exit paragraph
    end-if
    move 1 to gro-ejes obl-giro
    if ctm(1) * ctm(4) - ctm(2) * ctm(3) < 0
        move -1 to obl-giro
    end-if
    perform varying pol-i from 1 by 1 until pol-i > 4
        compute obl(pol-i) rounded = ctm(pol-i) * 1048576 / escala-trazo
    end-perform.

enderezar-ruta.
    perform varying ruta-i from 1 by 1 until ruta-i > ruta-n
        set obl-x-p to address of en-nada((obl(4) * ruta-x(ruta-i)
            - obl(3) * ruta-y(ruta-i)) / 1048576 * obl-giro + 1)
        set obl-y-p to address of en-nada((obl(1) * ruta-y(ruta-i)
            - obl(2) * ruta-x(ruta-i)) / 1048576 * obl-giro + 1)
        perform acotar-recto
        move obl-x to ruta-x(ruta-i)
        move obl-y to ruta-y(ruta-i)
    end-perform.

acotar-recto.
    if obl-x > 2000000000 move 2000000000 to obl-x end-if
    if obl-y > 2000000000 move 2000000000 to obl-y end-if
    if obl-x < -2000000000 move -2000000000 to obl-x end-if
    if obl-y < -2000000000 move -2000000000 to obl-y end-if.

deformar-poligono.
    perform varying pol-i from 1 by 1 until pol-i > pol-n
        set obl-x-p to address of en-nada((obl(1) * pol-x(pol-i)
            + obl(3) * pol-y(pol-i)) / 1048576 + 1)
        set obl-y-p to address of en-nada((obl(2) * pol-x(pol-i)
            + obl(4) * pol-y(pol-i)) / 1048576 + 1)
        perform acotar-recto
        move obl-x to pol-x(pol-i)
        move obl-y to pol-y(pol-i)
    end-perform.

trazar-subruta.
    move 0 to hay-anterior hay-primera
    move 0 to tra-cerrada
    if ruta-tipo(tra-fin) = 4
        move 1 to tra-cerrada
        if tra-fin - tra-ini > 3 and tra-fin - tra-ini < 10 and oblicuo = 0
            perform mirar-marco
            if es-marco = 1
                exit paragraph
            end-if
        end-if
    end-if
    perform varying tra-i from tra-ini by 1 until tra-i >= tra-fin
        if ruta-x(tra-i) not = ruta-x(tra-i + 1)
                or ruta-y(tra-i) not = ruta-y(tra-i + 1)
            perform trazar-segmento
        end-if
    end-perform
    if hay-primera = 0
        if eg-punta = 1 and (tra-fin > tra-ini)
            move ruta-x(tra-ini) to cen-x
            move ruta-y(tra-ini) to cen-y
            perform poner-circulo
        end-if
        exit paragraph
    end-if
    if tra-cerrada = 1
        move pri-nx to nor-x
        move pri-ny to nor-y
        move ruta-x(tra-ini) to cen-x
        move ruta-y(tra-ini) to cen-y
        move 0 to union-suave
        perform poner-union
    else
        if eg-punta = 1
            move ruta-x(tra-ini) to cen-x
            move ruta-y(tra-ini) to cen-y
            perform poner-circulo
            move ruta-x(tra-fin) to cen-x
            move ruta-y(tra-fin) to cen-y
            perform poner-circulo
        end-if
    end-if.

*> Un rectangulo cerrado, recto o girado, es su contorno de fuera menos el de
*> dentro. Con union redonda, solo si la esquina no llega a notarse.
mirar-marco.
    move 0 to es-marco
    evaluate true
        when eg-union = 0 and eg-inglete >= 1414213563
            continue
        when eg-union = 1 and medio-ancho <= 8192
            continue
        when other
            exit paragraph
    end-evaluate
*>  Fuera los puntos repetidos.
    move 0 to mar-n
    perform varying tra-i from tra-ini by 1 until tra-i > tra-fin
        if ruta-tipo(tra-i) = 2
            exit paragraph
        end-if
        if mar-n = 0
            move 1 to mar-n
            move ruta-punto(tra-i) to mar-punto(1)
        else
            if ruta-x(tra-i) not = mar-x(mar-n)
                    or ruta-y(tra-i) not = mar-y(mar-n)
                add 1 to mar-n
                move ruta-punto(tra-i) to mar-punto(mar-n)
            end-if
        end-if
    end-perform
    if mar-x(mar-n) = mar-x(1) and mar-y(mar-n) = mar-y(1)
        subtract 1 from mar-n
    end-if
    if mar-n < 4
        exit paragraph
    end-if
*>  Y los que estan en mitad de un lado.
    move mar-n to mar-de
    move mar-punto(1) to mar-punto(mar-n + 1)
    move 0 to mar-q
    perform varying mar-i from 1 by 1 until mar-i > mar-n
        set mar-ax-p to address of
            en-nada(mar-x(mar-i) + cero - mar-x(mar-de) + 1)
        set mar-ay-p to address of
            en-nada(mar-y(mar-i) + cero - mar-y(mar-de) + 1)
        set mar-bx-p to address of
            en-nada(mar-x(mar-i + 1) + cero - mar-x(mar-i) + 1)
        set mar-by-p to address of
            en-nada(mar-y(mar-i + 1) + cero - mar-y(mar-i) + 1)
        set cruz-p to address of en-nada(mar-ax * mar-by - mar-ay * mar-bx + 1)
        set punto-esc-p to address of
            en-nada(mar-ax * mar-bx + mar-ay * mar-by + 1)
        perform medir-holgura
        if punto-esc <= 0 or cruz > mar-holgura or cruz < mar-menos
            if mar-q = 4 or punto-esc > mar-holgura
                    or punto-esc < mar-menos
                exit paragraph
            end-if
            add 1 to mar-q
            move mar-punto(mar-i) to esq-punto(mar-q)
        end-if
        move mar-i to mar-de
    end-perform
    if mar-q not = 4
        exit paragraph
    end-if
*>  Con cuatro angulos rectos no hace falta mirar mas.
    set mar-ax-p to address of en-nada(esq-x(2) + cero - esq-x(1) + 1)
    set mar-ay-p to address of en-nada(esq-y(2) + cero - esq-y(1) + 1)
    set mar-bx-p to address of en-nada(esq-x(4) + cero - esq-x(1) + 1)
    set mar-by-p to address of en-nada(esq-y(4) + cero - esq-y(1) + 1)
    move mar-ax to seg-dx
    move mar-ay to seg-dy
    perform medir-segmento
    move seg-largo to mar-largo-a
    move mar-bx to seg-dx
    move mar-by to seg-dy
    perform medir-segmento
    move seg-largo to mar-largo-b
    if mar-largo-a < 1 or mar-largo-b < 1
        exit paragraph
    end-if
    move 1 to es-marco
    set mar-ex-p to address of
        en-nada(mar-ax * medio-ancho / mar-largo-a + 1)
    set mar-ey-p to address of
        en-nada(mar-ay * medio-ancho / mar-largo-a + 1)
    set mar-fx-p to address of
        en-nada(mar-bx * medio-ancho / mar-largo-b + 1)
    set mar-fy-p to address of
        en-nada(mar-by * medio-ancho / mar-largo-b + 1)
    move 4 to pol-n
    perform poner-esquinas
    perform poner-poligono
    if mar-largo-a > medio-ancho * 2 and mar-largo-b > medio-ancho * 2
        set mar-ex-p to address of en-nada(1 - mar-ex)
        set mar-ey-p to address of en-nada(1 - mar-ey)
        set mar-fx-p to address of en-nada(1 - mar-fx)
        set mar-fy-p to address of en-nada(1 - mar-fy)
        perform poner-esquinas
        move 1 to pol-hueco
        perform poner-poligono
        move 0 to pol-hueco
    end-if.

*> Lo que puede dar un producto solo por redondear los puntos.
medir-holgura.
    move mar-ax to mar-holgura
    if mar-ax < 0
        set mar-holgura-p to address of en-nada(1 - mar-ax)
    end-if
    if mar-ay < 0
        set mar-holgura-p to address of en-nada(mar-holgura - mar-ay + 1)
    else
        set mar-holgura-p to address of en-nada(mar-holgura + mar-ay + 1)
    end-if
    if mar-bx < 0
        set mar-holgura-p to address of en-nada(mar-holgura - mar-bx + 1)
    else
        set mar-holgura-p to address of en-nada(mar-holgura + mar-bx + 1)
    end-if
    if mar-by < 0
        set mar-holgura-p to address of en-nada(mar-holgura - mar-by + 1)
    else
        set mar-holgura-p to address of en-nada(mar-holgura + mar-by + 1)
    end-if
    set mar-holgura-p to address of en-nada(mar-holgura * 2 + 1)
    set mar-menos-p to address of en-nada(1 - mar-holgura).

poner-esquinas.
    set producto-p to address of en-nada(esq-x(1) - mar-ex - mar-fx + 1)
    move producto-bajo to pol-x(1)
    set producto-p to address of en-nada(esq-y(1) - mar-ey - mar-fy + 1)
    move producto-bajo to pol-y(1)
    set producto-p to address of en-nada(esq-x(2) + mar-ex - mar-fx + 1)
    move producto-bajo to pol-x(2)
    set producto-p to address of en-nada(esq-y(2) + mar-ey - mar-fy + 1)
    move producto-bajo to pol-y(2)
    set producto-p to address of en-nada(esq-x(3) + mar-ex + mar-fx + 1)
    move producto-bajo to pol-x(3)
    set producto-p to address of en-nada(esq-y(3) + mar-ey + mar-fy + 1)
    move producto-bajo to pol-y(3)
    set producto-p to address of en-nada(esq-x(4) - mar-ex + mar-fx + 1)
    move producto-bajo to pol-x(4)
    set producto-p to address of en-nada(esq-y(4) - mar-ey + mar-fy + 1)
    move producto-bajo to pol-y(4).

trazar-segmento.
    move ruta-x(tra-i) to seg-xa
    move ruta-y(tra-i) to seg-ya
    move ruta-x(tra-i + 1) to seg-xb
    move ruta-y(tra-i + 1) to seg-yb
    set seg-dx-p to address of en-nada(seg-xb + cero - seg-xa + 1)
    set seg-dy-p to address of en-nada(seg-yb + cero - seg-ya + 1)
    perform medir-segmento
    if seg-largo = 0
        exit paragraph
    end-if
    set producto-p to address of
        en-nada((0 - seg-dy) * medio-ancho / seg-largo + 1)
    move producto-bajo to nor-x
    set producto-p to address of
        en-nada(seg-dx * medio-ancho / seg-largo + 1)
    move producto-bajo to nor-y
    if hay-anterior = 1
        move seg-xa to cen-x
        move seg-ya to cen-y
        move 0 to union-suave
        if ruta-tipo(tra-i) = 2
            move 1 to union-suave
        end-if
        perform poner-union
    else
        move nor-x to pri-nx
        move nor-y to pri-ny
        move 1 to hay-primera
    end-if
    if eg-punta = 2 and tra-cerrada = 0
        if tra-i = tra-ini
            subtract nor-y from seg-xa
            add nor-x to seg-ya
        end-if
        if tra-i + 1 = tra-fin
            add nor-y to seg-xb
            subtract nor-x from seg-yb
        end-if
    end-if
    move seg-xa to pol-x(1) pol-x(4)
    move seg-ya to pol-y(1) pol-y(4)
    move seg-xb to pol-x(2) pol-x(3)
    move seg-yb to pol-y(2) pol-y(3)
    add nor-x to pol-x(1)
    add nor-y to pol-y(1)
    add nor-x to pol-x(2)
    add nor-y to pol-y(2)
    subtract nor-x from pol-x(3)
    subtract nor-y from pol-y(3)
    subtract nor-x from pol-x(4)
    subtract nor-y from pol-y(4)
    move 4 to pol-n
    perform poner-poligono
    move nor-x to ant-nx
    move nor-y to ant-ny
    move 1 to hay-anterior.

*> El largo de (seg-dx, seg-dy), con raiz entera si cabe.
medir-segmento.
    evaluate true
        when seg-dx = 0
            move seg-dy to seg-largo
        when seg-dy = 0
            move seg-dx to seg-largo
        when seg-dx > 1500000000 or seg-dx < -1500000000
                or seg-dy > 1500000000 or seg-dy < -1500000000
            compute seg-largo =
                function sqrt(seg-dx * seg-dx + seg-dy * seg-dy)
        when other
            set raiz-de-p to address of
                en-nada(seg-dx * seg-dx + seg-dy * seg-dy + 1)
            perform raiz-entera
            move raiz to seg-largo
    end-evaluate
    if seg-largo < 0
        set seg-largo-p to address of en-nada(1 - seg-largo)
    end-if.

*> Union en (cen-x, cen-y) entre las normales ant y nor.
poner-union.
    set cruz-p to address of en-nada((ant-nx + cero) * nor-y
        - (ant-ny + cero) * nor-x + 1)
    set punto-esc-p to address of en-nada((ant-nx + cero) * nor-x
        + (ant-ny + cero) * nor-y + 1)
    if cruz = 0 and punto-esc > 0
        exit paragraph
    end-if
    if eg-union = 1 and union-suave = 0
        perform poner-circulo
        exit paragraph
    end-if
    set cuadrado-p to address of en-nada(medio-ancho * medio-ancho + 1)
    move 1 to lado-union
    if cruz > 0
        move -1 to lado-union
    end-if
    move cen-x to pol-x(1) pol-x(2) pol-x(3)
    move cen-y to pol-y(1) pol-y(2) pol-y(3)
    if lado-union = 1
        add ant-nx to pol-x(2)
        add ant-ny to pol-y(2)
        add nor-x to pol-x(3)
        add nor-y to pol-y(3)
    else
        subtract ant-nx from pol-x(2)
        subtract ant-ny from pol-y(2)
        subtract nor-x from pol-x(3)
        subtract nor-y from pol-y(3)
    end-if
    move 3 to pol-n
*>  producto es el cuadrado por 1 + coseno. En puntas muy agudas la suma pierde
*>  las cifras buenas y se saca del seno.
    if punto-esc < 0
        compute producto = cruz * cruz / (cuadrado - punto-esc)
    else
        set producto-p to address of en-nada(cuadrado + punto-esc + 1)
    end-if
    if eg-union = 0 and producto > 0
        if 2000000000 * cuadrado / producto
                <= eg-inglete * eg-inglete / 1000000000
            move pol-x(3) to pol-x(4)
            move pol-y(3) to pol-y(4)
            compute punta-x = lado-union * (ant-nx + nor-x)
                * cuadrado / producto
            compute punta-y = lado-union * (ant-ny + nor-y)
                * cuadrado / producto
            if punta-x > max-punta or punta-x < - max-punta
                    or punta-y > max-punta or punta-y < - max-punta
                perform recortar-punta
            else
                compute pol-x(3) = cen-x + punta-x
                compute pol-y(3) = cen-y + punta-y
                move 4 to pol-n
            end-if
        end-if
    end-if
    perform poner-poligono.

*> La punta no cabe en las coordenadas: sus dos lados se cortan a la misma
*> proporcion, a mas de diez mil pixeles y sin cambiar de direccion.
recortar-punta.
    compute punta-mayor = function max(function abs(punta-x)
        function abs(punta-y))
    move pol-x(4) to pol-x(5)
    move pol-y(4) to pol-y(5)
    compute pol-x(3) = pol-x(2) + (punta-x - pol-x(2) + cen-x)
        * max-punta / punta-mayor
    compute pol-y(3) = pol-y(2) + (punta-y - pol-y(2) + cen-y)
        * max-punta / punta-mayor
    compute pol-x(4) = pol-x(5) + (punta-x - pol-x(5) + cen-x)
        * max-punta / punta-mayor
    compute pol-y(4) = pol-y(5) + (punta-y - pol-y(5) + cen-y)
        * max-punta / punta-mayor
    move 5 to pol-n.

*> Anade el poligono con giro siempre positivo.
poner-poligono.
    if oblicuo = 1
        perform deformar-poligono
    end-if
    set ari-ancho-p to address of en-nada(pol-x(1) + cero + 1)
    set ari-alto-p to address of en-nada(pol-y(1) + cero + 1)
    set producto-p to address of en-nada(
        (pol-x(2) - ari-ancho) * (pol-y(3) - ari-alto)
        - (pol-y(2) - ari-alto) * (pol-x(3) - ari-ancho) + 1)
    move producto to giro-poligono
    if pol-hueco = 1
        set giro-poligono-p to address of en-nada(0 - giro-poligono)
    end-if
    perform varying pol-i from 1 by 1 until pol-i > pol-n
        move pol-i to pol-j
        add 1 to pol-j
        if pol-j > pol-n
            move 1 to pol-j
        end-if
        if giro-poligono >= 0
            move pol-x(pol-i) to ari-xa
            move pol-y(pol-i) to ari-ya
            move pol-x(pol-j) to ari-xb
            move pol-y(pol-j) to ari-yb
        else
            move pol-x(pol-j) to ari-xa
            move pol-y(pol-j) to ari-ya
            move pol-x(pol-i) to ari-xb
            move pol-y(pol-i) to ari-yb
        end-if
        perform anadir-arista
    end-perform.

*> Vertices del circulo del grosor actual, segun su tamano.
preparar-circulo.
    if medio-ancho = cir-medio and oblicuo = cir-oblicuo
        exit paragraph
    end-if
    move medio-ancho to cir-medio
    move oblicuo to cir-oblicuo
    evaluate true
        when oblicuo = 1           move 64 to circulo-n
        when medio-ancho < 65536   move 8 to circulo-n
        when medio-ancho < 400000  move 16 to circulo-n
        when other                 move 64 to circulo-n
    end-evaluate
    if circulo-seno-hecho = 0
        move 1 to circulo-seno-hecho
        perform varying pol-i from 0 by 1 until pol-i > 80
            compute pol-j = function mod(pol-i, 32)
            if pol-j > 16
                compute pol-j = 32 - pol-j
            end-if
            move seno-de(pol-j + 1) to circulo-sen(pol-i + 1)
            if function mod(pol-i, 64) > 32
                compute circulo-sen(pol-i + 1) = - circulo-sen(pol-i + 1)
            end-if
        end-perform
    end-if
    divide 64 by circulo-n giving circulo-paso
    move 1 to circulo-k
    perform varying pol-i from 1 by 1 until pol-i > circulo-n
        add circulo-paso to circulo-k
        set valor-corto-p to address of en-nada(
            medio-ancho * circulo-sen(circulo-k + 16) / 1073741824 + 1)
        move valor-corto to circulo-x(pol-i)
        set valor-corto-p to address of en-nada(
            medio-ancho * circulo-sen(circulo-k) / 1073741824 + 1)
        move valor-corto to circulo-y(pol-i)
    end-perform.

poner-circulo.
    move circulo-n to pol-n
    perform varying pol-i from 1 by 1 until pol-i > circulo-n
        move cen-x to pol-x(pol-i)
        add circulo-x(pol-i) to pol-x(pol-i)
        move cen-y to pol-y(pol-i)
        add circulo-y(pol-i) to pol-y(pol-i)
    end-perform
    perform poner-poligono.

*> Rehace la ruta como tramos sueltos segun el patron de guiones.
partir-en-guiones.
    move 0 to guion-total
    perform varying guion from 1 by 1 until guion > eg-disc-n
        compute guion-largo(guion) =
            eg-disc(guion) * escala-trazo / 15258789062500
        add guion-largo(guion) to guion-total
    end-perform
    if guion-total < 6554
        perform aclarar-guiones
        exit paragraph
    end-if
    compute guion-fase = eg-disc-fase * escala-trazo / 15258789062500
    compute guion-fase = function mod(guion-fase, guion-total * 2)
    move ruta-n to copia-n
    move ruta-tabla(1:copia-n * 12) to copia-tabla(1:copia-n * 12)
    move 0 to ruta-n
    perform varying copia-i from 1 by 1 until copia-i > copia-n
        if copia-tipo(copia-i) = 1
            perform empezar-guiones
        else
            perform partir-segmento
        end-if
    end-perform.

*> Guiones de menos de un decimo de pixel: la linea entera, con la proporcion
*> de tinta del patron. Los remates cuadrados o redondos tapan los huecos.
aclarar-guiones.
    if eg-punta not = 0
        exit paragraph
    end-if
    move 0 to guion-tinta guion-todo
    perform varying guion from 1 by 1 until guion > eg-disc-n
        add eg-disc(guion) to guion-todo
        if function mod(guion, 2) = 1
            add eg-disc(guion) to guion-tinta
        end-if
    end-perform
    if guion-todo > 0
        if function mod(eg-disc-n, 2) = 1
            compute pinta-alfa rounded = pinta-alfa / 2
        else
            compute pinta-alfa rounded =
                pinta-alfa * guion-tinta / guion-todo
        end-if
    end-if.

empezar-guiones.
    move 1 to guion pintando
    move guion-fase to guion-queda
    perform until guion-queda < guion-largo(guion) or guion-queda = 0
        subtract guion-largo(guion) from guion-queda
        perform siguiente-guion
    end-perform
    compute guion-queda = guion-largo(guion) - guion-queda
    if pintando = 1
        move copia-x(copia-i) to pun-x
        move copia-y(copia-i) to pun-y
        perform ruta-mover
    end-if.

siguiente-guion.
    add 1 to guion
    if guion > eg-disc-n
        move 1 to guion
    end-if
    compute pintando = 1 - pintando.

partir-segmento.
    compute seg-dx = copia-x(copia-i) - copia-x(copia-i - 1)
    compute seg-dy = copia-y(copia-i) - copia-y(copia-i - 1)
    perform medir-segmento
    move 0 to seg-hecho
    perform until seg-hecho + guion-queda >= seg-largo or ruta-n >= max-ruta
        add guion-queda to seg-hecho
        compute pun-x = copia-x(copia-i - 1) + seg-dx * seg-hecho / seg-largo
        compute pun-y = copia-y(copia-i - 1) + seg-dy * seg-hecho / seg-largo
        if pintando = 1
            perform ruta-linea
        else
            perform ruta-mover
        end-if
        perform siguiente-guion
        move guion-largo(guion) to guion-queda
    end-perform
    compute guion-queda = guion-queda - (seg-largo - seg-hecho)
    if pintando = 1
        move copia-x(copia-i) to pun-x
        move copia-y(copia-i) to pun-y
        perform ruta-linea
        if copia-tipo(copia-i) = 2
            move 2 to ruta-tipo(ruta-n)
        end-if
    end-if.

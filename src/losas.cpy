*> ==================================================== Grupos que se repiten
*> Deja en losa-i la losa de la que se puede tomar el formulario stream-dic, ya
*> con su capa abierta, o 0 si hay que dibujarlo.
mirar-losa.
    move 0 to losa-i
    if lla-capa(llamada-n) = 0 or ancho-px < losa-menor
            or alto-px < losa-menor
            or llamada-n > 20 or capa-n > 34 or eg-grande = 1
        exit paragraph
    end-if
    if capa-aislada(capa-n) = 0 or capa-calada(capa-n) = 1 or forma-ya = 1
            or eg-rell-patron not = 0 or eg-traz-patron not = 0
        exit paragraph
    end-if
    perform buscar-pedido
    if ped-i = 0
        exit paragraph
    end-if
    if ped-w(ped-i) <= 0 or ped-h(ped-i) <= 0
        exit paragraph
    end-if
    compute los-ux = ctm(1) * ped-w(ped-i) / 1000000000
    compute los-uy = ctm(2) * ped-w(ped-i) / 1000000000
    compute los-vx = ctm(3) * ped-h(ped-i) / 1000000000
    compute los-vy = ctm(4) * ped-h(ped-i) / 1000000000
    compute los-largo = function max(
        function sqrt(los-ux * los-ux + los-uy * los-uy)
        function sqrt(los-vx * los-vx + los-vy * los-vy))
    move los-largo to los-pide
    if filas-fondo = 0 or fino = 1
        compute los-pide = los-largo * 128 / 65
    end-if
    move losa-menor to losa-lado
    perform until losa-lado * 1000000000 >= los-pide
            or losa-lado >= losa-mayor
        add losa-lado to losa-lado
    end-perform
    if losa-lado * 1000000000 < los-pide or losa-lado > ancho-px
            or losa-lado > alto-px
        exit paragraph
    end-if
    if ped-cuenta(ped-i) < losa-desde
        add 1 to ped-cuenta(ped-i)
        exit paragraph
    end-if
    compute los-det = los-ux * los-vy - los-uy * los-vx
    if los-det = 0
        exit paragraph
    end-if
    move eg(49:356) to losa-estado
    move eg(441:56) to losa-estado(357:56)
    perform varying losa-i from 1 by 1 until losa-i > losas-n
        if losa-dic(losa-i) = stream-dic and losa-lista(losa-i) = 1
                and losa-tam(losa-i) >= losa-lado
                and losa-clave(losa-i) = losa-estado
            exit paragraph
        end-if
    end-perform
    move 0 to losa-i
    if losas-n < max-losas and losa-libre + losa-lado * losa-lado * 4 / 3
            < 20971500
        perform hacer-losa
    end-if.

buscar-pedido.
    perform varying ped-i from 1 by 1 until ped-i > ped-n
        if ped-dic(ped-i) = stream-dic
            exit paragraph
        end-if
    end-perform
    if ped-n >= 500
        move 0 to ped-i
        exit paragraph
    end-if
    add 1 to ped-n
    move ped-n to ped-i
    initialize ped(ped-i)
    move stream-dic to ped-dic(ped-i) dic-pos
    move "BBox" to clave
    move 4 to lista-pedidos
    perform leer-lista-numeros
    if lista-n = 4
        move lista-num(1) to ped-x0(ped-i)
        move lista-num(2) to ped-y0(ped-i)
        compute ped-w(ped-i) = lista-num(3) - lista-num(1)
        compute ped-h(ped-i) = lista-num(4) - lista-num(2)
    end-if.

*> Dibuja el formulario derecho en una esquina de la capa. Dentro puede haber
*> otros que tambien hagan su losa.
hacer-losa.
    if losa-puntero = null
        allocate length of losa-memoria characters returning losa-puntero
        set address of losa-memoria to losa-puntero
    end-if
    add 1 to losas-n
    move losas-n to losa-i
    move losa-lado to losa-tam(losa-i)
    move losa-libre to losa-base(losa-i)
    compute losa-libre = losa-libre + losa-lado * losa-lado * 4 / 3 + 1
    move stream-dic to losa-dic(losa-i)
    move losa-estado to losa-clave(losa-i)
    move 0 to losa-lista(losa-i)
    perform entrar-llamada
    move losa-i to lla-losa(llamada-n)
    move ped-i to lla-pedido(llamada-n)
    move 0 to eg-rec-x0 eg-rec-y0 eg-mascara eg-suave eg-mezcla
    move losa-lado to eg-rec-x1 eg-rec-y1
    initialize eg-matriz
*>  En este orden: cobc junta las constantes seguidas en 64 bits.
    compute ctm(1) = 1000000000 / ped-w(ped-i) * 1000000000 * losa-lado
    compute ctm(4) = 1000000000 / ped-h(ped-i) * 1000000000 * losa-lado
    compute ctm(5) = - ped-x0(ped-i) * 1000000000 / ped-w(ped-i) * losa-lado
    compute ctm(6) = - ped-y0(ped-i) * 1000000000 / ped-h(ped-i) * losa-lado
    move eg-matriz to base-matriz
    move 1 to nueva-aislada
    move 0 to nueva-calada
    perform abrir-filas
    perform abrir-capa
    perform abrir-contenido
    perform interpretar
    move lla-losa(llamada-n) to losa-i
    move lla-pedido(llamada-n) to ped-i
    perform guardar-losa
    perform cerrar-capa
    perform cerrar-filas
    perform salir-llamada
    move 1 to losa-lista(losa-i)
    compute los-ux = ctm(1) * ped-w(ped-i) / 1000000000
    compute los-uy = ctm(2) * ped-w(ped-i) / 1000000000
    compute los-vx = ctm(3) * ped-h(ped-i) / 1000000000
    compute los-vy = ctm(4) * ped-h(ped-i) / 1000000000
    compute los-largo = function max(
        function sqrt(los-ux * los-ux + los-uy * los-uy)
        function sqrt(los-vx * los-vx + los-vy * los-vy))
    compute los-det = los-ux * los-vy - los-uy * los-vx.

guardar-losa.
    move losa-tam(losa-i) to losa-lado
    move losa-base(losa-i) to losa-ini
    move losa-ini to losa-a
    perform varying losa-y from 0 by 1 until losa-y >= losa-lado
        compute tapa-px = losa-y * ancho-px + 1
        compute octeto-px = (tapa-px - 1) * 3 + 1
        perform losa-lado times
            add 1 to losa-a
            multiply lz(octeto-px) by 64 giving lt-c(losa-a 1)
            multiply lz(octeto-px + 1) by 64 giving lt-c(losa-a 2)
            multiply lz(octeto-px + 2) by 64 giving lt-c(losa-a 3)
            multiply tp(tapa-px) by 64 giving lt-c(losa-a 4)
            add 1 to tapa-px
            add 3 to octeto-px
        end-perform
    end-perform
    move losa-ini to losa-de
    move losa-lado to losa-m
    perform until losa-m = 1
        perform varying losa-y from 0 by 2 until losa-y >= losa-m
            perform varying losa-x from 0 by 2 until losa-x >= losa-m
                add 1 to losa-a
                compute los-i1-64 = losa-de + losa-y * losa-m + losa-x + 1
                add 1 to los-i1-64 giving los-i2-64
                add losa-m to los-i1-64 giving los-i3-64
                add 1 to los-i3-64 giving los-i4-64
                perform varying los-k from 1 by 1 until los-k > 4
                    add lt-c(los-i1 los-k) lt-c(los-i2 los-k)
                        lt-c(los-i3 los-k) lt-c(los-i4 los-k) 2
                        giving losa-suma
                    divide 4 into losa-suma
                    move losa-suma to lt-c(losa-a los-k)
                end-perform
            end-perform
        end-perform
        compute losa-de = losa-de + losa-m * losa-m
        divide 2 into losa-m
    end-perform.

*> Cuatro puntos por pixel, de la reduccion que tiene entre dos y cuatro
*> veces los pixeles que ocupa el grupo.
pegar-losa.
    move losa-base(losa-i) to losa-ini
    move losa-tam(losa-i) to losa-m
    perform until losa-m = 1 or losa-m * 1000000000 < los-largo * 4
        compute losa-ini = losa-ini + losa-m * losa-m
        divide 2 into losa-m
    end-perform
    move losa-m to los-m
    compute los-ox = ctm(5) + (ctm(1) * ped-x0(ped-i)
        + ctm(3) * ped-y0(ped-i)) / 1000000000
    compute los-oy = ctm(6) + (ctm(2) * ped-x0(ped-i)
        + ctm(4) * ped-y0(ped-i)) / 1000000000
    compute los-dux = los-vy * losa-m * 65536 * 1000000000 / los-det
        on size error exit paragraph
    end-compute
    compute los-dvx = - los-uy * losa-m * 65536 * 1000000000 / los-det
        on size error exit paragraph
    end-compute
    compute los-duy = - los-vx * losa-m * 65536 * 1000000000 / los-det
        on size error exit paragraph
    end-compute
    compute los-dvy = los-ux * losa-m * 65536 * 1000000000 / los-det
        on size error exit paragraph
    end-compute
    compute los-tope = losa-m * 65536 - 1
    compute los-pu(1) = (- los-dux - los-duy) / 4
    compute los-pv(1) = (- los-dvx - los-dvy) / 4
    compute los-pu(2) = (los-dux - los-duy) / 4
    compute los-pv(2) = (los-dvx - los-dvy) / 4
    compute los-pu(3) = - los-pu(2)
    compute los-pv(3) = - los-pv(2)
    compute los-pu(4) = - los-pu(1)
    compute los-pv(4) = - los-pv(1)
    compute los-margen-u = function max(function abs(los-pu(1))
        function abs(los-pu(2))) + 1
    compute los-margen-v = function max(function abs(los-pv(1))
        function abs(los-pv(2))) + 1
    compute los-fuera-u = los-margen-u * 4
    compute los-fuera-v = los-margen-v * 4
    compute los-ini-u = (eg-rec-x0 + 0.5) * los-dux
        - (los-ox * los-dux + los-oy * los-duy) / 1000000000
    compute los-ini-v = (eg-rec-x0 + 0.5) * los-dvx
        - (los-ox * los-dvx + los-oy * los-dvy) / 1000000000
    compute tirada = eg-rec-x1 - eg-rec-x0
    perform varying fila from eg-rec-y0 by 1 until fila >= eg-rec-y1
        if fila-mia(fila + 1) = 1
            compute los-u = los-ini-u + (fila + 0.5) * los-duy
            compute los-v = los-ini-v + (fila + 0.5) * los-dvy
            compute tapa-px = fila * ancho-px + eg-rec-x0 + 1
            compute octeto-px = (tapa-px - 1) * 3 + 1
            perform tirada times
                if los-u >= los-margen-u and los-v >= los-margen-v
                        and los-u + los-margen-u < los-tope
                        and los-v + los-margen-v < los-tope
                    set los-i1-p to address of en-nada(
                        (los-v + los-pv(1)) / 65536 * los-m
                        + (los-u + los-pu(1)) / 65536 + losa-ini + 2)
                    set los-i2-p to address of en-nada(
                        (los-v + los-pv(2)) / 65536 * los-m
                        + (los-u + los-pu(2)) / 65536 + losa-ini + 2)
                    set los-i3-p to address of en-nada(
                        (los-v + los-pv(3)) / 65536 * los-m
                        + (los-u + los-pu(3)) / 65536 + losa-ini + 2)
                    set los-i4-p to address of en-nada(
                        (los-v + los-pv(4)) / 65536 * los-m
                        + (los-u + los-pu(4)) / 65536 + losa-ini + 2)
                    perform poner-de-losa
                else
                    if los-u > - los-fuera-u and los-v > - los-fuera-v
                            and los-u - los-fuera-u < los-tope
                            and los-v - los-fuera-v < los-tope
                        perform punto-de-borde
                        perform poner-de-losa
                    end-if
                end-if
                set los-u-p to address of en-nada(los-u + los-dux + 1)
                set los-v-p to address of en-nada(los-v + los-dvx + 1)
                add 1 to tapa-px
                add 3 to octeto-px
            end-perform
        end-if
    end-perform.

poner-de-losa.
    set los-suma-p to address of en-nada(lt(los-i1) + lt(los-i2)
        + lt(los-i3) + lt(los-i4) + los-redondeo + 1)
    move los-oct(2) to lz(octeto-px)
    move los-oct(4) to lz(octeto-px + 1)
    move los-oct(6) to lz(octeto-px + 2)
    move los-oct(8) to tp(tapa-px).

*> Fuera de la losa se repite su borde: el recorte ya difumina el del grupo.
punto-de-borde.
    perform varying los-k from 1 by 1 until los-k > 4
        compute los-cu = los-u + los-pu(los-k)
        compute los-cv = los-v + los-pv(los-k)
        if los-cu < 0 move 0 to los-cu end-if
        if los-cv < 0 move 0 to los-cv end-if
        if los-cu > los-tope move los-tope to los-cu end-if
        if los-cv > los-tope move los-tope to los-cv end-if
        divide 65536 into los-cu
        divide 65536 into los-cv
        compute los-i4-64 = los-cv * losa-m + los-cu + losa-ini + 1
        evaluate los-k
            when 1 move los-i4-64 to los-i1-64
            when 2 move los-i4-64 to los-i2-64
            when 3 move los-i4-64 to los-i3-64
        end-evaluate
    end-perform.

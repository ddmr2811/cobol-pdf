*> ================================================ Mosaicos muy pequenos
*> patron-pos -> mos-fino, y en ese caso el color con que hay que rellenar.
*> Hasta 1,25 pixeles por celda se usa siempre la media, y hasta 4, si harian
*> falta mas celdas de las que se dibujan.
mirar-mosaico-fino.
    move 0 to mos-fino mos-juntas
    perform buscar-pat
    if pat-i = 0 or base-grande = 1
        exit paragraph
    end-if
    if pat-paso-x(pat-i) = 0 or pat-paso-y(pat-i) = 0
            or pat-enorme(pat-i) = 1
        exit paragraph
    end-if
    move 1 to fin-grano
    if filas-fondo = 0
        move fino to fin-grano
    end-if
    if tela-grano > 0
        move tela-grano to fin-grano
    end-if
    compute fin-tope = 1250000000 * fin-grano
    if tela-grano > 0
        compute fin-tope = 300000000 * fin-grano
    end-if
    if modo-medio = 1
        divide medio-basto into medio-lado giving fin-grano
        compute fin-tope = 2000000000 * fin-grano
    end-if
    compute fin-x = function abs((pat-a(pat-i 1) * base-m(1)
        + pat-a(pat-i 2) * base-m(3)) / 1000000000
        * pat-paso-x(pat-i) / 1000000000)
    compute fin-y = function abs((pat-a(pat-i 1) * base-m(2)
        + pat-a(pat-i 2) * base-m(4)) / 1000000000
        * pat-paso-x(pat-i) / 1000000000)
    move fin-x to fin-lado
    if fin-y > fin-lado
        move fin-y to fin-lado
    end-if
    if fin-x > 1000000 and fin-y > 1000000 and modo-medio = 0
            and fin-lado < 2000000000000
        move 1 to mos-juntas
    end-if
    if fin-lado > 4000000000 * fin-grano
        exit paragraph
    end-if
    compute fin-area = function sqrt(fin-x * fin-x + fin-y * fin-y)
    compute fin-x = function abs((pat-a(pat-i 3) * base-m(1)
        + pat-a(pat-i 4) * base-m(3)) / 1000000000
        * pat-paso-y(pat-i) / 1000000000)
    compute fin-y = function abs((pat-a(pat-i 3) * base-m(2)
        + pat-a(pat-i 4) * base-m(4)) / 1000000000
        * pat-paso-y(pat-i) / 1000000000)
    move function max(fin-lado fin-x fin-y) to fin-lado
    if fin-lado > fin-tope
        if fin-lado > 4000000000 * fin-grano or modo-medio = 1
                or (mos-juntas = 1 and pat-tinta(pat-i) not = 2)
            exit paragraph
        end-if
        compute fin-area = fin-area / 1000000
            * function sqrt(fin-x * fin-x + fin-y * fin-y) / 1000000
        if fin-area < 1
            exit paragraph
        end-if
        perform medir-ruta
        compute fin-celdas =
            (function min(caja-x1 eg-rec-x1) - function max(caja-x0 eg-rec-x0))
            * (function min(caja-y1 eg-rec-y1)
            - function max(caja-y0 eg-rec-y0)) * 1000000 / fin-area
        if fin-celdas <= 20000
            exit paragraph
        end-if
    end-if
    move 1 to mos-fino
    if pat-estado(pat-i) not = 2
        if modo-medio = 1
            perform pedir-media
        else
            perform calcular-media
        end-if
    end-if
    perform pintar-con-media.

*> Un motivo girado que lo tapa todo: su color medio va debajo, para que el
*> suavizado de las juntas entre celdas no deje ver el fondo.
tapar-juntas.
    if pat-estado(pat-i) not = 2
        perform calcular-media
        move pat-pos(pat-i) to patron-pos
    end-if
    if pat-alfa(pat-i) = 255 and eg-alfa-rell = 255 and eg-mezcla = 0
        perform pintar-con-media
        perform figura-desde-ruta
        perform rasterizar
    end-if.

pintar-con-media.
    if pat-tinta(pat-i) = 2
        move eg-rell(1) to pinta-r
        move eg-rell(2) to pinta-g
        move eg-rell(3) to pinta-b
    else
        move pat-color(pat-i 1) to pinta-r
        move pat-color(pat-i 2) to pinta-g
        move pat-color(pat-i 3) to pinta-b
    end-if
    perform preparar-pinta-rgb
    move 0 to num-corto
    add prod(eg-alfa-rell + 1 pat-alfa(pat-i) + 1) to num-corto
    move num-corto to pinta-alfa
    move 1 to pintura.

*> Lo que hace falta saber de cada motivo se lee una sola vez.
buscar-pat.
    if pat-i > 0 and pat-i <= pat-n
        if pat-pos(pat-i) = patron-pos
            exit paragraph
        end-if
    end-if
    perform varying pat-i from 1 by 1 until pat-i > pat-n
        if pat-pos(pat-i) = patron-pos
            exit paragraph
        end-if
    end-perform
    if pat-n >= 500
        move 0 to pat-i
        exit paragraph
    end-if
    add 1 to pat-n
    move pat-n to pat-i
    move patron-pos to pat-pos(pat-i)
    perform entrar-estructura
    move patron-pos to dic-pos
    move "Matrix" to clave
    perform leer-matriz
    move matriz-a(1:32) to pat(pat-i)(9:32)
    move ma(5) to pat-e(pat-i)
    move ma(6) to pat-f(pat-i)
    move lista-hay-gran to pat-enorme(pat-i)
    move "XStep" to clave
    move 0 to tok-num
    perform buscar-numero
    compute pat-paso-x(pat-i) = function abs(tok-num)
    move "YStep" to clave
    move 0 to tok-num
    perform buscar-numero
    compute pat-paso-y(pat-i) = function abs(tok-num)
    move "PaintType" to clave
    move 1000000000 to tok-num
    perform buscar-numero
    move tok-ent to pat-tinta(pat-i)
    move 0 to pat-estado(pat-i) pat-alfa(pat-i)
    move 0 to pat-color(pat-i 1) pat-color(pat-i 2) pat-color(pat-i 3)
    perform salir-estructura.

*> Dentro de otra media: se apunta y se deja en blanco. Un motivo que se usa a
*> si mismo ya esta a medias y no pinta nada.
pedir-media.
    perform varying medio-px from pend-n by -1 until medio-px < 1
        if pend(medio-px) = pat-i or pat-estado(pend(medio-px)) = 1
            exit perform
        end-if
    end-perform
    if medio-px > 0
        if pend(medio-px) = pat-i
            move 1 to medio-falta
            exit paragraph
        end-if
    end-if
    if pat-estado(pat-i) = 0 and pend-n < 2000
        add 1 to pend-n
        move pat-i to pend(pend-n)
        move 1 to medio-falta
    end-if.

*> Un motivo puede necesitar la media de otros, y estos la de otros: se lleva
*> una lista en vez de entrar en cada uno, asi da igual cuantos niveles haya.
calcular-media.
    if capa-n > 37 or llamada-n >= 27
        move 2 to pat-estado(pat-i)
        exit paragraph
    end-if
    move pat-i to pat-este
    move regla-par to medio-regla
    move recorte-pendiente to medio-pendiente
    move 0 to recorte-pendiente
    move 1 to modo-medio pend-n
    move pat-i to pend(1)
    perform until pend-n = 0
        move pend(pend-n) to pat-i
        if pat-estado(pat-i) = 2
            subtract 1 from pend-n
        else
            move 1 to pat-estado(pat-i)
            move 0 to medio-falta
            perform dibujar-media
            if medio-falta = 0
                move 2 to pat-estado(pend(pend-n))
                subtract 1 from pend-n
            end-if
        end-if
    end-perform
    move 0 to modo-medio
    move pat-este to pat-i
    move medio-regla to regla-par
    move medio-pendiente to recorte-pendiente.

dibujar-media.
    move pat-i to medio-px
    move pat-pos(pat-i) to patron-pos stream-dic
    perform entrar-estructura
    perform entrar-llamada
    move 0 to ruta-n
    move 0 to eg-rec-x0 eg-rec-y0 eg-mascara eg-suave eg-mezcla
    move medio-basto to medio-lado
    move 0 to medio-fila
    perform varying medio-px from 1 by 1 until medio-px > pend-n
        if pat-estado(pend(medio-px)) = 1
            add 1 to medio-fila
        end-if
    end-perform
    if medio-fila <= medio-hondo and pat-paso-x(pat-i) = pat-paso-y(pat-i)
            and pat-paso-x(pat-i) <= 128000000000
        divide pat-paso-x(pat-i) by 1000000000 giving medio-lado
        if medio-lado < medio-basto or medio-lado > ancho-px
                or medio-lado > alto-px
                or medio-lado * 1000000000 not = pat-paso-x(pat-i)
            move medio-basto to medio-lado
        end-if
    end-if
    compute eg-rec-x1 = function min(medio-lado ancho-px)
    compute eg-rec-y1 = function min(medio-lado alto-px)
    move 255 to eg-alfa-rell eg-alfa-traz
    initialize eg-matriz eg-extra base-extra
    compute ctm(1) = eg-rec-x1 * 1000000000000000000 / pat-paso-x(pat-i)
    compute ctm(4) = eg-rec-y1 * 1000000000000000000 / pat-paso-y(pat-i)
    move 1 to nueva-aislada
    move 0 to nueva-calada
    perform abrir-filas
    perform abrir-capa
    move patron-pos to dic-pos stream-dic
    perform pintar-celdas
    move pend-n to pat-i
    perform sacar-media
    perform cerrar-capa
    perform cerrar-filas
    perform salir-llamada
    perform salir-estructura.

*> La media va al motivo que se estaba calculando. Los que ha pedido estan
*> encima en la lista, asi que se busca el ultimo a medias.
sacar-media.
    perform until pat-estado(pend(pat-i)) = 1 or pat-i = 1
        subtract 1 from pat-i
    end-perform
    move pend(pat-i) to pat-i
    initialize medio-suma
    perform varying medio-fila from 0 by 1
            until medio-fila >= capa-y1(capa-n)
        compute medio-px = medio-fila * ancho-px
        perform varying tapa-px from 1 by 1 until tapa-px > capa-x1(capa-n)
            compute octeto-px = (medio-px + tapa-px) * 3 - 2
            add lz(octeto-px) to medio-sum(1)
            add lz(octeto-px + 1) to medio-sum(2)
            add lz(octeto-px + 2) to medio-sum(3)
            add tp(medio-px + tapa-px) to medio-sum(4)
        end-perform
    end-perform
    if medio-sum(4) = 0
        move 0 to pat-alfa(pat-i)
        exit paragraph
    end-if
    perform varying canal from 1 by 1 until canal > 3
        compute medio-num rounded = medio-sum(canal) * 255 / medio-sum(4)
        if medio-num > 255
            move 255 to medio-num
        end-if
        move medio-num to pat-color(pat-i canal)
    end-perform
    compute medio-num rounded = medio-sum(4)
        / (capa-x1(capa-n) * capa-y1(capa-n))
*>  Las juntas entre figuras que lo tapan todo dejan pasar un poco de fondo.
    if medio-num > 244
        move 255 to medio-num
    end-if
    move medio-num to pat-alfa(pat-i).

*> Lo que se dibuja aparte necesita todas las filas, tambien las que en la hoja
*> pinta otro proceso.
abrir-filas.
    if filas-fondo = 0 and partes-n > 1
        move filas-tabla to filas-guarda
        perform varying parte-i from 1 by 1 until parte-i > alto-px
            move 1 to fila-mia(parte-i)
        end-perform
    end-if
    add 1 to filas-fondo.

cerrar-filas.
    subtract 1 from filas-fondo
    if filas-fondo = 0 and partes-n > 1
        move filas-guarda to filas-tabla
    end-if.

*> ================================================== Coordenadas enormes
*> eg = matriz-a x eg, con los numeros que no cabian en lista-gran.
multiplicar-enorme.
    perform varying gran-i from 1 by 1 until gran-i > 6
        if lista-hay-gran = 1 and (ma(gran-i) = 9000000000000000000
                or ma(gran-i) = -9000000000000000000)
            move lista-gran(gran-i) to ga(gran-i)
        else
            compute ga(gran-i) = ma(gran-i) / 1000000000
        end-if
        if eg-grande = 1
            move eg-gran(gran-i) to gb(gran-i)
        else
            compute gb(gran-i) = ctm(gran-i) / 1000000000
        end-if
    end-perform
    compute gc(1) = ga(1) * gb(1) + ga(2) * gb(3)
    compute gc(2) = ga(1) * gb(2) + ga(2) * gb(4)
    compute gc(3) = ga(3) * gb(1) + ga(4) * gb(3)
    compute gc(4) = ga(3) * gb(2) + ga(4) * gb(4)
    compute gc(5) = ga(5) * gb(1) + ga(6) * gb(3) + gb(5)
    compute gc(6) = ga(5) * gb(2) + ga(6) * gb(4) + gb(6)
    move 1 to eg-grande
    move 0 to lista-hay-gran
    perform varying gran-i from 1 by 1 until gran-i > 6
        move gc(gran-i) to eg-gran(gran-i)
    end-perform.

*> Vuelve a los 64 bits en cuanto la escala lo permite.
volver-de-enorme.
    move 0 to gran-mayor
    perform varying gran-i from 1 by 1 until gran-i > 4
        if function abs(eg-gran(gran-i)) > gran-mayor
            compute gran-mayor = function abs(eg-gran(gran-i))
        end-if
    end-perform
    if gran-mayor < 30 and function abs(eg-gran(5)) < 100000
            and function abs(eg-gran(6)) < 100000
        perform varying gran-i from 1 by 1 until gran-i > 6
            compute ctm(gran-i) rounded = eg-gran(gran-i) * 1000000000
        end-perform
        move 0 to eg-grande
    end-if.

*> usu-x, usu-y -> pg-x, pg-y sin acotar, y pun-x, pun-y en la caja.
transformar-enorme.
    compute pg-x = (eg-gran(1) * usu-x + eg-gran(3) * usu-y) / 1000000000
        + eg-gran(5)
    compute pg-y = (eg-gran(2) * usu-x + eg-gran(4) * usu-y) / 1000000000
        + eg-gran(6)
    perform acotar-enorme.

acotar-enorme.
    evaluate true
        when pg-x > caja-enorme
            compute pun-x = caja-enorme * 65536
        when pg-x < - caja-enorme
            compute pun-x = - caja-enorme * 65536
        when other
            compute pun-x = pg-x * 65536
    end-evaluate
    evaluate true
        when pg-y > caja-enorme
            compute pun-y = caja-enorme * 65536
        when pg-y < - caja-enorme
            compute pun-y = - caja-enorme * 65536
        when other
            compute pun-y = pg-y * 65536
    end-evaluate.

*> Linea hasta punto-gran. Se parte donde cruza la caja: lo de fuera recorre el
*> borde y lo de dentro no cambia, asi que se rellena justo lo mismo.
linea-enorme.
    if ruta-n = 0
        move 0 to eg-grande
        perform ruta-mover
        move 1 to eg-grande
        move punto-gran to actual-gran inicio-gran
        exit paragraph
    end-if
    move punto-gran to fin-gran
    move 0 to corte-n
    perform varying corte-lado from -1 by 2 until corte-lado > 1
        if fin-gx not = act-gx
            compute corte-t = (corte-lado * caja-enorme - act-gx)
                / (fin-gx - act-gx)
                on size error move 0 to corte-t
            end-compute
            perform apuntar-corte
        end-if
        if fin-gy not = act-gy
            compute corte-t = (corte-lado * caja-enorme - act-gy)
                / (fin-gy - act-gy)
                on size error move 0 to corte-t
            end-compute
            perform apuntar-corte
        end-if
    end-perform
    move 0 to eg-grande
    perform varying corte-i from 1 by 1 until corte-i > corte-n
        compute pg-x = act-gx + corte(corte-i) * (fin-gx - act-gx)
        compute pg-y = act-gy + corte(corte-i) * (fin-gy - act-gy)
        perform acotar-enorme
        perform ruta-linea
    end-perform
    move fin-gran to punto-gran actual-gran
    perform acotar-enorme
    perform ruta-linea
    move 1 to eg-grande.

*> Los cortes quedan ordenados.
apuntar-corte.
    if corte-t <= 0 or corte-t >= 1
        exit paragraph
    end-if
    add 1 to corte-n
    move corte-n to corte-j
    perform until corte-j = 1
        if corte(corte-j - 1) <= corte-t
            exit perform
        end-if
        move corte(corte-j - 1) to corte(corte-j)
        subtract 1 from corte-j
    end-perform
    move corte-t to corte(corte-j).

curva-enorme.
    move actual-gran to curva-g(1)
    if op-num = op-v
        move actual-gran to curva-g(2)
    else
        move operando(1) to usu-x
        move operando(2) to usu-y
        perform transformar-enorme
        move punto-gran to curva-g(2)
    end-if
    move operando(3) to usu-x
    move operando(4) to usu-y
    perform transformar-enorme
    move punto-gran to curva-g(3)
    move operando(5) to usu-x
    move operando(6) to usu-y
    perform transformar-enorme
    move punto-gran to curva-g(4)
    perform varying curva-k from 1 by 1 until curva-k > 16
        compute pg-x = (cu-gx(1) * (16 - curva-k) ** 3
            + 3 * cu-gx(2) * curva-k * (16 - curva-k) ** 2
            + 3 * cu-gx(3) * curva-k ** 2 * (16 - curva-k)
            + cu-gx(4) * curva-k ** 3) / 4096
        compute pg-y = (cu-gy(1) * (16 - curva-k) ** 3
            + 3 * cu-gy(2) * curva-k * (16 - curva-k) ** 2
            + 3 * cu-gy(3) * curva-k ** 2 * (16 - curva-k)
            + cu-gy(4) * curva-k ** 3) / 4096
        perform linea-enorme
    end-perform.

*> Las esquinas del recorte en el espacio del motivo, con dos unidades de
*> margen porque ahi un pixel no llega a la ultima cifra.
medir-mosaico-enorme.
    move 9000000000000000 to mos-x0 mos-y0
    move -9000000000000000 to mos-x1 mos-y1
    perform varying pol-i from 0 by 1 until pol-i > 3
        move eg-rec-x0 to rad-px
        move eg-rec-y0 to rad-py
        if pol-i = 1 or pol-i = 3
            move eg-rec-x1 to rad-px
        end-if
        if pol-i > 1
            move eg-rec-y1 to rad-py
        end-if
        compute usu-x = (eg-gran(4) * (rad-px - eg-gran(5))
            - eg-gran(3) * (rad-py - eg-gran(6))) * 1000000000
            / (eg-gran(1) * eg-gran(4) - eg-gran(2) * eg-gran(3))
            on size error move 0 to usu-x
        end-compute
        compute usu-y = (eg-gran(1) * (rad-py - eg-gran(6))
            - eg-gran(2) * (rad-px - eg-gran(5))) * 1000000000
            / (eg-gran(1) * eg-gran(4) - eg-gran(2) * eg-gran(3))
            on size error move 0 to usu-y
        end-compute
        move function min(mos-x0 usu-x) to mos-x0
        move function max(mos-x1 usu-x) to mos-x1
        move function min(mos-y0 usu-y) to mos-y0
        move function max(mos-y1 usu-y) to mos-y1
    end-perform
    subtract 2 from mos-x0 mos-y0
    add 2 to mos-x1 mos-y1.

*> Ajusta el recorte a lo que deja pasar la mascara. Si lo deja pasar todo, la
*> mascara sobra.
encoger-recorte.
    if eg-mascara = 0 or eg-rec-x0 >= eg-rec-x1
        exit paragraph
    end-if
    move 999999 to enc-y0 enc-x0
    move -1 to enc-y1 enc-x1
    move 1 to enc-lleno
    compute tirada = eg-rec-x1 - eg-rec-x0
    perform varying fila from eg-rec-y0 by 1 until fila >= eg-rec-y1
        if fila-mia(fila + 1) = 1
            compute octeto-px = (eg-mascara - 1) * total-px
                + fila * ancho-px + eg-rec-x0 + 1
            if mk-texto(octeto-px:tirada) not = high-values
                move 0 to enc-lleno
            end-if
            if mk-texto(octeto-px:tirada) not = low-values
                if enc-y0 = 999999
                    move fila to enc-y0
                end-if
                move fila to enc-y1
                perform varying celda from 0 by 1 until celda >= tirada
                    if mk(octeto-px + celda) > 0
                        exit perform
                    end-if
                end-perform
                if celda < enc-x0
                    move celda to enc-x0
                end-if
                perform varying celda from tirada by -1 until celda < 1
                    if mk(octeto-px + celda - 1) > 0
                        exit perform
                    end-if
                end-perform
                if celda > enc-x1
                    move celda to enc-x1
                end-if
            end-if
        end-if
    end-perform
    if enc-y1 < 0
        move 0 to eg-rec-x0 eg-rec-x1 eg-rec-y0 eg-rec-y1
        exit paragraph
    end-if
    move enc-y0 to eg-rec-y0
    compute eg-rec-y1 = enc-y1 + 1
    compute eg-rec-x1 = eg-rec-x0 + enc-x1
    add enc-x0 to eg-rec-x0
    if enc-lleno = 1
        move 0 to eg-mascara eg-mascara-libre
        move eg-mascara-base to eg-mascara-tope
    end-if.

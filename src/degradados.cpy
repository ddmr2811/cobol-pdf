*> ============================================= Motivos y degradados
*> Rellena la ruta con el motivo de eg-rell-patron.
rellenar-con-patron.
    move eg-rell-patron to patron-pos
    perform preparar-patron-degradado
    if pintura = 2
        perform figura-desde-ruta
        perform rasterizar
        move 1 to pintura
    else
        if patron-tipo = 1
            perform mirar-mosaico-fino
            if mos-fino = 1
                if pinta-alfa > 0
                    perform figura-desde-ruta
                    perform rasterizar
                end-if
            else
                move 0 to tela-hay
                if mos-juntas = 1
                    perform mirar-tela
                    if tela-hay = 0
                        perform tapar-juntas
                    end-if
                end-if
                if tela-hay = 1
                    perform figura-desde-ruta
                    perform rasterizar
                    move 1 to pintura
                else
                    perform rellenar-con-mosaico
                end-if
            end-if
        end-if
    end-if.

*> Si patron-pos es un degradado, deja pintura = 2 y todo preparado.
preparar-patron-degradado.
    perform entrar-estructura
    move patron-pos to dic-pos
    move "PatternType" to clave
    move 0 to tok-num
    perform buscar-numero
    move tok-ent to patron-tipo
    if patron-tipo = 2
        move "Matrix" to clave
        perform leer-matriz
        move base-matriz to matriz-b
        perform multiplicar-matrices
        move patron-pos to dic-pos
        move "Shading" to clave
        perform buscar-valor
        if val-pos not = 0
            move val-pos to deg-pos
            move 1 to deg-es-patron
            perform preparar-degradado
        end-if
    end-if
    perform salir-estructura.

*> matriz-c = matriz-a x matriz-b
multiplicar-matrices.
    compute mc(1) = (ma(1) * mb(1) + ma(2) * mb(3)) / 1000000000
    compute mc(2) = (ma(1) * mb(2) + ma(2) * mb(4)) / 1000000000
    compute mc(3) = (ma(3) * mb(1) + ma(4) * mb(3)) / 1000000000
    compute mc(4) = (ma(3) * mb(2) + ma(4) * mb(4)) / 1000000000
    compute mc(5) = (ma(5) * mb(1) + ma(6) * mb(3)) / 1000000000 + mb(5)
    compute mc(6) = (ma(5) * mb(2) + ma(6) * mb(4)) / 1000000000 + mb(6).

hacer-degradado.
    if oculto-desde > 0
        exit paragraph
    end-if
    perform entrar-estructura
    move "Shading" to categoria
    move op-nombre to nombre-recurso
    perform buscar-recurso
    if val-pos not = 0
        move val-pos to deg-pos
        move eg-matriz to matriz-c
        move 0 to deg-es-patron
        perform preparar-relleno
        move 0 to pintura
        perform preparar-degradado
        if pintura = 2
            move 0 to ruta-n
            perform ruta-de-recorte
            perform figura-desde-ruta
            perform rasterizar
        end-if
        move 1 to pintura
        move 0 to ruta-n
    end-if
    perform salir-estructura.

*> Un rectangulo igual a los limites actuales del recorte.
ruta-de-recorte.
    compute pun-x = eg-rec-x0 * 65536
    compute pun-y = eg-rec-y0 * 65536
    perform ruta-mover
    compute pun-x = eg-rec-x1 * 65536
    perform ruta-linea
    compute pun-y = eg-rec-y1 * 65536
    perform ruta-linea
    compute pun-x = eg-rec-x0 * 65536
    perform ruta-linea.

*> deg-pos y matriz-c -> pintura = 2 y todo listo para tomar-color-pixel.
preparar-degradado.
    perform varying deg-num from 1 by 1 until deg-num > deg-n
        if deg-uno-pos(deg-num) = deg-pos
            exit perform
        end-if
    end-perform
    if deg-num > deg-n
        move 0 to deg-bien
        perform leer-degradado
        if deg-n < 64
            add 1 to deg-n
        end-if
        if deg-sig >= 64
            move 0 to deg-sig
        end-if
        add 1 to deg-sig
        move degradado to deg-uno(deg-sig)
    else
        move deg-uno(deg-num) to degradado
    end-if
    compute deg-det = mc(1) * mc(4) - mc(2) * mc(3)
    if deg-bien = 0 or deg-det = 0
        exit paragraph
    end-if
    perform situar-caja-degradado
    evaluate deg-tipo
        when 2
            perform preparar-axial
        when 3
            perform preparar-radial
        when other
            perform preparar-malla
    end-evaluate
    move 2 to pintura.

leer-degradado.
    move deg-pos to dic-pos
    move "ShadingType" to clave
    move 0 to tok-num
    perform buscar-numero
    move tok-ent to deg-tipo
    move "ColorSpace" to clave
    perform buscar-valor
    if deg-tipo < 1 or deg-tipo > 7 or val-pos = 0
        move "tipo de degradado no admitido" to fallo-detalle
        perform avisar
        exit paragraph
    end-if
    perform espacio-en-val
    move esp-indice to deg-espacio
    move deg-pos to dic-pos
    move "Coords" to clave
    move 6 to lista-pedidos
    perform leer-lista-numeros
    move lista-numeros to deg-coordenadas
    move "Domain" to clave
    move 2 to lista-pedidos
    perform leer-lista-numeros
    if lista-n < 2
        move 0 to lista-num(1)
        move 1000000000 to lista-num(2)
    end-if
    move lista-num(1) to deg-desde
    move lista-num(2) to deg-hasta
    if deg-tipo > 3
        move "Decode" to clave
        move 6 to lista-pedidos
        perform leer-lista-numeros
        if lista-n > 5
            move lista-num(5) to deg-desde
            move lista-num(6) to deg-hasta
        end-if
    end-if
    move 0 to deg-antes deg-despues
    move "Extend" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to lugar
        perform leer-token
        perform leer-token
        if tok-texto = "true"
            move 1 to deg-antes
        end-if
        perform leer-token
        if tok-texto = "true"
            move 1 to deg-despues
        end-if
    end-if
    move 0 to deg-hay-caja
    move "BBox" to clave
    move 4 to lista-pedidos
    perform leer-lista-numeros
    if lista-n = 4
        move 1 to deg-hay-caja
        move lista-numeros(1:32) to deg-caja
    end-if
    move 0 to deg-hay-fondo
    move "Background" to clave
    move 32 to lista-pedidos
    perform leer-lista-numeros
    if lista-n > 0
        move 1 to deg-hay-fondo
        move lista-numeros(1:256) to componentes
        move deg-espacio to esp-indice
        perform convertir-color
        perform color-en-cuatro
        move deg-cuatro to deg-fondo
    end-if
    move 0 to deg-funcion
    move "Function" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to fun-pos
        perform preparar-funcion
        move fn-raiz to deg-funcion
        perform contar-entradas
        if deg-funcion = 0
            exit paragraph
        end-if
        if deg-tipo > 1
            perform tabla-de-degradado
        end-if
    end-if
    if deg-funcion not = 0 or deg-tipo > 3
        move 1 to deg-bien
    end-if.

*> Un degradado por funcion pide dos entradas, y los demas una. Si la funcion
*> quiere otra cosa, no se sabe que darle y no se pinta.
contar-entradas.
    move 1 to deg-num
    if deg-tipo = 1
        move 2 to deg-num
    end-if
    if fn-tipo(fn-raiz) not = 9
        if fn-tipo(fn-raiz) < 8 and fn-ent(fn-raiz) not = deg-num
            move 0 to deg-funcion
        end-if
    else
        perform varying fn-k from 1 by 1 until fn-k > fn-sal(fn-raiz)
            move fnum(fn-a(fn-raiz) + fn-k - 1) to fn-i
            if fn-tipo(fn-i) < 8 and fn-ent(fn-i) not = deg-num
                move 0 to deg-funcion
            end-if
        end-perform
    end-if
    if deg-funcion = 0
        move "la funcion del degradado no lleva esas entradas"
            to fallo-detalle
        perform avisar
    end-if.

color-en-cuatro.
    move color-r to pinta-r
    move color-g to pinta-g
    move color-b to pinta-b
    move pinta-r-oct to deg-oct(1)
    move pinta-g-oct to deg-oct(2)
    move pinta-b-oct to deg-oct(3)
    move x"01" to deg-oct(4).

*> El valor de val-pos puede ser un nombre o una lista.
espacio-en-val.
    move val-pos to lugar
    perform leer-token
    if es-nombre
        move tok-texto to esp-nombre
        perform espacio-por-nombre
    else
        perform leer-espacio
    end-if.

tabla-de-degradado.
    perform varying deg-num from 1 by 1 until deg-num > 256
        compute fun-ent(1) = deg-desde
            + (deg-hasta - deg-desde) * (deg-num - 1) / 255
        move deg-funcion to fn-i
        perform evaluar-en-tabla
        move fun-salidas to componentes
        move deg-espacio to esp-indice
        perform convertir-color
        perform color-en-cuatro
        move deg-cuatro to deg-color(deg-num)
    end-perform.

*> La caja de /BBox en pixeles. Si esta girada, los limites que la encierran.
situar-caja-degradado.
    move 0 to deg-x0 deg-y0
    move ancho-px to deg-x1
    move alto-px to deg-y1
    if deg-hay-caja = 0
        exit paragraph
    end-if
    move 100000 to deg-x0 deg-y0
    move -100000 to deg-x1 deg-y1
    perform varying pol-i from 0 by 1 until pol-i > 3
        move deg-caja-num(1) to mos-x0
        move deg-caja-num(2) to mos-y0
        if pol-i = 1 or pol-i = 3
            move deg-caja-num(3) to mos-x0
        end-if
        if pol-i > 1
            move deg-caja-num(4) to mos-y0
        end-if
        compute usu-x = (mc(1) * mos-x0 + mc(3) * mos-y0) / 1000000000
            + mc(5)
        compute usu-y = (mc(2) * mos-x0 + mc(4) * mos-y0) / 1000000000
            + mc(6)
        compute usu-x rounded = usu-x / 1000000000
        compute usu-y rounded = usu-y / 1000000000
        if usu-x < -100000 move -100000 to usu-x end-if
        if usu-x > 100000 move 100000 to usu-x end-if
        if usu-y < -100000 move -100000 to usu-y end-if
        if usu-y > 100000 move 100000 to usu-y end-if
        if usu-x < deg-x0 move usu-x to deg-x0 end-if
        if usu-x > deg-x1 move usu-x to deg-x1 end-if
        if usu-y < deg-y0 move usu-y to deg-y0 end-if
        if usu-y > deg-y1 move usu-y to deg-y1 end-if
    end-perform.

*> La posicion en el eje es lineal en x e y: basta sumar deg-dx por pixel.
preparar-axial.
    compute seg-dx = deg-coord(3) - deg-coord(1)
    compute seg-dy = deg-coord(4) - deg-coord(2)
    compute deg-largo2 = seg-dx * seg-dx + seg-dy * seg-dy
    if deg-largo2 = 0
        move 1 to deg-largo2
    end-if
    compute deg-dx-real = (mc(4) * seg-dx - mc(2) * seg-dy)
        * 1000000000 / deg-det * 1000000000 / deg-largo2
    compute deg-dy-real = (- mc(3) * seg-dx + mc(1) * seg-dy)
        * 1000000000 / deg-det * 1000000000 / deg-largo2
    compute deg-0-real = - (deg-coord(1) * seg-dx + deg-coord(2) * seg-dy)
        / deg-largo2
        - deg-dx-real * mc(5) / 1000000000
        - deg-dy-real * mc(6) / 1000000000.

*> Todo dividido por la mayor diferencia entre los dos circulos.
preparar-radial.
    compute rad-xa = deg-coord(1) / 1000000000
    compute rad-ya = deg-coord(2) / 1000000000
    compute rad-ra = deg-coord(3) / 1000000000
    compute rad-dx = deg-coord(4) / 1000000000 - rad-xa
    compute rad-dy = deg-coord(5) / 1000000000 - rad-ya
    compute rad-dr = deg-coord(6) / 1000000000 - rad-ra
    compute rad-a = rad-dx * rad-dx + rad-dy * rad-dy - rad-dr * rad-dr
    move 0 to circ-rapido
    compute rad-largo = function max(function abs(rad-dx)
        function abs(rad-dy) function abs(rad-dr))
    if rad-largo < 0.0001
        exit paragraph
    end-if
    if function abs(rad-ra) > 500 * rad-largo
        exit paragraph
    end-if
    compute circ-a = rad-a / rad-largo / rad-largo * 1048576
    compute circ-r = rad-ra / rad-largo * 1048576
    compute circ-dx = rad-dx / rad-largo * 1048576
    compute circ-dy = rad-dy / rad-largo * 1048576
    compute circ-dr = rad-dr / rad-largo * 1048576
    compute circ-ix = mc(4) * 1048576000000000 / deg-det
        / rad-largo * 1048576 on size error exit paragraph end-compute
    compute circ-iy = - mc(2) * 1048576000000000 / deg-det
        / rad-largo * 1048576 on size error exit paragraph end-compute
    move 1 to circ-rapido
    perform varying pol-i from 0 by 1 until pol-i > 3
        move eg-rec-x0 to rad-px
        move eg-rec-y0 to rad-py
        if pol-i = 1 or pol-i = 3
            move eg-rec-x1 to rad-px
        end-if
        if pol-i > 1
            move eg-rec-y1 to rad-py
        end-if
        perform pixel-a-circulo
        if function abs(rad-x) > 500 * rad-largo
                or function abs(rad-y) > 500 * rad-largo
            move 0 to circ-rapido
        end-if
    end-perform.

*> rad-px, rad-py en pantalla -> rad-x, rad-y desde el primer centro.
pixel-a-circulo.
    compute rad-px = rad-px - mc(5) / 1000000000
    compute rad-py = rad-py - mc(6) / 1000000000
    compute rad-x = (mc(4) * rad-px - mc(3) * rad-py)
        * 1000000000 / deg-det - rad-xa
    compute rad-y = (- mc(2) * rad-px + mc(1) * rad-py)
        * 1000000000 / deg-det - rad-ya.

*> Prepara la fila actual antes de recorrer sus pixeles.
preparar-fila-pintura.
    evaluate true
        when pintura = 3
            perform preparar-fila-imagen
        when pintura = 4
            perform preparar-fila-tela
        when deg-tipo = 2
            compute rad-t = (deg-0-real + deg-dx-real * (toca-min - medio)
                + deg-dy-real * (fila + medio)) * 16711680
            move rad-t to deg-t
            add 32768 to deg-t
            compute deg-dt = deg-dx-real * 16711680
        when deg-tipo = 3 and circ-rapido = 1
            compute rad-px = 0 - medio
            compute rad-py = fila + medio
            perform pixel-a-circulo
            compute circ-px = rad-x / rad-largo * 1099511627776
            compute circ-py = rad-y / rad-largo * 1099511627776
    end-evaluate.

*> deg-num sale con el color de la tabla, de 0 a 255, o -1 si no hay.
tomar-color-pixel.
    if pintura = 3
        perform tomar-pixel-imagen
        exit paragraph
    end-if
    if pintura = 4
        perform tomar-de-tela
        exit paragraph
    end-if
    if celda <= deg-x0 or celda > deg-x1 or fila < deg-y0 or fila >= deg-y1
        move 0 to alfa
        exit paragraph
    end-if
    evaluate true
        when deg-tipo = 2
            set deg-i-p to address of en-nada(
                (deg-t + deg-dt * (celda - toca-min)) / 65536 + 1)
            evaluate true
                when deg-i < 0
                    move -1 to deg-num
                    if deg-antes = 1
                        move 0 to deg-num
                    end-if
                when deg-i > 255
                    move -1 to deg-num
                    if deg-despues = 1
                        move 255 to deg-num
                    end-if
                when other
                    move deg-i to deg-num
            end-evaluate
        when deg-tipo = 3 and circ-rapido = 1
            perform tomar-radial-rapido
        when deg-tipo = 3
            perform tomar-radial
        when other
            set tri-lugar-p to address of
                en-nada((desplaz-fila + celda - 1) * 4 + 2)
            set address of malla-cuatro
                to address of malla-texto(tri-lugar:1)
            move malla-cuatro to deg-cuatro
            move 0 to deg-num
            if deg-oct(4) = x"00"
                move -1 to deg-num
            end-if
    end-evaluate
    if deg-num < 0
        if deg-hay-fondo = 0 or deg-es-patron = 0
            move 0 to alfa
            exit paragraph
        end-if
        move deg-fondo to deg-cuatro
    else
        if deg-tipo = 2 or deg-tipo = 3
            move deg-color(deg-num + 1) to deg-cuatro
        end-if
    end-if
    move deg-oct(1) to pinta-r-oct
    move deg-oct(2) to pinta-g-oct
    move deg-oct(3) to pinta-b-oct.

tomar-radial-rapido.
    move -1 to deg-num
    set circ-x-p to address of
        en-nada((circ-px + circ-ix * celda) / 1048576 + 1)
    set circ-y-p to address of
        en-nada((circ-py + circ-iy * celda) / 1048576 + 1)
    set circ-b-p to address of en-nada((circ-x * circ-dx
        + circ-y * circ-dy + circ-r * circ-dr) / 1048576 + 1)
    set circ-c-p to address of en-nada((circ-x * circ-x
        + circ-y * circ-y - circ-r * circ-r) / 1048576 + 1)
    if circ-a = 0
        if circ-b not = 0
            set circ-t-p to address of
                en-nada(circ-c * 524288 / circ-b + 1)
            perform probar-radial-rapido
        end-if
        exit paragraph
    end-if
    set raiz-de-p to address of
        en-nada(circ-b * circ-b - circ-a * circ-c + 1)
    if raiz-de < 0
        exit paragraph
    end-if
    perform raiz-entera
    if circ-a < 0
        subtract raiz from 0 giving raiz
    end-if
    set circ-t-p to address of
        en-nada((circ-b + raiz) * 1048576 / circ-a + 1)
    perform probar-radial-rapido
    if deg-num < 0
        set circ-t-p to address of
            en-nada((circ-b - raiz) * 1048576 / circ-a + 1)
        perform probar-radial-rapido
    end-if.

probar-radial-rapido.
    if circ-t > 1099511627776
        move 1099511627776 to circ-t
    end-if
    if circ-t < -1099511627776
        move -1099511627776 to circ-t
    end-if
    set circ-radio-p to address of
        en-nada(circ-r + circ-t * circ-dr / 1048576 + 1)
    if circ-radio >= 0
        evaluate true
            when circ-t < 0
                if deg-antes = 1
                    move 0 to deg-num
                end-if
            when circ-t > 1048576
                if deg-despues = 1
                    move 255 to deg-num
                end-if
            when other
                set circ-radio-p to address of
                    en-nada((circ-t * 255 + 524288) / 1048576 + 1)
                move circ-radio to deg-num
        end-evaluate
    end-if.

*> Lo mismo con decimales, para circulos muy pequenos o muy lejanos.
*> Resuelve |p - c(t)| = r(t) y se queda con la mayor t valida.
tomar-radial.
    move -1 to deg-num
    compute rad-px = celda - medio
    compute rad-py = fila + medio
    perform pixel-a-circulo
    compute rad-b = rad-x * rad-dx + rad-y * rad-dy + rad-ra * rad-dr
    compute rad-c = rad-x * rad-x + rad-y * rad-y - rad-ra * rad-ra
    if rad-a = 0
        if rad-b not = 0
            compute rad-t = rad-c / (2 * rad-b)
            perform probar-radial
        end-if
        exit paragraph
    end-if
    compute rad-disc = rad-b * rad-b - rad-a * rad-c
    if rad-disc < 0
        exit paragraph
    end-if
    compute rad-raiz = function sqrt(rad-disc)
    if rad-a < 0
        compute rad-raiz = - rad-raiz
    end-if
    compute rad-t = (rad-b + rad-raiz) / rad-a
    perform probar-radial
    if deg-num < 0
        compute rad-t = (rad-b - rad-raiz) / rad-a
        perform probar-radial
    end-if.

probar-radial.
    if rad-ra + rad-t * rad-dr >= 0
        evaluate true
            when rad-t < 0
                if deg-antes = 1
                    move 0 to deg-num
                end-if
            when rad-t > 1
                if deg-despues = 1
                    move 255 to deg-num
                end-if
            when other
                compute deg-num rounded = rad-t * 255
        end-evaluate
    end-if.

*> ================================================================ Mallas
preparar-malla.
    if deg-pos = mh-pos and matriz-c = mh-matriz
            and eg-rec-x0 >= mh-x0 and eg-rec-x1 <= mh-x1
            and eg-rec-y0 >= mh-y0 and eg-rec-y1 <= mh-y1
        exit paragraph
    end-if
    if malla-puntero = null
        compute punto = total-px * 4
        call "calloc" using by value punto uno-largo returning malla-puntero
        set address of malla to malla-puntero
    end-if
    move deg-pos to mh-pos
    move matriz-c to mh-matriz
    move eg-rec-x0 to mh-x0
    move eg-rec-y0 to mh-y0
    move eg-rec-x1 to mh-x1
    move eg-rec-y1 to mh-y1
    if mh-x0 >= mh-x1
        exit paragraph
    end-if
    compute tirada = (mh-x1 - mh-x0) * 4
    perform varying tri-fila from mh-y0 by 1 until tri-fila >= mh-y1
        if fila-mia(tri-fila + 1) = 1
            compute tri-lugar = (tri-fila * ancho-px + mh-x0) * 4 + 1
            move low-values to malla-texto(tri-lugar:tirada)
        end-if
    end-perform
    move 3 to malla-canales
    if deg-funcion not = 0 and deg-tipo > 1
        move 1 to malla-canales
    end-if
    move matriz-c to malla-nueva
    if deg-tipo = 1
        perform malla-de-funcion
    else
        perform malla-de-datos
    end-if
    move malla-nueva to matriz-c.

*> Los ejes de los datos, de minimo a maximo, llevados a la pantalla.
situar-ejes.
    compute malla-ox = ((mc(1) * malla-dec(1) + mc(3) * malla-dec(3))
        / 1000000000 + mc(5)) * 256 / 1000000000
    compute malla-oy = ((mc(2) * malla-dec(1) + mc(4) * malla-dec(3))
        / 1000000000 + mc(6)) * 256 / 1000000000
    compute malla-xx = mc(1) * (malla-dec(2) - malla-dec(1))
        * 256 / 1000000000000000000
    compute malla-xy = mc(2) * (malla-dec(2) - malla-dec(1))
        * 256 / 1000000000000000000
    compute malla-yx = mc(3) * (malla-dec(4) - malla-dec(3))
        * 256 / 1000000000000000000
    compute malla-yy = mc(4) * (malla-dec(4) - malla-dec(3))
        * 256 / 1000000000000000000.

*> Tipo 1: la funcion se evalua en el centro de cada pixel. mc es la matriz del
*> dominio a la pantalla.
malla-de-funcion.
    move deg-pos to dic-pos
    move "Domain" to clave
    move 4 to lista-pedidos
    perform leer-lista-numeros
    if lista-n = 4
        move lista-numeros(1:32) to malla-decode(1:32)
    else
        move 0 to malla-dec(1) malla-dec(3)
        move 1000000000 to malla-dec(2) malla-dec(4)
    end-if
    move matriz-c to matriz-b
    move "Matrix" to clave
    perform leer-matriz
    perform multiplicar-matrices
    perform situar-ejes
    compute fun-det = mc(1) * mc(4) - mc(2) * mc(3)
    if fun-det = 0
        exit paragraph
    end-if
    compute fun-x-col = mc(4) * 1000000000000000000 / fun-det
    compute fun-y-col = - mc(2) * 1000000000000000000 / fun-det
    perform limites-de-funcion
    move deg-funcion to fn-i
    perform preparar-lote
    perform varying tri-fila from fun-fila-ini by 1
            until tri-fila >= fun-fila-fin
        perform mirar-reparto
        if fila-mia(tri-fila + 1) = 1
            perform fila-de-funcion
        end-if
    end-perform.

*> Los pixeles que puede tocar el dominio, dentro de lo que se va a pintar.
limites-de-funcion.
    compute fun-lado = malla-ox + function min(0 malla-xx)
        + function min(0 malla-yx)
    compute fun-col-ini = function max(mh-x0 function min(mh-x1
        function integer(fun-lado / 256)))
    compute fun-lado = malla-ox + function max(0 malla-xx)
        + function max(0 malla-yx)
    compute fun-col-fin = function max(mh-x0 function min(mh-x1
        function integer(fun-lado / 256) + 1))
    compute fun-lado = malla-oy + function min(0 malla-xy)
        + function min(0 malla-yy)
    compute fun-fila-ini = function max(mh-y0 function min(mh-y1
        function integer(fun-lado / 256)))
    compute fun-lado = malla-oy + function max(0 malla-xy)
        + function max(0 malla-yy)
    compute fun-fila-fin = function max(mh-y0 function min(mh-y1
        function integer(fun-lado / 256) + 1)).

fila-de-funcion.
    compute fun-x = ((fun-col-ini * 1000000000 + 500000000 - mc(5)) * mc(4)
        - (tri-fila * 1000000000 + 500000000 - mc(6)) * mc(3))
        * 1000000000 / fun-det
    compute fun-y = ((tri-fila * 1000000000 + 500000000 - mc(6)) * mc(1)
        - (fun-col-ini * 1000000000 + 500000000 - mc(5)) * mc(2))
        * 1000000000 / fun-det
    compute tri-lugar = (tri-fila * ancho-px + fun-col-ini) * 4 + 1
    if lote-vale = 1
        perform fila-por-lotes
        exit paragraph
    end-if
    perform varying tri-col from fun-col-ini by 1
            until tri-col >= fun-col-fin
        if fun-x >= malla-dec(1) and fun-x <= malla-dec(2)
                and fun-y >= malla-dec(3) and fun-y <= malla-dec(4)
            move fun-x to fun-ent(1)
            move fun-y to fun-ent(2)
            move deg-funcion to fn-i
            perform evaluar-en-tabla
            move fun-salidas to componentes
            move tri-lugar to ahi
            perform poner-color-funcion
        end-if
        add fun-x-col to fun-x
        add fun-y-col to fun-y
        add 4 to tri-lugar
    end-perform.

*> componentes -> pixel ahi de la malla
poner-color-funcion.
    move ahi to fun-lugar
    move deg-espacio to esp-indice
    perform convertir-color
    move color-r to fun-color
    move fun-octeto to deg-oct(1)
    move color-g to fun-color
    move fun-octeto to deg-oct(2)
    move color-b to fun-color
    move fun-octeto to deg-oct(3)
    move x"01" to deg-oct(4)
    move deg-cuatro to malla-texto(fun-lugar:4).

*> bit-u y bit-v, de 0 a 2 ** 30, -> ver-x, ver-y
situar-vertice.
    set ver-x-p to address of en-nada(malla-ox
        + (bit-u * malla-xx + bit-v * malla-yx) / 1073741824 + 1)
    set ver-y-p to address of en-nada(malla-oy
        + (bit-u * malla-xy + bit-v * malla-yy) / 1073741824 + 1).

color-de-vertice.
    if malla-canales = 1
        if deg-hasta = deg-desde
            move 32768 to ver-c(1)
        else
            compute ver-c(1) = (compo(1) - deg-desde) * 16711680
                / (deg-hasta - deg-desde)
            add 32768 to ver-c(1)
            if ver-c(1) < 0
                move 0 to ver-c(1)
            end-if
            if ver-c(1) > 16744448
                move 16744448 to ver-c(1)
            end-if
        end-if
        move 0 to ver-c(2) ver-c(3)
    else
        move deg-espacio to esp-indice
        perform convertir-color
        compute ver-c(1) = color-r * 65536 + 32768
        compute ver-c(2) = color-g * 65536 + 32768
        compute ver-c(3) = color-b * 65536 + 32768
    end-if.

unir-filas.
    perform varying par-k from 1 by 1 until par-k >= fila-n
        move fila-ver(fila-otra + par-k) to tri(1)
        set ahi-p to address of en-nada(fila-otra + par-k + 2)
        move fila-ver(ahi) to tri(2)
        move fila-ver(fila-esta + par-k) to tri(3)
        perform hacer-triangulo
        set ahi-p to address of en-nada(fila-esta + par-k + 2)
        move fila-ver(ahi) to tri(1)
        perform hacer-triangulo
    end-perform.

malla-de-datos.
    if dos-listo = 0
        perform preparar-dos
    end-if
    move deg-pos to dic-pos
    move "BitsPerCoordinate" to clave
    move 0 to tok-num
    perform buscar-numero
    move tok-ent to malla-bits-xy
    move "BitsPerComponent" to clave
    move 0 to tok-num
    perform buscar-numero
    move tok-ent to malla-bits-color
    move "BitsPerFlag" to clave
    move 0 to tok-num
    perform buscar-numero
    move tok-ent to malla-bits-marca
    move "VerticesPerRow" to clave
    move 0 to tok-num
    perform buscar-numero
    move tok-ent to malla-por-fila
    move "Decode" to clave
    move 64 to lista-pedidos
    perform leer-lista-numeros
    move lista-numeros(1:512) to malla-decode
    compute malla-nc = lista-n / 2 - 2
    if malla-canales = 1
        move 1 to malla-nc
    end-if
    if malla-nc < 1 or malla-bits-xy < 1 or malla-bits-xy > 32
            or malla-bits-color < 1 or malla-bits-color > 16
            or malla-bits-marca < 0 or malla-bits-marca > 8
        move "malla de degradado no admitida" to fallo-detalle
        perform avisar
        exit paragraph
    end-if
    perform situar-ejes
    move zona-fin to fng-zona
    move stream-dic to fng-dic
    move deg-pos to stream-dic
    perform cargar-stream
    move datos-ini to bit-p
    move datos-fin to bit-fin
    move fng-zona to zona-fin
    move fng-dic to stream-dic
    move 0 to bit-acum bit-hay
    evaluate deg-tipo
        when 4     perform malla-libre
        when 5     perform malla-en-filas
        when other perform malla-de-parches
    end-evaluate.

leer-bits-malla.
    perform until bit-hay >= bit-pide
        if bit-p > bit-fin
            set bit-acum-p to address of en-nada(bit-acum * 256 + 1)
        else
            set bit-acum-p to address of
                en-nada(bit-acum * 256 + doc-byte(bit-p) + 1)
        end-if
        add 1 to bit-p
        add 8 to bit-hay
    end-perform
    subtract bit-pide from bit-hay
    set bit-valor-p to address of
        en-nada(bit-acum / dos-de(bit-hay + 1) + 1)
    set bit-acum-p to address of
        en-nada(bit-acum - bit-valor * dos-de(bit-hay + 1) + 1).

leer-punto-malla.
    move malla-bits-xy to bit-pide
    perform leer-bits-malla
    set bit-u-p to address of en-nada(
        bit-valor * 1073741824 / (dos-de(malla-bits-xy + 1) - 1) + 1)
    perform leer-bits-malla
    set bit-v-p to address of en-nada(
        bit-valor * 1073741824 / (dos-de(malla-bits-xy + 1) - 1) + 1)
    perform situar-vertice.

leer-color-malla.
    move malla-bits-color to bit-pide
    perform varying par-k from 1 by 1 until par-k > malla-nc
        perform leer-bits-malla
        set compo-p to address of en-nada(malla-dec(par-k * 2 + 3)
            + bit-valor
            * (malla-dec(par-k * 2 + 4) - malla-dec(par-k * 2 + 3))
            / (dos-de(malla-bits-color + 1) - 1) + 1)
        move compo-num to compo(par-k)
    end-perform
    perform color-de-vertice.

leer-marca.
    move malla-bits-marca to bit-pide
    perform leer-bits-malla
    move bit-valor to marca.

leer-vertice-libre.
    perform leer-marca
    perform leer-punto-malla
    perform leer-color-malla
    move 0 to bit-hay bit-acum.

malla-libre.
    perform until bit-p > bit-fin
        perform leer-vertice-libre
        evaluate marca
            when 1
                move tri(2) to tri(1)
                move tri(3) to tri(2)
            when 2
                move tri(3) to tri(2)
            when other
                move vertice to tri(1)
                perform leer-vertice-libre
                move vertice to tri(2)
                perform leer-vertice-libre
        end-evaluate
        move vertice to tri(3)
        if bit-p <= bit-fin + 1
            perform hacer-triangulo
        end-if
    end-perform.

malla-en-filas.
    if malla-por-fila < 2 or malla-por-fila > 5000
        exit paragraph
    end-if
    move malla-por-fila to fila-n
    move 0 to fila-otra par-j
    move 5000 to fila-esta
    perform until bit-p > bit-fin
        perform varying par-i from 1 by 1 until par-i > fila-n
            perform leer-punto-malla
            perform leer-color-malla
            move vertice to fila-ver(fila-esta + par-i)
        end-perform
        if bit-p > bit-fin + 1
            exit perform
        end-if
        if par-j > 0
            perform unir-filas
        end-if
        move 1 to par-j
        move fila-otra to par-k
        move fila-esta to fila-otra
        move par-k to fila-esta
    end-perform.

*> Con marca 1, 2 o 3 el parche comparte un lado con el anterior.
malla-de-parches.
    perform until bit-p > bit-fin
        perform leer-marca
        move parche to parche-previo
        move parche-colores to parche-colores-antes
        move 5 to par-desde
        evaluate marca
            when 1
                perform varying par-i from 1 by 1 until par-i > 4
                    move pp-x(par-i 4) to pt-x(1 par-i)
                    move pp-y(par-i 4) to pt-y(1 par-i)
                end-perform
            when 2
                perform varying par-i from 1 by 1 until par-i > 4
                    move pp-x(4 5 - par-i) to pt-x(1 par-i)
                    move pp-y(4 5 - par-i) to pt-y(1 par-i)
                end-perform
            when 3
                perform varying par-i from 1 by 1 until par-i > 4
                    move pp-x(5 - par-i 1) to pt-x(1 par-i)
                    move pp-y(5 - par-i 1) to pt-y(1 par-i)
                end-perform
            when other
                move 0 to marca
                move 1 to par-desde
        end-evaluate
        move 12 to par-n
        if deg-tipo = 7
            move 16 to par-n
        end-if
        perform varying par-i from par-desde by 1 until par-i > par-n
            perform leer-punto-malla
            move ver-x to pt-x(orden-i(par-i) orden-j(par-i))
            move ver-y to pt-y(orden-i(par-i) orden-j(par-i))
        end-perform
        move 3 to par-desde
        evaluate marca
            when 0
                move 1 to par-desde
            when 1
                perform varying tri-canal from 1 by 1 until tri-canal > 3
                    move pp-c(2 tri-canal) to pt-c(1 tri-canal)
                    move pp-c(3 tri-canal) to pt-c(2 tri-canal)
                end-perform
            when 2
                perform varying tri-canal from 1 by 1 until tri-canal > 3
                    move pp-c(3 tri-canal) to pt-c(1 tri-canal)
                    move pp-c(4 tri-canal) to pt-c(2 tri-canal)
                end-perform
            when 3
                perform varying tri-canal from 1 by 1 until tri-canal > 3
                    move pp-c(4 tri-canal) to pt-c(1 tri-canal)
                    move pp-c(1 tri-canal) to pt-c(2 tri-canal)
                end-perform
        end-evaluate
        perform varying par-i from par-desde by 1 until par-i > 4
            perform leer-color-malla
            perform varying tri-canal from 1 by 1 until tri-canal > 3
                move ver-c(tri-canal) to pt-c(par-i tri-canal)
            end-perform
        end-perform
        if bit-p > bit-fin + 1
            exit perform
        end-if
        if deg-tipo = 6
            perform puntos-interiores
        end-if
        perform dibujar-parche
    end-perform.

*> En los parches de Coons los cuatro puntos de dentro salen del borde.
puntos-interiores.
    compute pt-x(2 2) = (6 * (pt-x(1 2) + pt-x(2 1)) - 4 * pt-x(1 1)
        - 2 * (pt-x(1 4) + pt-x(4 1)) + 3 * (pt-x(4 2) + pt-x(2 4))
        - pt-x(4 4)) / 9
    compute pt-y(2 2) = (6 * (pt-y(1 2) + pt-y(2 1)) - 4 * pt-y(1 1)
        - 2 * (pt-y(1 4) + pt-y(4 1)) + 3 * (pt-y(4 2) + pt-y(2 4))
        - pt-y(4 4)) / 9
    compute pt-x(2 3) = (6 * (pt-x(1 3) + pt-x(2 4)) - 4 * pt-x(1 4)
        - 2 * (pt-x(1 1) + pt-x(4 4)) + 3 * (pt-x(4 3) + pt-x(2 1))
        - pt-x(4 1)) / 9
    compute pt-y(2 3) = (6 * (pt-y(1 3) + pt-y(2 4)) - 4 * pt-y(1 4)
        - 2 * (pt-y(1 1) + pt-y(4 4)) + 3 * (pt-y(4 3) + pt-y(2 1))
        - pt-y(4 1)) / 9
    compute pt-x(3 2) = (6 * (pt-x(4 2) + pt-x(3 1)) - 4 * pt-x(4 1)
        - 2 * (pt-x(4 4) + pt-x(1 1)) + 3 * (pt-x(1 2) + pt-x(3 4))
        - pt-x(1 4)) / 9
    compute pt-y(3 2) = (6 * (pt-y(4 2) + pt-y(3 1)) - 4 * pt-y(4 1)
        - 2 * (pt-y(4 4) + pt-y(1 1)) + 3 * (pt-y(1 2) + pt-y(3 4))
        - pt-y(1 4)) / 9
    compute pt-x(3 3) = (6 * (pt-x(4 3) + pt-x(3 4)) - 4 * pt-x(4 4)
        - 2 * (pt-x(4 1) + pt-x(1 4)) + 3 * (pt-x(1 3) + pt-x(3 1))
        - pt-x(1 1)) / 9
    compute pt-y(3 3) = (6 * (pt-y(4 3) + pt-y(3 4)) - 4 * pt-y(4 4)
        - 2 * (pt-y(4 1) + pt-y(1 4)) + 3 * (pt-y(1 3) + pt-y(3 1))
        - pt-y(1 1)) / 9.

*> Divide el parche en celdas de unos seis pixeles y une sus esquinas.
dibujar-parche.
    move 9000000000 to usu-x usu-y
    move -9000000000 to mos-x1 mos-y1
    perform varying par-i from 1 by 1 until par-i > 4
        perform varying par-j from 1 by 1 until par-j > 4
            if pt-x(par-i par-j) < usu-x
                move pt-x(par-i par-j) to usu-x
            end-if
            if pt-x(par-i par-j) > mos-x1
                move pt-x(par-i par-j) to mos-x1
            end-if
            if pt-y(par-i par-j) < usu-y
                move pt-y(par-i par-j) to usu-y
            end-if
            if pt-y(par-i par-j) > mos-y1
                move pt-y(par-i par-j) to mos-y1
            end-if
        end-perform
    end-perform
    if usu-x < -268435456 or usu-y < -268435456
            or mos-x1 > 268435456 or mos-y1 > 268435456
        exit paragraph
    end-if
    if mos-x1 - usu-x > mos-y1 - usu-y
        compute par-num = (mos-x1 - usu-x) / 1536
    else
        compute par-num = (mos-y1 - usu-y) / 1536
    end-if
    evaluate true
        when par-num < 3  move 3 to par-pasos
        when par-num > 40 move 40 to par-pasos
        when other        move par-num to par-pasos
    end-evaluate
    perform varying par-i from 0 by 1 until par-i > par-pasos
        compute par-num = par-i * 1024 / par-pasos
        compute par-peso(par-i + 1 1) = (1024 - par-num) ** 3
        compute par-peso(par-i + 1 2) = 3 * par-num * (1024 - par-num) ** 2
        compute par-peso(par-i + 1 3) = 3 * par-num ** 2 * (1024 - par-num)
        compute par-peso(par-i + 1 4) = par-num ** 3
    end-perform
    move 0 to fila-otra
    move 5000 to fila-esta
    compute fila-n = par-pasos + 1
    perform varying par-j from 0 by 1 until par-j > par-pasos
        perform varying par-k from 1 by 1 until par-k > 4
            set par-tx-p(par-k) to address of en-nada((
                pt-x(1 par-k) * par-peso(par-j + 1 1)
                + pt-x(2 par-k) * par-peso(par-j + 1 2)
                + pt-x(3 par-k) * par-peso(par-j + 1 3)
                + pt-x(4 par-k) * par-peso(par-j + 1 4)) / 1073741824 + 1)
            set par-ty-p(par-k) to address of en-nada((
                pt-y(1 par-k) * par-peso(par-j + 1 1)
                + pt-y(2 par-k) * par-peso(par-j + 1 2)
                + pt-y(3 par-k) * par-peso(par-j + 1 3)
                + pt-y(4 par-k) * par-peso(par-j + 1 4)) / 1073741824 + 1)
        end-perform
        perform varying par-i from 0 by 1 until par-i > par-pasos
            set ver-x-p to address of en-nada((
                par-tx(1) * par-peso(par-i + 1 1)
                + par-tx(2) * par-peso(par-i + 1 2)
                + par-tx(3) * par-peso(par-i + 1 3)
                + par-tx(4) * par-peso(par-i + 1 4)) / 1073741824 + 1)
            set ver-y-p to address of en-nada((
                par-ty(1) * par-peso(par-i + 1 1)
                + par-ty(2) * par-peso(par-i + 1 2)
                + par-ty(3) * par-peso(par-i + 1 3)
                + par-ty(4) * par-peso(par-i + 1 4)) / 1073741824 + 1)
            perform varying tri-canal from 1 by 1
                    until tri-canal > malla-canales
                set ver-c-p(tri-canal) to address of en-nada((
                    pt-c(1 tri-canal) * (par-pasos - par-j)
                    * (par-pasos - par-i)
                    + pt-c(2 tri-canal) * (par-pasos - par-j) * par-i
                    + pt-c(3 tri-canal) * par-j * par-i
                    + pt-c(4 tri-canal) * par-j * (par-pasos - par-i))
                    / (par-pasos * par-pasos) + 1)
            end-perform
            set ahi-p to address of en-nada(fila-esta + par-i + 2)
            move vertice to fila-ver(ahi)
        end-perform
        if par-j > 0
            perform unir-filas
        end-if
        move fila-otra to par-k
        move fila-esta to fila-otra
        move par-k to fila-esta
    end-perform.

*> Pinta los pixeles cuyo centro cae dentro. Coordenadas en 256 avos.
hacer-triangulo.
    move triangulo to tri-guarda
    if tri-y(1) > tri-y(2)
        move tri(1) to tri-suelto
        move tri(2) to tri(1)
        move tri-suelto to tri(2)
    end-if
    if tri-y(2) > tri-y(3)
        move tri(2) to tri-suelto
        move tri(3) to tri(2)
        move tri-suelto to tri(3)
        if tri-y(1) > tri-y(2)
            move tri(1) to tri-suelto
            move tri(2) to tri(1)
            move tri-suelto to tri(2)
        end-if
    end-if
    perform varying tri-num from 1 by 1 until tri-num > 3
        if tri-x(tri-num) > 268435456 or tri-x(tri-num) < -268435456
                or tri-y(tri-num) > 268435456 or tri-y(tri-num) < -268435456
            move tri-guarda to triangulo
            exit paragraph
        end-if
    end-perform
    if tri-y(1) <= mh-y0 * 256 + 128
        move mh-y0 to tri-fila
    else
        set tri-fila-p to address of en-nada((tri-y(1) + 127) / 256 + 1)
    end-if
    if tri-y(3) <= 128
        move 0 to tri-ultima
    else
        set tri-ultima-p to address of en-nada((tri-y(3) + 127) / 256 + 1)
    end-if
    if tri-ultima > mh-y1
        move mh-y1 to tri-ultima
    end-if
    perform until tri-fila >= tri-ultima
        if fila-mia(tri-fila + 1) = 1
            perform fila-de-triangulo
        end-if
        add 1 to tri-fila
    end-perform
    move tri-guarda to triangulo.

fila-de-triangulo.
    compute tri-centro = tri-fila * 256 + 128
    set tri-xa-p to address of en-nada(tri-x(1) + (tri-x(3) - tri-x(1))
        * (tri-centro - tri-y(1)) / (tri-y(3) - tri-y(1)) + 1)
    move 2 to tri-num
    if tri-centro < tri-y(2)
        move 1 to tri-num
    end-if
    set tri-xb-p to address of en-nada(tri-x(tri-num)
        + (tri-x(tri-num + 1) - tri-x(tri-num))
        * (tri-centro - tri-y(tri-num))
        / (tri-y(tri-num + 1) - tri-y(tri-num)) + 1)
    perform varying tri-canal from 1 by 1 until tri-canal > malla-canales
        set tri-ca-p(tri-canal) to address of en-nada(tri-c(1 tri-canal)
            + (tri-c(3 tri-canal) - tri-c(1 tri-canal))
            * (tri-centro - tri-y(1)) / (tri-y(3) - tri-y(1)) + 1)
        set tri-cb-p(tri-canal) to address of
            en-nada(tri-c(tri-num tri-canal)
            + (tri-c(tri-num + 1 tri-canal) - tri-c(tri-num tri-canal))
            * (tri-centro - tri-y(tri-num))
            / (tri-y(tri-num + 1) - tri-y(tri-num)) + 1)
    end-perform
    if tri-xa > tri-xb
        move tri-xa to tri-col
        move tri-xb to tri-xa
        move tri-col to tri-xb
        perform varying tri-canal from 1 by 1 until tri-canal > malla-canales
            move tri-ca(tri-canal) to tri-col
            move tri-cb(tri-canal) to tri-ca(tri-canal)
            move tri-col to tri-cb(tri-canal)
        end-perform
    end-if
    if tri-xa <= mh-x0 * 256 + 128
        move mh-x0 to tri-col
    else
        set tri-col-p to address of en-nada((tri-xa + 127) / 256 + 1)
    end-if
    if tri-xb <= 128
        move 0 to tri-fin
    else
        set tri-fin-p to address of en-nada((tri-xb + 127) / 256 + 1)
    end-if
    if tri-fin > mh-x1
        move mh-x1 to tri-fin
    end-if
    if tri-col >= tri-fin
        exit paragraph
    end-if
    perform varying tri-canal from 1 by 1 until tri-canal > malla-canales
        set tri-paso-p(tri-canal) to address of en-nada(
            (tri-cb(tri-canal) - tri-ca(tri-canal)) * 256
            / (tri-xb - tri-xa) + 1)
        set tri-va-p(tri-canal) to address of en-nada(tri-ca(tri-canal)
            + (tri-cb(tri-canal) - tri-ca(tri-canal))
            * (tri-col * 256 + 128 - tri-xa) / (tri-xb - tri-xa) + 1)
    end-perform
    set tri-lugar-p to address of
        en-nada((tri-fila * ancho-px + tri-col) * 4 + 2)
    move x"01" to deg-oct(4)
    perform until tri-col >= tri-fin
        set address of malla-cuatro to address of malla-texto(tri-lugar:1)
        if malla-canales = 1
            move deg-color(tri-indice + 1) to malla-cuatro
            set tri-va-p(1) to address of
                en-nada(tri-va(1) + tri-paso(1) + 1)
        else
            move tri-va-oct(1) to deg-oct(1)
            move tri-va-oct(2) to deg-oct(2)
            move tri-va-oct(3) to deg-oct(3)
            move deg-cuatro to malla-cuatro
            set tri-va-p(1) to address of
                en-nada(tri-va(1) + tri-paso(1) + 1)
            set tri-va-p(2) to address of
                en-nada(tri-va(2) + tri-paso(2) + 1)
            set tri-va-p(3) to address of
                en-nada(tri-va(3) + tri-paso(3) + 1)
        end-if
        set tri-lugar-p to address of en-nada(tri-lugar + 5)
        set tri-col-p to address of en-nada(tri-col + 2)
    end-perform.

*> Repite la celda del motivo sobre la zona que ocupa la ruta.
rellenar-con-mosaico.
    move patron-pos to stream-dic
    perform mirar-si-dentro
    if llamada-n >= 28 or ya-dentro = 1
        exit paragraph
    end-if
    perform entrar-estructura
    perform entrar-llamada
    perform recortar-con-ruta
    if eg-grande = 1
        perform encoger-recorte
    end-if
    move 0 to ruta-n
    move patron-pos to dic-pos
    move "Matrix" to clave
    perform leer-matriz
    move base-matriz to eg-matriz
    move base-extra to eg-extra
    if lista-hay-gran = 1 or eg-grande = 1
        perform multiplicar-enorme
        perform volver-de-enorme
    else
        perform multiplicar-ctm
    end-if
    perform pintar-celdas
    perform salir-llamada
    perform salir-estructura.

*> El motivo esta en dic-pos y su matriz, ya multiplicada, en eg.
pintar-celdas.
    move eg-matriz to base-matriz
    move eg-extra to base-extra
    move "PaintType" to clave
    move 1000000000 to tok-num
    perform buscar-numero
    move 0 to eg-rell-patron eg-traz-patron
    if tok-ent = 2
        move eg-rell-col to eg-traz-col
        move 1 to eg-color-fijo
    else
        initialize eg-rell-col eg-traz-col
        move 1 to eg-rell-esp eg-traz-esp
    end-if
    move 1000000000 to eg-ancho
    move 10000000000 to eg-inglete
    move 0 to eg-disc-n eg-punta eg-union eg-disc-fase
    move "XStep" to clave
    move 0 to tok-num
    perform buscar-numero
    move tok-num to mos-paso-x
    move "YStep" to clave
    move 0 to tok-num
    perform buscar-numero
    move tok-num to mos-paso-y
    move "BBox" to clave
    move 4 to lista-pedidos
    perform leer-lista-numeros
    move lista-numeros to mos-caja
    move "Resources" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to recursos-pos
    end-if
    perform medir-mosaico
    perform until mos-cuantos <= 200000
        if mos-ib - mos-ia > mos-jb - mos-ja
            add mos-paso-x to mos-paso-x
        else
            add mos-paso-y to mos-paso-y
        end-if
        perform medir-mosaico
    end-perform
    if mos-cuantos > 0
        perform abrir-contenido
        move llamada-n to mos-nivel
        move lugar to mos-lugar(mos-nivel)
        move lim to mos-lim(mos-nivel)
        perform repetir-mosaico
    end-if.

*> Lleva las cuatro esquinas del recorte al espacio del motivo.
medir-mosaico.
    move 0 to mos-cuantos
    move 1 to deg-det
    if eg-grande = 0
        compute deg-det = ctm(1) * ctm(4) - ctm(2) * ctm(3)
    end-if
    if mos-paso-x = 0 or mos-paso-y = 0 or deg-det = 0
            or eg-rec-x0 >= eg-rec-x1
        exit paragraph
    end-if
    if mos-paso-x < 0 compute mos-paso-x = - mos-paso-x end-if
    if mos-paso-y < 0 compute mos-paso-y = - mos-paso-y end-if
    if eg-grande = 1
        perform medir-mosaico-enorme
    else
        perform medir-mosaico-normal
    end-if
    compute mos-ia = function integer((mos-x0 - mos-bx1) / mos-paso-x)
    compute mos-ib = function integer((mos-x1 - mos-bx0) / mos-paso-x) + 1
    compute mos-ja = function integer((mos-y0 - mos-by1) / mos-paso-y)
    compute mos-jb = function integer((mos-y1 - mos-by0) / mos-paso-y) + 1
    compute mos-cuantos = (mos-ib - mos-ia + 1) * (mos-jb - mos-ja + 1).

medir-mosaico-normal.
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
        compute rad-px = rad-px - ctm(5) / 1000000000
        compute rad-py = rad-py - ctm(6) / 1000000000
        compute usu-x = (ctm(4) * rad-px - ctm(3) * rad-py)
            * 1000000000000000000 / deg-det
        compute usu-y = (- ctm(2) * rad-px + ctm(1) * rad-py)
            * 1000000000000000000 / deg-det
        move function min(mos-x0 usu-x) to mos-x0
        move function max(mos-x1 usu-x) to mos-x1
        move function min(mos-y0 usu-y) to mos-y0
        move function max(mos-y1 usu-y) to mos-y1
    end-perform.

repetir-mosaico.
    move mos-datos to mos-guarda(mos-nivel)
    perform varying mos-j from mos-ja by 1 until mos-j > mos-jb
        perform varying mos-i from mos-ia by 1 until mos-i > mos-ib
            perform guardar-estado
            move matriz-identidad to matriz-a
            compute ma(5) = mos-i * mos-paso-x
            compute ma(6) = mos-j * mos-paso-y
            perform multiplicar-ctm
*>          Los motivos de dentro parten de cada celda: todas salen iguales.
            move eg-matriz to base-matriz
            move eg-extra to base-extra
            move mos-bx0 to operando(1)
            move mos-by0 to operando(2)
            compute operando(3) = mos-bx1 - mos-bx0
            compute operando(4) = mos-by1 - mos-by0
            move 0 to ruta-n
            perform hacer-rectangulo
            move 0 to regla-par
            perform recortar-con-ruta
            if eg-grande = 1
                perform encoger-recorte
            end-if
            move 0 to ruta-n
            if eg-rec-x0 < eg-rec-x1
                move mos-i to mos-vi(mos-nivel)
                move mos-j to mos-vj(mos-nivel)
                move mos-lugar(mos-nivel) to lugar
                move mos-lim(mos-nivel) to lim
                move eg-n to eg-base
                perform interpretar
                move eg-base to eg-n
                move llamada-n to mos-nivel
                move mos-guarda(mos-nivel) to mos-datos
                move mos-vi(mos-nivel) to mos-i
                move mos-vj(mos-nivel) to mos-j
            end-if
            move pila-eg(eg-n) to eg
            subtract 1 from eg-n
        end-perform
    end-perform.

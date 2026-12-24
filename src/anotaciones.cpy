*> ============================================ Anotaciones sin apariencia
*> Si el PDF no trae el dibujo de la anotacion, se escribe en la zona un
*> contenido corriente con lo que dicen sus claves y se interpreta.
dibujar-sin-apariencia.
    evaluate anot-tipo
        when "Highlight" when "Underline" when "StrikeOut" when "Squiggly"
        when "Square"    when "Circle"    when "Line"      when "Ink"
        when "Polygon"   when "PolyLine"
            continue
        when other
            exit paragraph
    end-evaluate
    move 0 to anot-hay-color anot-hay-fondo anot-subruta
    perform preparar-salida
    perform leer-borde-anotacion
    move 32 to lista-pedidos
    move anotacion to dic-pos
    move "C" to clave
    perform leer-lista-numeros
    move lista-n to anot-hay-color
    if anot-tipo = "Highlight"
        move 1 to anot-lado
    else
        move 2 to anot-lado
    end-if
    perform escribir-color
    move anotacion to dic-pos
    move "IC" to clave
    perform leer-lista-numeros
    move lista-n to anot-hay-fondo
    move 1 to anot-lado
    if anot-tipo not = "Highlight"
        perform escribir-color
    end-if
    evaluate anot-tipo
        when "Square" when "Circle"
            perform escribir-marco
        when "Line"
            move "L" to clave
            perform escribir-vertices
        when "Polygon" when "PolyLine"
            move "Vertices" to clave
            perform escribir-vertices
        when "Ink"
            perform escribir-tinta
        when other
            perform escribir-marcas
    end-evaluate
    perform cerrar-salida
    if anot-hay-color = 0 and anot-hay-fondo = 0
        exit paragraph
    end-if
    move datos-ini to anot-ini
    move datos-fin to anot-fin
    perform guardar-estado
    move anotacion to dic-pos
    move 1000000000 to tok-num
    move "CA" to clave
    perform buscar-numero
    perform acotar-unidad
    compute eg-alfa-rell rounded = tok-num * 255 / 1000000000
    move eg-alfa-rell to eg-alfa-traz
    if anot-tipo = "Highlight"
        move 1 to eg-mezcla
    end-if
    move anot-ini to lugar
    move anot-fin to lim
    perform interpretar
    move zona-fin to lim
    move 0 to ruta-n
    move pila-eg(1) to eg
    move 0 to eg-n.

*> Grosor: /BS /W, el tercero de /Border, o 1.
leer-borde-anotacion.
    move 1000000000 to anot-grosor
    move anotacion to dic-pos
    move 3 to lista-pedidos
    move "Border" to clave
    perform leer-lista-numeros
    if lista-n = 3
        move lista-num(3) to anot-grosor
    end-if
    move "BS" to clave
    perform buscar-valor
    if val-pos not = 0
        move val-pos to dic-pos
        move anot-grosor to tok-num
        move "W" to clave
        perform buscar-numero
        move tok-num to anot-grosor
    end-if
    move anot-grosor to anot-num
    perform escribir-numero
    move "w" to anot-orden
    perform escribir-orden.

escribir-numero.
    compute anot-edit rounded = anot-num / 1000000000
    move anot-edit to doc(salida-pos:18)
    move space to doc(salida-pos + 18:1)
    if salida-pos < salida-max - 100
        add 19 to salida-pos
    end-if.

escribir-orden.
    move anot-orden to doc(salida-pos:4)
    if salida-pos < salida-max - 100
        add 4 to salida-pos
    end-if.

*> Uno, tres o cuatro numeros: gris, RGB o CMYK.
escribir-color.
    if lista-n not = 1 and lista-n not = 3 and lista-n not = 4
        exit paragraph
    end-if
    move lista-n to anot-n
    perform varying anot-i from 1 by 1 until anot-i > anot-n
        move lista-num(anot-i) to anot-num
        perform escribir-numero
    end-perform
    evaluate anot-n also anot-lado
        when 1 also 1 move "g" to anot-orden
        when 1 also 2 move "G" to anot-orden
        when 3 also 1 move "rg" to anot-orden
        when 3 also 2 move "RG" to anot-orden
        when 4 also 1 move "k" to anot-orden
        when 4 also 2 move "K" to anot-orden
    end-evaluate
    perform escribir-orden.

escribir-punto.
    move anot-x to anot-num
    perform escribir-numero
    move anot-y to anot-num
    perform escribir-numero.

*> Rellena, traza o las dos cosas, segun los colores que haya.
escribir-pintura.
    evaluate true
        when anot-hay-fondo > 0 and anot-hay-color > 0 and anot-grosor > 0
            move "B" to anot-orden
        when anot-hay-fondo > 0
            move "f" to anot-orden
        when anot-hay-color > 0 and anot-grosor > 0
            move "S" to anot-orden
        when other
            move "n" to anot-orden
    end-evaluate
    perform escribir-orden.

escribir-marco.
    move anotacion to dic-pos
    move 4 to lista-pedidos
    move "Rect" to clave
    perform leer-lista-numeros
    if lista-n < 4
        exit paragraph
    end-if
    move lista-numeros(1:32) to caja-tabla
    perform ordenar-caja
    move "RD" to clave
    perform leer-lista-numeros
    if lista-n = 4
        add lista-num(1) to caja(1)
        add lista-num(2) to caja(2)
        subtract lista-num(3) from caja(3)
        subtract lista-num(4) from caja(4)
    end-if
    compute caja(1) = caja(1) + anot-grosor / 2
    compute caja(2) = caja(2) + anot-grosor / 2
    compute caja(3) = caja(3) - anot-grosor / 2
    compute caja(4) = caja(4) - anot-grosor / 2
    if anot-tipo = "Square"
        move caja(1) to anot-x
        move caja(2) to anot-y
        perform escribir-punto
        compute anot-x = caja(3) - caja(1)
        compute anot-y = caja(4) - caja(2)
        perform escribir-punto
        move "re" to anot-orden
        perform escribir-orden
    else
        perform escribir-elipse
    end-if
    perform escribir-pintura.

*> Cuatro curvas; 0,5523 es la distancia habitual de los controles.
escribir-elipse.
    compute anot-cx = (caja(1) + caja(3)) / 2
    compute anot-cy = (caja(2) + caja(4)) / 2
    compute anot-rx = (caja(3) - caja(1)) / 2
    compute anot-ry = (caja(4) - caja(2)) / 2
    move caja(3) to anot-x
    move anot-cy to anot-y
    perform escribir-punto
    move "m" to anot-orden
    perform escribir-orden
    perform varying anot-i from 1 by 1 until anot-i > 12
        compute anot-x = anot-cx + anot-rx * elipse-x(anot-i) / 10000
        compute anot-y = anot-cy + anot-ry * elipse-y(anot-i) / 10000
        perform escribir-punto
        if anot-i = 3 or anot-i = 6 or anot-i = 9 or anot-i = 12
            move "c" to anot-orden
            perform escribir-orden
        end-if
    end-perform
    move "h" to anot-orden
    perform escribir-orden.

escribir-vertices.
    move anotacion to dic-pos
    move 2100 to lista-pedidos
    if anot-tipo = "Line"
        move 4 to lista-pedidos
        move 0 to anot-hay-fondo
    end-if
    perform leer-lista-numeros
    perform escribir-quebrada
    if anot-tipo = "Polygon"
        move "h" to anot-orden
        perform escribir-orden
    end-if
    perform escribir-pintura.

escribir-quebrada.
    perform varying anot-i from 1 by 2 until anot-i >= lista-n
        move lista-num(anot-i) to anot-x
        move lista-num(anot-i + 1) to anot-y
        perform escribir-punto
        move "l" to anot-orden
        if anot-i = 1
            move "m" to anot-orden
        end-if
        perform escribir-orden
    end-perform.

*> /InkList: una lista de listas de puntos.
escribir-tinta.
    move 0 to anot-hay-fondo
    move anotacion to dic-pos
    move "InkList" to clave
    perform buscar-valor
    if val-pos = 0
        exit paragraph
    end-if
    move val-pos to lugar
    perform leer-token
    if not es-lista-abre
        exit paragraph
    end-if
    move lugar to anot-lugar
    perform 2000 times
        move anot-lugar to lugar val-pos
        perform leer-token
        if not es-lista-abre and not es-numero
            exit perform
        end-if
        move anot-lugar to lugar
        perform saltar-valor
        move lugar to anot-lugar
        perform resolver
        move 2100 to lista-pedidos
        perform leer-lista-en-val
        perform escribir-quebrada
        perform escribir-pintura
    end-perform.

*> Subrayados y resaltados: cuatro puntos por trozo de texto, en el orden
*> arriba izquierda, arriba derecha, abajo izquierda y abajo derecha.
escribir-marcas.
    if anot-hay-color = 0
        exit paragraph
    end-if
    move 2096 to lista-pedidos
    move anotacion to dic-pos
    move "QuadPoints" to clave
    perform leer-lista-numeros
    perform varying anot-i from 0 by 8 until anot-i + 8 > lista-n
        if anot-tipo = "Highlight"
            move 1 to anot-j
            move "m" to anot-orden
            perform escribir-esquina
            move 2 to anot-j
            move "l" to anot-orden
            perform escribir-esquina
            move 4 to anot-j
            perform escribir-esquina
            move 3 to anot-j
            perform escribir-esquina
            move "f" to anot-orden
            perform escribir-orden
        else
            perform escribir-raya
        end-if
    end-perform.

escribir-esquina.
    move lista-num(anot-i + anot-j * 2 - 1) to anot-x
    move lista-num(anot-i + anot-j * 2) to anot-y
    perform escribir-punto
    perform escribir-orden.

*> La raya queda a una parte del alto, contando desde abajo.
escribir-raya.
    move 75 to anot-parte
    if anot-tipo = "StrikeOut"
        move 375 to anot-parte
    end-if
    compute anot-num = function sqrt(
        ((lista-num(anot-i + 1) - lista-num(anot-i + 5)) / 1000000) ** 2
        + ((lista-num(anot-i + 2) - lista-num(anot-i + 6)) / 1000000) ** 2)
        * 70000
    perform escribir-numero
    move "w" to anot-orden
    perform escribir-orden
    perform varying anot-j from 1 by 1 until anot-j > 2
        compute anot-x = lista-num(anot-i + anot-j * 2 + 3)
            + (lista-num(anot-i + anot-j * 2 - 1)
            - lista-num(anot-i + anot-j * 2 + 3)) * anot-parte / 1000
        compute anot-y = lista-num(anot-i + anot-j * 2 + 4)
            + (lista-num(anot-i + anot-j * 2)
            - lista-num(anot-i + anot-j * 2 + 4)) * anot-parte / 1000
        perform escribir-punto
        move "m" to anot-orden
        if anot-j = 2
            move "l" to anot-orden
        end-if
        perform escribir-orden
    end-perform
    move "S" to anot-orden
    perform escribir-orden.

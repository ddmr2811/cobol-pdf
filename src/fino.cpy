*> ================================================== Repaso mas fino
*> No depende de cuantos procesos dibujen: las aristas se cuentan enteras.
apuntar-bordes.
    add 1 to fino-figuras
    add figura-bordes to fino-bordes.

mirar-fino.
    move 1 to fino
    if fino-forzado > 0
        move fino-forzado to fino
    else
        if fr-esperas = 99999 or fino-bordes > total-px * fino-hasta
            exit paragraph
        end-if
        if losas-n > 0
            move 2 to fino
        end-if
*>      Con mosaicos dentro, a mas de dos se vuelve lento.
        if fino-bordes > total-px * fino-desde and fino-figuras > 50
            move 4 to fino
            if pat-n > 0
                move 2 to fino
            end-if
        end-if
    end-if
    if fino > fino-tope
        move fino-tope to fino
    end-if
    perform until fino = 1 or (ancho-px * fino <= max-lado
            and alto-px * fino <= max-lado)
        subtract 1 from fino
    end-perform.

*> La hoja ampliada mide justo fino veces la pedida.
repasar-fino.
    move ancho-px to fino-ancho
    move alto-px to fino-alto
    multiply fino by lado
    compute ancho-px = fino-ancho * fino
    compute alto-px = fino-alto * fino
    perform pedir-lienzo
    move -1 to grosor-fondo cir-medio
    move low-values to recorte-ultimo
    move 0 to losas-n losa-libre reparto-hecho telas-n
    move 1 to losa-desde
    move 64 to losa-menor
    move 512 to losa-mayor
    perform varying parte-i from 1 by 1 until parte-i > 4100
        move 1 to fila-mia(parte-i)
    end-perform
    perform preparar-estado
    perform dibujar-pagina
    perform juntar-partes
    perform reducir-lienzo.

*> Cada pixel es la media de los suyos, en el mismo sitio.
reducir-lienzo.
    compute fino-mitad = fino * fino / 2
    move 1 to octeto-px fino-de
    compute tirada = fino-ancho * 3
    perform fino-alto times
        initialize fino-sumas
        perform fino times
            move 1 to fino-celda
            perform fino-ancho times
                perform fino times
                    add lz(fino-de) to fino-sum(fino-celda)
                    add lz(fino-de + 1) to fino-sum(fino-celda + 1)
                    add lz(fino-de + 2) to fino-sum(fino-celda + 2)
                    add 3 to fino-de
                end-perform
                add 3 to fino-celda
            end-perform
        end-perform
        perform varying fino-celda from 1 by 1 until fino-celda > tirada
            set ahi-p to address of en-nada((fino-sum(fino-celda)
                + fino-mitad) / (fino * fino) + 1)
            move ahi to lz(octeto-px)
            add 1 to octeto-px
        end-perform
    end-perform
    divide fino into lado
    move fino-ancho to ancho-px
    move fino-alto to alto-px
    compute total-px = ancho-px * alto-px
    compute total-bytes = total-px * 3
    move 1 to fino.

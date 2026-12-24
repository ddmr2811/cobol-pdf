*> ================================================ Rellenos aplazados
*> Deja apl-tapa = 1 si la ruta es un rectangulo que cubre todo el recorte y el
*> relleno ya queda apuntado, sin pintar nada.
mirar-aplazado.
    move 0 to apl-tapa
    if apl-recortado = 0 and apl-activa = 0
        move 0 to apl-racha
        exit paragraph
    end-if
    move 0 to apl-recortado
    if eg-rell-patron not = 0 or eg-alfa-rell not = 255 or eg-mezcla not = 0
            or eg-suave not = 0 or eg-mascara <= eg-mascara-base
            or capa-n > 0 or filas-fondo > 0 or calada-ya = 1 or forma-ya = 1
            or recorte-pendiente > 0 or eg-grande = 1
            or eg-rec-x0 >= eg-rec-x1 or total-px > apl-tope
        perform soltar-aplazado
        exit paragraph
    end-if
    perform medir-ruta
    perform es-ruta-rectangulo
    if es-rectangulo = 0 or min-x > eg-rec-x0 * 65536
            or min-y > eg-rec-y0 * 65536 or max-x < eg-rec-x1 * 65536
            or max-y < eg-rec-y1 * 65536
        perform soltar-aplazado
        exit paragraph
    end-if
    if apl-activa = 0
        add 1 to apl-racha
        if apl-racha < apl-desde
            exit paragraph
        end-if
        perform empezar-aplazado
        if apl-activa = 0
            exit paragraph
        end-if
    end-if
    move eg-rell(1) to apl-canal(1)
    move eg-rell(2) to apl-canal(2)
    move eg-rell(3) to apl-canal(3)
    move 0 to apl-canal(4)
    move 1 to apl-tapa.

*> Lo que ya queda fuera de la mascara cuenta con el color que tiene.
empezar-aplazado.
    if apl-puntero = null or apl-bytes < total-px * 8
        if apl-puntero not = null
            call "free" using by value apl-puntero
        end-if
        compute apl-bytes = total-px * 8
        call "malloc" using by value apl-bytes returning apl-puntero
        if apl-puntero = null
            move 0 to apl-racha
            exit paragraph
        end-if
    end-if
    set address of apl-sumas to apl-puntero
    move eg-rec-y0 to apl-y0
    move eg-rec-y1 to apl-y1
    move eg-rec-x0 to apl-x0
    move eg-rec-x1 to apl-x1
    move 0 to apl-canal(4)
    perform varying fila from apl-y0 by 1 until fila >= apl-y1
        compute apl-ini(fila + 1) = apl-x0 + 1
        move apl-x1 to apl-fin(fila + 1)
        if fila-mia(fila + 1) = 1
            perform situar-aplazado
            compute octeto-px = (apl-base + apl-x0) * 3 + 1
            perform varying apl-celda from apl-ini(fila + 1) by 1
                    until apl-celda > apl-x1
                move 255 to apl-queda
                subtract mk(apl-mk + apl-celda) from apl-queda
                if apl-queda = 0
                    move 0 to apl-suma(apl-base + apl-celda)
                else
                    move lz(octeto-px) to apl-canal(1)
                    move lz(octeto-px + 1) to apl-canal(2)
                    move lz(octeto-px + 2) to apl-canal(3)
                    set apl-valor-p to address of
                        en-nada(apl-color * apl-queda + 1)
                    move apl-valor to apl-suma(apl-base + apl-celda)
                end-if
                add 3 to octeto-px
            end-perform
        end-if
    end-perform
    move eg-n to apl-nivel
    move 1 to apl-activa.

situar-aplazado.
    set apl-base-p to address of en-nada(fila * ancho-px + 1)
    set apl-mk-p to address of en-nada((eg-mascara - 1) * (total-px + cero)
        + apl-base + 1).

*> El recorte nuevo, ya en la figura, dentro del que hay. Donde se cruzan
*> bordes se queda el menor: es lo exacto si uno esta dentro del otro.
recortar-aplazado.
    add 1 to apl-turno
    move 3 to destino
    perform rasterizar
    move 1 to destino
    perform varying fila from apl-y0 by 1 until fila >= apl-y1
        if fila-mia(fila + 1) = 1 and apl-visto(fila + 1) not = apl-turno
                and apl-ini(fila + 1) <= apl-fin(fila + 1)
            perform situar-aplazado
            move apl-ini(fila + 1) to apl-celda
            move apl-fin(fila + 1) to apl-hasta
            perform dejar-fuera
            move 1 to apl-ini(fila + 1)
            move 0 to apl-fin(fila + 1)
        end-if
    end-perform.

*> Lo que hay entre apl-celda y apl-hasta sale del recorte con el color que
*> estaba pendiente.
dejar-fuera.
    perform until apl-celda > apl-hasta
        if mk(apl-mk + apl-celda) > 0
            move 0 to apl-era
            add mk(apl-mk + apl-celda) to apl-era
            move apl-suma(apl-base + apl-celda) to apl-valor
            set apl-valor-p to address of
                en-nada(apl-valor + apl-color * apl-era + 1)
            move apl-valor to apl-suma(apl-base + apl-celda)
            move 0 to mk(apl-mk + apl-celda)
        end-if
        add 1 to apl-celda
    end-perform.

emitir-fila-aplazada.
    move apl-turno to apl-visto(fila + 1)
    perform situar-aplazado
    if apl-ini(fila + 1) < toca-min
        move apl-ini(fila + 1) to apl-celda
        move toca-min to apl-hasta
        subtract 1 from apl-hasta
        if apl-hasta > apl-fin(fila + 1)
            move apl-fin(fila + 1) to apl-hasta
        end-if
        perform dejar-fuera
        move toca-min to apl-ini(fila + 1)
    end-if
    if apl-fin(fila + 1) > toca-max
        move toca-max to apl-celda
        add 1 to apl-celda
        if apl-celda < apl-ini(fila + 1)
            move apl-ini(fila + 1) to apl-celda
        end-if
        move apl-fin(fila + 1) to apl-hasta
        perform dejar-fuera
        move toca-max to apl-fin(fila + 1)
    end-if
    move toca-min to celda
    perform until celda > toca-max
        add acum(celda) to cubierto
        move 0 to acum(celda)
        evaluate true
            when cubierto >= 2048
                add 1 to celda
                perform saltar-iguales
            when cubierto <= 0
                move celda to apl-celda
                add 1 to celda
                perform saltar-iguales
                move celda to apl-hasta
                subtract 1 from apl-hasta
                perform dejar-fuera
            when other
                move alfa-de(cubierto + 1) to alfa
                move 0 to apl-era
                add mk(apl-mk + celda) to apl-era
                if apl-era > alfa
                    subtract alfa from apl-era
                    move apl-suma(apl-base + celda) to apl-valor
                    set apl-valor-p to address of
                        en-nada(apl-valor + apl-color * apl-era + 1)
                    move apl-valor to apl-suma(apl-base + celda)
                    move alfa-octeto to mk(apl-mk + celda)
                end-if
                add 1 to celda
        end-evaluate
    end-perform.

*> Pinta lo pendiente y vuelve a lo normal.
soltar-aplazado.
    move 0 to apl-racha apl-recortado
    if apl-activa = 0
        exit paragraph
    end-if
    move 0 to apl-activa
    perform varying fila from apl-y0 by 1 until fila >= apl-y1
        if fila-mia(fila + 1) = 1
            perform situar-aplazado
            compute octeto-px = (apl-base + apl-x0) * 3 + 1
            move apl-x0 to apl-celda
            add 1 to apl-celda
            perform until apl-celda > apl-x1
                move 0 to apl-era
                add mk(apl-mk + apl-celda) to apl-era
                move apl-suma(apl-base + apl-celda) to apl-valor
                set apl-valor-p to address of
                    en-nada(apl-valor + apl-color * apl-era + 1)
                perform varying canal from 1 by 1 until canal > 3
                    move 127 to apl-num
                    add apl-parte(canal) to apl-num
                    set ahi-p to address of en-nada(apl-num / 255 + 1)
                    move ahi to lz(octeto-px)
                    add 1 to octeto-px
                end-perform
                add 1 to apl-celda
            end-perform
        end-if
    end-perform.

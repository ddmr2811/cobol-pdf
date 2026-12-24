*> ===================================================== Letras diminutas
*> Por debajo de un cuarto de pixel no se distingue la forma de una letra,
*> solo cuanta tinta lleva: se dibuja una caja con la misma tinta y la misma
*> altura, y toda la cadena es una sola figura.
mirar-diminutas.
    move 0 to dim-vale
    if eg-tr not = 0 or eg-ts not = 0 or eg-tc not = 0 or eg-tw not = 0
            or recorte-texto not = 0 or eg-rell-patron not = 0
            or oculto-desde not = 0 or eg-grande = 1
            or fu-tipo(fu) < 1 or fu-tipo(fu) > 3
            or fu-vertical(fu) not = 0 or tex-largo > 1000
            or eg-tamano > 100000000000 or eg-tamano < -100000000000
            or tr-a(1) > dim-tope or tr-a(1) < dim-suelo
            or tr-a(2) > dim-tope or tr-a(2) < dim-suelo
            or tr-a(3) > dim-tope or tr-a(3) < dim-suelo
            or tr-a(4) > dim-tope or tr-a(4) < dim-suelo
            or tm-a(1) > dim-tope-tm or tm-a(1) < dim-suelo-tm
            or tm-a(2) > dim-tope-tm or tm-a(2) < dim-suelo-tm
        exit paragraph
    end-if
    move 1 to dim-vale.

*> Si aparece algo raro, tex-i se queda ahi y sigue la manera normal.
dibujar-diminutas.
    perform situar-letra
    if ori-x > 60000000000000 or ori-x < -60000000000000
            or ori-y > 60000000000000 or ori-y < -60000000000000
        exit paragraph
    end-if
    move ori-x to dim-ori-x
    move ori-y to dim-ori-y
    set dim-kx-p to address of en-nada(tm-a(1) * 1048576 / 1000000000 + 1)
    set dim-ky-p to address of en-nada(tm-a(2) * 1048576 / 1000000000 + 1)
    move 0 to dim-suma regla-par
    perform iniciar-figura
    perform until tex-i > tex-largo
        move tex-i to dim-i
        perform leer-codigo
        perform medir-codigo
        if ancho-codigo > 4000000 or ancho-codigo < 0
            move dim-i to tex-i
            exit perform
        end-if
        perform buscar-glifo
        if gid >= 100000
            move dim-i to tex-i
            exit perform
        end-if
        perform preparar-contorno
        if hecha-caja(letra) = 0
            perform medir-tinta
        end-if
        if hecha-caja(letra) = 1
            if fu-sustituta(fu) = 1
                perform estirar-sustituta
            end-if
            perform poner-caja
        end-if
        set avance-p to address of
            en-nada(ancho-codigo * eg-tamano / 1000000 + 1)
        if eg-tz not = 1000000000
            compute avance = avance * eg-tz / 1000000000
        end-if
        set dim-suma-p to address of en-nada(dim-suma + avance + 1)
        set ori-x-p to address of en-nada(dim-ori-x
            + dim-suma / 1000 * dim-kx * 4096 / 1000000 + 1)
        set ori-y-p to address of en-nada(dim-ori-y
            + dim-suma / 1000 * dim-ky * 4096 / 1000000 + 1)
    end-perform
    perform rasterizar
    move dim-suma to avance
    perform avanzar-texto.

poner-caja.
    set dim-a-p to address of en-nada(gl-b * caja-izq(letra) + ori-y + 1)
    set dim-b-p to address of en-nada(gl-b * caja-der(letra) + ori-y + 1)
    set dim-c-p to address of en-nada(gl-d * caja-aba(letra) + 1)
    set dim-d-p to address of en-nada(gl-d * caja-arr(letra) + 1)
    set producto-p to address of en-nada(dim-a + dim-c + 1)
    move producto-alto to cj-y(1) dim-menor dim-mayor
    set producto-p to address of en-nada(dim-b + dim-c + 1)
    move producto-alto to cj-y(2)
    set producto-p to address of en-nada(dim-b + dim-d + 1)
    move producto-alto to cj-y(3)
    set producto-p to address of en-nada(dim-a + dim-d + 1)
    move producto-alto to cj-y(4)
    perform varying dim-j from 2 by 1 until dim-j > 4
        if cj-y(dim-j) < dim-menor
            move cj-y(dim-j) to dim-menor
        end-if
        if cj-y(dim-j) > dim-mayor
            move cj-y(dim-j) to dim-mayor
        end-if
    end-perform
*>  Entre dos centros de subfila no pinta nada.
    set producto-p to address of en-nada((dim-menor + cero) * 8 + 32761)
    move producto-alto to sub-a
    set producto-p to address of en-nada((dim-mayor + cero) * 8 + 32761)
    if sub-a = producto-alto
        exit paragraph
    end-if
    set dim-a-p to address of en-nada(gl-a * caja-izq(letra) + ori-x + 1)
    set dim-b-p to address of en-nada(gl-a * caja-der(letra) + ori-x + 1)
    set dim-c-p to address of en-nada(gl-c * caja-aba(letra) + 1)
    set dim-d-p to address of en-nada(gl-c * caja-arr(letra) + 1)
    set producto-p to address of en-nada(dim-a + dim-c + 1)
    move producto-alto to cj-x(1)
    set producto-p to address of en-nada(dim-b + dim-c + 1)
    move producto-alto to cj-x(2)
    set producto-p to address of en-nada(dim-b + dim-d + 1)
    move producto-alto to cj-x(3)
    set producto-p to address of en-nada(dim-a + dim-d + 1)
    move producto-alto to cj-x(4)
    move cj-punto(1) to cj-punto(5)
    perform varying dim-j from 1 by 1 until dim-j > 4
        if cj-y(dim-j) not = cj-y(dim-j + 1)
            move cj-x(dim-j) to ari-xa
            move cj-y(dim-j) to ari-ya
            move cj-x(dim-j + 1) to ari-xb
            move cj-y(dim-j + 1) to ari-yb
            perform anadir-arista
        end-if
    end-perform.

*> El area de tinta de la letra, una vez, y la caja que la guarda.
medir-tinta.
    move 2 to hecha-caja(letra)
    move 0 to tnt-area tnt-x tnt-y tnt-ini-x tnt-ini-y
    move 2000000000 to tnt-x0 tnt-y0
    move -2000000000 to tnt-x1 tnt-y1
    perform varying contorno-i from hecha-ini(letra) by 1
            until contorno-i > hecha-fin(letra)
        evaluate con-op(contorno-i)
            when 1
                move tnt-ini-x to tnt-bx
                move tnt-ini-y to tnt-by
                perform sumar-tinta
                move con-x(contorno-i) to tnt-x tnt-ini-x
                move con-y(contorno-i) to tnt-y tnt-ini-y
            when 2
                move con-x(contorno-i) to tnt-bx
                move con-y(contorno-i) to tnt-by
                perform sumar-tinta
            when 5
                move tnt-x to tnt-px
                move tnt-y to tnt-py
                perform varying dim-j from 1 by 1 until dim-j > 8
                    compute tnt-bx = (tnt-px * (8 - dim-j) ** 3
                        + con-x(contorno-i - 2) * 3 * (8 - dim-j) ** 2 * dim-j
                        + con-x(contorno-i - 1) * 3 * (8 - dim-j) * dim-j ** 2
                        + con-x(contorno-i) * dim-j ** 3) / 512
                    compute tnt-by = (tnt-py * (8 - dim-j) ** 3
                        + con-y(contorno-i - 2) * 3 * (8 - dim-j) ** 2 * dim-j
                        + con-y(contorno-i - 1) * 3 * (8 - dim-j) * dim-j ** 2
                        + con-y(contorno-i) * dim-j ** 3) / 512
                    perform sumar-tinta
                end-perform
        end-evaluate
    end-perform
    move tnt-ini-x to tnt-bx
    move tnt-ini-y to tnt-by
    perform sumar-tinta
    if tnt-area < 0
        compute tnt-area = - tnt-area
    end-if
    if tnt-x1 <= tnt-x0 or tnt-y1 <= tnt-y0 or tnt-area = 0
        exit paragraph
    end-if
    compute tnt-ancho = tnt-area / 2 / (tnt-y1 - tnt-y0)
    if tnt-ancho > tnt-x1 - tnt-x0
        compute tnt-ancho = tnt-x1 - tnt-x0
    end-if
    compute caja-izq(letra) = (tnt-x0 + tnt-x1 - tnt-ancho) / 2
    compute caja-der(letra) = caja-izq(letra) + tnt-ancho
    move tnt-y0 to caja-aba(letra)
    move tnt-y1 to caja-arr(letra)
    move 1 to hecha-caja(letra).

*> El lado de (tnt-x, tnt-y) a (tnt-bx, tnt-by).
sumar-tinta.
    if tnt-x = tnt-bx and tnt-y = tnt-by
        exit paragraph
    end-if
    compute tnt-area = tnt-area + tnt-x * tnt-by - tnt-bx * tnt-y
    compute tnt-x0 = function min(tnt-x0 tnt-x tnt-bx)
    compute tnt-x1 = function max(tnt-x1 tnt-x tnt-bx)
    compute tnt-y0 = function min(tnt-y0 tnt-y tnt-by)
    compute tnt-y1 = function max(tnt-y1 tnt-y tnt-by)
    move tnt-bx to tnt-x
    move tnt-by to tnt-y.

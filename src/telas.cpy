*> ================================================ Motivos como tela
*> El motivo pat-i, girado y con muchas celdas, sale de una sola ya dibujada.
*> Deja tela-hay = 1 y todo listo para tomar-de-tela.
mirar-tela.
    move 0 to tela-hay
    if pat-tinta(pat-i) = 2 or modo-medio = 1 or base-grande = 1
            or eg-grande = 1 or pat-enorme(pat-i) = 1
            or llamada-n > 24 or capa-n > 34 or tela-nivel >= 30
        exit paragraph
    end-if
    move patron-pos to stream-dic
    perform mirar-si-dentro
    if ya-dentro = 1
        exit paragraph
    end-if
    compute te-m(1) = (pat-a(pat-i 1) * base-m(1)
        + pat-a(pat-i 2) * base-m(3)) / 1000000000000000000
    compute te-m(2) = (pat-a(pat-i 1) * base-m(2)
        + pat-a(pat-i 2) * base-m(4)) / 1000000000000000000
    compute te-m(3) = (pat-a(pat-i 3) * base-m(1)
        + pat-a(pat-i 4) * base-m(3)) / 1000000000000000000
    compute te-m(4) = (pat-a(pat-i 3) * base-m(2)
        + pat-a(pat-i 4) * base-m(4)) / 1000000000000000000
    compute te-m(5) = ((pat-e(pat-i) * base-m(1)
        + pat-f(pat-i) * base-m(3)) / 1000000000 + base-m(5)) / 1000000000
    compute te-m(6) = ((pat-e(pat-i) * base-m(2)
        + pat-f(pat-i) * base-m(4)) / 1000000000 + base-m(6)) / 1000000000
*>  De unidades del motivo a vueltas de celda.
    compute te-m(1) = te-m(1) * pat-paso-x(pat-i) / 1000000000
    compute te-m(2) = te-m(2) * pat-paso-x(pat-i) / 1000000000
    compute te-m(3) = te-m(3) * pat-paso-y(pat-i) / 1000000000
    compute te-m(4) = te-m(4) * pat-paso-y(pat-i) / 1000000000
    compute tela-largo = function sqrt(te-m(1) * te-m(1) + te-m(2) * te-m(2))
    compute tela-largo-y = function sqrt(te-m(3) * te-m(3) + te-m(4) * te-m(4))
    compute tela-det = te-m(1) * te-m(4) - te-m(2) * te-m(3)
    if tela-largo > tela-largo-y * 2 or tela-largo-y > tela-largo * 2
            or function abs(tela-det) < tela-largo * tela-largo-y / 2
        exit paragraph
    end-if
    if tela-largo-y > tela-largo
        move tela-largo-y to tela-largo
    end-if
    if tela-grano = 0
        perform medir-ruta
        compute tela-total =
            (function min(caja-x1 eg-rec-x1) - function max(caja-x0 eg-rec-x0))
            * (function min(caja-y1 eg-rec-y1)
            - function max(caja-y0 eg-rec-y0)) / function abs(tela-det)
        if tela-total < 8
            exit paragraph
        end-if
        compute tela-minimo = tela-largo * 4
        compute tela-pide = function max(tela-minimo
            function min(tela-largo * 11 200))
    else
        compute tela-minimo = tela-largo * 2
        move tela-minimo to tela-pide
    end-if
    compute tela-cabe = function min(tela-mayor ancho-px alto-px)
*>  Con un numero entero de puntos por unidad, los bordes caen en su sitio.
    move 16 to tela-m
    if pat-paso-x(pat-i) = pat-paso-y(pat-i)
            and pat-paso-x(pat-i) < 200000000000
        divide pat-paso-x(pat-i) by 1000000000 giving tela-unidades
        if tela-unidades >= 16 and tela-unidades * 1000000000
                = pat-paso-x(pat-i)
            move tela-unidades to tela-m
        end-if
    end-if
    move tela-m to tela-unidades
    perform until tela-m >= tela-pide or tela-m + tela-unidades > tela-cabe
        add tela-unidades to tela-m
    end-perform
    if tela-m > tela-cabe or tela-m < tela-minimo
        exit paragraph
    end-if
    perform varying tela-i from 1 by 1 until tela-i > telas-n
        if tela-pat(tela-i) = pat-i and tela-lado(tela-i) = tela-m
                and tela-escala(tela-i) = tela-grano
                and tela-base(tela-i 1) = base-m(1)
                and tela-base(tela-i 2) = base-m(2)
                and tela-base(tela-i 3) = base-m(3)
                and tela-base(tela-i 4) = base-m(4)
            exit perform
        end-if
    end-perform
    if tela-i > telas-n
        if telas-n >= max-telas
            exit paragraph
        end-if
        perform hacer-tela
    end-if
    if tela-lista(tela-i) = 0
        exit paragraph
    end-if
    move tela-lado(tela-i) to tela-m
    set address of tela-puntos to tela-puntero(tela-i)
    perform pasos-de-tela
    compute tela-u0 = - (te-m(4) * (te-m(5) - 0.5)
        - te-m(3) * (te-m(6) - 0.5)) / tela-det * tela-m * 65536
    compute tela-v0 = (te-m(2) * (te-m(5) - 0.5)
        - te-m(1) * (te-m(6) - 0.5)) / tela-det * tela-m * 65536
    compute tela-lejos = tela-m * 65536
    subtract 28672 from tela-u0 tela-v0
    compute tela-u0 = function mod(tela-u0 tela-lejos) + tela-lejos * 1048576
    compute tela-v0 = function mod(tela-v0 tela-lejos) + tela-lejos * 1048576
    move tela-lejos to tela-vuelta
    move tela-m to tela-m64
    subtract 1 from tela-m64 giving tela-ultima
    move 4 to pintura
    move eg-alfa-rell to pinta-alfa
    move 1 to tela-hay.

*> Lo que se avanza en la tela, con 16 bits de fraccion, por cada pixel.
pasos-de-tela.
    compute tela-ux rounded = te-m(4) / tela-det * tela-m * 65536
    compute tela-uy rounded = - te-m(3) / tela-det * tela-m * 65536
    compute tela-vx rounded = - te-m(2) / tela-det * tela-m * 65536
    compute tela-vy rounded = te-m(1) / tela-det * tela-m * 65536.

preparar-fila-tela.
    set tela-u-p to address of en-nada(tela-u0 + tela-uy * fila
        + tela-ux * (toca-min - 1) + 1)
    set tela-v-p to address of en-nada(tela-v0 + tela-vy * fila
        + tela-vx * (toca-min - 1) + 1)
    move toca-min to tela-col.

*> alfa ya trae la cobertura de la figura. Entre los cuatro puntos vecinos, en
*> octavos: tela-uu y tela-vv van medio punto atras.
tomar-de-tela.
    set tela-uu-p to address of
        en-nada(tela-u + tela-ux * (celda - tela-col) + 1)
    set tela-vv-p to address of
        en-nada(tela-v + tela-vx * (celda - tela-col) + 1)
    set tela-ai-p to address of en-nada(
        tela-uu / 65536 - tela-uu / tela-vuelta * tela-m + 1)
    set tela-aj-p to address of en-nada(
        tela-vv / 65536 - tela-vv / tela-vuelta * tela-m + 1)
    set tela-pa-p to address of en-nada(
        tela-uu / 8192 - tela-uu / 65536 * 8 + 1)
    set tela-pb-p to address of en-nada(
        tela-vv / 8192 - tela-vv / 65536 * 8 + 1)
    if tela-aj = tela-ultima
        move 0 to tela-bj
    else
        set tela-bj-p to address of en-nada(tela-aj * tela-m64 + tela-m64 + 1)
    end-if
    set tela-aj-p to address of en-nada(tela-aj * tela-m64 + 1)
    if tela-ai = tela-ultima
        move 0 to tela-bi
    else
        set tela-bi-p to address of en-nada(tela-ai + 2)
    end-if
    set tela-i1-p to address of en-nada(tela-aj + tela-ai + 2)
    set tela-i2-p to address of en-nada(tela-aj + tela-bi + 2)
    set tela-i3-p to address of en-nada(tela-bj + tela-ai + 2)
    set tela-i4-p to address of en-nada(tela-bj + tela-bi + 2)
    move tela-punto(tela-i1) to tela-t1
    move tela-punto(tela-i2) to tela-t2
    move tela-punto(tela-i3) to tela-t3
    move tela-punto(tela-i4) to tela-t4
    set tela-ocho-p to address of en-nada(
        (tela-t1 * (8 - tela-pa) + tela-t2 * tela-pa) * (8 - tela-pb)
        + (tela-t3 * (8 - tela-pa) + tela-t4 * tela-pa) * tela-pb
        + tela-redondeo + 1)
    move tela-oct(2) to pinta-r-oct
    move tela-oct(4) to pinta-g-oct
    move tela-oct(6) to pinta-b-oct
    if tela-oct(8) not = x"FF"
        move 1 to num-doble
        add tela-num(8) to num-doble
        move 0 to num-corto
        add prod(alfa + 1 num-doble) to num-corto
        move num-corto to alfa
    end-if.

*> Dibuja una celda, con las vecinas que entren en ella, en una esquina de una
*> capa. Lo de dentro puede hacer sus propias telas.
hacer-tela.
    add 1 to telas-n
    move telas-n to tela-i
    move pat-i to tela-pat(tela-i)
    move tela-m to tela-lado(tela-i)
    move tela-grano to tela-escala(tela-i)
    move base-matriz(1:32) to tela(tela-i)(17:32)
    move 0 to tela-lista(tela-i)
    add 1 to tela-nivel
    move tela-i to tg-tela(tela-nivel)
    move tela-grano to tg-grano(tela-nivel)
    move regla-par to tg-regla(tela-nivel)
    move recorte-pendiente to tg-pendiente(tela-nivel)
    move 0 to recorte-pendiente
    if tela-grano = 0
        compute tela-grano = tela-m / tela-largo
    else
        compute tela-grano = tela-grano * tela-m / tela-largo
    end-if
    perform entrar-estructura
    perform entrar-llamada
    move 0 to ruta-n
    move 0 to eg-rec-x0 eg-rec-y0 eg-mascara eg-suave eg-mezcla
    move tela-m to eg-rec-x1 eg-rec-y1
    move 255 to eg-alfa-rell eg-alfa-traz
    initialize eg-matriz eg-extra base-extra
    compute ctm(1) = tela-m * 1000000000000000000 / pat-paso-x(pat-i)
    compute ctm(4) = tela-m * 1000000000000000000 / pat-paso-y(pat-i)
    move 1 to nueva-aislada
    move 0 to nueva-calada
    perform abrir-filas
    perform abrir-capa
    move patron-pos to dic-pos stream-dic
    perform pintar-celdas
    move tg-tela(tela-nivel) to tela-i
    move tela-pat(tela-i) to pat-i
    move pat-pos(pat-i) to patron-pos
    move tela-lado(tela-i) to tela-m
    move tg-grano(tela-nivel) to tela-grano
    move tg-regla(tela-nivel) to regla-par
    move tg-pendiente(tela-nivel) to recorte-pendiente
    subtract 1 from tela-nivel
    perform medir-de-tela
    perform guardar-tela
    perform cerrar-capa
    perform cerrar-filas
    perform salir-llamada
    perform salir-estructura
    perform medir-de-tela.

*> Otra vez la matriz: dibujar lo de dentro la ha cambiado.
medir-de-tela.
    compute te-m(1) = (pat-a(pat-i 1) * tela-base(tela-i 1)
        + pat-a(pat-i 2) * tela-base(tela-i 3)) / 1000000000000000000
        * pat-paso-x(pat-i) / 1000000000
    compute te-m(2) = (pat-a(pat-i 1) * tela-base(tela-i 2)
        + pat-a(pat-i 2) * tela-base(tela-i 4)) / 1000000000000000000
        * pat-paso-x(pat-i) / 1000000000
    compute te-m(3) = (pat-a(pat-i 3) * tela-base(tela-i 1)
        + pat-a(pat-i 4) * tela-base(tela-i 3)) / 1000000000000000000
        * pat-paso-y(pat-i) / 1000000000
    compute te-m(4) = (pat-a(pat-i 3) * tela-base(tela-i 2)
        + pat-a(pat-i 4) * tela-base(tela-i 4)) / 1000000000000000000
        * pat-paso-y(pat-i) / 1000000000
    compute te-m(5) = ((pat-e(pat-i) * base-m(1)
        + pat-f(pat-i) * base-m(3)) / 1000000000 + base-m(5)) / 1000000000
    compute te-m(6) = ((pat-e(pat-i) * base-m(2)
        + pat-f(pat-i) * base-m(4)) / 1000000000 + base-m(6)) / 1000000000
    compute tela-det = te-m(1) * te-m(4) - te-m(2) * te-m(3).

*> La media de un pixel girado se hace en dos pasadas, una por cada lado.
guardar-tela.
    if tela-media-puntero = null
        allocate 2097152 characters returning tela-media-puntero
        if tela-media-puntero = null
            exit paragraph
        end-if
        set address of tela-medias to tela-media-puntero
    end-if
    compute tela-mm = tela-m * tela-m
    compute tela-total = tela-mm * 8
    allocate tela-total characters returning tela-puntero(tela-i)
    if tela-puntero(tela-i) = null
        exit paragraph
    end-if
    set address of tela-puntos to tela-puntero(tela-i)
    perform pasos-de-tela
    compute tela-vuelta = tela-m * 65536
    compute tela-lejos = tela-m * 65536 * 64
    compute tela-kn = function max(function abs(tela-ux) function abs(tela-uy)
        function abs(tela-vx) function abs(tela-vy)) / 32768 + 2
    if tela-kn > 16
        move 16 to tela-kn
    end-if
    compute tela-div = tela-kn * tela-kn
    perform copiar-capa-a-tela
    perform varying tela-k from 1 by 1 until tela-k > tela-kn
        compute tela-pu(tela-k) = tela-lejos + 32768
            + tela-ux * (tela-k * 2 - 1 - tela-kn) / (tela-kn * 2)
        compute tela-pv(tela-k) = tela-lejos + 32768
            + tela-vx * (tela-k * 2 - 1 - tela-kn) / (tela-kn * 2)
    end-perform
    move 0 to tela-a
    perform varying tela-fila from 0 by 1 until tela-fila >= tela-m
        perform varying tela-col from 0 by 1 until tela-col >= tela-m
            move 0 to tela-ocho
            perform varying tela-k from 1 by 1 until tela-k > tela-kn
                set tela-vv-p to address of
                    en-nada(tela-fila * 65536 + tela-pv(tela-k) + 1)
                set tela-uu-p to address of
                    en-nada(tela-col * 65536 + tela-pu(tela-k) + 1)
                set tela-i1-p to address of en-nada((tela-vv / 65536
                    - tela-vv / tela-vuelta * tela-m) * tela-m
                    + tela-uu / 65536 - tela-uu / tela-vuelta * tela-m + 2)
                move tela-punto(tela-i1) to tela-t1
                set tela-ocho-p to address of
                    en-nada(tela-ocho + tela-t1 + 1)
            end-perform
            add 1 to tela-a
            move tela-ocho to tela-medio(tela-a)
        end-perform
    end-perform
    perform varying tela-k from 1 by 1 until tela-k > tela-kn
        compute tela-pu(tela-k) = tela-lejos + 32768
            + tela-uy * (tela-k * 2 - 1 - tela-kn) / (tela-kn * 2)
        compute tela-pv(tela-k) = tela-lejos + 32768
            + tela-vy * (tela-k * 2 - 1 - tela-kn) / (tela-kn * 2)
    end-perform
    move 0 to tela-a
    perform varying tela-fila from 0 by 1 until tela-fila >= tela-m
        perform varying tela-col from 0 by 1 until tela-col >= tela-m
            move 0 to tela-ocho
            perform varying tela-k from 1 by 1 until tela-k > tela-kn
                set tela-vv-p to address of
                    en-nada(tela-fila * 65536 + tela-pv(tela-k) + 1)
                set tela-uu-p to address of
                    en-nada(tela-col * 65536 + tela-pu(tela-k) + 1)
                set tela-i1-p to address of en-nada((tela-vv / 65536
                    - tela-vv / tela-vuelta * tela-m) * tela-m
                    + tela-uu / 65536 - tela-uu / tela-vuelta * tela-m + 2)
                move tela-medio(tela-i1) to tela-t1
                set tela-ocho-p to address of
                    en-nada(tela-ocho + tela-t1 + 1)
            end-perform
            add 1 to tela-a
            perform poner-en-tela
        end-perform
    end-perform
    move 1 to tela-lista(tela-i).

*> Rojo, verde, azul y opacidad juntos: con 16 x 16 puntos por media, las sumas
*> caben en 16 bits cada una.
copiar-capa-a-tela.
    move 0 to tela-total tela-a
    move 0 to tela-ocho
    perform varying tela-fila from 0 by 1 until tela-fila >= tela-m
        compute tapa-px = tela-fila * ancho-px + 1
        compute octeto-px = (tapa-px - 1) * 3 + 1
        perform tela-m times
            move lienzo-texto(octeto-px:1) to tela-oct(1)
            move lienzo-texto(octeto-px + 1:1) to tela-oct(3)
            move lienzo-texto(octeto-px + 2:1) to tela-oct(5)
            move tp-texto(tapa-px:1) to tela-oct(7)
            add tp(tapa-px) to tela-total
            add 1 to tapa-px tela-a
            add 3 to octeto-px
            move tela-ocho to tela-punto(tela-a)
        end-perform
    end-perform
*>  Las juntas entre figuras que lo tapan todo dejan pasar un poco de fondo.
    compute tela-total = tela-total / tela-mm.

*> Los colores de la capa vienen multiplicados por lo que tapan.
poner-en-tela.
    if tela-ocho = 0
        move 0 to tela-punto(tela-a)
        exit paragraph
    end-if
    move tela-suma(4) to tela-suma-4
    if tela-suma-4 = 0
        move 1 to tela-suma-4
    end-if
    perform varying tela-k from 1 by 1 until tela-k > 3
        move tela-suma(tela-k) to tela-suma-k
        set tela-de-p to address of en-nada((tela-suma-k * 510 + tela-suma-4)
            / (tela-suma-4 + tela-suma-4) * 4 + 1)
        if tela-de > 1020
            move 1020 to tela-de
        end-if
        move tela-de to tela-suma(tela-k)
    end-perform
    if tela-total > 244
        move 1020 to tela-suma(4)
    else
        set tela-de-p to address of en-nada(
            (tela-suma-4 * 2 + tela-div) / (tela-div * 2) * 4 + 1)
        move tela-de to tela-suma(4)
    end-if
    move tela-ocho to tela-punto(tela-a).

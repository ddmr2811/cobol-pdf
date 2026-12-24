*> ================================= Descomprimir entre varios procesos
*> Entra como descomprimir, con la salida ya preparada. Si no sale bien,
*> pl-hecho queda en 0 y se descomprime de la manera normal.
descomprimir-a-la-vez.
    move 0 to pl-hecho
    if reparto-hecho = 1 or partes-n > 1
        exit paragraph
    end-if
    perform contar-nucleos
    move max-pl to pl-n
    if pl-n > nucleos
        move nucleos to pl-n
    end-if
    if pl-n < 3
        exit paragraph
    end-if
    perform cortar-comprimido
    perform compartir-salida
    if pl-hecho = 0
        exit paragraph
    end-if
    move 0 to pl-hecho
    perform crear-infladores
    if pl-i = pl-n
        perform primer-tramo
    end-if
    perform esperar-infladores
    if pl-hecho = 1
        compute zona-fin = salida-ini + pl-total - 1
        compute salida-pos = zona-fin + 1
    end-if
    perform dejar-de-compartir.

*> El primero va mas deprisa, porque sabe lo que hay antes.
cortar-comprimido.
    compute pl-parte = (datos-fin - datos-ini) * 10 / (pl-n * 10 + 6)
    move datos-ini to pl-corte(1)
    compute pl-corte(2) = datos-ini + pl-parte * 16 / 10
    perform varying pl-i from 3 by 1 until pl-i > pl-n
        compute pl-corte(pl-i) = pl-corte(pl-i - 1) + pl-parte
    end-perform
    compute pl-corte(pl-n + 1) = datos-fin + 100.

*> La zona empieza en un multiplo de 65536 octetos. Lo que se comparte, tambien.
compartir-salida.
    compute pl-zona-ini = function integer((salida-ini + 65534) / 65536)
        * 65536
    compute pl-zona-fin = salida-ini + (datos-fin - datos-ini) * 16
    if pl-zona-fin > salida-max
        move salida-max to pl-zona-fin
    end-if
    compute pl-zona-fin = function integer(pl-zona-fin / 65536) * 65536
    if pl-zona-fin - pl-zona-ini < 1000000
        exit paragraph
    end-if
    compute pl-largo-comun = function length(pl-comun)
    call "mmap" using by value sin-puntero pl-largo-comun 3
        mapa-compartido -1 cero-largo returning pl-puntero
    if pl-direccion = -1 or pl-direccion = 0
        exit paragraph
    end-if
    set address of pl-comun to pl-puntero
    compute pl-cuantos = pl-zona-fin - pl-zona-ini
    compute pl-tipo-mapa = mapa-compartido + 16
    set puntero to address of doc(pl-zona-ini + 1:1)
    call "mmap" using by value puntero pl-cuantos 3 pl-tipo-mapa -1
        cero-largo returning puntero
    if puntero-num = -1
        perform dejar-de-compartir
        exit paragraph
    end-if
    move 1 to pl-hecho.

*> Lo que sobra vuelve a ser de cada proceso.
dejar-de-compartir.
    if pl-hecho = 1
        compute pl-cola-ini = function integer(zona-fin / 65536) * 65536
    else
        move pl-zona-ini to pl-cola-ini
    end-if
    compute pl-cola-largo = zona-fin - pl-cola-ini
    if pl-hecho = 1 and pl-cola-largo > 0
        move doc(pl-cola-ini + 1:pl-cola-largo) to pl-cola
    end-if
    compute pl-cuantos = pl-zona-fin - pl-cola-ini
    if pl-cuantos > 0
        compute pl-tipo-mapa = mapa-compartido + 17
        set puntero to address of doc(pl-cola-ini + 1:1)
        call "mmap" using by value puntero pl-cuantos 3 pl-tipo-mapa -1
            cero-largo returning puntero
        if puntero-num = -1
            move "no hay memoria" to fallo-detalle
            perform fallo-sistema
        end-if
    end-if
    if pl-hecho = 1 and pl-cola-largo > 0
        move pl-cola(1:pl-cola-largo) to doc(pl-cola-ini + 1:pl-cola-largo)
    end-if
    call "munmap" using by value pl-puntero pl-largo-comun.

*> Quedan en hijo(1) en adelante. Si falta alguno, pl-i no llega a pl-n.
crear-infladores.
    perform varying pl-i from 1 by 1 until pl-i >= pl-n
        call "CBL_GC_FORK" returning proceso
        if proceso = 0
            move 30 to avisos-n
            compute pl-j = pl-i + 1
            perform otro-tramo
            move 0 to return-code
            stop run
        end-if
        if proceso < 0
            move -1 to pl-estado(1)
            compute pl-j = pl-i
            exit perform
        end-if
        move proceso to hijo(pl-i)
    end-perform.

primer-tramo.
    move datos-ini to pl-ent-ini
    move datos-fin to pl-ent-fin
    move salida-ini to pl-sal-ini
    move pl-zona-fin to pl-sal-max
    move pl-corte(2) to pl-meta
    move 5 to pl-modo
    call "inflar" using zona zona pl-ent-ini pl-ent-fin pl-sal-ini
        pl-sal-max pl-sal-fin pl-estado-inflar pl-modo pl-sal-max
        cero-largo pl-corte-inflar
    compute pl-largo(1) = pl-sal-fin - pl-sal-ini + 1
    if pl-estado-inflar not = 0 or pl-modo not = 2 or pl-largo(1) < 131072
        move -1 to pl-estado(1)
        exit paragraph
    end-if
    move doc(pl-sal-fin - pl-ventana-largo + 1:pl-ventana-largo)
        to pl-ventana(1)
    move pl-octeto to pl-fin-octeto(1)
    move pl-bit to pl-fin-bit(1)
    move 1 to pl-estado(1).

*> Cada uno solo espera a los de delante, asi que en este orden no se atasca.
esperar-infladores.
    compute pl-k = pl-i - 1
    move 1 to pl-hecho
    if pl-estado(1) not = 1
        move 0 to pl-hecho
    end-if
    perform varying pl-i from 1 by 1 until pl-i > pl-k
        move 0 to estado-hijo
        call "waitpid" using by value hijo(pl-i)
            by reference estado-hijo by value 0
        if estado-hijo not = 0 or pl-estado(pl-i + 1) not = 1
            move -1 to pl-estado(pl-i + 1)
            move 0 to pl-hecho
        end-if
    end-perform
    move 0 to pl-total
    if pl-hecho = 1
        perform varying pl-i from 1 by 1 until pl-i > pl-n
            add pl-largo(pl-i) to pl-total
        end-perform
    end-if.

*> El tramo pl-j, en un proceso aparte.
otro-tramo.
    call "getppid" returning fr-padre
    perform inflar-a-ciegas
    if pl-hecho = 1
        perform esperar-al-de-delante
    end-if
    if pl-hecho = 0
        move -1 to pl-estado(pl-j)
        exit paragraph
    end-if
    perform poner-ventana
    move 1 to pl-estado(pl-j)
    compute pl-sal-ini = salida-ini
    perform varying pl-k from 1 by 1 until pl-k >= pl-j
        add pl-largo(pl-k) to pl-sal-ini
    end-perform
    if pl-sal-ini < pl-zona-ini + 1
            or pl-sal-ini + pl-largo(pl-j) > pl-zona-fin
        move -1 to pl-estado(pl-j)
        exit paragraph
    end-if
    set address of pl-salida to address of doc(pl-sal-ini:1)
    move pl-largo(pl-j) to pl-i
    move pl-ventana-largo to pl-k
    perform varying pl-numero from 1 by 1 until pl-numero > pl-i
        add 1 to pl-k
        move pl-mapa-car(pl-simbolo(pl-k) + 1) to pl-salida-car(pl-numero)
    end-perform.

inflar-a-ciegas.
    move 0 to pl-hecho
    compute pl-sal-max = function min(260000000
        (pl-corte(pl-j + 1) - pl-corte(pl-j)) * 40 + 1000000)
    compute pl-largo-ancho = pl-sal-max * 2 + 65536
    call "mmap" using by value sin-puntero pl-largo-ancho 3
        mapa-propio -1 cero-largo returning pl-ancho-puntero
    if pl-ancho-direccion = -1 or pl-ancho-direccion = 0
        exit paragraph
    end-if
    set address of pl-ancho to pl-ancho-puntero
    perform varying pl-k from 1 by 1 until pl-k > pl-ventana-largo
        compute pl-simbolo(pl-k) = 32767 + pl-k
    end-perform
    compute pl-sal-ini = pl-ventana-largo + 1
    move pl-corte(pl-j) to pl-octeto
    move 0 to pl-bit pl-intentos
    perform until pl-intentos > 20
        move pl-corte(pl-j + 1) to pl-meta
        move datos-ini to pl-ent-ini
        move datos-fin to pl-ent-fin
        move 6 to pl-modo
        call "inflar" using zona pl-ancho pl-ent-ini pl-ent-fin pl-sal-ini
            pl-sal-max pl-sal-fin pl-estado-inflar pl-modo pl-sal-max
            cero-largo pl-corte-inflar
        evaluate pl-estado-inflar
            when 0
                move pl-octeto to pl-ini-octeto(pl-j)
                move pl-bit to pl-ini-bit(pl-j)
                move datos-ini to pl-ent-ini
                move 4 to pl-modo
                call "inflar" using zona pl-ancho pl-ent-ini pl-ent-fin
                    pl-sal-ini pl-sal-max pl-sal-fin pl-estado-inflar
                    pl-modo pl-sal-max cero-largo pl-corte-inflar
                if pl-estado-inflar = 0
                    exit perform
                end-if
                add 1 to pl-intentos
                move pl-ini-octeto(pl-j) to pl-octeto
                move pl-ini-bit(pl-j) to pl-bit
            when 2
                exit paragraph
        end-evaluate
        add 1 to pl-bit
        if pl-bit > 7
            move 0 to pl-bit
            add 1 to pl-octeto
        end-if
    end-perform
    compute pl-largo(pl-j) = pl-sal-fin - pl-sal-ini + 1
    if pl-estado-inflar not = 0 or pl-largo(pl-j) < pl-ventana-largo
        exit paragraph
    end-if
    if (pl-j < pl-n and pl-modo not = 2) or (pl-j = pl-n and pl-modo not = 3)
        exit paragraph
    end-if
    move pl-octeto to pl-fin-octeto(pl-j)
    move pl-bit to pl-fin-bit(pl-j)
    move 1 to pl-hecho.

*> Donde acaba uno tiene que empezar el siguiente.
esperar-al-de-delante.
    compute pl-k = pl-j - 1
    perform until pl-estado(pl-k) not = 0
        call "usleep" using by value 50
        call "getppid" returning fr-padre-ahora
        if fr-padre-ahora not = fr-padre
            stop run
        end-if
    end-perform
    if pl-estado(pl-k) not = 1
            or pl-fin-octeto(pl-k) not = pl-ini-octeto(pl-j)
            or pl-fin-bit(pl-k) not = pl-ini-bit(pl-j)
        move 0 to pl-hecho
    end-if.

*> Con lo que dejo el de delante ya se sabe todo. Lo primero, dejar lo mismo
*> al de detras.
poner-ventana.
    move low-values to pl-mapa
    perform varying pl-numero from 0 by 1 until pl-numero > 255
        move pl-octeto-uno to pl-mapa-car(pl-numero + 1)
    end-perform
    move pl-ventana(pl-j - 1) to pl-mapa-ventana
    move pl-largo(pl-j) to pl-k
    perform varying pl-i from 1 by 1 until pl-i > pl-ventana-largo
        move pl-mapa-car(pl-simbolo(pl-k + pl-i) + 1)
            to pl-ventana(pl-j)(pl-i:1)
    end-perform.

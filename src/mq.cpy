*> ============================================= Descodificador aritmetico
preparar-mq.
    move 1 to mq-hechas
    perform varying mq-i from 1 by 1 until mq-i > 47
        compute mq-j = mq-i * 2 - 1
        move mq-dig-q(mq-i) to mq-qe(mq-j) mq-qe(mq-j + 1)
        move 0 to mq-probable(mq-j)
        move 1 to mq-probable(mq-j + 1)
        compute mq-mas(mq-j) = mq-dig-mas(mq-i) * 2 + 1
        compute mq-mas(mq-j + 1) = mq-dig-mas(mq-i) * 2 + 2
        compute mq-menos(mq-j) = mq-dig-menos(mq-i) * 2 + 1
            + mq-dig-cambio(mq-i)
        compute mq-menos(mq-j + 1) = mq-dig-menos(mq-i) * 2 + 2
            - mq-dig-cambio(mq-i)
    end-perform.

*> Empieza en mq-lugar. Los datos acaban en mq-fin.
iniciar-mq.
    if mq-hechas = 0
        perform preparar-mq
    end-if
    move 0 to mq-pasado
    move 255 to mq-b
    if mq-lugar <= mq-fin
        move zona-octeto(mq-lugar) to mq-b
    end-if
    compute mq-c = mq-b * 65536
    perform siguiente-octeto-mq
    compute mq-doble = mq-c * 128
    move mq-doble-bajo to mq-c
    subtract 7 from mq-ct
    move 32768 to mq-a.

*> Tras un FF, un octeto mayor que 8F es una marca: no se consume.
*> mq-pasado cuenta lo que se lee de mas, tras una marca o tras mq-fin.
siguiente-octeto-mq.
    move 255 to mq-j
    if mq-lugar < mq-fin
        move zona-octeto(mq-lugar + 1) to mq-j
    end-if
    if mq-b = 255
        if mq-j > 143
            add 1 to mq-pasado
            set mq-doble-p to address of en-nada(mq-c + 65280 + 1)
            move 8 to mq-ct
        else
            set mq-doble-p to address of en-nada(mq-c + mq-j * 512 + 1)
            move 7 to mq-ct
            add 1 to mq-lugar
            move mq-j to mq-b
        end-if
    else
        set mq-doble-p to address of en-nada(mq-c + mq-j * 256 + 1)
        move 8 to mq-ct
        add 1 to mq-lugar
        move mq-j to mq-b
    end-if
    move mq-doble-bajo to mq-c.

*> Deja en mq-bit el simbolo del contexto cx(cx-i) y actualiza su estado.
leer-bit-mq.
    move cx(cx-i) to mq-st
    move mq-qe(mq-st) to mq-q
    subtract mq-q from mq-a
    move mq-probable(mq-st) to mq-bit
    if mq-c-alto < mq-q
        if mq-a < mq-q
            move mq-mas(mq-st) to cx(cx-i)
        else
            move mq-menos(mq-st) to cx(cx-i)
            subtract 1 from mq-bit
            if mq-bit < 0
                move 1 to mq-bit
            end-if
        end-if
        move mq-q to mq-a
        perform renormalizar-mq
    else
        subtract mq-q from mq-c-alto
        if mq-a < 32768
            if mq-a < mq-q
                move mq-menos(mq-st) to cx(cx-i)
                subtract 1 from mq-bit
                if mq-bit < 0
                    move 1 to mq-bit
                end-if
            else
                move mq-mas(mq-st) to cx(cx-i)
            end-if
            perform renormalizar-mq
        end-if
    end-if.

renormalizar-mq.
    perform with test after until mq-a >= 32768
        if mq-ct = 0
            perform siguiente-octeto-mq
        end-if
        add mq-a to mq-a
        add mq-c to mq-c
        subtract 1 from mq-ct
    end-perform.

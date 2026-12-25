*> ================================================ Calculadoras por lotes
*> fn-i -> ins y lote-vale. Si algo no se puede traducir, lote-vale queda en 0
*> y el programa se ejecuta pixel a pixel, como los cortos.
preparar-lote.
    if fn-i = lote-fn
        exit paragraph
    end-if
    move fn-i to lote-fn
    move 0 to lote-vale
    if fn-tipo(fn-i) not = 4 or fn-ent(fn-i) not = 2
            or fn-b(fn-i) - fn-a(fn-i) < lote-minimo
        exit paragraph
    end-if
    perform probar-si-cabe
    if cal-gran = 1
        exit paragraph
    end-if
    if ins-puntero = null
        compute punto = max-ins * 48
        allocate punto characters returning ins-puntero
        set address of ins-tabla to ins-puntero
    end-if
    move 1 to lote-vale
    move 0 to ins-n marco-n marca-viva fijos-n
    initialize registros-estado claves-tabla registro(1)
    move 2 to sim-n sim-r(1)
    move 3 to sim-r(2) turno
    move 1 to sim-t(1) sim-t(2)
    move 0 to sim-k(1) sim-k(2)
    perform varying cod-i from fn-a(fn-i) by 1
            until cod-i > fn-b(fn-i) or lote-vale = 0
        perform cerrar-bloques
        perform traducir-a-registros
    end-perform
    if lote-vale = 1
        perform cerrar-bloques
        perform apuntar-salidas
    end-if.

*> Los registros llegan a 2 ** 31. Se prueba el programa en una cuadricula del
*> dominio: si alguna cuenta pasa, no va por lotes.
probar-si-cabe.
    compute lot-k = 600000 / (fn-b(fn-i) - fn-a(fn-i) + 1)
    move 6 to lot-j
    perform until lot-j < 3 or lot-j * lot-j <= lot-k
        subtract 1 from lot-j
    end-perform
    move fn-sal(fn-i) to fun-sal-n
    compute lot-i = fn-dom(fn-i) - 1
    move 0 to cal-gran
    perform varying probar-y from 0 by 1
            until probar-y >= lot-j or cal-gran = 1
        perform varying probar-x from 0 by 1
                until probar-x >= lot-j or cal-gran = 1
            compute fun-ent(1) = fnum(lot-i + 1) + (fnum(lot-i + 2)
                - fnum(lot-i + 1)) * probar-x / (lot-j - 1)
            compute fun-ent(2) = fnum(lot-i + 3) + (fnum(lot-i + 4)
                - fnum(lot-i + 3)) * probar-y / (lot-j - 1)
            perform evaluar-calculadora
        end-perform
    end-perform.

apuntar-salidas.
    move fn-sal(fn-i) to lote-sal-n
    if marco-n > 0 or sim-n < lote-sal-n
        move 0 to lote-vale
        exit paragraph
    end-if
    perform varying lot-i from 1 by 1 until lot-i > lote-sal-n
        compute lot-j = sim-n - lote-sal-n + lot-i
        move sim(lot-j) to lot-uno
        if uno-t = 3
            move 0 to lote-vale
        end-if
        perform uno-a-registro
        move uno-r to lote-sal(lot-i)
    end-perform.

traducir-a-registros.
    if sim-n > 90 or ins-n > max-ins - 200
        move 0 to lote-vale
        exit paragraph
    end-if
    evaluate cod-op(cod-i)
        when 1
            add 1 to sim-n
            move 0 to sim-r(sim-n)
            move 1 to sim-t(sim-n)
            if cod-valor(cod-i) >= 2147483648000000000
                    or cod-valor(cod-i) <= -2147483648000000000
                move 0 to lote-vale
            else
                move cod-valor(cod-i) to lote-num
                perform mil-a-lote
                move lote-num to sim-k(sim-n)
                if function mod(cod-valor(cod-i) 1000000000) = 0
                    move 2 to sim-t(sim-n)
                end-if
            end-if
        when 2
            perform abrir-marco
        when 3
            perform cerrar-primer-bloque
        when 4
            perform sacar-uno
        when 5
            perform sacar-uno
            perform meter-uno
            perform meter-uno
        when 6
            perform sacar-dos
            perform meter-dos
            perform meter-uno
        when 7
            perform sacar-cuantos
            if lot-cuantos < 0 or lot-cuantos > sim-n
                move 0 to lote-vale
            else
                compute lot-j = sim-n - lot-cuantos
                perform varying lot-i from 1 by 1 until lot-i > lot-cuantos
                    move sim(lot-j + lot-i) to sim(sim-n + lot-i)
                end-perform
                add lot-cuantos to sim-n
            end-if
        when 8
            perform sacar-cuantos
            if lot-cuantos < 0 or lot-cuantos >= sim-n
                move 0 to lote-vale
            else
                compute lot-j = sim-n - lot-cuantos
                move sim(lot-j) to lot-uno
                perform meter-uno
            end-if
        when 9
            perform rodar-sim
        when other
            if cod-op(cod-i) < 23
                perform traducir-de-uno
            else
                perform traducir-de-dos
            end-if
    end-evaluate.

sacar-uno.
    if sim-n < 1
        move 0 to lote-vale
        initialize lot-uno
    else
        move sim(sim-n) to lot-uno
        subtract 1 from sim-n
    end-if.

*> El primero queda en lot-uno y el de encima en lot-dos.
sacar-dos.
    perform sacar-uno
    move lot-uno to lot-dos
    perform sacar-uno.

meter-uno.
    add 1 to sim-n
    move lot-uno to sim(sim-n).

meter-dos.
    add 1 to sim-n
    move lot-dos to sim(sim-n).

*> Un numero que mueve la pila tiene que estar escrito en el programa.
sacar-cuantos.
    perform sacar-uno
    move 0 to lot-cuantos
    if uno-r not = 0 or uno-t not = 2 or uno-k > 429496729600
            or uno-k < -429496729600
        move 0 to lote-vale
    else
        compute lot-cuantos = uno-k / base-32
    end-if.

rodar-sim.
    perform sacar-cuantos
    move lot-cuantos to lot-veces
    perform sacar-cuantos
    if lot-cuantos < 0 or lot-cuantos > sim-n
        move 0 to lote-vale
    end-if
    if lot-cuantos < 2 or lote-vale = 0
        exit paragraph
    end-if
    compute lot-veces = function mod(lot-veces lot-cuantos)
    compute lot-j = sim-n - lot-cuantos
    perform varying lot-i from 1 by 1 until lot-i > lot-cuantos
        move sim(lot-j + lot-i) to osi(lot-i)
    end-perform
    perform varying lot-i from 1 by 1 until lot-i > lot-cuantos
        add 1 to lot-veces
        if lot-veces > lot-cuantos
            move 1 to lot-veces
        end-if
        move osi(lot-i) to sim(lot-j + lot-veces)
    end-perform.

*> lote-num pasa de mil millones a 32 bits de fraccion, y al reves.
mil-a-lote.
    set lote-num-p to address of en-nada(lote-num / 1000000000 * base-32
        + (lote-num - lote-num / 1000000000 * 1000000000) * base-32
        / 1000000000 + 1).

lote-a-mil.
    set lote-num-p to address of en-nada(
        (lote-num b-shift-r 32) * 1000000000
        + (((lote-num b-and mitad-baja) * 1000000000)
        b-shift-r 32) + 1).

*> ------------------------------------------------------------- Registros
*> Los que aun hacen falta: los de la pila y los que guarda cada bloque.
marcar-vivos.
    add 1 to marca-viva
    perform varying lot-i from 1 by 1 until lot-i > sim-n
        if sim-r(lot-i) not = 0
            move marca-viva to clv-viva(sim-r(lot-i))
        end-if
    end-perform
    perform varying lot-j from 1 by 1 until lot-j > marco-n
        move marca-viva to clv-viva(marco-c(lot-j))
        perform varying lot-i from 1 by 1 until lot-i > marco-altura(lot-j)
            if maa-r(lot-j lot-i) not = 0
                move marca-viva to clv-viva(maa-r(lot-j lot-i))
            end-if
        end-perform
        perform varying lot-i from 1 by 1 until lot-i > marco-altura-si(lot-j)
            if mas-r(lot-j lot-i) not = 0
                move marca-viva to clv-viva(mas-r(lot-j lot-i))
            end-if
        end-perform
    end-perform
    move marca-viva to clv-viva(lot-a) clv-viva(lot-b).

pedir-registro.
    perform ultimo-paso times
        add 1 to turno
        if turno > ultimo-paso
            move 2 to turno
        end-if
        if clv-viva(turno) not = marca-viva
            move turno to lot-z
            move 0 to clv-op(lot-z)
            exit paragraph
        end-if
    end-perform
    move 2 to lot-z
    move 0 to lote-vale.

*> La constante lot-k -> registro lot-z.
fijar-constante.
    perform varying lot-z from primer-fijo by 1
            until lot-z >= primer-fijo + fijos-n
        if registro-valor(lot-z 1) = lot-k
            exit paragraph
        end-if
    end-perform
    if lot-z > max-registros
        move 0 to lote-vale
        move 1 to lot-z
        exit paragraph
    end-if
    add 1 to fijos-n
    perform varying carril from 1 by 1 until carril > 64
        move lot-k to registro-valor(lot-z carril)
    end-perform.

uno-a-registro.
    if uno-r = 0
        move uno-k to lot-k
        perform fijar-constante
        move lot-z to uno-r
    end-if.

dos-a-registro.
    if dos-r = 0
        move dos-k to lot-k
        perform fijar-constante
        move lot-z to dos-r
    end-if.

*> lot-op, lot-a, lot-b, lot-k y lot-t -> orden nueva y su resultado en la
*> pila. Si un registro libre ya guarda ese mismo calculo se vuelve a usar: al
*> ejecutar, si nada ha cambiado, no hay que repetirlo.
emitir-calculo.
    perform marcar-vivos
    add 1 to ins-n
    move 0 to ins-repetida(ins-n) ins-c(ins-n)
    perform varying lot-z from 2 by 1 until lot-z > ultimo-paso
        if clv-op(lot-z) = lot-op and clv-a(lot-z) = lot-a
                and clv-b(lot-z) = lot-b and clv-k(lot-z) = lot-k
                and clv-viva(lot-z) not = marca-viva
            move 1 to ins-repetida(ins-n)
            exit perform
        end-if
    end-perform
    if lot-z > ultimo-paso
        perform pedir-registro
        add 1 to llave-n
        move llave-n to clv-id(lot-z)
        move lot-op to clv-op(lot-z)
        move lot-a to clv-a(lot-z)
        move lot-b to clv-b(lot-z)
        move lot-k to clv-k(lot-z)
    end-if
    move lot-op to ins-op(ins-n)
    move lot-z to ins-z(ins-n)
    move lot-a to ins-a(ins-n)
    move lot-b to ins-b(ins-n)
    move lot-k to ins-k(ins-n)
    move clv-id(lot-z) to ins-llave(ins-n)
    if lot-op = 15
        perform preparar-resto
    end-if
    add 1 to sim-n
    move lot-z to sim-r(sim-n)
    move lot-t to sim-t(sim-n)
    move 0 to sim-k(sim-n).

*> Dividir por k es multiplicar por ins-m y quitar ins-s bits. Con 31 bits mas
*> que k el cociente de cualquier entero de 32 bits sale exacto.
preparar-resto.
    move 31 to ins-s(ins-n)
    move 1 to lote-num
    perform until lote-num >= lot-k / base-32
        add lote-num to lote-num
        add 1 to ins-s(ins-n)
    end-perform
    compute ins-m(ins-n) = 1
        + function integer(2 ** ins-s(ins-n) / (lot-k / base-32)).

*> --------------------------------------------------------------- Bloques
abrir-marco.
    perform sacar-uno
    if uno-r = 0 or uno-t not = 3 or marco-n >= 20
        move 0 to lote-vale
        exit paragraph
    end-if
    add 1 to ins-n
    move 18 to ins-op(ins-n)
    move uno-r to ins-a(ins-n)
    move 1 to ins-z(ins-n) ins-b(ins-n)
    move 0 to ins-repetida(ins-n) ins-llave(ins-n)
    add 1 to marco-n
    move uno-r to marco-c(marco-n)
    move 1 to marco-estado(marco-n)
    move cod-salto(cod-i) to marco-fin(marco-n)
    move ins-n to marco-ins(marco-n)
    move sim-n to marco-altura(marco-n)
    move 0 to marco-altura-si(marco-n)
    move pila-sim to marco-antes(marco-n).

*> Tras el primer bloque hay un salto: a la orden siguiente si es "if" y
*> pasado el segundo bloque si es "ifelse".
cerrar-primer-bloque.
    if marco-n = 0
        move 0 to lote-vale
        exit paragraph
    end-if
    if marco-estado(marco-n) not = 1
            or marco-fin(marco-n) not = cod-i + 1
        move 0 to lote-vale
        exit paragraph
    end-if
    if cod-salto(cod-i) = cod-i + 1
        if sim-n = marco-altura(marco-n)
            perform unir-con-lo-de-antes
        else
            move 0 to lote-vale
        end-if
    else
        move pila-sim to marco-si(marco-n)
        move sim-n to marco-altura-si(marco-n)
        move marco-altura(marco-n) to sim-n
        move marco-antes(marco-n) to pila-sim
        move 2 to marco-estado(marco-n)
        move cod-salto(cod-i) to marco-fin(marco-n)
        compute ins-c(marco-ins(marco-n)) = ins-n + 1
    end-if.

*> Los pixeles que no entran conservan lo que habia. Si nadie mas mira el
*> registro de antes, se cambia en el sitio y saltar el bloque sale gratis.
unir-con-lo-de-antes.
    move 0 to lot-veces
    perform varying lot-cuantos from 1 by 1 until lot-cuantos > sim-n
        move sim(lot-cuantos) to lot-uno
        move maa(marco-n lot-cuantos) to lot-dos
        if lot-uno not = lot-dos
            perform mirar-si-en-sitio
            if lot-i = 1
                perform tipo-comun
                perform uno-a-registro
                add 1 to ins-n
                move 16 to ins-op(ins-n)
                move dos-r to ins-z(ins-n)
                move uno-r to ins-a(ins-n)
                move 1 to ins-b(ins-n)
                move marco-c(marco-n) to ins-c(ins-n)
                move 0 to ins-repetida(ins-n) ins-llave(ins-n)
                    clv-op(dos-r)
                move lot-dos to sim(lot-cuantos)
                move lot-t to sim-t(lot-cuantos)
*>              Asi la segunda vuelta no lo toca.
                move lot-dos to maa(marco-n lot-cuantos)
                move lot-t to maa-t(marco-n lot-cuantos)
            end-if
        end-if
    end-perform
    compute ins-c(marco-ins(marco-n)) = ins-n + 1
    perform varying lot-cuantos from 1 by 1 until lot-cuantos > sim-n
        move sim(lot-cuantos) to lot-uno
        move maa(marco-n lot-cuantos) to lot-dos
        if lot-uno not = lot-dos
            perform elegir-entre-dos
        end-if
    end-perform
    subtract 1 from marco-n.

cerrar-bloques.
    perform until marco-n = 0
        if marco-estado(marco-n) not = 2 or marco-fin(marco-n) not = cod-i
            exit perform
        end-if
        if sim-n not = marco-altura-si(marco-n)
            move 0 to lote-vale marco-n
            exit paragraph
        end-if
        perform varying lot-cuantos from 1 by 1 until lot-cuantos > sim-n
            move mas(marco-n lot-cuantos) to lot-uno
            move sim(lot-cuantos) to lot-dos
            if lot-uno not = lot-dos
                perform elegir-entre-dos
            end-if
        end-perform
        subtract 1 from marco-n
    end-perform.

elegir-entre-dos.
    perform tipo-comun
    perform uno-a-registro
    perform dos-a-registro
    move uno-r to lot-a
    move dos-r to lot-b
    move lot-cuantos to lot-veces
    perform marcar-vivos
    perform pedir-registro
    add 1 to ins-n
    move 17 to ins-op(ins-n)
    move lot-z to ins-z(ins-n)
    move uno-r to ins-a(ins-n)
    move dos-r to ins-b(ins-n)
    move marco-c(marco-n) to ins-c(ins-n)
    move 0 to ins-repetida(ins-n) ins-llave(ins-n)
    move lot-z to sim-r(lot-cuantos)
    move lot-t to sim-t(lot-cuantos)
    move 0 to sim-k(lot-cuantos).

tipo-comun.
    move 1 to lot-t
    if uno-t = dos-t
        move uno-t to lot-t
    else
        if uno-t = 3 or dos-t = 3
            move 0 to lote-vale
        end-if
    end-if.

*> lot-i = 1 si el registro de lot-dos solo esta en esa posicion de la pila.
mirar-si-en-sitio.
    move 0 to lot-i
    if dos-r = 0
        exit paragraph
    end-if
    perform varying lot-j from 1 by 1 until lot-j > sim-n
        if sim-r(lot-j) = dos-r
            exit paragraph
        end-if
        if maa-r(marco-n lot-j) = dos-r and lot-j not = lot-cuantos
            exit paragraph
        end-if
    end-perform
    perform varying lot-j from 1 by 1 until lot-j >= marco-n
        if marco-c(lot-j) = dos-r
            exit paragraph
        end-if
        perform varying lot-veces from 1 by 1
                until lot-veces > marco-altura(lot-j)
            if maa-r(lot-j lot-veces) = dos-r
                exit paragraph
            end-if
        end-perform
        perform varying lot-veces from 1 by 1
                until lot-veces > marco-altura-si(lot-j)
            if mas-r(lot-j lot-veces) = dos-r
                exit paragraph
            end-if
        end-perform
    end-perform
    if marco-c(marco-n) not = dos-r
        move 1 to lot-i
    end-if.

*> --------------------------------------------------------------- Ordenes
traducir-de-uno.
    perform sacar-uno
    if uno-t = 3 and cod-op(cod-i) not = 22
        move 0 to lote-vale
    end-if
    move uno-t to lot-t
    move 0 to lot-k
    evaluate cod-op(cod-i)
        when 10
            if uno-r = 0
                compute uno-k = - uno-k
                perform meter-uno
            else
                move 2 to lot-op
                move 1 to lot-a
                move uno-r to lot-b
                perform emitir-calculo
            end-if
        when 11
            perform uno-a-registro
            move 0 to lot-k
            move 11 to lot-op
            move uno-r to lot-a
            move 1 to lot-b
            perform emitir-calculo
        when 18
            perform traducir-seno
        when 19
            perform uno-a-registro
            move 5 to lot-op
            move uno-r to lot-a
            move 1 to lot-b
            compute lot-k = 90 * base-32
            perform emitir-calculo
            perform sacar-uno
            perform traducir-seno
        when 22
            perform traducir-no
        when other
            if cod-op(cod-i) < 17 and uno-t = 2
                perform meter-uno
            else
                move 1 to lot-t
                if cod-op(cod-i) < 17
                    move 2 to lot-t
                end-if
                perform uno-a-registro
                move cod-op(cod-i) to lot-k
                move 20 to lot-op
                move uno-r to lot-a
                move 1 to lot-b
                perform emitir-calculo
            end-if
    end-evaluate.

traducir-seno.
    if sen-listo = 0
        perform preparar-seno-lote
    end-if
    perform uno-a-registro
    move 0 to lot-k
    move 1 to lot-t lot-b
    move 19 to lot-op
    move uno-r to lot-a
    perform emitir-calculo.

*> Negar una comparacion recien hecha es hacer la contraria.
traducir-no.
    perform uno-a-registro
    if uno-t not = 3
        compute lot-k = - base-32
        perform fijar-constante
        move lot-z to lot-a
        move uno-r to lot-b
        move 2 to lot-op
        move 0 to lot-k
        if uno-t = 1
            move 0 to lote-vale
        end-if
        perform emitir-calculo
        exit paragraph
    end-if
    move 0 to lot-k
    if ins-z(ins-n) = uno-r and ins-op(ins-n) >= 7 and ins-op(ins-n) <= 10
        evaluate ins-op(ins-n)
            when 7  move 8 to lot-op
            when 8  move 7 to lot-op
            when 9  move 10 to lot-op
            when 10 move 9 to lot-op
        end-evaluate
        if lot-op < 9
            move ins-b(ins-n) to lot-a
            move ins-a(ins-n) to lot-b
        else
            move ins-a(ins-n) to lot-a
            move ins-b(ins-n) to lot-b
        end-if
        perform marcar-vivos
        if clv-viva(uno-r) not = marca-viva
            subtract 1 from ins-n
        end-if
        perform emitir-calculo
        exit paragraph
    end-if
    move -1 to lot-k
    perform fijar-constante
    move 0 to lot-k
    move lot-z to lot-a
    move uno-r to lot-b
    move 2 to lot-op
    perform emitir-calculo.

traducir-de-dos.
    perform sacar-dos
    move 0 to lot-k
    if (uno-t = 3 or dos-t = 3) and (uno-t not = dos-t
            or cod-op(cod-i) < 31 or (cod-op(cod-i) > 33
            and cod-op(cod-i) < 38) or cod-op(cod-i) > 39)
        move 0 to lote-vale
        exit paragraph
    end-if
    move 1 to lot-t
    if uno-t = 2 and dos-t = 2
        move 2 to lot-t
    end-if
    evaluate cod-op(cod-i)
        when 23
            if uno-r = 0
                perform cambiar-dos
            end-if
            if dos-r = 0
                move dos-k to lot-k
                perform emitir-mas-constante
            else
                move 1 to lot-op
                perform emitir-simetrica
            end-if
        when 24
            if dos-r = 0
                compute lot-k = - dos-k
                perform emitir-mas-constante
            else
                move 2 to lot-op
                perform emitir-de-dos
            end-if
        when 25
            perform traducir-producto
        when 26
            move 1 to lot-t
            if dos-r = 0 and dos-t = 2 and dos-k > 0
                    and dos-k <= 21474836480000
                compute dos-k rounded = base-32 * base-32 / dos-k
                move 1 to dos-t
                perform traducir-producto
            else
                perform emitir-lenta
            end-if
        when 28
            if lot-t = 2 and dos-r = 0 and dos-k > 0
                perform uno-a-registro
                move 15 to lot-op
                move uno-r to lot-a
                move 1 to lot-b
                move dos-k to lot-k
                perform emitir-calculo
            else
                perform emitir-lenta
            end-if
        when 31 thru 33
            move uno-t to lot-t
            if uno-t = 1 or dos-t = 1
                move 0 to lote-vale
            end-if
            compute lot-op = cod-op(cod-i) - 19
            perform emitir-simetrica
        when 34
            perform cambiar-dos
            move 7 to lot-op
            move 3 to lot-t
            perform emitir-de-dos
        when 35
            perform cambiar-dos
            move 8 to lot-op
            move 3 to lot-t
            perform emitir-de-dos
        when 36
            move 7 to lot-op
            move 3 to lot-t
            perform emitir-de-dos
        when 37
            move 8 to lot-op
            move 3 to lot-t
            perform emitir-de-dos
        when 38
            move 10 to lot-op
            move 3 to lot-t
            perform emitir-simetrica
        when 39
            move 9 to lot-op
            move 3 to lot-t
            perform emitir-simetrica
        when other
            if cod-op(cod-i) not = 27
                move 1 to lot-t
            end-if
            perform emitir-lenta
    end-evaluate.

cambiar-dos.
    move lot-uno to sim-suelta
    move lot-dos to lot-uno
    move sim-suelta to lot-dos.

emitir-mas-constante.
    move lot-k to lote-num
    perform uno-a-registro
    move lote-num to lot-k
    move 5 to lot-op
    move uno-r to lot-a
    move 1 to lot-b
    perform emitir-calculo.

emitir-de-dos.
    perform uno-a-registro
    perform dos-a-registro
    move 0 to lot-k
    move uno-r to lot-a
    move dos-r to lot-b
    perform emitir-calculo.

emitir-simetrica.
    perform uno-a-registro
    perform dos-a-registro
    if uno-r > dos-r
        perform cambiar-dos
    end-if
    perform emitir-de-dos.

*> Lo poco frecuente se calcula pixel a pixel con la otra calculadora.
emitir-lenta.
    perform uno-a-registro
    perform dos-a-registro
    move cod-op(cod-i) to lot-k
    move 21 to lot-op
    move uno-r to lot-a
    move dos-r to lot-b
    perform emitir-calculo.

*> Un factor entero ahorra dos de las tres multiplicaciones.
traducir-producto.
    if uno-r = 0
        perform cambiar-dos
    end-if
    evaluate true
        when dos-r = 0 and dos-t = 2
            perform uno-a-registro
            compute lot-k = dos-k / base-32
            move 6 to lot-op
            move uno-r to lot-a
            move 1 to lot-b
            perform emitir-calculo
        when dos-t = 2 and dos-r not = 0
            move 4 to lot-op
            perform emitir-de-dos
        when uno-t = 2 and uno-r not = 0
            perform cambiar-dos
            move 4 to lot-op
            perform emitir-de-dos
        when other
            move 3 to lot-op
            perform emitir-simetrica
    end-evaluate.

preparar-seno-lote.
    move 1 to sen-listo
    move 0 to seno-a
    move 1 to seno-b
    perform varying lot-i from 1 by 1 until lot-i > 16385
        compute sen(lot-i) rounded = seno-a * base-32
        compute seno-c rounded = seno-a * sen-pb + seno-b * sen-pa
        compute seno-b rounded = seno-b * sen-pb - seno-a * sen-pa
        move seno-c to seno-a
    end-perform
    perform varying lot-i from 1 by 1 until lot-i > 16384
        compute sen-salto(lot-i) = sen(lot-i + 1) - sen(lot-i)
    end-perform.

*> -------------------------------------------------------------- Ejecutar
*> Las entradas estan en los registros 2 y 3.
ejecutar-lote.
    add 1 to lote-reloj
    move lote-reloj to sello(2) sello(3)
    move 0 to llave-en(2) llave-en(3)
    move 1 to ins-i
    perform until ins-i > ins-n
        set address of una to address of ins(ins-i)
        add 1 to ins-i
        if una-repetida = 1 and una-llave = llave-en(una-z)
                and sello(una-z) > sello(una-a)
                and sello(una-z) > sello(una-b)
            continue
        else
            perform ejecutar-orden
        end-if
    end-perform.

ejecutar-orden.
    set address of xa-numeros to address of registro(una-a)
    set address of xa-mitades to address of registro(una-a)
    set address of xb-numeros to address of registro(una-b)
    set address of xb-mitades to address of registro(una-b)
    if una-op not = 18
        add 1 to lote-reloj
        move lote-reloj to sello(una-z)
        move una-llave to llave-en(una-z)
        set address of xz-numeros to address of registro(una-z)
        set address of xz-punteros to address of registro(una-z)
        if una-op = 16 or una-op = 17
            set address of xc-numeros to address of registro(una-c)
        end-if
    end-if
    evaluate una-op
*>      mas una constante
        when 5
            perform varying carril from 0 by 8 until carril > 56
                set xz-p(carril + 1) to address of en-nada(
                    xa(carril + 1) + una-k + 1)
                set xz-p(carril + 2) to address of en-nada(
                    xa(carril + 2) + una-k + 1)
                set xz-p(carril + 3) to address of en-nada(
                    xa(carril + 3) + una-k + 1)
                set xz-p(carril + 4) to address of en-nada(
                    xa(carril + 4) + una-k + 1)
                set xz-p(carril + 5) to address of en-nada(
                    xa(carril + 5) + una-k + 1)
                set xz-p(carril + 6) to address of en-nada(
                    xa(carril + 6) + una-k + 1)
                set xz-p(carril + 7) to address of en-nada(
                    xa(carril + 7) + una-k + 1)
                set xz-p(carril + 8) to address of en-nada(
                    xa(carril + 8) + una-k + 1)
            end-perform
*>      suma
        when 1
            perform varying carril from 0 by 8 until carril > 56
                set xz-p(carril + 1) to address of en-nada(
                    xa(carril + 1) + xb(carril + 1) + 1)
                set xz-p(carril + 2) to address of en-nada(
                    xa(carril + 2) + xb(carril + 2) + 1)
                set xz-p(carril + 3) to address of en-nada(
                    xa(carril + 3) + xb(carril + 3) + 1)
                set xz-p(carril + 4) to address of en-nada(
                    xa(carril + 4) + xb(carril + 4) + 1)
                set xz-p(carril + 5) to address of en-nada(
                    xa(carril + 5) + xb(carril + 5) + 1)
                set xz-p(carril + 6) to address of en-nada(
                    xa(carril + 6) + xb(carril + 6) + 1)
                set xz-p(carril + 7) to address of en-nada(
                    xa(carril + 7) + xb(carril + 7) + 1)
                set xz-p(carril + 8) to address of en-nada(
                    xa(carril + 8) + xb(carril + 8) + 1)
            end-perform
*>      resto de dividir enteros por una constante
        when 15
            perform varying carril from 0 by 8 until carril > 56
                set xz-p(carril + 1) to address of en-nada(
                    xa(carril + 1) - (((xa-alto(carril + 1) * una-m)
                    b-shift-r una-s) - (xa(carril + 1) b-shift-r 63))
                    * una-k + 1)
                set xz-p(carril + 2) to address of en-nada(
                    xa(carril + 2) - (((xa-alto(carril + 2) * una-m)
                    b-shift-r una-s) - (xa(carril + 2) b-shift-r 63))
                    * una-k + 1)
                set xz-p(carril + 3) to address of en-nada(
                    xa(carril + 3) - (((xa-alto(carril + 3) * una-m)
                    b-shift-r una-s) - (xa(carril + 3) b-shift-r 63))
                    * una-k + 1)
                set xz-p(carril + 4) to address of en-nada(
                    xa(carril + 4) - (((xa-alto(carril + 4) * una-m)
                    b-shift-r una-s) - (xa(carril + 4) b-shift-r 63))
                    * una-k + 1)
                set xz-p(carril + 5) to address of en-nada(
                    xa(carril + 5) - (((xa-alto(carril + 5) * una-m)
                    b-shift-r una-s) - (xa(carril + 5) b-shift-r 63))
                    * una-k + 1)
                set xz-p(carril + 6) to address of en-nada(
                    xa(carril + 6) - (((xa-alto(carril + 6) * una-m)
                    b-shift-r una-s) - (xa(carril + 6) b-shift-r 63))
                    * una-k + 1)
                set xz-p(carril + 7) to address of en-nada(
                    xa(carril + 7) - (((xa-alto(carril + 7) * una-m)
                    b-shift-r una-s) - (xa(carril + 7) b-shift-r 63))
                    * una-k + 1)
                set xz-p(carril + 8) to address of en-nada(
                    xa(carril + 8) - (((xa-alto(carril + 8) * una-m)
                    b-shift-r una-s) - (xa(carril + 8) b-shift-r 63))
                    * una-k + 1)
            end-perform
*>      por una constante entera
        when 6
            perform varying carril from 0 by 8 until carril > 56
                set xz-p(carril + 1) to address of en-nada(
                    xa(carril + 1) * una-k + 1)
                set xz-p(carril + 2) to address of en-nada(
                    xa(carril + 2) * una-k + 1)
                set xz-p(carril + 3) to address of en-nada(
                    xa(carril + 3) * una-k + 1)
                set xz-p(carril + 4) to address of en-nada(
                    xa(carril + 4) * una-k + 1)
                set xz-p(carril + 5) to address of en-nada(
                    xa(carril + 5) * una-k + 1)
                set xz-p(carril + 6) to address of en-nada(
                    xa(carril + 6) * una-k + 1)
                set xz-p(carril + 7) to address of en-nada(
                    xa(carril + 7) * una-k + 1)
                set xz-p(carril + 8) to address of en-nada(
                    xa(carril + 8) * una-k + 1)
            end-perform
*>      por un registro entero
        when 4
            perform varying carril from 0 by 8 until carril > 56
                set xz-p(carril + 1) to address of en-nada(
                    xa(carril + 1) * xb-alto(carril + 1) + 1)
                set xz-p(carril + 2) to address of en-nada(
                    xa(carril + 2) * xb-alto(carril + 2) + 1)
                set xz-p(carril + 3) to address of en-nada(
                    xa(carril + 3) * xb-alto(carril + 3) + 1)
                set xz-p(carril + 4) to address of en-nada(
                    xa(carril + 4) * xb-alto(carril + 4) + 1)
                set xz-p(carril + 5) to address of en-nada(
                    xa(carril + 5) * xb-alto(carril + 5) + 1)
                set xz-p(carril + 6) to address of en-nada(
                    xa(carril + 6) * xb-alto(carril + 6) + 1)
                set xz-p(carril + 7) to address of en-nada(
                    xa(carril + 7) * xb-alto(carril + 7) + 1)
                set xz-p(carril + 8) to address of en-nada(
                    xa(carril + 8) * xb-alto(carril + 8) + 1)
            end-perform
*>      producto
        when 3
            perform varying carril from 0 by 8 until carril > 56
                set xz-p(carril + 1) to address of en-nada(
                    xa(carril + 1) * xb-alto(carril + 1)
                    + (xa-alto(carril + 1) + cero) * xb-bajo(carril + 1)
                    + (((xa-bajo(carril + 1) + cero-natural)
                    * xb-bajo(carril + 1)) b-shift-r 32) + 1)
                set xz-p(carril + 2) to address of en-nada(
                    xa(carril + 2) * xb-alto(carril + 2)
                    + (xa-alto(carril + 2) + cero) * xb-bajo(carril + 2)
                    + (((xa-bajo(carril + 2) + cero-natural)
                    * xb-bajo(carril + 2)) b-shift-r 32) + 1)
                set xz-p(carril + 3) to address of en-nada(
                    xa(carril + 3) * xb-alto(carril + 3)
                    + (xa-alto(carril + 3) + cero) * xb-bajo(carril + 3)
                    + (((xa-bajo(carril + 3) + cero-natural)
                    * xb-bajo(carril + 3)) b-shift-r 32) + 1)
                set xz-p(carril + 4) to address of en-nada(
                    xa(carril + 4) * xb-alto(carril + 4)
                    + (xa-alto(carril + 4) + cero) * xb-bajo(carril + 4)
                    + (((xa-bajo(carril + 4) + cero-natural)
                    * xb-bajo(carril + 4)) b-shift-r 32) + 1)
                set xz-p(carril + 5) to address of en-nada(
                    xa(carril + 5) * xb-alto(carril + 5)
                    + (xa-alto(carril + 5) + cero) * xb-bajo(carril + 5)
                    + (((xa-bajo(carril + 5) + cero-natural)
                    * xb-bajo(carril + 5)) b-shift-r 32) + 1)
                set xz-p(carril + 6) to address of en-nada(
                    xa(carril + 6) * xb-alto(carril + 6)
                    + (xa-alto(carril + 6) + cero) * xb-bajo(carril + 6)
                    + (((xa-bajo(carril + 6) + cero-natural)
                    * xb-bajo(carril + 6)) b-shift-r 32) + 1)
                set xz-p(carril + 7) to address of en-nada(
                    xa(carril + 7) * xb-alto(carril + 7)
                    + (xa-alto(carril + 7) + cero) * xb-bajo(carril + 7)
                    + (((xa-bajo(carril + 7) + cero-natural)
                    * xb-bajo(carril + 7)) b-shift-r 32) + 1)
                set xz-p(carril + 8) to address of en-nada(
                    xa(carril + 8) * xb-alto(carril + 8)
                    + (xa-alto(carril + 8) + cero) * xb-bajo(carril + 8)
                    + (((xa-bajo(carril + 8) + cero-natural)
                    * xb-bajo(carril + 8)) b-shift-r 32) + 1)
            end-perform
*>      elegir sobre el mismo registro
        when 16
            perform varying carril from 0 by 8 until carril > 56
                set xz-p(carril + 1) to address of en-nada(
                    (xa(carril + 1) b-and xc(carril + 1))
                    + (xz(carril + 1) b-and (-1 - xc(carril + 1))) + 1)
                set xz-p(carril + 2) to address of en-nada(
                    (xa(carril + 2) b-and xc(carril + 2))
                    + (xz(carril + 2) b-and (-1 - xc(carril + 2))) + 1)
                set xz-p(carril + 3) to address of en-nada(
                    (xa(carril + 3) b-and xc(carril + 3))
                    + (xz(carril + 3) b-and (-1 - xc(carril + 3))) + 1)
                set xz-p(carril + 4) to address of en-nada(
                    (xa(carril + 4) b-and xc(carril + 4))
                    + (xz(carril + 4) b-and (-1 - xc(carril + 4))) + 1)
                set xz-p(carril + 5) to address of en-nada(
                    (xa(carril + 5) b-and xc(carril + 5))
                    + (xz(carril + 5) b-and (-1 - xc(carril + 5))) + 1)
                set xz-p(carril + 6) to address of en-nada(
                    (xa(carril + 6) b-and xc(carril + 6))
                    + (xz(carril + 6) b-and (-1 - xc(carril + 6))) + 1)
                set xz-p(carril + 7) to address of en-nada(
                    (xa(carril + 7) b-and xc(carril + 7))
                    + (xz(carril + 7) b-and (-1 - xc(carril + 7))) + 1)
                set xz-p(carril + 8) to address of en-nada(
                    (xa(carril + 8) b-and xc(carril + 8))
                    + (xz(carril + 8) b-and (-1 - xc(carril + 8))) + 1)
            end-perform
*>      Saltar el bloque si no entra ningun pixel
        when 18
            if hay-sello(una-a) not = sello(una-a)
                perform mirar-si-hay
            end-if
            if hay(una-a) = 0
                move una-c to ins-i
            end-if
*>      resta
        when 2
            perform varying carril from 0 by 8 until carril > 56
                set xz-p(carril + 1) to address of en-nada(
                    xa(carril + 1) - xb(carril + 1) + 1)
                set xz-p(carril + 2) to address of en-nada(
                    xa(carril + 2) - xb(carril + 2) + 1)
                set xz-p(carril + 3) to address of en-nada(
                    xa(carril + 3) - xb(carril + 3) + 1)
                set xz-p(carril + 4) to address of en-nada(
                    xa(carril + 4) - xb(carril + 4) + 1)
                set xz-p(carril + 5) to address of en-nada(
                    xa(carril + 5) - xb(carril + 5) + 1)
                set xz-p(carril + 6) to address of en-nada(
                    xa(carril + 6) - xb(carril + 6) + 1)
                set xz-p(carril + 7) to address of en-nada(
                    xa(carril + 7) - xb(carril + 7) + 1)
                set xz-p(carril + 8) to address of en-nada(
                    xa(carril + 8) - xb(carril + 8) + 1)
            end-perform
*>      menor
        when 7
            perform varying carril from 0 by 8 until carril > 56
                set xz-p(carril + 1) to address of en-nada(
                    (xa(carril + 1) - xb(carril + 1)) b-shift-r 63 + 1)
                set xz-p(carril + 2) to address of en-nada(
                    (xa(carril + 2) - xb(carril + 2)) b-shift-r 63 + 1)
                set xz-p(carril + 3) to address of en-nada(
                    (xa(carril + 3) - xb(carril + 3)) b-shift-r 63 + 1)
                set xz-p(carril + 4) to address of en-nada(
                    (xa(carril + 4) - xb(carril + 4)) b-shift-r 63 + 1)
                set xz-p(carril + 5) to address of en-nada(
                    (xa(carril + 5) - xb(carril + 5)) b-shift-r 63 + 1)
                set xz-p(carril + 6) to address of en-nada(
                    (xa(carril + 6) - xb(carril + 6)) b-shift-r 63 + 1)
                set xz-p(carril + 7) to address of en-nada(
                    (xa(carril + 7) - xb(carril + 7)) b-shift-r 63 + 1)
                set xz-p(carril + 8) to address of en-nada(
                    (xa(carril + 8) - xb(carril + 8)) b-shift-r 63 + 1)
            end-perform
*>      menor o igual
        when 8
            perform varying carril from 0 by 8 until carril > 56
                set xz-p(carril + 1) to address of en-nada(
                    (xa(carril + 1) - xb(carril + 1) - 1) b-shift-r 63 + 1)
                set xz-p(carril + 2) to address of en-nada(
                    (xa(carril + 2) - xb(carril + 2) - 1) b-shift-r 63 + 1)
                set xz-p(carril + 3) to address of en-nada(
                    (xa(carril + 3) - xb(carril + 3) - 1) b-shift-r 63 + 1)
                set xz-p(carril + 4) to address of en-nada(
                    (xa(carril + 4) - xb(carril + 4) - 1) b-shift-r 63 + 1)
                set xz-p(carril + 5) to address of en-nada(
                    (xa(carril + 5) - xb(carril + 5) - 1) b-shift-r 63 + 1)
                set xz-p(carril + 6) to address of en-nada(
                    (xa(carril + 6) - xb(carril + 6) - 1) b-shift-r 63 + 1)
                set xz-p(carril + 7) to address of en-nada(
                    (xa(carril + 7) - xb(carril + 7) - 1) b-shift-r 63 + 1)
                set xz-p(carril + 8) to address of en-nada(
                    (xa(carril + 8) - xb(carril + 8) - 1) b-shift-r 63 + 1)
            end-perform
*>      valor absoluto
        when 11
            perform varying carril from 0 by 8 until carril > 56
                set xz-p(carril + 1) to address of en-nada(
                    (xa(carril + 1) b-xor (xa(carril + 1) b-shift-r 63))
                    - (xa(carril + 1) b-shift-r 63) + 1)
                set xz-p(carril + 2) to address of en-nada(
                    (xa(carril + 2) b-xor (xa(carril + 2) b-shift-r 63))
                    - (xa(carril + 2) b-shift-r 63) + 1)
                set xz-p(carril + 3) to address of en-nada(
                    (xa(carril + 3) b-xor (xa(carril + 3) b-shift-r 63))
                    - (xa(carril + 3) b-shift-r 63) + 1)
                set xz-p(carril + 4) to address of en-nada(
                    (xa(carril + 4) b-xor (xa(carril + 4) b-shift-r 63))
                    - (xa(carril + 4) b-shift-r 63) + 1)
                set xz-p(carril + 5) to address of en-nada(
                    (xa(carril + 5) b-xor (xa(carril + 5) b-shift-r 63))
                    - (xa(carril + 5) b-shift-r 63) + 1)
                set xz-p(carril + 6) to address of en-nada(
                    (xa(carril + 6) b-xor (xa(carril + 6) b-shift-r 63))
                    - (xa(carril + 6) b-shift-r 63) + 1)
                set xz-p(carril + 7) to address of en-nada(
                    (xa(carril + 7) b-xor (xa(carril + 7) b-shift-r 63))
                    - (xa(carril + 7) b-shift-r 63) + 1)
                set xz-p(carril + 8) to address of en-nada(
                    (xa(carril + 8) b-xor (xa(carril + 8) b-shift-r 63))
                    - (xa(carril + 8) b-shift-r 63) + 1)
            end-perform
*>      seno
        when 19
            perform senos-del-lote
*>      y
        when 12
            perform varying carril from 0 by 8 until carril > 56
                set xz-p(carril + 1) to address of en-nada(
                    (xa(carril + 1) b-and xb(carril + 1)) + 1)
                set xz-p(carril + 2) to address of en-nada(
                    (xa(carril + 2) b-and xb(carril + 2)) + 1)
                set xz-p(carril + 3) to address of en-nada(
                    (xa(carril + 3) b-and xb(carril + 3)) + 1)
                set xz-p(carril + 4) to address of en-nada(
                    (xa(carril + 4) b-and xb(carril + 4)) + 1)
                set xz-p(carril + 5) to address of en-nada(
                    (xa(carril + 5) b-and xb(carril + 5)) + 1)
                set xz-p(carril + 6) to address of en-nada(
                    (xa(carril + 6) b-and xb(carril + 6)) + 1)
                set xz-p(carril + 7) to address of en-nada(
                    (xa(carril + 7) b-and xb(carril + 7)) + 1)
                set xz-p(carril + 8) to address of en-nada(
                    (xa(carril + 8) b-and xb(carril + 8)) + 1)
            end-perform
*>      o exclusivo
        when 14
            perform varying carril from 0 by 8 until carril > 56
                set xz-p(carril + 1) to address of en-nada(
                    (xa(carril + 1) b-xor xb(carril + 1)) + 1)
                set xz-p(carril + 2) to address of en-nada(
                    (xa(carril + 2) b-xor xb(carril + 2)) + 1)
                set xz-p(carril + 3) to address of en-nada(
                    (xa(carril + 3) b-xor xb(carril + 3)) + 1)
                set xz-p(carril + 4) to address of en-nada(
                    (xa(carril + 4) b-xor xb(carril + 4)) + 1)
                set xz-p(carril + 5) to address of en-nada(
                    (xa(carril + 5) b-xor xb(carril + 5)) + 1)
                set xz-p(carril + 6) to address of en-nada(
                    (xa(carril + 6) b-xor xb(carril + 6)) + 1)
                set xz-p(carril + 7) to address of en-nada(
                    (xa(carril + 7) b-xor xb(carril + 7)) + 1)
                set xz-p(carril + 8) to address of en-nada(
                    (xa(carril + 8) b-xor xb(carril + 8)) + 1)
            end-perform
*>      o
        when 13
            perform varying carril from 0 by 8 until carril > 56
                set xz-p(carril + 1) to address of en-nada(
                    (xa(carril + 1) b-or xb(carril + 1)) + 1)
                set xz-p(carril + 2) to address of en-nada(
                    (xa(carril + 2) b-or xb(carril + 2)) + 1)
                set xz-p(carril + 3) to address of en-nada(
                    (xa(carril + 3) b-or xb(carril + 3)) + 1)
                set xz-p(carril + 4) to address of en-nada(
                    (xa(carril + 4) b-or xb(carril + 4)) + 1)
                set xz-p(carril + 5) to address of en-nada(
                    (xa(carril + 5) b-or xb(carril + 5)) + 1)
                set xz-p(carril + 6) to address of en-nada(
                    (xa(carril + 6) b-or xb(carril + 6)) + 1)
                set xz-p(carril + 7) to address of en-nada(
                    (xa(carril + 7) b-or xb(carril + 7)) + 1)
                set xz-p(carril + 8) to address of en-nada(
                    (xa(carril + 8) b-or xb(carril + 8)) + 1)
            end-perform
*>      elegir entre dos
        when 17
            perform varying carril from 0 by 8 until carril > 56
                set xz-p(carril + 1) to address of en-nada(
                    (xa(carril + 1) b-and xc(carril + 1))
                    + (xb(carril + 1) b-and (-1 - xc(carril + 1))) + 1)
                set xz-p(carril + 2) to address of en-nada(
                    (xa(carril + 2) b-and xc(carril + 2))
                    + (xb(carril + 2) b-and (-1 - xc(carril + 2))) + 1)
                set xz-p(carril + 3) to address of en-nada(
                    (xa(carril + 3) b-and xc(carril + 3))
                    + (xb(carril + 3) b-and (-1 - xc(carril + 3))) + 1)
                set xz-p(carril + 4) to address of en-nada(
                    (xa(carril + 4) b-and xc(carril + 4))
                    + (xb(carril + 4) b-and (-1 - xc(carril + 4))) + 1)
                set xz-p(carril + 5) to address of en-nada(
                    (xa(carril + 5) b-and xc(carril + 5))
                    + (xb(carril + 5) b-and (-1 - xc(carril + 5))) + 1)
                set xz-p(carril + 6) to address of en-nada(
                    (xa(carril + 6) b-and xc(carril + 6))
                    + (xb(carril + 6) b-and (-1 - xc(carril + 6))) + 1)
                set xz-p(carril + 7) to address of en-nada(
                    (xa(carril + 7) b-and xc(carril + 7))
                    + (xb(carril + 7) b-and (-1 - xc(carril + 7))) + 1)
                set xz-p(carril + 8) to address of en-nada(
                    (xa(carril + 8) b-and xc(carril + 8))
                    + (xb(carril + 8) b-and (-1 - xc(carril + 8))) + 1)
            end-perform
*>      distinto
        when 9
            perform varying carril from 0 by 8 until carril > 56
                set xz-p(carril + 1) to address of en-nada(
                    ((xa(carril + 1) - xb(carril + 1))
                    b-or (xb(carril + 1) - xa(carril + 1))) b-shift-r 63 + 1)
                set xz-p(carril + 2) to address of en-nada(
                    ((xa(carril + 2) - xb(carril + 2))
                    b-or (xb(carril + 2) - xa(carril + 2))) b-shift-r 63 + 1)
                set xz-p(carril + 3) to address of en-nada(
                    ((xa(carril + 3) - xb(carril + 3))
                    b-or (xb(carril + 3) - xa(carril + 3))) b-shift-r 63 + 1)
                set xz-p(carril + 4) to address of en-nada(
                    ((xa(carril + 4) - xb(carril + 4))
                    b-or (xb(carril + 4) - xa(carril + 4))) b-shift-r 63 + 1)
                set xz-p(carril + 5) to address of en-nada(
                    ((xa(carril + 5) - xb(carril + 5))
                    b-or (xb(carril + 5) - xa(carril + 5))) b-shift-r 63 + 1)
                set xz-p(carril + 6) to address of en-nada(
                    ((xa(carril + 6) - xb(carril + 6))
                    b-or (xb(carril + 6) - xa(carril + 6))) b-shift-r 63 + 1)
                set xz-p(carril + 7) to address of en-nada(
                    ((xa(carril + 7) - xb(carril + 7))
                    b-or (xb(carril + 7) - xa(carril + 7))) b-shift-r 63 + 1)
                set xz-p(carril + 8) to address of en-nada(
                    ((xa(carril + 8) - xb(carril + 8))
                    b-or (xb(carril + 8) - xa(carril + 8))) b-shift-r 63 + 1)
            end-perform
*>      igual
        when 10
            perform varying carril from 0 by 8 until carril > 56
                set xz-p(carril + 1) to address of en-nada(
                    -1 - (((xa(carril + 1) - xb(carril + 1))
                    b-or (xb(carril + 1) - xa(carril + 1))) b-shift-r 63) + 1)
                set xz-p(carril + 2) to address of en-nada(
                    -1 - (((xa(carril + 2) - xb(carril + 2))
                    b-or (xb(carril + 2) - xa(carril + 2))) b-shift-r 63) + 1)
                set xz-p(carril + 3) to address of en-nada(
                    -1 - (((xa(carril + 3) - xb(carril + 3))
                    b-or (xb(carril + 3) - xa(carril + 3))) b-shift-r 63) + 1)
                set xz-p(carril + 4) to address of en-nada(
                    -1 - (((xa(carril + 4) - xb(carril + 4))
                    b-or (xb(carril + 4) - xa(carril + 4))) b-shift-r 63) + 1)
                set xz-p(carril + 5) to address of en-nada(
                    -1 - (((xa(carril + 5) - xb(carril + 5))
                    b-or (xb(carril + 5) - xa(carril + 5))) b-shift-r 63) + 1)
                set xz-p(carril + 6) to address of en-nada(
                    -1 - (((xa(carril + 6) - xb(carril + 6))
                    b-or (xb(carril + 6) - xa(carril + 6))) b-shift-r 63) + 1)
                set xz-p(carril + 7) to address of en-nada(
                    -1 - (((xa(carril + 7) - xb(carril + 7))
                    b-or (xb(carril + 7) - xa(carril + 7))) b-shift-r 63) + 1)
                set xz-p(carril + 8) to address of en-nada(
                    -1 - (((xa(carril + 8) - xb(carril + 8))
                    b-or (xb(carril + 8) - xa(carril + 8))) b-shift-r 63) + 1)
            end-perform
        when 20
            perform varying carril from 1 by 1 until carril > 64
                move xa(carril) to lote-num
                perform lote-a-mil
                move lote-num to cal-b
                move una-k to cal-op
                perform operar-uno
                move cal-r to lote-num
                perform mil-a-lote
                move lote-num to xz(carril)
            end-perform
        when 21
            perform varying carril from 1 by 1 until carril > 64
                move xb(carril) to lote-num
                perform lote-a-mil
                move lote-num to cal-b
                move xa(carril) to lote-num
                perform lote-a-mil
                move lote-num to cal-a
                move una-k to cal-op
                perform operar-dos
                move cal-r to lote-num
                perform mil-a-lote
                move lote-num to xz(carril)
            end-perform
    end-evaluate.

mirar-si-hay.
    move 0 to lote-hay
    perform varying carril from 0 by 8 until carril > 56
        set lote-hay-p to address of en-nada((lote-hay
            b-or xa(carril + 1) b-or xa(carril + 2)
            b-or xa(carril + 3) b-or xa(carril + 4)
            b-or xa(carril + 5) b-or xa(carril + 6)
            b-or xa(carril + 7) b-or xa(carril + 8)) + 1)
    end-perform
    move 0 to hay(una-a)
    if lote-hay not = 0
        move 1 to hay(una-a)
    end-if
    move sello(una-a) to hay-sello(una-a).

*> Grados a vueltas por 2 ** 48; los 14 bits altos son la casilla de la tabla
*> y los 34 bajos, lo que falta hasta la siguiente.
senos-del-lote.
    perform varying carril from 0 by 8 until carril > 56
        set sen-giro-p(carril + 1) to address of en-nada(
            ((xa-alto(carril + 1) * vuelta-48
            + ((xa-bajo(carril + 1) * vuelta-32) b-shift-r 16))
            b-and paso-vuelta) + 1)
        set sen-giro-p(carril + 2) to address of en-nada(
            ((xa-alto(carril + 2) * vuelta-48
            + ((xa-bajo(carril + 2) * vuelta-32) b-shift-r 16))
            b-and paso-vuelta) + 1)
        set sen-giro-p(carril + 3) to address of en-nada(
            ((xa-alto(carril + 3) * vuelta-48
            + ((xa-bajo(carril + 3) * vuelta-32) b-shift-r 16))
            b-and paso-vuelta) + 1)
        set sen-giro-p(carril + 4) to address of en-nada(
            ((xa-alto(carril + 4) * vuelta-48
            + ((xa-bajo(carril + 4) * vuelta-32) b-shift-r 16))
            b-and paso-vuelta) + 1)
        set sen-giro-p(carril + 5) to address of en-nada(
            ((xa-alto(carril + 5) * vuelta-48
            + ((xa-bajo(carril + 5) * vuelta-32) b-shift-r 16))
            b-and paso-vuelta) + 1)
        set sen-giro-p(carril + 6) to address of en-nada(
            ((xa-alto(carril + 6) * vuelta-48
            + ((xa-bajo(carril + 6) * vuelta-32) b-shift-r 16))
            b-and paso-vuelta) + 1)
        set sen-giro-p(carril + 7) to address of en-nada(
            ((xa-alto(carril + 7) * vuelta-48
            + ((xa-bajo(carril + 7) * vuelta-32) b-shift-r 16))
            b-and paso-vuelta) + 1)
        set sen-giro-p(carril + 8) to address of en-nada(
            ((xa-alto(carril + 8) * vuelta-48
            + ((xa-bajo(carril + 8) * vuelta-32) b-shift-r 16))
            b-and paso-vuelta) + 1)
    end-perform
    perform varying carril from 0 by 8 until carril > 56
        set sen-casilla-p to address of en-nada(
            (sen-giro(carril + 1) b-shift-r 34) + 2)
        set xz-p(carril + 1) to address of en-nada(sen(sen-casilla)
            + ((sen-salto(sen-casilla)
            * (sen-giro(carril + 1) b-and paso-seno))
            b-shift-r 34) + 1)
        set sen-casilla-p to address of en-nada(
            (sen-giro(carril + 2) b-shift-r 34) + 2)
        set xz-p(carril + 2) to address of en-nada(sen(sen-casilla)
            + ((sen-salto(sen-casilla)
            * (sen-giro(carril + 2) b-and paso-seno))
            b-shift-r 34) + 1)
        set sen-casilla-p to address of en-nada(
            (sen-giro(carril + 3) b-shift-r 34) + 2)
        set xz-p(carril + 3) to address of en-nada(sen(sen-casilla)
            + ((sen-salto(sen-casilla)
            * (sen-giro(carril + 3) b-and paso-seno))
            b-shift-r 34) + 1)
        set sen-casilla-p to address of en-nada(
            (sen-giro(carril + 4) b-shift-r 34) + 2)
        set xz-p(carril + 4) to address of en-nada(sen(sen-casilla)
            + ((sen-salto(sen-casilla)
            * (sen-giro(carril + 4) b-and paso-seno))
            b-shift-r 34) + 1)
        set sen-casilla-p to address of en-nada(
            (sen-giro(carril + 5) b-shift-r 34) + 2)
        set xz-p(carril + 5) to address of en-nada(sen(sen-casilla)
            + ((sen-salto(sen-casilla)
            * (sen-giro(carril + 5) b-and paso-seno))
            b-shift-r 34) + 1)
        set sen-casilla-p to address of en-nada(
            (sen-giro(carril + 6) b-shift-r 34) + 2)
        set xz-p(carril + 6) to address of en-nada(sen(sen-casilla)
            + ((sen-salto(sen-casilla)
            * (sen-giro(carril + 6) b-and paso-seno))
            b-shift-r 34) + 1)
        set sen-casilla-p to address of en-nada(
            (sen-giro(carril + 7) b-shift-r 34) + 2)
        set xz-p(carril + 7) to address of en-nada(sen(sen-casilla)
            + ((sen-salto(sen-casilla)
            * (sen-giro(carril + 7) b-and paso-seno))
            b-shift-r 34) + 1)
        set sen-casilla-p to address of en-nada(
            (sen-giro(carril + 8) b-shift-r 34) + 2)
        set xz-p(carril + 8) to address of en-nada(sen(sen-casilla)
            + ((sen-salto(sen-casilla)
            * (sen-giro(carril + 8) b-and paso-seno))
            b-shift-r 34) + 1)
    end-perform.

*> ------------------------------------------------------- Fila de pixeles
*> Como fila-de-funcion, de 64 en 64.
fila-por-lotes.
    perform varying lote-col from fun-col-ini by 64
            until lote-col >= fun-col-fin
        move 0 to lote-dentro
        perform varying carril from 1 by 1 until carril > 64
            move 0 to dentro(carril)
            if lote-col + carril <= fun-col-fin
                    and fun-x >= malla-dec(1) and fun-x <= malla-dec(2)
                    and fun-y >= malla-dec(3) and fun-y <= malla-dec(4)
                move 1 to dentro(carril) lote-dentro
            end-if
            move fun-x to lote-num
            perform mil-a-lote
            move lote-num to registro-valor(2 carril)
            move fun-y to lote-num
            perform mil-a-lote
            move lote-num to registro-valor(3 carril)
            add fun-x-col to fun-x
            add fun-y-col to fun-y
        end-perform
        if lote-dentro = 1
            perform repartir-fuera
            perform ejecutar-lote
            perform pintar-lote
        end-if
        add 256 to tri-lugar
    end-perform.

*> Lo de fuera del dominio repite un pixel de dentro, para no dar trabajo.
repartir-fuera.
    perform varying lot-i from 1 by 1 until dentro(lot-i) = 1
        continue
    end-perform
    perform varying carril from 1 by 1 until carril > 64
        if dentro(carril) = 1
            move carril to lot-i
        else
            move registro-valor(2 lot-i) to registro-valor(2 carril)
            move registro-valor(3 lot-i) to registro-valor(3 carril)
        end-if
    end-perform.

pintar-lote.
    perform varying carril from 1 by 1 until carril > 64
        if dentro(carril) = 1
            perform varying cal-i from 1 by 1 until cal-i > lote-sal-n
                move registro-valor(lote-sal(cal-i) carril) to lote-num
                perform lote-a-mil
                set ahi-p to address of
                    en-nada(fn-ran(deg-funcion) + cal-i * 2 - 1)
                if lote-num < fnum(ahi)
                    move fnum(ahi) to lote-num
                end-if
                if lote-num > fnum(ahi + 1)
                    move fnum(ahi + 1) to lote-num
                end-if
                move lote-num to compo(cal-i)
            end-perform
            set ahi-p to address of en-nada(tri-lugar + carril * 4 - 3)
            perform poner-color-funcion
        end-if
    end-perform.

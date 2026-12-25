*> ============================================================== Colores
*> componentes + esp-indice -> color-r, color-g, color-b de 0 a 255.
*> Todos los valores van por mil millones.
convertir-color.
    move esp-indice to esp-actual
    perform 8 times
        evaluate es-tipo(esp-actual)
            when 1
                move compo(1) to compo(2) compo(3)
                perform componentes-a-rgb
                exit perform
            when 2
                perform componentes-a-rgb
                exit perform
            when 3
                perform cmyk-a-rgb
                exit perform
            when 5
                divide compo(1) by 1000000000 giving esp-valor
                if esp-valor < 0
                    move 0 to esp-valor
                end-if
                if esp-valor > es-maximo(esp-actual)
                    move es-maximo(esp-actual) to esp-valor
                end-if
                move es-tabla(esp-actual) to esp-tabla-pos
                move es-base(esp-actual) to esp-actual
                if esp-tabla-pos > 0
                    perform varying comp-i from 1 by 1
                            until comp-i > es-n(esp-actual)
                        compute compo(comp-i) = 1000000000 *
                            doc-byte(esp-tabla-pos + esp-valor
                            * es-n(esp-actual) + comp-i - 1) / 255
                        if es-tipo(esp-actual) = 6
                            perform desplegar-lab
                        end-if
                    end-perform
                end-if
            when 6
                perform lab-a-rgb
                perform componentes-a-rgb
                exit perform
            when 7
                move es-funcion(esp-actual) to fn-i
                move componentes to fun-entradas
                move es-base(esp-actual) to esp-actual
                perform evaluar-en-tabla
                move fun-salidas to componentes
            when 8
                perform gris-calibrado
                perform componentes-a-rgb
                exit perform
            when 9
                perform rgb-calibrado
                perform componentes-a-rgb
                exit perform
            when other
                move 128 to color-r color-g color-b
                exit perform
        end-evaluate
    end-perform.

*> De 0 a 1 al rango de cada eje de Lab.
desplegar-lab.
    if comp-i = 1
        compute compo(1) = compo(1) * 100
    else
        move es-tabla(esp-actual) to fn-k
        compute compo(comp-i) = fnum(fn-k + comp-i * 2 - 4) + compo(comp-i)
            * (fnum(fn-k + comp-i * 2 - 3) - fnum(fn-k + comp-i * 2 - 4))
            / 1000000000
    end-if.

acotar-componentes.
    perform varying comp-i from 1 by 1 until comp-i > 4
        if compo(comp-i) < 0
            move 0 to compo(comp-i)
        end-if
        if compo(comp-i) > 1000000000
            move 1000000000 to compo(comp-i)
        end-if
    end-perform.

componentes-a-rgb.
    perform acotar-componentes
    set compo-p to address of
        en-nada((compo(1) * 255 + 500000000) / 1000000000 + 1)
    move compo-num to color-r
    set compo-p to address of
        en-nada((compo(2) * 255 + 500000000) / 1000000000 + 1)
    move compo-num to color-g
    set compo-p to address of
        en-nada((compo(3) * 255 + 500000000) / 1000000000 + 1)
    move compo-num to color-b.

*> Entre los pasos medidos se mezcla segun la parte de cada uno.
cmyk-a-rgb.
    perform acotar-componentes
    move 1 to tinta-base ti-k
    perform varying comp-i from 1 by 1 until comp-i > 4
        divide compo(comp-i) by 125000000 giving tinta-celda
        if tinta-celda > 7
            move 7 to tinta-celda
        end-if
        compute tinta-parte(comp-i 2) =
            compo(comp-i) * 8 - tinta-celda * 1000000000
        subtract tinta-parte(comp-i 2) from 1000000000
            giving tinta-parte(comp-i 1)
        compute tinta-base = tinta-base + tinta-celda * ti-k
        move ti-k to tinta-salto(comp-i)
        multiply 9 by ti-k
    end-perform
    move 0 to tinta-r tinta-g tinta-b
    perform varying ti-c from 1 by 1 until ti-c > 2
      perform varying ti-m from 1 by 1 until ti-m > 2
        perform varying ti-y from 1 by 1 until ti-y > 2
          perform varying ti-k from 1 by 1 until ti-k > 2
            set tinta-peso-p to address of en-nada(
                tinta-parte(1 ti-c) * tinta-parte(2 ti-m) / 1000000000
                * tinta-parte(3 ti-y) / 1000000000
                * tinta-parte(4 ti-k) / 1000000000 + 1)
            if tinta-peso > 0
                compute tinta = tinta-base + (ti-c - 1) * tinta-salto(1)
                    + (ti-m - 1) * tinta-salto(2)
                    + (ti-y - 1) * tinta-salto(3)
                    + (ti-k - 1) * tinta-salto(4)
                set tinta-r-p to address of en-nada(
                    tinta-r + tinta-peso * tinta-oct(tinta 1) + 1)
                set tinta-g-p to address of en-nada(
                    tinta-g + tinta-peso * tinta-oct(tinta 2) + 1)
                set tinta-b-p to address of en-nada(
                    tinta-b + tinta-peso * tinta-oct(tinta 3) + 1)
            end-if
          end-perform
        end-perform
      end-perform
    end-perform
    set compo-p to address of
        en-nada((tinta-r + 500000000) / 1000000000 + 1)
    move compo-num to color-r
    set compo-p to address of
        en-nada((tinta-g + 500000000) / 1000000000 + 1)
    move compo-num to color-g
    set compo-p to address of
        en-nada((tinta-b + 500000000) / 1000000000 + 1)
    move compo-num to color-b.

*> L*a*b* con blanco D50 a sRGB.
lab-a-rgb.
    set lab-fy-p to address of
        en-nada((compo(1) / 1000 + 16000000) * 1000 / 116 + 1)
    set lab-fx-p to address of en-nada(lab-fy + compo(2) / 500 + 1)
    set lab-fz-p to address of en-nada(lab-fy - compo(3) / 200 + 1)
    move lab-fx to lab-valor
    perform lab-inversa
    set lab-fx-p to address of en-nada(lab-valor * 9642 / 10000 + 1)
    move lab-fy to lab-valor
    perform lab-inversa
    move lab-valor to lab-fy
    move lab-fz to lab-valor
    perform lab-inversa
    set lab-fz-p to address of en-nada(lab-valor * 8249 / 10000 + 1)
    perform xyz-a-rgb.

*> De X, Y, Z (en lab-fx, lab-fy, lab-fz) a componentes sRGB.
xyz-a-rgb.
    set lab-valor-p to address of en-nada(
        (31339 * lab-fx - 16169 * lab-fy - 4906 * lab-fz) / 10000 + 1)
    perform lab-gamma
    move lab-valor to compo(1)
    set lab-valor-p to address of en-nada(
        (19161 * lab-fy - 9788 * lab-fx + 335 * lab-fz) / 10000 + 1)
    perform lab-gamma
    move lab-valor to compo(2)
    set lab-valor-p to address of en-nada(
        (719 * lab-fx - 2290 * lab-fy + 14052 * lab-fz) / 10000 + 1)
    perform lab-gamma
    move lab-valor to compo(3).

lab-inversa.
    if lab-valor > 206896552
        if lab-valor > 2000000000
            move 2000000000 to lab-valor
        end-if
        set lab-valor-p to address of en-nada(
            lab-valor * lab-valor / 1000000000 * lab-valor / 1000000000 + 1)
    else
        set lab-valor-p to address of
            en-nada((lab-valor - 137931034) * 12842 / 100000 + 1)
    end-if.

lab-gamma.
    if gama-hecha = 0
        perform preparar-gamma
    end-if
    evaluate true
        when lab-valor <= 0
            move 0 to lab-valor
        when lab-valor >= 1000000000
            move 1000000000 to lab-valor
        when lab-valor < 3130800
            set lab-valor-p to address of en-nada(lab-valor * 1292 / 100 + 1)
        when other
            set gama-i-p to address of
                en-nada(lab-valor * 4096 / 1000000000 + 2)
            set lab-valor-p to address of en-nada(gama(gama-i)
                + (gama(gama-i + 1) - gama(gama-i))
                * (lab-valor * 4096 - (gama-i-64 - 1) * 1000000000)
                / 1000000000 + 1)
    end-evaluate.

preparar-gamma.
    move 1 to gama-hecha
    move 416666667 to nat-e
    perform varying gama-i from 1 by 1 until gama-i > 4098
        compute nat-x = (gama-i - 1) * 1000000000 / 4096
        if nat-x < 3130800
            compute gama(gama-i) = nat-x * 12.92
        else
            perform nat-potencia
            compute gama(gama-i) = nat-y * 1.055 - 55000000
        end-if
    end-perform.

*> CalGray y CalRGB: gammas y matriz, ya pasadas al blanco D50.
gris-calibrado.
    perform acotar-componentes
    move compo(1) to nat-x
    move fnum(es-tabla(esp-actual)) to nat-e
    perform nat-potencia
    move nat-y to lab-valor
    perform lab-gamma
    move lab-valor to compo(1) compo(2) compo(3).

rgb-calibrado.
    perform acotar-componentes
    move es-tabla(esp-actual) to fn-k
    perform varying comp-i from 1 by 1 until comp-i > 3
        move compo(comp-i) to nat-x
        set ahi-p to address of en-nada(fn-k + comp-i)
        move fnum(ahi) to nat-e
        perform nat-potencia
        move nat-y to compo(comp-i)
    end-perform
    set lab-fx-p to address of en-nada((compo(1) * fnum(fn-k + 3)
        + compo(2) * fnum(fn-k + 6)
        + compo(3) * fnum(fn-k + 9)) / 1000000000 + 1)
    set lab-fy-p to address of en-nada((compo(1) * fnum(fn-k + 4)
        + compo(2) * fnum(fn-k + 7)
        + compo(3) * fnum(fn-k + 10)) / 1000000000 + 1)
    set lab-fz-p to address of en-nada((compo(1) * fnum(fn-k + 5)
        + compo(2) * fnum(fn-k + 8)
        + compo(3) * fnum(fn-k + 11)) / 1000000000 + 1)
    perform xyz-a-rgb.

*> ==================================================== Leer las funciones
reservar-fnum.
    if fnum-puntero = null
        compute punto = max-fnum * 8
        allocate punto characters returning fnum-puntero
        set address of fnum-tabla to fnum-puntero
        compute punto = max-cod * 16
        allocate punto characters returning puntero
        set address of ordenes to puntero
    end-if.

*> Anade lista-num a fnum y deja en fn-primero donde empieza.
guardar-lista.
    perform reservar-fnum
    compute fn-primero = fnum-n + 1
    perform varying fn-k from 1 by 1 until fn-k > lista-n
        if fnum-n < max-fnum
            add 1 to fnum-n
            move lista-num(fn-k) to fnum(fnum-n)
        end-if
    end-perform.

*> val-pos -> fn-hallada, sin leerla todavia.
apuntar-funcion.
    perform varying fn-hallada from 1 by 1 until fn-hallada > fn-n
        if fn-pos(fn-hallada) = val-pos
            exit paragraph
        end-if
    end-perform
    if fn-n >= max-funciones
        move "demasiadas funciones" to fallo-detalle
        perform avisar
        move 1 to fn-hallada
        exit paragraph
    end-if
    add 1 to fn-n
    move val-pos to fn-pos(fn-n)
    move 0 to fn-tipo(fn-n) fn-ran(fn-n) fn-a(fn-n) fn-b(fn-n) fn-c(fn-n)
    move 1 to fn-ent(fn-n)
    move 0 to fn-sal(fn-n) fn-dom(fn-n)
    move fn-n to fn-hallada.

*> fun-pos -> fn-raiz. Lee tambien las funciones en que se apoya.
preparar-funcion.
    move fun-pos to val-pos
    perform apuntar-funcion
    move fn-hallada to fn-raiz
    if fn-tipo(fn-raiz) not = 0
        exit paragraph
    end-if
    perform entrar-estructura
    move stream-dic to fng-dic
    move datos-ini to fng-ini
    move datos-fin to fng-fin
    move zona-fin to fng-zona
    move filtro-imagen to fng-filtro
    perform varying fn-i from fn-raiz by 1 until fn-i > fn-n
        if fn-tipo(fn-i) = 0
            perform leer-funcion
        end-if
    end-perform
    move fng-dic to stream-dic
    move fng-ini to datos-ini
    move fng-fin to datos-fin
    move fng-zona to zona-fin
    move fng-filtro to filtro-imagen
    perform salir-estructura.

*> Tipos: 2, 3 y 4 los del PDF, 1 muestras, 8 identidad, 9 varias a la vez,
*> 10 no admitida.
leer-funcion.
    move fn-pos(fn-i) to lugar
    perform leer-token
    evaluate true
        when es-lista-abre
            perform leer-lista-funciones
            exit paragraph
        when es-nombre
            move 8 to fn-tipo(fn-i)
            exit paragraph
        when not es-dic-abre
            move 10 to fn-tipo(fn-i)
            exit paragraph
    end-evaluate
    move fn-pos(fn-i) to dic-pos
    move "Domain" to clave
    move 64 to lista-pedidos
    perform leer-lista-numeros
    if lista-n < 2
        move 2 to lista-n
        move 0 to lista-num(1)
        move 1000000000 to lista-num(2)
    end-if
    divide lista-n by 2 giving fn-ent(fn-i)
    perform guardar-lista
    move fn-primero to fn-dom(fn-i)
    move "Range" to clave
    perform leer-lista-numeros
    if lista-n > 1
        divide lista-n by 2 giving fn-sal(fn-i)
        perform guardar-lista
        move fn-primero to fn-ran(fn-i)
    end-if
    move "FunctionType" to clave
    move -1000000000 to tok-num
    perform buscar-numero
    evaluate tok-ent
        when 0 perform leer-muestreada
        when 2 perform leer-exponencial
        when 3 perform leer-cosida
        when 4 perform leer-calculadora
        when other
            move "funcion de color no admitida" to fallo-detalle
            perform avisar
            move 10 to fn-tipo(fn-i)
    end-evaluate.

leer-lista-funciones.
    move 9 to fn-tipo(fn-i)
    move 0 to lista-n
    perform until lista-n >= 32
        move lugar to fn-lugar
        perform leer-token
        if es-lista-cierra or es-fin
            exit perform
        end-if
        move fn-lugar to lugar
        perform saltar-valor
        move lugar to fn-sigue
        move fn-lugar to val-pos
        perform resolver
        perform apuntar-funcion
        add 1 to lista-n
        move fn-hallada to lista-num(lista-n)
        move fn-sigue to lugar
    end-perform
    move lista-n to fn-sal(fn-i)
    perform guardar-lista
    move fn-primero to fn-a(fn-i).

leer-exponencial.
    move 2 to fn-tipo(fn-i)
    move 1000000000 to tok-num
    move "N" to clave
    perform buscar-numero
    move tok-num to fn-exponente(fn-i)
    move "C0" to clave
    move 32 to lista-pedidos
    perform leer-lista-numeros
    if lista-n = 0
        move 1 to lista-n
        move 0 to lista-num(1)
    end-if
    move lista-n to fn-sal(fn-i)
    perform guardar-lista
    move fn-primero to fn-a(fn-i)
    move "C1" to clave
    perform leer-lista-numeros
    if lista-n = 0
        move 1000000000 to lista-num(1)
    end-if
    move fn-sal(fn-i) to lista-n
    perform guardar-lista
    move fn-primero to fn-b(fn-i).

*> a: limites con los del dominio; b: Encode; c: funciones.
leer-cosida.
    move "Functions" to clave
    perform buscar-valor
    if val-pos = 0
        move 10 to fn-tipo(fn-i)
        exit paragraph
    end-if
    move val-pos to lugar
    perform leer-token
    move fn-sal(fn-i) to cal-i
    perform leer-lista-funciones
    move cal-i to fn-sal(fn-i)
    move 3 to fn-tipo(fn-i)
    move fn-a(fn-i) to fn-c(fn-i)
    move lista-n to cal-cuantos
    move fnum(fn-dom(fn-i)) to lista-num(1)
    move 1 to lista-n
    perform guardar-lista
    move fn-primero to fn-a(fn-i)
    move fn-pos(fn-i) to dic-pos
    move "Bounds" to clave
    move 1000 to lista-pedidos
    perform leer-lista-numeros
    perform varying lista-n from lista-n by 1
            until lista-n >= cal-cuantos - 1
        move fnum(fn-dom(fn-i) + 1) to lista-num(lista-n + 1)
    end-perform
    compute lista-n = cal-cuantos - 1
    perform guardar-lista
    move fnum(fn-dom(fn-i) + 1) to lista-num(1)
    move 1 to lista-n
    perform guardar-lista
    move "Encode" to clave
    move 2000 to lista-pedidos
    perform leer-lista-numeros
    perform until lista-n >= cal-cuantos * 2
        add 2 to lista-n
        move 0 to lista-num(lista-n - 1)
        move 1000000000 to lista-num(lista-n)
    end-perform
    perform guardar-lista
    move fn-primero to fn-b(fn-i).

*> a: medidas; b: por cada entrada, Encode en 65536 avos; c: las muestras,
*> ya pasadas por Decode.
leer-muestreada.
    move 10 to fn-tipo(fn-i)
    if dos-listo = 0
        perform preparar-dos
    end-if
    move "BitsPerSample" to clave
    move 8000000000 to tok-num
    perform buscar-numero
    move tok-ent to mue-bits
    move "Size" to clave
    move 64 to lista-pedidos
    perform leer-lista-numeros
    if lista-n < fn-ent(fn-i) or fn-ran(fn-i) = 0
            or mue-bits < 1 or mue-bits > 32
        exit paragraph
    end-if
    move fn-ent(fn-i) to lista-n
    move fn-sal(fn-i) to mue-total
    perform varying cal-i from 1 by 1 until cal-i > lista-n
        divide lista-num(cal-i) by 1000000000 giving lista-num(cal-i)
        if lista-num(cal-i) < 1 or lista-num(cal-i) > max-fnum
            exit paragraph
        end-if
        compute mue-total = mue-total * lista-num(cal-i)
        if mue-total > max-fnum - fnum-n - 5000
            move "tabla de funcion demasiado grande" to fallo-detalle
            perform avisar
            exit paragraph
        end-if
    end-perform
    perform guardar-lista
    move fn-primero to fn-a(fn-i)
    move "Encode" to clave
    perform leer-lista-numeros
    perform varying cal-i from 1 by 1 until cal-i > fn-ent(fn-i)
        if lista-n < cal-i * 2
            move 0 to lista-num(cal-i * 2 - 1)
            compute lista-num(cal-i * 2) =
                (fnum(fn-a(fn-i) + cal-i - 1) - 1) * 65536
        else
            compute lista-num(cal-i * 2 - 1) =
                lista-num(cal-i * 2 - 1) * 65536 / 1000000000
            compute lista-num(cal-i * 2) =
                lista-num(cal-i * 2) * 65536 / 1000000000
        end-if
    end-perform
    compute lista-n = fn-ent(fn-i) * 2
    perform guardar-lista
    move fn-primero to fn-b(fn-i)
    move "Decode" to clave
    perform leer-lista-numeros
    if lista-n < fn-sal(fn-i) * 2
        perform varying cal-i from 1 by 1 until cal-i > fn-sal(fn-i) * 2
            move fnum(fn-ran(fn-i) + cal-i - 1) to lista-num(cal-i)
        end-perform
    end-if
    move fn-pos(fn-i) to stream-dic
    perform cargar-stream
    move datos-ini to mue-p
    compute fn-c(fn-i) = fnum-n + 1
    compute mue-tope = dos-de(mue-bits + 1) - 1
    if mue-bits > 24
        compute mue-tope = dos-de(mue-bits - 7) - 1
    end-if
    move 0 to mue-acum mue-hay mue-canal
    perform mue-total times
        perform until mue-hay >= mue-bits
            if mue-p > datos-fin
                set mue-acum-p to address of en-nada(mue-acum * 256 + 1)
            else
                set mue-acum-p to address of
                    en-nada(mue-acum * 256 + doc-byte(mue-p) + 1)
            end-if
            add 1 to mue-p
            add 8 to mue-hay
        end-perform
        subtract mue-bits from mue-hay
        set mue-valor-p to address of
            en-nada(mue-acum / dos-de(mue-hay + 1) + 1)
        set mue-acum-p to address of
            en-nada(mue-acum - mue-valor * dos-de(mue-hay + 1) + 1)
        if mue-bits > 24
            set mue-valor-p to address of en-nada(mue-valor / 256 + 1)
        end-if
        add 1 to mue-canal
        add 1 to fnum-n
        set ahi-p to address of en-nada(mue-canal * 2)
        set mue-valor-p to address of en-nada(lista-num(ahi)
            + mue-valor * (lista-num(ahi + 1) - lista-num(ahi))
            / mue-tope + 1)
        move mue-valor to fnum(fnum-n)
        if mue-canal = fn-sal(fn-i)
            move 0 to mue-canal
        end-if
    end-perform
    move fng-zona to zona-fin
    move 1 to fn-tipo(fn-i).

preparar-dos.
    move 1 to dos-listo dos-de(1)
    perform varying cal-i from 2 by 1 until cal-i > 63
        compute dos-de(cal-i) = dos-de(cal-i - 1) * 2
    end-perform.

*> Traduce el programa a ordenes seguidas. Los bloques pasan a ser saltos,
*> siempre hacia delante: todo programa acaba, aunque este mal hecho.
leer-calculadora.
    move 10 to fn-tipo(fn-i)
    move fn-pos(fn-i) to stream-dic
    perform cargar-stream
    move datos-ini to lugar
    move datos-fin to lim
    perform reservar-fnum
    compute fn-a(fn-i) = cod-n + 1
    move 0 to blq-n
    perform leer-token
    perform forever
        perform leer-token
        evaluate true
            when es-fin
                exit perform
            when cod-n > max-cod - 10
                move "programa de color demasiado largo" to fallo-detalle
                perform avisar
                compute cod-n = fn-a(fn-i) - 1
                move fng-zona to zona-fin
                exit paragraph
            when es-numero
                add 1 to cod-n
                move 1 to cod-op(cod-n)
                move tok-num to cod-valor(cod-n)
                if tok-num > cal-tope or tok-num < cal-tope-menos
                    move 41 to cod-op(cod-n)
                    if num-ent > 9000000000
                        compute cod-real(cod-n) = tok-gran
                    else
                        compute cod-real(cod-n) = tok-num / 1000000000
                    end-if
                end-if
            when es-otro and car = "{"
                perform abrir-bloque
            when es-otro and car = "}"
                if blq-n = 0
                    exit perform
                end-if
                if blq-estado(blq-n) = 1
                    add 1 to cod-n
                    move 3 to cod-op(cod-n)
                    compute cod-salto(cod-n) = cod-n + 1
                    move cod-n to blq-jmp(blq-n)
                end-if
                if blq-estado(blq-n) = 1 or blq-estado(blq-n) = 2
                    add 2 to blq-estado(blq-n)
                else
                    exit perform
                end-if
            when es-palabra
                perform traducir-orden
        end-evaluate
    end-perform
    move cod-n to fn-b(fn-i)
    move fng-zona to zona-fin
    if fn-ran(fn-i) not = 0
        move 4 to fn-tipo(fn-i)
    end-if.

*> Estados: 1 y 2, primer y segundo bloque abiertos; 3 y 4, cerrados.
abrir-bloque.
    if blq-n > 0
        if blq-estado(blq-n) = 3
            move 2 to blq-estado(blq-n)
            exit paragraph
        end-if
    end-if
    if blq-n < 100
        add 1 to blq-n
    end-if
    add 1 to cod-n
    move 2 to cod-op(cod-n)
    compute cod-salto(cod-n) = cod-n + 1
    move 1 to blq-estado(blq-n)
    move cod-n to blq-jz(blq-n) blq-jmp(blq-n).

traducir-orden.
    if tok-texto = "if" or tok-texto = "ifelse"
        if blq-n > 0
            compute cod-salto(blq-jz(blq-n)) = blq-jmp(blq-n) + 1
            compute cod-salto(blq-jmp(blq-n)) = cod-n + 1
            subtract 1 from blq-n
        end-if
        exit paragraph
    end-if
    add 1 to cod-n
    evaluate tok-texto
        when "pop"      move 4 to cod-op(cod-n)
        when "dup"      move 5 to cod-op(cod-n)
        when "exch"     move 6 to cod-op(cod-n)
        when "copy"     move 7 to cod-op(cod-n)
        when "index"    move 8 to cod-op(cod-n)
        when "roll"     move 9 to cod-op(cod-n)
        when "neg"      move 10 to cod-op(cod-n)
        when "abs"      move 11 to cod-op(cod-n)
        when "cvr"      subtract 1 from cod-n
        when "cvi"      move 13 to cod-op(cod-n)
        when "truncate" move 13 to cod-op(cod-n)
        when "floor"    move 14 to cod-op(cod-n)
        when "ceiling"  move 15 to cod-op(cod-n)
        when "round"    move 16 to cod-op(cod-n)
        when "sqrt"     move 17 to cod-op(cod-n)
        when "sin"      move 18 to cod-op(cod-n)
        when "cos"      move 19 to cod-op(cod-n)
        when "ln"       move 20 to cod-op(cod-n)
        when "log"      move 21 to cod-op(cod-n)
        when "not"      move 22 to cod-op(cod-n)
        when "add"      move 23 to cod-op(cod-n)
        when "sub"      move 24 to cod-op(cod-n)
        when "mul"      move 25 to cod-op(cod-n)
        when "div"      move 26 to cod-op(cod-n)
        when "idiv"     move 27 to cod-op(cod-n)
        when "mod"      move 28 to cod-op(cod-n)
        when "exp"      move 29 to cod-op(cod-n)
        when "atan"     move 30 to cod-op(cod-n)
        when "and"      move 31 to cod-op(cod-n)
        when "or"       move 32 to cod-op(cod-n)
        when "xor"      move 33 to cod-op(cod-n)
        when "gt"       move 34 to cod-op(cod-n)
        when "ge"       move 35 to cod-op(cod-n)
        when "lt"       move 36 to cod-op(cod-n)
        when "le"       move 37 to cod-op(cod-n)
        when "eq"       move 38 to cod-op(cod-n)
        when "ne"       move 39 to cod-op(cod-n)
        when "bitshift" move 40 to cod-op(cod-n)
        when "true"
            move 1 to cod-op(cod-n)
            move 1000000000 to cod-valor(cod-n)
        when "false"
            move 1 to cod-op(cod-n)
            move 0 to cod-valor(cod-n)
        when other
            subtract 1 from cod-n
            move "orden desconocida en una funcion" to fallo-detalle
            perform avisar
    end-evaluate.

*> ======================================================== Evaluar
*> fn-i es la funcion; fun-ent las entradas; fun-sal el resultado.
evaluar-en-tabla.
    if fn-tipo(fn-i) not = 9
        perform evaluar-una
        exit paragraph
    end-if
    move fn-i to fn-lista
    move fun-entradas to fn-copia
    perform varying fn-k from 1 by 1 until fn-k > fn-sal(fn-lista)
        set ahi-p to address of en-nada(fn-a(fn-lista) + fn-k)
        move fnum(ahi) to fn-i
        if fn-tipo(fn-i) not = 9
            move fn-copia to fun-entradas
            perform evaluar-una
            move fun-sal(1) to fn-junta(fn-k)
        end-if
    end-perform
    move fn-juntas to fun-salidas
    move fn-sal(fn-lista) to fun-sal-n.

evaluar-una.
    perform 8 times
        if fn-tipo(fn-i) < 8
            perform varying cal-i from 1 by 1 until cal-i > fn-ent(fn-i)
                set ahi-p to address of en-nada(fn-dom(fn-i) + cal-i * 2 - 1)
                if fun-ent(cal-i) < fnum(ahi)
                    move fnum(ahi) to fun-ent(cal-i)
                end-if
                if fun-ent(cal-i) > fnum(ahi + 1)
                    move fnum(ahi + 1) to fun-ent(cal-i)
                end-if
            end-perform
        end-if
        move fn-sal(fn-i) to fun-sal-n
        evaluate fn-tipo(fn-i)
            when 1
                perform evaluar-muestreada
                exit perform
            when 2
                perform evaluar-exponencial
                exit perform
            when 3
                perform evaluar-cosida
            when 4
                perform evaluar-calculadora
                exit perform
            when 8
                move fun-entradas to fun-salidas
                move 1 to fun-sal-n
                exit perform
            when other
                initialize fun-salidas
                exit perform
        end-evaluate
    end-perform
    if fn-ran(fn-i) not = 0
        perform varying cal-i from 1 by 1 until cal-i > fn-sal(fn-i)
            set ahi-p to address of en-nada(fn-ran(fn-i) + cal-i * 2 - 1)
            if fun-sal(cal-i) < fnum(ahi)
                move fnum(ahi) to fun-sal(cal-i)
            end-if
            if fun-sal(cal-i) > fnum(ahi + 1)
                move fnum(ahi + 1) to fun-sal(cal-i)
            end-if
        end-perform
    end-if.

*> raz = raz-n / raz-d, por 2 ** 30. raz-n no puede pasar de raz-d.
razon.
    if raz-d <= 0
        move 0 to raz
    else
        perform until raz-d < 8000000000
            set raz-p to address of en-nada(raz-n / 1024 + 1)
            move raz to raz-n
            set raz-p to address of en-nada(raz-d / 1024 + 1)
            move raz to raz-d
        end-perform
        set raz-p to address of en-nada(raz-n * 1073741824 / raz-d + 1)
    end-if.

evaluar-exponencial.
    evaluate fn-exponente(fn-i)
        when 1000000000
            move fun-ent(1) to nat-y
        when 2000000000
            set nat-y-p to address of
                en-nada(fun-ent(1) * fun-ent(1) / 1000000000 + 1)
        when other
            move fun-ent(1) to nat-x
            move fn-exponente(fn-i) to nat-e
            perform nat-potencia
    end-evaluate
    move nat-y to cal-a
    perform varying cal-j from 1 by 1 until cal-j > fun-sal-n
        set ahi-p to address of en-nada(fn-a(fn-i) + cal-j)
        set alli-p to address of en-nada(fn-b(fn-i) + cal-j)
        set cal-b-p to address of en-nada(fnum(alli) - fnum(ahi) + 1)
        perform multiplicar-cal
        set cal-r-p to address of en-nada(cal-r + fnum(ahi) + 1)
        move cal-r to fun-sal(cal-j)
    end-perform.

*> Elige el tramo y sigue con la funcion que le toca.
evaluar-cosida.
    move fn-a(fn-i) to cal-i
    compute cal-j = fn-b(fn-i) - 2
    perform until cal-i >= cal-j
        if fun-ent(1) < fnum(cal-i + 1)
            exit perform
        end-if
        add 1 to cal-i
    end-perform
    compute cal-j = cal-i - fn-a(fn-i)
    subtract fnum(cal-i) from fun-ent(1) giving raz-n
    subtract fnum(cal-i) from fnum(cal-i + 1) giving raz-d
    perform razon
    compute cal-i = fn-b(fn-i) + cal-j * 2
    set raz-p to address of en-nada(fnum(cal-i)
        + (fnum(cal-i + 1) - fnum(cal-i)) * raz / 1073741824 + 1)
    move raz to fun-ent(1)
    move fnum(fn-c(fn-i) + cal-j) to fn-i.

*> Interpola en todas las entradas si son cuatro o menos.
evaluar-muestreada.
    move fun-sal-n to mue-paso
    move 1 to mue-esquinas
    perform varying cal-i from 1 by 1 until cal-i > fn-ent(fn-i)
        set ahi-p to address of en-nada(fn-dom(fn-i) + cal-i * 2 - 1)
        subtract fnum(ahi) from fun-ent(cal-i) giving raz-n
        subtract fnum(ahi) from fnum(ahi + 1) giving raz-d
        perform razon
        set ahi-p to address of en-nada(fn-b(fn-i) + cal-i * 2 - 1)
        move fnum(ahi) to raz-n
        move fnum(ahi + 1) to raz-d
        set mue-valor-p to address of
            en-nada(raz-n + (raz-d - raz-n) * raz / 1073741824 + 1)
        if mue-valor < 0
            move 0 to mue-valor
        end-if
        set mue-ent-p(cal-i) to address of en-nada(mue-valor / 65536 + 1)
        set ahi-p to address of en-nada(fn-a(fn-i) + cal-i)
        if mue-ent(cal-i) >= fnum(ahi) - 1
            subtract 1 from fnum(ahi) giving mue-ent(cal-i)
            move 0 to mue-frac(cal-i)
        else
            set mue-frac-p(cal-i) to address of
                en-nada(mue-valor - mue-ent(cal-i) * 65536 + 1)
        end-if
        if cal-i > 4 and mue-frac(cal-i) >= 32768
            add 1 to mue-ent(cal-i)
        end-if
        move mue-paso to mue-salto(cal-i)
        set mue-paso-p to address of
            en-nada(mue-paso * fnum(ahi) + 1)
        if cal-i < 5
            add mue-esquinas to mue-esquinas
        end-if
    end-perform
    initialize fun-salidas
    perform varying mue-esquina from 0 by 1
            until mue-esquina >= mue-esquinas
        move 65536 to mue-peso
        move fn-c(fn-i) to mue-base
        move mue-esquina to mue-resto
        perform varying cal-i from 1 by 1
                until cal-i > fn-ent(fn-i) or mue-peso = 0
            divide mue-resto by 2 giving mue-mitad remainder cal-j
            move mue-mitad to mue-resto
            if cal-j = 1
                set mue-peso-p to address of
                    en-nada(mue-peso * mue-frac(cal-i) / 65536 + 1)
            else
                if cal-i < 5
                    set mue-peso-p to address of en-nada(
                        mue-peso * (65536 - mue-frac(cal-i)) / 65536 + 1)
                end-if
            end-if
            set mue-base-p to address of en-nada(mue-base
                + (mue-ent(cal-i) + cal-j) * mue-salto(cal-i) + 1)
        end-perform
        if mue-peso > 0
            perform varying cal-j from 1 by 1 until cal-j > fun-sal-n
                set ahi-p to address of en-nada(mue-base + cal-j)
                set mue-suma-p to address of
                    en-nada(fun-sal(cal-j) + fnum(ahi) * mue-peso + 1)
                move mue-suma to fun-sal(cal-j)
            end-perform
        end-if
    end-perform
    perform varying cal-j from 1 by 1 until cal-j > fun-sal-n
        set mue-suma-p to address of en-nada(fun-sal(cal-j) / 65536 + 1)
        move mue-suma to fun-sal(cal-j)
    end-perform.

*> La pila empieza en 11 para que un programa mal hecho no salga de ella. Lo
*> que tome de debajo vale cero, y no lo que dejara el pixel anterior.
*> Con enteros por mil millones. Si algo no cabe, se repite con coma flotante.
evaluar-calculadora.
    move low-values to cal-fondo
    move 10 to cal-n
    move 0 to cal-gran
    perform varying cal-i from 1 by 1 until cal-i > fn-ent(fn-i)
        add 1 to cal-n
        move fun-ent(cal-i) to cal(cal-n)
        if fun-ent(cal-i) > cal-tope or fun-ent(cal-i) < cal-tope-menos
            move 1 to cal-gran
        end-if
    end-perform
    move fn-a(fn-i) to cod-i
    perform until cod-i > fn-b(fn-i) or cal-gran = 1
        evaluate true
            when cal-n < 10  move 10 to cal-n
            when cal-n > 200 move 200 to cal-n
        end-evaluate
        move cal(cal-n) to cal-b
        evaluate cod-op(cod-i)
            when 1
                add 1 to cal-n
                move cod-valor(cod-i) to cal(cal-n)
            when 2
                subtract 1 from cal-n
                if cal-b = 0
                    compute cod-i = cod-salto(cod-i) - 1
                end-if
            when 3
                compute cod-i = cod-salto(cod-i) - 1
            when 4
                subtract 1 from cal-n
            when 5
                add 1 to cal-n
                move cal-b to cal(cal-n)
            when 6
                move cal(cal-n - 1) to cal(cal-n)
                move cal-b to cal(cal-n - 1)
            when 7
                perform copiar-cal
            when 8
                divide cal-b by 1000000000 giving cal-cuantos
                if cal-cuantos >= 0 and cal-cuantos < cal-n - 1
                    set ahi-p to address of en-nada(cal-n - cal-cuantos)
                    move cal(ahi) to cal(cal-n)
                end-if
            when 9
                perform rotar-cal
            when 41
                move 1 to cal-gran
            when other
                move cod-op(cod-i) to cal-op
                if cal-op < 23
                    perform operar-uno
                else
                    subtract 1 from cal-n
                    move cal(cal-n) to cal-a
                    perform operar-dos
                end-if
                move cal-r to cal(cal-n)
                if cal-r > cal-tope or cal-r < cal-tope-menos
                    move 1 to cal-gran
                end-if
        end-evaluate
        add 1 to cod-i
    end-perform
    if cal-gran = 1
        perform evaluar-con-reales
        exit paragraph
    end-if
    perform varying cal-i from fun-sal-n by -1 until cal-i < 1
        move 0 to fun-sal(cal-i)
        if cal-n > 10
            move cal(cal-n) to fun-sal(cal-i)
            subtract 1 from cal-n
        end-if
    end-perform.

copiar-cal.
    subtract 1 from cal-n
    divide cal-b by 1000000000 giving cal-cuantos
    if cal-cuantos > 0 and cal-cuantos <= cal-n - 10
        perform varying cal-i from 1 by 1 until cal-i > cal-cuantos
            set ahi-p to address of en-nada(cal-n - cal-cuantos + cal-i + 1)
            move cal(ahi) to cal(cal-n + cal-i)
        end-perform
        add cal-cuantos to cal-n
    end-if.

rotar-cal.
    divide cal-b by 1000000000 giving cal-giro
    divide cal(cal-n - 1) by 1000000000 giving cal-cuantos
    subtract 2 from cal-n
    if cal-cuantos < 2 or cal-cuantos > cal-n - 10
        exit paragraph
    end-if
    compute cal-giro = function mod(cal-giro cal-cuantos)
    if cal-giro = 0
        exit paragraph
    end-if
    perform varying cal-i from 1 by 1 until cal-i > cal-cuantos
        set ahi-p to address of en-nada(cal-n - cal-cuantos + cal-i + 1)
        move cal(ahi) to cal-c(cal-i)
    end-perform
    move cal-giro to cal-j
    perform varying cal-i from 1 by 1 until cal-i > cal-cuantos
        add 1 to cal-j
        if cal-j > cal-cuantos
            move 1 to cal-j
        end-if
        set ahi-p to address of en-nada(cal-n - cal-cuantos + cal-j + 1)
        move cal-c(cal-i) to cal(ahi)
    end-perform.

*> cal-r = cal-a x cal-b, partiendo los factores para que quepan.
multiplicar-cal.
    set cal-r-p to address of en-nada(cal-a * (cal-b / 1000000000)
        + (cal-a / 1000000000)
        * (cal-b - cal-b / 1000000000 * 1000000000)
        + (cal-a - cal-a / 1000000000 * 1000000000)
        * (cal-b - cal-b / 1000000000 * 1000000000) / 1000000000 + 1).

dividir-cal.
    evaluate true
        when cal-b = 0
            move 0 to cal-r
        when cal-b < 9000000000 and cal-b > -9000000000
            set cal-r-p to address of en-nada(
                cal-a / cal-b * 1000000000
                + (cal-a - cal-a / cal-b * cal-b) * 1000000000 / cal-b + 1)
        when other
            set cal-r-p to address of
                en-nada(cal-a * 1000 / (cal-b / 1000000) + 1)
    end-evaluate.

operar-uno.
    evaluate cal-op
        when 10
            subtract cal-b from 0 giving cal-r
        when 11
            move cal-b to cal-r
            if cal-r < 0
                subtract cal-b from 0 giving cal-r
            end-if
        when 13
            set cal-r-p to address of
                en-nada(cal-b / 1000000000 * 1000000000 + 1)
        when 14
            perform suelo-cal
        when 15
            subtract cal-b from 0 giving cal-b
            perform suelo-cal
            subtract cal-r from 0 giving cal-r
        when 16
            add 500000000 to cal-b
            perform suelo-cal
        when 17
            perform raiz-cal
        when 18
            perform seno-cal
        when 19
            add 90000000000 to cal-b
            perform seno-cal
        when 20
            move cal-b to nat-x
            perform nat-logaritmo
            move nat-y to cal-r
        when 21
            move cal-b to nat-x
            perform nat-logaritmo
            set cal-r-p to address of
                en-nada(nat-y * 434294482 / 1000000000 + 1)
        when 22
            if cal-b = 0
                move 1000000000 to cal-r
            else
                move 0 to cal-r
            end-if
    end-evaluate.

suelo-cal.
    set cal-r-p to address of en-nada(cal-b / 1000000000 * 1000000000 + 1)
    if cal-r > cal-b
        subtract 1000000000 from cal-r
    end-if.

raiz-cal.
    evaluate true
        when cal-b <= 0
            move 0 to cal-r
        when cal-b < 9000000000
            compute raiz-de = cal-b * 1000000000
            perform raiz-entera
            move raiz to cal-r
        when other
            compute raiz-de = cal-b * 10
            perform raiz-entera
            compute cal-r = raiz * 10000
    end-evaluate.

*> raiz = raiz cuadrada entera de raiz-de, por Newton.
raiz-entera.
    if raiz-de <= 0
        move 0 to raiz
        exit paragraph
    end-if
*>  La anterior suele ser parecida: con ella bastan dos o tres vueltas.
    set raiz-otra-p to address of en-nada(raiz-de / raiz-previa + 1)
    if raiz-otra < raiz-previa * 4 and raiz-previa < raiz-otra * 4
        set raiz-p to address of en-nada((raiz-otra + raiz-previa) / 2 + 1)
    else
        move 1 to raiz
        move raiz-de to raiz-otra
        perform until raiz-otra < 4
            set raiz-otra-p to address of en-nada(raiz-otra / 4 + 1)
            set raiz-p to address of en-nada(raiz * 2 + 1)
        end-perform
        set raiz-p to address of en-nada(raiz * 2 + 1)
    end-if
    perform forever
        set raiz-otra-p to address of
            en-nada((raiz + raiz-de / raiz) / 2 + 1)
        if raiz-otra >= raiz
            exit perform
        end-if
        move raiz-otra to raiz
    end-perform
    move raiz to raiz-previa.

seno-cal.
    if seno-listo = 0
        perform preparar-seno
    end-if
    set cal-r-p to address of
        en-nada(cal-b - cal-b / vuelta-entera * vuelta-entera + 1)
    if cal-r < 0
        add 360000000000 to cal-r
    end-if
    move cal-r to cal-b
    set raz-p to address of en-nada(cal-b / 100000000 + 1)
    move raz to cal-i
    set cal-r-p to address of en-nada(seno(cal-i + 1)
        + (seno(cal-i + 2) - seno(cal-i + 1))
        * (cal-b - raz * 100000000) / 100000000 + 1).

preparar-seno.
    move 1 to seno-listo
    move 0 to seno-a
    move 1 to seno-b
    perform varying cal-i from 1 by 1 until cal-i > 3602
        compute seno(cal-i) rounded = seno-a * 1000000000
        compute seno-c rounded = seno-a * seno-pb + seno-b * seno-pa
        compute seno-b rounded = seno-b * seno-pb - seno-a * seno-pa
        move seno-c to seno-a
    end-perform.

operar-dos.
    evaluate cal-op
        when 23
            set cal-r-p to address of en-nada(cal-a + cal-b + 1)
        when 24
            set cal-r-p to address of en-nada(cal-a - cal-b + 1)
        when 25
            set cal-m-p to address of en-nada((cal-a / 1000000000)
                * (cal-b / 1000000000) + 1)
            if cal-m > 2000000000 or cal-m < -2000000000
                move 1 to cal-gran
            end-if
            perform multiplicar-cal
        when 26
            perform mirar-si-divide
            perform dividir-cal
        when 27
            if cal-b = 0
                move 0 to cal-r
            else
                set cal-r-p to address of
                    en-nada(cal-a / cal-b * 1000000000 + 1)
            end-if
        when 28
            if cal-b = 0
                move 0 to cal-r
            else
                set cal-r-p to address of
                    en-nada(cal-a - cal-a / cal-b * cal-b + 1)
            end-if
        when 29
            move cal-a to nat-x
            move cal-b to nat-e
            if cal-b > 1000000000000 or cal-b < -1000000000000
                move 1 to cal-gran
            else
                perform nat-potencia
                move nat-y to cal-r
                if cal-r >= 485165195000000000
                        or cal-r <= -485165195000000000
                    move 1 to cal-gran
                end-if
            end-if
        when 30
            perform arco-tangente
        when 31
            set cal-r-p to address of en-nada(((cal-a / 1000000000)
                b-and (cal-b / 1000000000)) * 1000000000 + 1)
        when 32
            set cal-r-p to address of en-nada(((cal-a / 1000000000)
                b-or (cal-b / 1000000000)) * 1000000000 + 1)
        when 33
            set cal-r-p to address of en-nada(((cal-a / 1000000000)
                b-xor (cal-b / 1000000000)) * 1000000000 + 1)
        when 40
            if cal-b >= 0
                if cal-b > 30000000000
                    move 1 to cal-gran
                    exit paragraph
                end-if
                compute cal-m = 2000000000 / 2 ** (cal-b / 1000000000)
                if cal-a / 1000000000 > cal-m
                        or cal-a / 1000000000 < - cal-m
                    move 1 to cal-gran
                    exit paragraph
                end-if
                compute cal-r = cal-a * 2 ** (cal-b / 1000000000)
            else
                compute cal-r = function integer(cal-a / 1000000000
                    / 2 ** (- cal-b / 1000000000)) * 1000000000
            end-if
        when other
            move 0 to cal-r
            evaluate true
                when cal-op = 34 and cal-a > cal-b
                when cal-op = 35 and cal-a >= cal-b
                when cal-op = 36 and cal-a < cal-b
                when cal-op = 37 and cal-a <= cal-b
                when cal-op = 38 and cal-a = cal-b
                when cal-op = 39 and cal-a not = cal-b
                    move 1000000000 to cal-r
            end-evaluate
    end-evaluate.

*> Lo que no cabe al dividir: el resultado o el paso intermedio.
mirar-si-divide.
    if cal-b = 0
        exit paragraph
    end-if
    if cal-b < 9000000000 and cal-b > -9000000000
        set cal-m-p to address of en-nada(cal-a / cal-b + 1)
        if cal-m > 2000000000 or cal-m < -2000000000
            move 1 to cal-gran
        end-if
    else
        if cal-a > cal-medio or cal-a < cal-medio-menos
            move 1 to cal-gran
        end-if
    end-if.

*> Lo mismo que evaluar-calculadora, mas despacio y sin tope.
evaluar-con-reales.
    move low-values to cal-fondo
    move 10 to cal-n
    perform varying cal-i from 1 by 1 until cal-i > fn-ent(fn-i)
        add 1 to cal-n
        compute cal-real(cal-n) = fun-ent(cal-i) / 1000000000
    end-perform
    move fn-a(fn-i) to cod-i
    perform until cod-i > fn-b(fn-i)
        evaluate true
            when cal-n < 10  move 10 to cal-n
            when cal-n > 200 move 200 to cal-n
        end-evaluate
        move cal-real(cal-n) to real-b
        evaluate cod-op(cod-i)
            when 1
                add 1 to cal-n
                compute cal-real(cal-n) = cod-valor(cod-i) / 1000000000
            when 41
                add 1 to cal-n
                move cod-real(cod-i) to cal-real(cal-n)
            when 2
                subtract 1 from cal-n
                if real-b = 0
                    compute cod-i = cod-salto(cod-i) - 1
                end-if
            when 3
                compute cod-i = cod-salto(cod-i) - 1
            when 4
                subtract 1 from cal-n
            when 5
                add 1 to cal-n
                move real-b to cal-real(cal-n)
            when 6
                move cal-real(cal-n - 1) to cal-real(cal-n)
                move real-b to cal-real(cal-n - 1)
            when 7
                perform real-a-entero
                perform copiar-cal
            when 8
                perform real-a-entero
                divide cal-b by 1000000000 giving cal-cuantos
                if cal-cuantos >= 0 and cal-cuantos < cal-n - 1
                    set ahi-p to address of en-nada(cal-n - cal-cuantos)
                    move cal(ahi) to cal(cal-n)
                end-if
            when 9
                move cal-real(cal-n - 1) to real-b
                perform real-a-entero
                move cal-b to cal(cal-n - 1)
                move cal-real(cal-n) to real-b
                perform real-a-entero
                perform rotar-cal
            when other
                move cod-op(cod-i) to cal-op
                move 0 to real-r
                if cal-op < 23
                    perform operar-real
                else
                    subtract 1 from cal-n
                    move cal-real(cal-n) to real-a
                    perform operar-dos-reales
                end-if
                move real-r to cal-real(cal-n)
        end-evaluate
        add 1 to cod-i
    end-perform
    perform varying cal-i from fun-sal-n by -1 until cal-i < 1
        move 0 to fun-sal(cal-i)
        if cal-n > 10
            move cal-real(cal-n) to real-b
            perform real-a-entero
            move cal-b to fun-sal(cal-i)
            subtract 1 from cal-n
        end-if
    end-perform.

*> real-b -> cal-b, por mil millones y sin pasarse.
real-a-entero.
    evaluate true
        when real-b >= 2000000000
            move cal-tope to cal-b
        when real-b <= -2000000000
            move cal-tope-menos to cal-b
        when other
            compute cal-b = real-b * 1000000000
    end-evaluate.

*> Lo pequeno se calcula como siempre; lo grande se reduce antes.
operar-real.
    if real-b < 2000000000 and real-b > -2000000000
        perform real-a-entero
        evaluate cal-op
            when 10
                compute real-r = 0 - real-b
            when 11
                move real-b to real-r
                if real-b < 0
                    compute real-r = 0 - real-b
                end-if
            when 22
                if real-b = 0
                    move 1 to real-r
                end-if
            when other
                perform operar-uno
                compute real-r = cal-r / 1000000000
        end-evaluate
        exit paragraph
    end-if
    evaluate cal-op
        when 10
            compute real-r = 0 - real-b
        when 11
            move real-b to real-r
            if real-b < 0
                compute real-r = 0 - real-b
            end-if
        when 13
            perform parte-entera
        when 14
            perform parte-entera
            perform bajar-si-pasa
        when 15
            perform parte-entera
            compute real-suma = real-b - real-r
            if real-suma > 0
                compute real-r = real-r + 1
            end-if
        when 16
            compute real-b = real-b + 0.5
            perform parte-entera
            perform bajar-si-pasa
        when 17
            if real-b > 0
                compute real-r = real-b ** 0.5
                    on size error move 0 to real-r
                end-compute
            end-if
        when 18
        when 19
            move real-b to real-a
            compute real-b = real-a / 360
            perform parte-entera
            compute real-b = real-a - real-r * 360
            perform real-a-entero
            perform operar-uno
            compute real-r = cal-r / 1000000000
        when 20
        when 21
            if real-b > 0
                move 0 to real-suma
                perform until real-b < 1000000000
                    compute real-b = real-b / 1073741824
                    compute real-suma = real-suma + 20.79441541679836
                end-perform
                compute nat-x = real-b * 1000000000
                perform nat-logaritmo
                compute real-r = nat-y / 1000000000 + real-suma
                if cal-op = 21
                    compute real-r = real-r * 0.4342944819032518
                end-if
            else
                move -20 to real-r
            end-if
        when other
            move 0 to real-r
    end-evaluate.

*> real-b sin decimales, en real-r. Pasado cierto tamano ya no tiene.
parte-entera.
    move real-b to real-r
    if real-b < 9000000000000000 and real-b > -9000000000000000
        move real-b to real-ent
        move real-ent to real-r
    end-if.

*> Dos reales casi iguales se toman por iguales: se mira la resta.
bajar-si-pasa.
    compute real-suma = real-r - real-b
    if real-suma > 0
        compute real-r = real-r - 1
    end-if.

operar-dos-reales.
    evaluate cal-op
        when 23
            compute real-r = real-a + real-b
                on size error move 0 to real-r
            end-compute
        when 24
            compute real-r = real-a - real-b
                on size error move 0 to real-r
            end-compute
        when 25
            compute real-r = real-a * real-b
                on size error move 0 to real-r
            end-compute
        when 26
            if real-b not = 0
                compute real-r = real-a / real-b
                    on size error move 0 to real-r
                end-compute
            end-if
        when 27
        when 28
            if real-b not = 0
                move real-b to real-suma
                compute real-b = real-a / real-suma
                    on size error move 0 to real-b
                end-compute
                perform parte-entera
                if cal-op = 28
                    compute real-r = real-a - real-r * real-suma
                end-if
            end-if
        when 29
            evaluate true
                when real-b = 0
                    move 1 to real-r
                when real-a > 0
                    compute real-r = real-a ** real-b
                        on size error move 0 to real-r
                    end-compute
                when function abs(real-b) < 1000
                    move real-b to nat-par
                    compute real-suma = real-b - nat-par
                    if real-suma = 0
                        compute real-r = function abs(real-a) ** real-b
                            on size error move 0 to real-r
                        end-compute
                        if function mod(nat-par 2) = 1
                            compute real-r = 0 - real-r
                        end-if
                    end-if
            end-evaluate
        when 30
            move function abs(real-a) to real-suma
            if function abs(real-b) > real-suma
                move function abs(real-b) to real-suma
            end-if
            if real-suma > 1000000
                compute real-a = real-a / real-suma
                compute real-b = real-b / real-suma
            end-if
            compute cal-a = real-a * 1000000000
            compute cal-b = real-b * 1000000000
            perform arco-tangente
            compute real-r = cal-r / 1000000000
        when 31
        when 32
        when 33
            if function abs(real-a) < 9000000000000000000
                    and function abs(real-b) < 9000000000000000000
                move real-a to real-ent
                move real-b to real-ent-b
                evaluate cal-op
                    when 31
                        compute real-ent = real-ent b-and real-ent-b
                    when 32
                        compute real-ent = real-ent b-or real-ent-b
                    when 33
                        compute real-ent = real-ent b-xor real-ent-b
                end-evaluate
                move real-ent to real-r
            end-if
        when 40
            if function abs(real-b) < 1000
                move real-b to real-suma
                compute real-b = real-a * 2 ** real-suma
                    on size error move 0 to real-b
                end-compute
                perform parte-entera
                perform bajar-si-pasa
            end-if
        when other
            compute real-suma = real-a - real-b
            evaluate true
                when cal-op = 34 and real-suma > 0
                when cal-op = 35 and real-suma >= 0
                when cal-op = 36 and real-suma < 0
                when cal-op = 37 and real-suma <= 0
                when cal-op = 38 and real-suma = 0
                when cal-op = 39 and real-suma not = 0
                    move 1 to real-r
            end-evaluate
    end-evaluate.

*> Angulo de (cal-b, cal-a), de 0 a 360 grados.
arco-tangente.
    move cal-a to nat-x
    move cal-b to nat-z
    if nat-x < 0
        subtract nat-x from 0 giving nat-x
    end-if
    if nat-z < 0
        subtract nat-z from 0 giving nat-z
    end-if
    if nat-x > nat-z
        move nat-z to raz-n
        move nat-x to raz-d
    else
        move nat-x to raz-n
        move nat-z to raz-d
    end-if
    perform razon
    set nat-z2-p to address of en-nada(raz * raz / 1073741824 + 1)
    move serie-atan(9) to nat-s
    perform varying nat-i from 8 by -1 until nat-i < 1
        set nat-s-p to address of en-nada(
            nat-s * nat-z2 / 1073741824 + serie-atan(nat-i) + 1)
    end-perform
    set nat-s-p to address of en-nada(nat-s * raz / 1073741824 + 1)
    set cal-r-p to address of
        en-nada(nat-s * 572957795 / 1073741824 * 100 + 1)
    if nat-x > nat-z
        subtract cal-r from 90000000000 giving cal-r
    end-if
    if cal-b < 0
        subtract cal-r from 180000000000 giving cal-r
    end-if
    if cal-a < 0
        subtract cal-r from 360000000000 giving cal-r
    end-if.

*> ------------------------------------------- Potencias sin la biblioteca
*> nat-y = nat-x ** nat-e. Todo va por mil millones.
nat-potencia.
    divide nat-e by 1000000000 giving nat-par
    evaluate true
        when nat-e = 0
            move 1000000000 to nat-y
        when nat-e = 1000000000
            move nat-x to nat-y
        when nat-x < 0 and nat-e = nat-par * 1000000000
            subtract nat-x from 0 giving nat-x
            perform nat-potencia-de-positivo
            if function mod(nat-par 2) = 1
                subtract nat-y from 0 giving nat-y
            end-if
        when nat-x <= 0
            move 0 to nat-y
        when other
            perform nat-potencia-de-positivo
    end-evaluate.

nat-potencia-de-positivo.

    perform nat-logaritmo
    set nat-y-p to address of
        en-nada(nat-y / 1000 * (nat-e / 1000) / 1000 + 1)
    perform nat-exponencial.

nat-logaritmo.
    if nat-x <= 0
        move -20000000000 to nat-y
        exit paragraph
    end-if
    move 0 to nat-k
    move nat-x to nat-z2
    perform until nat-z2 < 2000000000
        set nat-z2-p to address of en-nada(nat-z2 / 2 + 1)
        add 1 to nat-k
    end-perform
    perform until nat-z2 >= 1000000000
        add nat-z2 to nat-z2
        subtract 1 from nat-k
    end-perform
    set nat-z-p to address of en-nada((nat-z2 - 1000000000) * 1073741824
        / (nat-z2 + 1000000000) + 1)
    set nat-z2-p to address of en-nada(nat-z * nat-z / 1073741824 + 1)
    move serie-ln(8) to nat-s
    perform varying nat-i from 7 by -1 until nat-i < 1
        set nat-s-p to address of en-nada(
            nat-s * nat-z2 / 1073741824 + serie-ln(nat-i) + 1)
    end-perform
    set nat-s-p to address of en-nada(nat-s * nat-z / 1073741824 + 1)
    set nat-y-p to address of en-nada(
        nat-s * 2000000000 / 1073741824 + nat-k * 693147181 + 1).

*> nat-y = e ** nat-y
nat-exponencial.
    evaluate true
        when nat-y > 20000000000
            move 485165195000000000 to nat-y
            exit paragraph
        when nat-y < -21000000000
            move 0 to nat-y
            exit paragraph
    end-evaluate
    set nat-k-p to address of en-nada(nat-y / 693147181 + 1)
    if nat-k * 693147181 > nat-y
        subtract 1 from nat-k
    end-if
    set nat-z-p to address of en-nada((nat-y - nat-k * 693147181)
        * 1073741824 / 1000000000 + 1)
    move 1073741824 to nat-s
    perform varying nat-i from 11 by -1 until nat-i < 1
        set nat-s-p to address of en-nada(
            nat-s * nat-z / 1073741824 / nat-i + 1073741824 + 1)
    end-perform
    set nat-y-p to address of en-nada(nat-s * 1000000000 / 1073741824 + 1)
    perform until nat-k = 0
        if nat-k > 0
            add nat-y to nat-y
            subtract 1 from nat-k
        else
            set nat-y-p to address of en-nada(nat-y / 2 + 1)
            add 1 to nat-k
        end-if
    end-perform.

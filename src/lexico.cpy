*> ===================================================== Analizador lexico
*> Lee doc desde lugar hasta lim. Deja el tipo en tok-tipo.
leer-token.
    perform saltar-blancos
    move lugar to tok-ini
    if lugar > lim
        set es-fin to true
        exit paragraph
    end-if
    evaluate true
        when clase-car(car-num + 1) = 1
        when es-inicio-numero
            perform leer-numero
        when car = "/"
            perform leer-nombre
        when car = "("
            perform leer-cadena
        when car = "["
            set es-lista-abre to true
            add 1 to lugar
        when car = "]"
            set es-lista-cierra to true
            add 1 to lugar
        when car = "<"
            if lugar < lim and doc(lugar + 1:1) = "<"
                set es-dic-abre to true
                add 2 to lugar
            else
                perform leer-cadena-hex
            end-if
        when car = ">"
            if lugar < lim and doc(lugar + 1:1) = ">"
                set es-dic-cierra to true
                add 2 to lugar
            else
                set es-otro to true
                add 1 to lugar
            end-if
        when es-delim
            set es-otro to true
            add 1 to lugar
        when other
            perform leer-regular
            set es-palabra to true
    end-evaluate.

saltar-blancos.
    if lugar < 1
        move pos-nula to lugar
    end-if
    perform until lugar > lim
        move doc(lugar:1) to car
        evaluate true
            when clase-car(car-num + 1) = 2
                set lugar-p to address of en-nada(lugar + 2)
            when car = "%"
                perform until lugar > lim
                        or doc(lugar:1) = x"0A" or doc(lugar:1) = x"0D"
                    add 1 to lugar
                end-perform
            when other
                exit perform
        end-evaluate
    end-perform.

leer-regular.
    move spaces to tok-texto
    move 0 to tok-largo
    perform until lugar > lim
        move doc(lugar:1) to car
        if clase-car(car-num + 1) > 1
            exit perform
        end-if
        if tok-largo < 128
            add 1 to tok-largo
            move car to tok-texto(tok-largo:1)
        end-if
        add 1 to lugar
    end-perform.

*> tok-num lleva el valor por mil millones. tok-ent, la parte entera.
leer-numero.
    move 0 to num-sobran num-signo num-digitos num-decimales num-ent num-parte
    move 0 to tok-con-punto
    if car = "-"
        move 1 to num-signo
        add 1 to lugar
    else
        if car = "+"
            add 1 to lugar
        end-if
    end-if
    perform until lugar > lim
        move doc(lugar:1) to car
        if clase-car(car-num + 1) not = 1
            exit perform
        end-if
        if num-digitos < 17
            set num-ent-p to address of en-nada(num-ent * 10 + car-num - 47)
            add 1 to num-digitos
        else
            add 1 to num-sobran
        end-if
        set lugar-p to address of en-nada(lugar + 2)
    end-perform
    if lugar <= lim and car = "."
        move 1 to tok-con-punto
        add 1 to lugar
        perform until lugar > lim
            move doc(lugar:1) to car
            if clase-car(car-num + 1) not = 1
                exit perform
            end-if
            if num-decimales < 9
                set num-parte-p to address of
                    en-nada(num-parte * 10 + car-num - 47)
                add 1 to num-decimales
            end-if
            set lugar-p to address of en-nada(lugar + 2)
        end-perform
    end-if
    if lugar <= lim and clase-car(car-num + 1) = 0
        if car not = "-" and car not = "."
            move tok-ini to lugar
            perform leer-regular
            set es-palabra to true
            exit paragraph
        end-if
        perform leer-regular
    end-if
    if num-ent > 9000000000
        move 9000000000000000000 to tok-num
        compute tok-gran = num-ent * 10 ** num-sobran
            + num-parte * pot-diez(num-decimales + 1) / 1000000000
            on size error move 0 to tok-gran
        end-compute
        if num-signo = 1
            compute tok-gran = - tok-gran
        end-if
    else
        set tok-num-p to address of en-nada(num-ent * 1000000000
            + num-parte * pot-diez(num-decimales + 1) + 1)
    end-if
    if num-signo = 1
        set tok-num-p to address of en-nada(1 - tok-num)
        set tok-ent-p to address of en-nada(1 - num-ent)
    else
        move num-ent to tok-ent
    end-if
    set es-numero to true.

*> Los nombres pueden llevar bytes escritos como #xx.
leer-nombre.
    move spaces to tok-texto
    move 0 to tok-largo
    add 1 to lugar
    perform until lugar > lim
        move doc(lugar:1) to car
        if clase-car(car-num + 1) > 1
            exit perform
        end-if
        if car = "#" and lugar + 2 <= lim
            move doc(lugar + 1:1) to hex-car
            move hex-de(hex-num + 1) to hex-alto
            move doc(lugar + 2:1) to hex-car
            move hex-de(hex-num + 1) to hex-bajo
            if hex-alto < 16 and hex-bajo < 16
                compute hex-valor = hex-alto * 16 + hex-bajo
                move hex-octeto to car
                add 2 to lugar
            end-if
        end-if
        if tok-largo < 128
            add 1 to tok-largo
            move car to tok-texto(tok-largo:1)
        end-if
        add 1 to lugar
    end-perform
    set es-nombre to true.

*> Las cadenas quedan descodificadas en cadena(1:cad-largo).
leer-cadena.
    move 0 to cad-largo cad-nivel
    add 1 to lugar
    perform until lugar > lim
        move doc(lugar:1) to car
        evaluate car
            when "\"
                perform leer-escape
            when "("
                add 1 to cad-nivel
                perform guardar-en-cadena
            when ")"
                if cad-nivel = 0
                    add 1 to lugar
                    exit perform
                end-if
                subtract 1 from cad-nivel
                perform guardar-en-cadena
            when other
                perform guardar-en-cadena
        end-evaluate
        add 1 to lugar
    end-perform
    set es-cadena to true.

guardar-en-cadena.
    if cad-largo < 65535
        add 1 to cad-largo
        move car to cadena(cad-largo:1)
    end-if.

leer-escape.
    add 1 to lugar
    move doc(lugar:1) to car
    evaluate car
        when "n" move x"0A" to car
        when "r" move x"0D" to car
        when "t" move x"09" to car
        when "b" move x"08" to car
        when "f" move x"0C" to car
        when x"0A"
            exit paragraph
        when x"0D"
            if doc(lugar + 1:1) = x"0A"
                add 1 to lugar
            end-if
            exit paragraph
    end-evaluate
    if car >= "0" and car <= "7"
        move 0 to hex-valor
        perform varying num-doble from 1 by 1 until num-doble > 3
            move doc(lugar:1) to car
            if car < "0" or car > "7"
                exit perform
            end-if
            compute hex-valor = hex-valor * 8 + car-num - 48
            add 1 to lugar
        end-perform
        subtract 1 from lugar
        move hex-octeto to car
    end-if
    perform guardar-en-cadena.

leer-cadena-hex.
    move 0 to cad-largo cad-nivel
    add 1 to lugar
    perform until lugar > lim
        move doc(lugar:1) to hex-car
        add 1 to lugar
        if hex-car = ">"
            exit perform
        end-if
        move hex-de(hex-num + 1) to hex-bajo
        if hex-bajo < 16
            if cad-nivel = 0
                move hex-bajo to hex-alto
                move 1 to cad-nivel
            else
                perform guardar-par-hex
                move 0 to cad-nivel
            end-if
        end-if
    end-perform
    if cad-nivel = 1
        move 0 to hex-bajo
        perform guardar-par-hex
    end-if
    set es-cadena to true.

guardar-par-hex.
    compute hex-valor = hex-alto * 16 + hex-bajo
    move hex-octeto to car
    perform guardar-en-cadena.

leer-entero.
    perform leer-token
    if not es-numero or tok-con-punto = 1 or tok-ent < 0
        move "se esperaba un entero en la estructura" to fallo-detalle
        perform fallo-no-valido
        move 0 to tok-ent tok-num
    end-if.

*> Avanza sobre un valor completo, sea simple, lista o diccionario.
saltar-valor.
    perform leer-token
    evaluate true
        when es-dic-abre
        when es-lista-abre
            move 1 to nivel
            perform until nivel = 0
                perform leer-token
                evaluate true
                    when es-dic-abre
                    when es-lista-abre
                        add 1 to nivel
                    when es-dic-cierra
                    when es-lista-cierra
                        subtract 1 from nivel
                    when es-fin
                        move "diccionario o lista sin cerrar"
                            to fallo-detalle
                        perform fallo-no-valido
                        exit paragraph
                end-evaluate
            end-perform
        when es-numero
            move lugar to pos-guardada
            perform leer-token
            if es-numero
                perform leer-token
                if es-palabra and tok-texto = "R"
                    exit paragraph
                end-if
            end-if
            move pos-guardada to lugar
    end-evaluate.

*> Deja el texto del PDF en caracteres seguros para el JSON.
limpiar-token.
    perform varying indice from 1 by 1 until indice > tok-largo
        move tok-texto(indice:1) to car
        if not ((car >= "a" and car <= "z") or (car >= "A" and car <= "Z")
                or es-cifra or car = "*" or car = "-")
            move "?" to tok-texto(indice:1)
        end-if
    end-perform.

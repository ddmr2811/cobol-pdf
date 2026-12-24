*> El bucle rapido de inflar.cob, para octetos sueltos o de dos en dos.
    perform until entrada >= seguro-entrada or salida >= seguro-salida
        set address of ocho to address of entrada-car(entrada)
        move ocho to crudo-texto
        set prod-p to address of en-nada(crudo * potencia(33 - bit-resto) + 1)
        set address of cual to address of
            rapida(1 prod-corto - prod-corto / 2048 * 2048 + 1)
        if cu-extra < es-literal
            add cu-bits to bit-resto
            set prod-p to address of
                en-nada(prod-alto * potencia(33 - cu-bits) + 1)
            set prod-p to address of
                en-nada(prod-bajo * potencia(cu-extra + 1) + 1)
            set suma-p to address of en-nada(prod-alto + cu-base + 1)
            if cu-copia > 16 or cu-copia > suma
                move suma to distancia
                perform copia-delicada
            else
                set suma-p to address of en-nada(salida - suma + 1)
                if suma < primera-salida
                    move 1 to estado
                    perform terminar
                end-if
                set address of de-dieciseis to address of sitio(suma)
                set address of dieciseis to address of sitio(salida)
                traer-dieciseis
                add cu-copia to salida
            end-if
        else
            if cu-extra = es-literal
                move lo-que-vale to sitio(salida)
                add 1 to salida
                add cu-bits to bit-resto
            else
                perform simbolo-raro
                if cu-extra = es-largo
                    exit perform cycle
                end-if
                exit perform
            end-if
        end-if
        set prod-p to address of en-nada(crudo * potencia(33 - bit-resto) + 1)
        set address of cual to address of
            rapida(1 prod-corto - prod-corto / 2048 * 2048 + 1)
        if cu-extra < es-literal
            add cu-bits to bit-resto
            set prod-p to address of
                en-nada(prod-alto * potencia(33 - cu-bits) + 1)
            set prod-p to address of
                en-nada(prod-bajo * potencia(cu-extra + 1) + 1)
            set suma-p to address of en-nada(prod-alto + cu-base + 1)
            if cu-copia > 16 or cu-copia > suma
                move suma to distancia
                perform copia-delicada
            else
                set suma-p to address of en-nada(salida - suma + 1)
                if suma < primera-salida
                    move 1 to estado
                    perform terminar
                end-if
                set address of de-dieciseis to address of sitio(suma)
                set address of dieciseis to address of sitio(salida)
                traer-dieciseis
                add cu-copia to salida
            end-if
        else
            if cu-extra = es-literal
                move lo-que-vale to sitio(salida)
                add 1 to salida
                add cu-bits to bit-resto
            else
                perform simbolo-raro
                if cu-extra = es-largo
                    exit perform cycle
                end-if
                exit perform
            end-if
        end-if
        set suma-p to address of en-nada(bit-resto / 8 + 1)
        add suma to entrada
        set suma-p to address of en-nada(bit-resto - suma * 8 + 1)
        move suma to bit-resto
    end-perform

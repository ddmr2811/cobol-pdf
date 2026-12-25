*> ============================================== Reparto entre nucleos
empezar-reparto.
    move 0 to reparto-hecho parte
    move 1 to partes-n
    perform varying parte-i from 1 by 1 until parte-i > 4100
        move 1 to fila-mia(parte-i)
    end-perform
    move spaces to arg-texto
    accept arg-texto from environment "COBOLPDF_ESPERA_MS"
        on exception
            move spaces to arg-texto
    end-accept
    if arg-texto not = spaces
        perform leer-argumento-entero
        compute reparto-espera = arg-valor * 1000000
    end-if
    move spaces to arg-texto
    accept arg-texto from environment "COBOLPDF_NUCLEOS"
        on exception
            move spaces to arg-texto
    end-accept
    if arg-texto not = spaces
        perform leer-argumento-entero
        move arg-valor to nucleos
    end-if
    move spaces to arg-texto
    accept arg-texto from environment "COBOLPDF_SISTEMA"
        on exception
            move spaces to arg-texto
    end-accept
    if arg-texto not = spaces
        move arg-texto to directorio-sistema
    end-if
    move spaces to arg-texto
    accept arg-texto from environment "COBOLPDF_FINO"
        on exception
            move spaces to arg-texto
    end-accept
    if arg-texto not = spaces
        perform leer-argumento-entero
        move arg-valor to fino-forzado
    end-if
    move spaces to arg-texto
    accept arg-texto from environment "COBOLPDF_HOJA_MIN"
        on exception
            move spaces to arg-texto
    end-accept
    if arg-texto not = spaces
        perform leer-argumento-entero
        move arg-valor to hoja-minima
    end-if
    move spaces to arg-texto
    accept arg-texto from environment "COBOLPDF_FRANJAS_MIN"
        on exception
            move spaces to arg-texto
    end-accept
    if arg-texto not = spaces
        perform leer-argumento-entero
        move arg-valor to fr-minimo
        move 1 to fr-forzar
        move 60000 to pl-minimo
        move 8192 to fr-supuesto
    end-if.

*> Se llama a menudo durante el dibujo. El primer aviso despues de la espera
*> divide el proceso alli donde este.
mirar-reparto.
    if reparto-hecho = 0 and filas-fondo = 0 and fr-larga = 0
        perform leer-reloj
        if ahora - inicio >= reparto-espera
            move 1 to reparto-hecho
            perform contar-nucleos
            if nucleos > 1
                perform dividir-pagina
            end-if
        end-if
    end-if.

contar-nucleos.
    if nucleos = 0
        call "sysconf" using by value clave-nucleos returning nucleos
    end-if
    if nucleos > max-partes
        move max-partes to nucleos
    end-if
    if nucleos > alto-px
        move alto-px to nucleos
    end-if.

*> El proceso se queda con la parte 0. Si no hay memoria compartida o no se
*> pueden crear procesos, sigue solo.
dividir-pagina.
    if hoja-comun = 0
        perform pedir-compartido
        if compartido-direccion = 0
            exit paragraph
        end-if
    end-if
    move nucleos to partes-n
    perform varying parte from 1 by 1 until parte >= partes-n
        call "CBL_GC_FORK" returning proceso
        if proceso = 0
            move 30 to avisos-n
            exit perform
        end-if
        if proceso < 0
            move parte to partes-n
            perform parar-partes
            move 0 to parte
            exit paragraph
        end-if
        move proceso to hijo(parte)
    end-perform
    if parte = partes-n
        move 0 to parte
    end-if
    perform varying parte-i from 1 by 1 until parte-i > alto-px
        if function mod(parte-i - 1, partes-n) not = parte
            move 0 to fila-mia(parte-i)
        end-if
    end-perform.

pedir-compartido.
    move total-bytes to compartido-largo
    call "mmap" using by value sin-puntero compartido-largo 3
        mapa-compartido -1 cero-largo returning compartido-puntero
    if compartido-direccion = -1
        move 0 to compartido-direccion
    end-if.

*> Una hoja grande se reparte ya, y cada proceso blanquea y dibuja sus filas
*> en su sitio. Un contenido muy largo se reparte luego, por franjas, y quiere
*> una hoja propia.
repartir-hoja.
    if hoja-comun = 0
        exit paragraph
    end-if
    if reparto-hecho = 1
        exit paragraph
    end-if
    if lim - lugar >= fr-minimo
        call "munmap" using by value compartido-puntero compartido-largo
        move 0 to hoja-comun
        perform pedir-hoja-propia
        exit paragraph
    end-if
    move 1 to reparto-hecho
    perform contar-nucleos
    if nucleos > max-pronto
        move nucleos to intercambio
        move max-pronto to nucleos
        perform dividir-pagina
        move intercambio to nucleos
    else
        perform dividir-pagina
    end-if
    compute tirada = ancho-px * 3
    move 1 to octeto-px
    perform varying fila from 1 by 1 until fila > alto-px
        if fila-mia(fila) = 1
            move all x"FF" to lienzo-texto(octeto-px:tirada)
        end-if
        add tirada to octeto-px
    end-perform.

parar-partes.
    perform varying parte-i from 1 by 1 until parte-i >= partes-n
        call "kill" using by value hijo(parte-i) 9
        call "waitpid" using by value hijo(parte-i)
            by reference estado-hijo by value 0
    end-perform
    move 1 to partes-n.

*> Los hijos dejan sus filas y terminan. El primero recoge las de todos.
juntar-partes.
    if partes-n = 1
        exit paragraph
    end-if
    set address of compartido to compartido-puntero
    compute tirada = ancho-px * 3
    if parte > 0 and hoja-comun = 0
        perform varying fila from 0 by 1 until fila >= alto-px
            if fila-mia(fila + 1) = 1
                compute octeto-px = fila * tirada + 1
                move lienzo-texto(octeto-px:tirada)
                    to compartido-texto(octeto-px:tirada)
            end-if
        end-perform
    end-if
    if parte > 0
        move 0 to return-code
        stop run
    end-if
    move 0 to peor-codigo
    perform varying parte-i from 1 by 1 until parte-i >= partes-n
        move 0 to estado-hijo
        call "waitpid" using by value hijo(parte-i)
            by reference estado-hijo by value 0
        if estado-hijo not = 0
            move 4 to peor-codigo
        end-if
    end-perform
    if peor-codigo > 0
        move 1 to partes-n
        move "el dibujo no ha terminado" to fallo-detalle
        perform fallo-sistema
    end-if
    if hoja-comun = 1
        move 1 to partes-n
        exit paragraph
    end-if
    perform varying fila from 0 by 1 until fila >= alto-px
        if fila-mia(fila + 1) = 0
            compute octeto-px = fila * tirada + 1
            move compartido-texto(octeto-px:tirada)
                to lienzo-texto(octeto-px:tirada)
        end-if
    end-perform
    move 1 to partes-n
    call "munmap" using by value compartido-puntero compartido-largo.

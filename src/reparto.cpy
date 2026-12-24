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
    end-if.

*> Se llama a menudo durante el dibujo. El primer aviso despues de la espera
*> divide el proceso alli donde este.
mirar-reparto.
    if reparto-hecho = 0 and filas-fondo = 0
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
    move total-bytes to compartido-largo
    call "mmap" using by value sin-puntero compartido-largo 3
        mapa-compartido -1 cero-largo returning compartido-puntero
    if compartido-direccion = -1 or compartido-direccion = 0
        exit paragraph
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
    if parte > 0
        perform varying fila from parte by partes-n until fila >= alto-px
            compute octeto-px = fila * tirada + 1
            move lienzo-texto(octeto-px:tirada)
                to compartido-texto(octeto-px:tirada)
        end-perform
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
    perform varying fila from 0 by 1 until fila >= alto-px
        if fila-mia(fila + 1) = 0
            compute octeto-px = fila * tirada + 1
            move compartido-texto(octeto-px:tirada)
                to lienzo-texto(octeto-px:tirada)
        end-if
    end-perform
    move 1 to partes-n
    call "munmap" using by value compartido-puntero compartido-largo.

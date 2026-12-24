*> Lector PDF en COBOL.
*> Uso: cobolpdf fichero.pdf LADO_PX PREFIJO PAGINA [PAGINA...]
*> Todo el calculo va con enteros: las coordenadas del PDF, por mil
*> millones; las de la imagen, con 16 bits de fraccion.
identification division.
program-id. cobolpdf.

data division.
working-storage section.
copy "datos.cpy".
copy "texto-datos.cpy".
copy "imagen-datos.cpy".
copy "anotaciones-datos.cpy".
copy "reparto-datos.cpy".
copy "lotes-datos.cpy".
copy "mosaicos-datos.cpy".
copy "losas-datos.cpy".

procedure division.
principal.
    perform leer-reloj
    move ahora to inicio
    perform leer-argumentos
    display '{"paso":"motor","nombre":"COBOL PDF","version":"0.4.0"}'
    perform vaciar-salida
    move "abrir" to fase
    perform preparar-tablas
    perform cargar-fichero
    perform leer-xref
    perform comprobar-xref
    perform preparar-cifrado
    perform cargar-contenedores
    perform localizar-raiz
    go to abierto.

*> Segundo intento, tras un error de estructura.
abrir-reparando.
    move 1 to tolerante
    move 0 to en-comunes
    perform reconstruir-xref
    if raiz-pos = 0
        perform buscar-catalogo
    end-if
    move 0 to tolerante
    perform localizar-raiz.

abierto.
    perform calcular-segundos
    move paginas-total to num-texto-a
    display '{"paso":"abrir","s":' function trim(segundos-texto)
        ',"paginas":' function trim(num-texto-a) '}'
    perform vaciar-salida
    move "pagina" to fase
    if pedidas-n > 1
        perform repartir-paginas
        stop run
    end-if
    move pedida(1) to pagina-pedida
    perform una-pagina
    move 0 to return-code
    stop run.

*> Con varias paginas, cada una se dibuja en un proceso hijo que hereda el
*> documento abierto. Asi todas empiezan igual y un fallo no afecta al resto.
repartir-paginas.
    move 0 to peor-codigo
    perform varying pedida-i from 1 by 1 until pedida-i > pedidas-n
        move pedida(pedida-i) to pagina-pedida
        call "CBL_GC_FORK" returning proceso
        if proceso = 0
            perform una-pagina
            move 0 to return-code
            stop run
        end-if
        move 4 to salida-hijo
        if proceso > 0
            move 0 to estado-hijo
            call "waitpid" using by value proceso by reference estado-hijo
                by value 0
            if function mod(estado-hijo 128) = 0
                compute salida-hijo = estado-hijo / 256
            else
                move -1 to salida-hijo
            end-if
        end-if
        if salida-hijo < 0 or salida-hijo > 4 or proceso < 0
            move pagina-pedida to num-texto-c
            display '{"paso":"pagina","n":' function trim(num-texto-c)
                ',"error":"el dibujo no ha terminado"}'
            perform vaciar-salida
            move 4 to salida-hijo
        end-if
        if salida-hijo > peor-codigo
            move salida-hijo to peor-codigo
        end-if
    end-perform
    move peor-codigo to return-code.

*> Quien mide lee cada linea en cuanto sale.
vaciar-salida.
    call "fflush" using by value sin-puntero.

una-pagina.
    perform leer-reloj
    move ahora to inicio
    perform empezar-reparto
    if pagina-pedida > paginas-total
        move "el PDF no tiene esa pagina" to fallo-detalle
        perform fallo-no-valido
    end-if
    perform localizar-pagina
    move 1 to tolerante
    perform leer-capas
    perform medir-pagina
    perform preparar-lienzo
    perform preparar-estado
    perform dibujar-pagina
    perform juntar-partes
    perform calcular-segundos
    move 0 to tolerante
    perform guardar-ppm
    move ancho-pt to valor-pt
    perform formatear-pt
    move pt-texto to pt-ancho-texto
    move alto-pt to valor-pt
    perform formatear-pt
    move ancho-px to num-texto-a
    move alto-px to num-texto-b
    move pagina-pedida to num-texto-c
    display '{"paso":"pagina","n":' function trim(num-texto-c)
        ',"s":' function trim(segundos-texto)
        ',"pt":[' function trim(pt-ancho-texto)
        ',' function trim(pt-texto)
        '],"px":[' function trim(num-texto-a)
        ',' function trim(num-texto-b) ']}'
    perform vaciar-salida.

*> ============================================================== Tiempos
*> El reloj 4 es CLOCK_MONOTONIC_RAW, el mismo numero en Linux y en macOS.
leer-reloj.
    call "clock_gettime" using by value 4 by reference reloj
    if return-code not = 0
        move "no se pudo leer el reloj del sistema" to fallo-detalle
        perform fallo-sistema
    end-if
    compute ahora = reloj-seg * 1000000000 + reloj-nano.

calcular-segundos.
    perform leer-reloj
    compute segundos-texto rounded = (ahora - inicio) / 1000000000.

*> Milmillonesimas de punto a texto, sin ceros decimales sobrantes.
formatear-pt.
    compute pt-editado rounded = valor-pt / 1000000000
    move function trim(pt-editado) to pt-texto
    move function length(function trim(pt-texto)) to indice
    perform until pt-texto(indice:1) not = "0"
        move space to pt-texto(indice:1)
        subtract 1 from indice
    end-perform
    if pt-texto(indice:1) = "."
        move space to pt-texto(indice:1)
    end-if.

*> =========================================================== Argumentos
leer-argumentos.
    accept arg-num from argument-number
    if arg-num < 4 or arg-num > max-pedidas + 3
        move "uso: cobolpdf fichero.pdf LADO_PX PREFIJO PAGINA [PAGINA...]"
            to fallo-detalle
        perform fallo-uso
    end-if
    accept arg-fichero from argument-value
    accept arg-texto from argument-value
    perform leer-argumento-entero
    if arg-valor < 1 or arg-valor > max-lado
        move "LADO_PX debe ser un entero de 1 a 4096" to fallo-detalle
        perform fallo-uso
    end-if
    move arg-valor to lado
    accept arg-prefijo from argument-value
    compute pedidas-n = arg-num - 3
    perform varying pedida-i from 1 by 1 until pedida-i > pedidas-n
        accept arg-texto from argument-value
        perform leer-argumento-entero
        if arg-valor < 1
            move "PAGINA debe ser un entero desde 1" to fallo-detalle
            perform fallo-uso
        end-if
        move arg-valor to pedida(pedida-i)
    end-perform.

leer-argumento-entero.
    move 0 to arg-valor
    perform varying indice from 1 by 1 until indice > 9
        move arg-texto(indice:1) to car
        if not es-cifra
            exit perform
        end-if
        compute arg-valor = arg-valor * 10 + car-num - 48
    end-perform
    if arg-texto(indice:) not = spaces
        move 0 to arg-valor
    end-if.

*> ============================================================== Tablas
preparar-tablas.
    perform varying tab-i from 1 by 1 until tab-i > 256
        move 99 to hex-de(tab-i)
    end-perform
    perform varying tab-i from 0 by 1 until tab-i > 9
        move tab-i to hex-de(tab-i + 49)
    end-perform
    perform varying tab-i from 10 by 1 until tab-i > 15
        move tab-i to hex-de(tab-i + 56) hex-de(tab-i + 88)
    end-perform
    perform varying tab-i from 1 by 1 until tab-i > 256
        compute car-num = tab-i - 1
        evaluate true
            when es-cifra  move 1 to clase-car(tab-i)
            when es-blanco move 2 to clase-car(tab-i)
            when es-delim  move 3 to clase-car(tab-i)
            when other     move 0 to clase-car(tab-i)
        end-evaluate
    end-perform
    move 1000000000 to pot-diez(1)
    perform varying tab-i from 2 by 1 until tab-i > 10
        compute pot-diez(tab-i) = pot-diez(tab-i - 1) / 10
    end-perform
    move 1 to pot-dos(1)
    perform varying tab-i from 2 by 1 until tab-i > 31
        compute pot-dos(tab-i) = pot-dos(tab-i - 1) * 2
    end-perform
    perform varying tab-i from 1 by 1 until tab-i > 520
        compute mitad-de(tab-i) = (tab-i - 1) / 2
    end-perform
    perform varying tab-i from 1 by 1 until tab-i > 2100
        compute alfa-de(tab-i) rounded = (tab-i - 1) * 255 / 2048
        if alfa-de(tab-i) > 255
            move 255 to alfa-de(tab-i)
        end-if
    end-perform
    perform tabla-de-productos
    move 0 to tab-j
    initialize tabla-operadores
    perform varying tab-i from 1 by 1 until tab-i > 70
        move tab-i to tab-j
        if tab-j > op-nada
            move op-nada to tab-j
        end-if
        move tab-j to tabla-op(op-car-1(tab-i) + 1 op-car-2(tab-i) + 1)
    end-perform
    perform varying tab-i from 1 by 1 until tab-i > 6
        compute potencia-curva(tab-i 1) = 4294967296 / 2 ** tab-i
        compute potencia-curva(tab-i 2) = 4294967296 / 4 ** tab-i
        compute potencia-curva(tab-i 3) = 4294967296 / 8 ** tab-i
    end-perform.

*> prod(a + 1, b + 1) = a * b / 255 redondeado, solo con sumas.
tabla-de-productos.
    perform varying tab-i from 1 by 1 until tab-i > 256
        move 127 to tab-suma
        move 0 to mezcla
        perform varying tab-j from 1 by 1 until tab-j > 256
            move mezcla-octeto to prod(tab-i tab-j)
            add tab-i to tab-suma
            subtract 1 from tab-suma
            if tab-suma >= 255
                subtract 255 from tab-suma
                add 1 to mezcla
            end-if
        end-perform
    end-perform.

*> ============================================================= Ficheros
cargar-fichero.
    move 1 to modo-acceso
    call "CBL_OPEN_FILE" using arg-fichero modo-acceso modo-compartir
        modo-dispositivo manejador
    if return-code not = 0
        move "no se puede abrir el fichero" to fallo-detalle
        perform fallo-sistema
    end-if
    move 0 to desplazamiento cantidad
    move 128 to indicador
    call "CBL_READ_FILE" using manejador desplazamiento cantidad
        indicador cabecera
    if return-code not = 0
        move "no se puede medir el fichero" to fallo-detalle
        perform fallo-sistema
    end-if
    move desplazamiento to doc-largo
    if doc-largo > max-doc
        move "fichero de mas de 512 MB" to fallo-detalle
        perform fallo-no-admitido
    end-if
    if doc-largo < 32
        move "fichero demasiado corto para ser un PDF" to fallo-detalle
        move 1 to reparado
        perform fallo-no-valido
    end-if
    move max-reserva to reserva
    call "calloc" using by value reserva uno-largo returning puntero
    set address of zona to puntero
    compute punto = function length(objetos)
    call "calloc" using by value punto uno-largo returning puntero
    set address of objetos to puntero
    move 0 to desplazamiento indicador
    move doc-largo to cantidad
    call "CBL_READ_FILE" using manejador desplazamiento cantidad
        indicador zona
    if return-code not = 0
        move "no se puede leer el fichero" to fallo-detalle
        perform fallo-sistema
    end-if
    call "CBL_CLOSE_FILE" using manejador
    perform varying punto from 1 by 1 until punto > 1024
        if doc(punto:5) = "%PDF-"
            exit perform
        end-if
    end-perform
    if punto > 1024 and doc(1:1) not = "%"
        move "no empieza por %PDF-" to fallo-detalle
        move 1 to reparado
        perform fallo-no-valido
    end-if
    compute pos-nula = doc-largo + 2
    move "null " to doc(pos-nula:5)
    compute zona-fin = doc-largo + 8.

guardar-ppm.
    move ancho-px to num-texto-a
    move alto-px to num-texto-b
    move 1 to cabecera-largo
    string "P6" x"0A" function trim(num-texto-a) " "
        function trim(num-texto-b) x"0A" "255" x"0A"
        delimited by size into cabecera with pointer cabecera-largo
    subtract 1 from cabecera-largo
    move pagina-pedida to num-texto-c
    move spaces to ruta-fichero
    string function trim(arg-prefijo trailing) "_p"
        function trim(num-texto-c) ".ppm"
        delimited by size into ruta-fichero
    move 2 to modo-acceso
    call "CBL_CREATE_FILE" using ruta-fichero modo-acceso modo-compartir
        modo-dispositivo manejador
    if return-code not = 0
        move "no se puede crear el PPM" to fallo-detalle
        perform fallo-sistema
    end-if
    move 0 to desplazamiento indicador
    move cabecera-largo to cantidad
    call "CBL_WRITE_FILE" using manejador desplazamiento cantidad
        indicador cabecera
    if return-code = 0
        move cabecera-largo to desplazamiento
        move total-bytes to cantidad
        call "CBL_WRITE_FILE" using manejador desplazamiento cantidad
            indicador lienzo
    end-if
    if return-code not = 0
        move "no se puede escribir el PPM" to fallo-detalle
        perform fallo-sistema
    end-if
    call "CBL_CLOSE_FILE" using manejador.

copy "lexico.cpy".
copy "objetos.cpy".
copy "cifrado.cpy".
copy "streams.cpy".
copy "pagina.cpy".
copy "anotaciones.cpy".
copy "operadores.cpy".
copy "funciones.cpy".
copy "lotes.cpy".
copy "mosaicos.cpy".
copy "losas.cpy".
copy "degradados.cpy".
copy "grupos.cpy".
copy "trazado.cpy".
copy "texto.cpy".
copy "fuentes.cpy".
copy "letras.cpy".
copy "imagen.cpy".
copy "reparto.cpy".

*> ====================================================== Avisos y fallos
*> Un aviso sale por stderr y no detiene el dibujo.
avisar.
    if fallo-detalle not = aviso-ultimo and avisos-n < 30
        add 1 to avisos-n
        move fallo-detalle to aviso-ultimo
        display "aviso: " function trim(fallo-detalle) upon syserr
    end-if.

fallo-uso.
    move 1 to fallo-codigo
    perform terminar-con-fallo.

fallo-no-valido.
    move 2 to fallo-codigo
    if tolerante = 1
        perform avisar
    else
        perform terminar-con-fallo
    end-if.

fallo-no-admitido.
    move 3 to fallo-codigo
    if tolerante = 1
        perform avisar
    else
        perform terminar-con-fallo
    end-if.

fallo-sistema.
    move 4 to fallo-codigo
    perform terminar-con-fallo.

*> Un error de estructura al abrir da paso a la reparacion, una vez.
terminar-con-fallo.
    if fase = "abrir" and fallo-codigo = 2 and reparado = 0
        move 1 to reparado
        go to abrir-reparando
    end-if
    if parte > 0
        move fallo-codigo to return-code
        stop run
    end-if
    if partes-n > 1
        perform parar-partes
    end-if
    evaluate fase
        when "pagina"
            move pagina-pedida to num-texto-c
            display '{"paso":"pagina","n":' function trim(num-texto-c)
                ',"error":"' function trim(fallo-detalle) '"}'
        when "abrir"
            display '{"paso":"abrir","error":"'
                function trim(fallo-detalle) '"}'
        when other
            display function trim(fallo-detalle) upon syserr
    end-evaluate
    move fallo-codigo to return-code
    stop run.

end program cobolpdf.
